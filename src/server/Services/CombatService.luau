--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AbilityDefs = require(Shared.Definitions.AbilityDefs)
local CombatTuning = require(Shared.Config.CombatTuning)

local CombatService = {}

type RemotesTable = {
	CastAbility: RemoteEvent,
	AbilityEffect: RemoteEvent,
	HitFeedback: RemoteEvent,
}

local lastRequestAt: { [Player]: number } = {}
local abilityReadyAt: { [Player]: { [string]: number } } = {}

local function isFiniteVector(vec: Vector3): boolean
	return vec.X == vec.X and vec.Y == vec.Y and vec.Z == vec.Z
end

local function sanitizeAimDirection(rawDir: unknown): Vector3?
	if typeof(rawDir) ~= "Vector3" then
		return nil
	end
	local vec = rawDir :: Vector3
	if not isFiniteVector(vec) then
		return nil
	end
	local flat = Vector3.new(vec.X, 0, vec.Z)
	if flat.Magnitude < 0.001 then
		return nil
	end
	return flat.Unit
end

local function collectHitHumanoids(
	casterModel: Model,
	origin: Vector3,
	dir: Vector3,
	rangeStuds: number,
	widthStuds: number
): { { humanoid: Humanoid, hitPos: Vector3 } }
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { casterModel }

	local corridorCenter = origin + dir * (rangeStuds * 0.5)
	local corridorCFrame = CFrame.lookAt(corridorCenter, corridorCenter + dir)
	local boxSize = Vector3.new(widthStuds, 8, rangeStuds)

	local parts = Workspace:GetPartBoundsInBox(corridorCFrame, boxSize, params)
	local seenModels: { [Model]: boolean } = {}
	local hits: { { humanoid: Humanoid, hitPos: Vector3 } } = {}

	for _, part in parts do
		local model = part:FindFirstAncestorOfClass("Model")
		if model and not seenModels[model] then
			seenModels[model] = true
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 and model:GetAttribute("CombatTarget") == true then
				local primary = model.PrimaryPart or part
				table.insert(hits, {
					humanoid = humanoid,
					hitPos = primary.Position,
				})
			end
		end
	end

	return hits
end

function CombatService.Init(remotes: RemotesTable)
	Players.PlayerRemoving:Connect(function(player: Player)
		lastRequestAt[player] = nil
		abilityReadyAt[player] = nil
	end)

	remotes.CastAbility.OnServerEvent:Connect(
		function(player: Player, abilityId: unknown, rawDir: unknown)
			if typeof(abilityId) ~= "string" then
				return
			end

			local spec = AbilityDefs[abilityId]
			if not spec then
				return
			end

			local now = os.clock()
			local prevReq = lastRequestAt[player] or 0
			if (now - prevReq) < CombatTuning.Security.MinRequestInterval then
				return
			end
			lastRequestAt[player] = now

			local playerCooldowns = abilityReadyAt[player]
			if not playerCooldowns then
				playerCooldowns = {}
				abilityReadyAt[player] = playerCooldowns
			end

			local readyAt = playerCooldowns[abilityId] or 0
			if (now + CombatTuning.Security.CooldownGraceSeconds) < readyAt then
				return
			end

			local character = player.Character
			if not character then
				return
			end
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local rootPart = character:FindFirstChild("HumanoidRootPart")
			if
				not humanoid
				or humanoid.Health <= 0
				or not rootPart
				or not rootPart:IsA("BasePart")
			then
				return
			end

			local aimDir = sanitizeAimDirection(rawDir)
				or Vector3.new(rootPart.CFrame.LookVector.X, 0, rootPart.CFrame.LookVector.Z).Unit
			playerCooldowns[abilityId] = now + spec.CooldownSeconds

			local origin = rootPart.Position + aimDir * 2.5
			remotes.AbilityEffect:FireAllClients(player, abilityId, origin, aimDir)

			-- Authoritative hit check synced after brief windup
			task.delay(spec.WindupSeconds, function()
				if not character.Parent or humanoid.Health <= 0 then
					return
				end
				local castOrigin = rootPart.Position + aimDir * 2.5
				local hits = collectHitHumanoids(
					character,
					castOrigin,
					aimDir,
					spec.RangeStuds,
					spec.WidthStuds
				)
				for _, hit in hits do
					hit.humanoid:TakeDamage(spec.BaseDamage)
					remotes.HitFeedback:FireClient(player, hit.hitPos, spec.BaseDamage)
				end
			end)
		end
	)
end

return CombatService
