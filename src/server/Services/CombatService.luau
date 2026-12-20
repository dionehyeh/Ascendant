--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AbilityDefs = require(Shared.Definitions.AbilityDefs)
local CombatTuning = require(Shared.Config.CombatTuning)
local Remotes = require(Shared.Net.Remotes)

local ProgressionService = require(script.Parent.ProgressionService)

type RemotesTable = Remotes.RemotesTable

local CombatService = {}

local lastRequestAt: { [Player]: number } = {}
local abilityReadyAt: { [Player]: { [string]: number } } = {}
local lightReadyAt: { [Player]: number } = {}
local dodgeReadyAt: { [Player]: number } = {}
local invulnerableUntil: { [Player]: number } = {}
local enemyContributors: { [Model]: { [Player]: boolean } } = {}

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

local function getAliveCharacter(player: Player): (Model?, Humanoid?, BasePart?)
	local character = player.Character
	if not character then
		return nil, nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not rootPart or not rootPart:IsA("BasePart") then
		return nil, nil, nil
	end
	return character, humanoid, rootPart
end

local function passRateLimit(player: Player): boolean
	local now = os.clock()
	local prev = lastRequestAt[player] or 0
	if (now - prev) < CombatTuning.Security.MinRequestInterval then
		return false
	end
	lastRequestAt[player] = now
	return true
end

local function applyCorridorHits(
	remotes: RemotesTable,
	attacker: Player,
	casterModel: Model,
	origin: Vector3,
	dir: Vector3,
	rangeStuds: number,
	widthStuds: number,
	baseDamage: number,
	counterMultiplier: number,
	isAstral: boolean
)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { casterModel }

	local corridorCenter = origin + dir * (rangeStuds * 0.5)
	local corridorCFrame = CFrame.lookAt(corridorCenter, corridorCenter + dir)
	local parts =
		Workspace:GetPartBoundsInBox(corridorCFrame, Vector3.new(widthStuds, 8, rangeStuds), params)

	local seenModels: { [Model]: boolean } = {}
	local hitAny = false
	for _, part in parts do
		local model = part:FindFirstAncestorOfClass("Model")
		if model and not seenModels[model] then
			seenModels[model] = true
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 and model:GetAttribute("CombatTarget") == true then
				hitAny = true
				if not enemyContributors[model] then
					enemyContributors[model] = {}
				end
				enemyContributors[model][attacker] = true

				local isExposed = model:GetAttribute("Exposed") == true
				local mult = if isExposed then counterMultiplier else 1.0
				local finalDamage = math.floor((baseDamage * mult) + 0.5)
				humanoid:TakeDamage(finalDamage)
				local primary = model.PrimaryPart or part
				local tag = if isExposed and mult > 1.0 then "Counter" else "Hit"
				remotes.HitFeedback:FireClient(attacker, primary.Position, finalDamage, tag)
			end
		end
	end

	if hitAny and isAstral then
		ProgressionService.GrantAstralMasteryXP(attacker, 15)
	end
end

function CombatService.IsPlayerInvulnerable(player: Player): boolean
	local untilTime = invulnerableUntil[player] or 0
	return os.clock() <= untilTime
end

function CombatService.ConsumeContributors(model: Model): { [Player]: boolean }
	local map = enemyContributors[model] or {}
	enemyContributors[model] = nil
	return map
end

function CombatService.Init(remotes: RemotesTable)
	Players.PlayerRemoving:Connect(function(player: Player)
		lastRequestAt[player] = nil
		abilityReadyAt[player] = nil
		lightReadyAt[player] = nil
		dodgeReadyAt[player] = nil
		invulnerableUntil[player] = nil
	end)

	remotes.DodgeIntent.OnServerEvent:Connect(function(player: Player)
		local character = getAliveCharacter(player)
		if not character then
			return
		end
		local now = os.clock()
		local readyAt = dodgeReadyAt[player] or 0
		if (now + CombatTuning.Security.CooldownGraceSeconds) < readyAt then
			return
		end
		dodgeReadyAt[player] = now + CombatTuning.Movement.DashCooldown
		invulnerableUntil[player] = now + CombatTuning.Movement.DodgeIframeSeconds
	end)

	remotes.LightAttack.OnServerEvent:Connect(
		function(player: Player, rawStep: unknown, rawDir: unknown)
			if typeof(rawStep) ~= "number" or not passRateLimit(player) then
				return
			end
			local stepIndex = math.floor(rawStep)
			local stepSpec = CombatTuning.Combat.LightCombo[stepIndex]
			if not stepSpec then
				return
			end

			local now = os.clock()
			local readyAt = lightReadyAt[player] or 0
			if (now + CombatTuning.Security.CooldownGraceSeconds) < readyAt then
				return
			end

			local character, _, rootPart = getAliveCharacter(player)
			if not character or not rootPart then
				return
			end

			lightReadyAt[player] = now + stepSpec.CooldownSeconds
			local aimDir = sanitizeAimDirection(rawDir)
				or Vector3.new(rootPart.CFrame.LookVector.X, 0, rootPart.CFrame.LookVector.Z).Unit

			local totalDamage = stepSpec.Damage + ProgressionService.GetWeaponDamageBonus(player)
			local origin = rootPart.Position + aimDir * 1.5
			remotes.AttackEffect:FireAllClients(player, stepIndex, origin, aimDir)
			applyCorridorHits(
				remotes,
				player,
				character,
				origin,
				aimDir,
				stepSpec.RangeStuds,
				stepSpec.WidthStuds,
				totalDamage,
				stepSpec.CounterMultiplier,
				false
			)
		end
	)

	remotes.CastAbility.OnServerEvent:Connect(
		function(player: Player, abilityId: unknown, rawDir: unknown)
			if typeof(abilityId) ~= "string" or not passRateLimit(player) then
				return
			end

			local spec = AbilityDefs[abilityId]
			if not spec then
				return
			end

			local now = os.clock()
			local playerCooldowns = abilityReadyAt[player]
			if not playerCooldowns then
				playerCooldowns = {}
				abilityReadyAt[player] = playerCooldowns
			end

			local readyAt = playerCooldowns[abilityId] or 0
			if (now + CombatTuning.Security.CooldownGraceSeconds) < readyAt then
				return
			end

			local character, humanoid, rootPart = getAliveCharacter(player)
			if not character or not humanoid or not rootPart then
				return
			end

			local aimDir = sanitizeAimDirection(rawDir)
				or Vector3.new(rootPart.CFrame.LookVector.X, 0, rootPart.CFrame.LookVector.Z).Unit
			playerCooldowns[abilityId] = now + spec.CooldownSeconds

			local totalDamage = spec.BaseDamage
				+ ProgressionService.GetWeaponDamageBonus(player)
				+ ProgressionService.GetAstralBonus(player)

			local origin = rootPart.Position + aimDir * 2.5
			remotes.AbilityEffect:FireAllClients(player, abilityId, origin, aimDir)

			task.delay(spec.WindupSeconds, function()
				if not character.Parent or humanoid.Health <= 0 then
					return
				end
				local castOrigin = rootPart.Position + aimDir * 2.5
				applyCorridorHits(
					remotes,
					player,
					character,
					castOrigin,
					aimDir,
					spec.RangeStuds,
					spec.WidthStuds,
					totalDamage,
					spec.CounterMultiplier,
					true
				)
			end)
		end
	)
end

return CombatService
