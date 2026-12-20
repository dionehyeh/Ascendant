--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameTypes = require(Shared.Types.GameTypes)
local Remotes = require(Shared.Net.Remotes)

local CombatService = require(script.Parent.CombatService)
local PartyService = require(script.Parent.PartyService)
local ProgressionService = require(script.Parent.ProgressionService)

type EnemyArchetypeSpec = GameTypes.EnemyArchetypeSpec
type EnemyState = GameTypes.EnemyState
type RemotesTable = Remotes.RemotesTable

local EnemyService = {}

local STATE_COLORS: { [EnemyState]: Color3 } = {
	Idle = Color3.fromRGB(255, 110, 72),
	Windup = Color3.fromRGB(255, 58, 42),
	Strike = Color3.fromRGB(255, 28, 28),
	Exposed = Color3.fromRGB(72, 235, 255),
	Recovery = Color3.fromRGB(190, 145, 90),
}

local function setVisualState(model: Model, state: EnemyState)
	model:SetAttribute("EnemyState", state)
	model:SetAttribute("Exposed", state == "Exposed")
	local core = model:FindFirstChild("CoreCrystal")
	if core and core:IsA("BasePart") then
		core.Color = STATE_COLORS[state]
	end
end

local function findNearestPlayer(pos: Vector3, maxRange: number): (Player?, BasePart?)
	local bestPlayer: Player? = nil
	local bestRoot: BasePart? = nil
	local bestDist = maxRange

	for _, player in Players:GetPlayers() do
		local char = player.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if hum and hum.Health > 0 and root and root:IsA("BasePart") then
			if math.abs(root.Position.Y - pos.Y) < 22 then
				local d = (root.Position - pos).Magnitude
				if d <= bestDist then
					bestDist = d
					bestPlayer = player
					bestRoot = root
				end
			end
		end
	end

	return bestPlayer, bestRoot
end

local function resolveStrikeDamage(
	remotes: RemotesTable,
	origin: Vector3,
	radius: number,
	damage: number,
	crossMode: boolean
)
	for _, player in Players:GetPlayers() do
		local char = player.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if
			hum
			and hum.Health > 0
			and root
			and root:IsA("BasePart")
			and math.abs(root.Position.Y - origin.Y) < 16
		then
			local dx = math.abs(root.Position.X - origin.X)
			local dz = math.abs(root.Position.Z - origin.Z)
			local flatDist = Vector3.new(dx, 0, dz).Magnitude
			local hit = if crossMode
				then ((dx <= 4.5 and dz <= radius * 1.45) or (dz <= 4.5 and dx <= radius * 1.45))
				else (flatDist <= radius)

			if hit then
				if CombatService.IsPlayerInvulnerable(player) then
					remotes.HitFeedback:FireClient(player, root.Position, 0, "Dodged")
				else
					hum:TakeDamage(damage)
					remotes.HitFeedback:FireClient(player, root.Position, damage, "PlayerHit")
				end
			end
		end
	end
end

function EnemyService.StartEnemy(model: Model, spec: EnemyArchetypeSpec, remotes: RemotesTable)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model.PrimaryPart
	if not humanoid or not root then
		return
	end

	local homePos = (model:GetAttribute("HomePosition") :: Vector3?) or root.Position
	local floorY = homePos.Y - (root.Size.Y * 0.5) - 0.1
	local patternIndex = 0

	task.spawn(function()
		while model.Parent do
			if humanoid.Health <= 0 then
				setVisualState(model, "Recovery")
				local contributors = CombatService.ConsumeContributors(model)
				local recipients = PartyService.GetCreditRecipients(contributors)
				if #recipients > 0 then
					ProgressionService.RecordEnemyDefeat(
						recipients,
						spec.Id,
						spec.RewardXP,
						spec.RewardAurels,
						spec.DropItemId
					)
				end

				task.wait(4.5)
				if model.Parent then
					humanoid.Health = humanoid.MaxHealth
					root.CFrame = CFrame.new(homePos)
					setVisualState(model, "Idle")
				end
				continue
			end

			local _, targetRoot = findNearestPlayer(root.Position, spec.AggroRange)
			if not targetRoot then
				setVisualState(model, "Idle")
				if (root.Position - homePos).Magnitude > 3 then
					humanoid:MoveTo(homePos)
				end
				task.wait(0.35)
				continue
			end

			local dist = (targetRoot.Position - root.Position).Magnitude
			if dist > spec.AttackRange then
				humanoid:MoveTo(targetRoot.Position)
				task.wait(0.22)
				continue
			end

			patternIndex += 1
			local useCross = spec.AttackMode == "BossDual" and (patternIndex % 2 == 0)

			humanoid:MoveTo(root.Position)
			setVisualState(model, "Windup")
			local targetPos = targetRoot.Position
			local strikeOrigin = if spec.AttackMode == "Lunge"
				then Vector3.new(targetPos.X, floorY, targetPos.Z)
				else Vector3.new(root.Position.X, floorY, root.Position.Z)

			local kind = if useCross then "BossCross" else "Windup"
			remotes.EnemyTelegraph:FireAllClients(
				kind,
				strikeOrigin,
				spec.SlamRadius,
				spec.WindupSeconds
			)
			task.wait(spec.WindupSeconds)

			if humanoid.Health <= 0 or not model.Parent then
				continue
			end

			setVisualState(model, "Strike")
			if spec.AttackMode == "Lunge" then
				local flatTarget = Vector3.new(strikeOrigin.X, root.Position.Y, strikeOrigin.Z)
				root.CFrame = CFrame.lookAt(flatTarget, flatTarget + root.CFrame.LookVector)
			end
			remotes.EnemyTelegraph:FireAllClients(
				if useCross then "BossCrossStrike" else "Strike",
				strikeOrigin,
				spec.SlamRadius,
				0.26
			)
			resolveStrikeDamage(remotes, strikeOrigin, spec.SlamRadius, spec.SlamDamage, useCross)
			task.wait(0.18)

			if humanoid.Health <= 0 or not model.Parent then
				continue
			end

			setVisualState(model, "Exposed")
			remotes.EnemyTelegraph:FireAllClients(
				"Exposed",
				Vector3.new(root.Position.X, floorY, root.Position.Z),
				spec.SlamRadius,
				spec.ExposedSeconds
			)
			task.wait(spec.ExposedSeconds)

			if humanoid.Health <= 0 or not model.Parent then
				continue
			end

			setVisualState(model, "Recovery")
			task.wait(spec.RecoverySeconds)
		end
	end)
end

return EnemyService
