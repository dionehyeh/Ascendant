--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTuning = require(Shared.Config.CombatTuning)
local GameTypes = require(Shared.Types.GameTypes)
local Remotes = require(Shared.Net.Remotes)

local CombatService = require(script.Parent.CombatService)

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
			local d = (root.Position - pos).Magnitude
			if d <= bestDist then
				bestDist = d
				bestPlayer = player
				bestRoot = root
			end
		end
	end

	return bestPlayer, bestRoot
end

local function resolveSlamDamage(remotes: RemotesTable, origin: Vector3)
	local cfg = CombatTuning.Enemy
	for _, player in Players:GetPlayers() do
		local char = player.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if hum and hum.Health > 0 and root and root:IsA("BasePart") then
			local flatDist =
				Vector3.new(root.Position.X - origin.X, 0, root.Position.Z - origin.Z).Magnitude
			if flatDist <= cfg.SlamRadius then
				if CombatService.IsPlayerInvulnerable(player) then
					remotes.HitFeedback:FireClient(player, root.Position, 0, "Dodged")
				else
					hum:TakeDamage(cfg.SlamDamage)
					remotes.HitFeedback:FireClient(
						player,
						root.Position,
						cfg.SlamDamage,
						"PlayerHit"
					)
				end
			end
		end
	end
end

function EnemyService.StartWarden(warden: Model, remotes: RemotesTable)
	local humanoid = warden:FindFirstChildOfClass("Humanoid")
	local root = warden.PrimaryPart
	if not humanoid or not root then
		return
	end

	local homePos = (warden:GetAttribute("HomePosition") :: Vector3?) or root.Position
	local cfg = CombatTuning.Enemy

	task.spawn(function()
		while warden.Parent do
			if humanoid.Health <= 0 then
				setVisualState(warden, "Recovery")
				task.wait(2.5)
				if warden.Parent then
					humanoid.Health = humanoid.MaxHealth
					root.CFrame = CFrame.new(homePos)
					setVisualState(warden, "Idle")
				end
				continue
			end

			local _, targetRoot = findNearestPlayer(root.Position, cfg.AggroRange)
			if not targetRoot then
				setVisualState(warden, "Idle")
				if (root.Position - homePos).Magnitude > 3 then
					humanoid:MoveTo(homePos)
				end
				task.wait(0.35)
				continue
			end

			local dist = (targetRoot.Position - root.Position).Magnitude
			if dist > cfg.SlamRadius * 0.72 then
				humanoid:MoveTo(targetRoot.Position)
				task.wait(0.25)
				continue
			end

			-- Stop and begin 0.75s telegraphed windup
			humanoid:MoveTo(root.Position)
			setVisualState(warden, "Windup")
			local groundOrigin = Vector3.new(root.Position.X, 1.05, root.Position.Z)
			remotes.EnemyTelegraph:FireAllClients(
				"Windup",
				groundOrigin,
				cfg.SlamRadius,
				cfg.WindupSeconds
			)
			task.wait(cfg.WindupSeconds)

			if humanoid.Health <= 0 or not warden.Parent then
				continue
			end

			setVisualState(warden, "Strike")
			remotes.EnemyTelegraph:FireAllClients("Strike", groundOrigin, cfg.SlamRadius, 0.25)
			resolveSlamDamage(remotes, root.Position)
			task.wait(0.18)

			if humanoid.Health <= 0 or not warden.Parent then
				continue
			end

			-- Clear 1.4s counterattack opening
			setVisualState(warden, "Exposed")
			remotes.EnemyTelegraph:FireAllClients(
				"Exposed",
				groundOrigin,
				cfg.SlamRadius,
				cfg.ExposedSeconds
			)
			task.wait(cfg.ExposedSeconds)

			if humanoid.Health <= 0 or not warden.Parent then
				continue
			end

			setVisualState(warden, "Recovery")
			task.wait(cfg.RecoverySeconds)
		end
	end)
end

return EnemyService
