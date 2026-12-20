--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameTypes = require(Shared.Types.GameTypes)
local Remotes = require(Shared.Net.Remotes)

local CombatService = require(script.Parent.CombatService)
local PartyGuildService = require(script.Parent.PartyGuildService)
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

local function updateArmPose(model: Model, pitchDeg: number, duration: number)
	local torso = model.PrimaryPart
	local motor = if torso then torso:FindFirstChild("WeaponArmMotor") else nil
	if not motor or not motor:IsA("Motor6D") then
		return
	end
	local base = CFrame.new(motor.C0.Position)
	TweenService
		:Create(motor, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			C0 = base * CFrame.Angles(math.rad(pitchDeg), 0, 0),
		})
		:Play()
end

local function updateOverheadBar(
	model: Model,
	humanoid: Humanoid,
	state: EnemyState,
	spec: EnemyArchetypeSpec
)
	local head = model:FindFirstChild("Head")
	local plate = if head then head:FindFirstChild("EnemyOverheadPlate") else nil
	if not plate then
		return
	end
	local hpFill = plate:FindFirstChild("HpFill", true)
	if hpFill and hpFill:IsA("Frame") then
		hpFill.Size =
			UDim2.fromScale(math.clamp(humanoid.Health / math.max(1, humanoid.MaxHealth), 0, 1), 1)
		hpFill.BackgroundColor3 = STATE_COLORS[state]
	end
	local nameLabel = plate:FindFirstChild("NameLabel")
	if nameLabel and nameLabel:IsA("TextLabel") then
		if state == "Windup" then
			nameLabel.Text = spec.DisplayName .. " [WINDUP!]"
		elseif state == "Exposed" then
			nameLabel.Text = spec.DisplayName .. " [EXPOSED!]"
		else
			nameLabel.Text = spec.DisplayName
		end
	end
end

local function setVisualState(
	model: Model,
	humanoid: Humanoid,
	state: EnemyState,
	spec: EnemyArchetypeSpec
)
	model:SetAttribute("EnemyState", state)
	model:SetAttribute("Exposed", state == "Exposed")
	local core = model:FindFirstChild("CoreCrystal")
	if core and core:IsA("BasePart") then
		core.Color = STATE_COLORS[state]
	end

	if state == "Windup" then
		updateArmPose(model, 145, 0.25)
	elseif state == "Strike" then
		updateArmPose(model, -45, 0.1)
	elseif state == "Exposed" then
		updateArmPose(model, -80, 0.2)
	else
		updateArmPose(model, 0, 0.25)
	end

	updateOverheadBar(model, humanoid, state, spec)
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
): boolean
	local anyParried = false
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
				local outcome, finalDmg = CombatService.EvaluateIncomingHit(player, damage)
				if outcome == "Dodged" then
					remotes.HitFeedback:FireClient(player, root.Position, 0, "Dodged")
				elseif outcome == "Parried" then
					anyParried = true
					ProgressionService.RecordParry(player)
					remotes.HitFeedback:FireClient(player, root.Position, 0, "Parried")
				elseif outcome == "Guarded" then
					hum:TakeDamage(finalDmg)
					remotes.HitFeedback:FireClient(player, root.Position, finalDmg, "Guarded")
				else
					hum:TakeDamage(finalDmg)
					remotes.HitFeedback:FireClient(player, root.Position, finalDmg, "PlayerHit")
				end
			end
		end
	end
	return anyParried
end

function EnemyService.StartEnemy(
	model: Model,
	spec: EnemyArchetypeSpec,
	remotes: RemotesTable,
	oneShot: boolean?
)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model.PrimaryPart
	if not humanoid or not root then
		return
	end

	local homePos = (model:GetAttribute("HomePosition") :: Vector3?) or root.Position
	local floorY = homePos.Y - (root.Size.Y * 0.5) - 0.8
	local patternIndex = 0

	humanoid.HealthChanged:Connect(function()
		local state = ((model:GetAttribute("EnemyState") :: string?) or "Idle") :: EnemyState
		updateOverheadBar(model, humanoid, state, spec)
	end)

	task.spawn(function()
		while model.Parent do
			task.wait(0.6)
			if humanoid.Health > 0 then
				local now = os.clock()
				local frostUntil = (model:GetAttribute("FrostUntil") :: number?) or 0
				humanoid.WalkSpeed = if now <= frostUntil
					then spec.WalkSpeed * 0.65
					else spec.WalkSpeed

				local burnUntil = (model:GetAttribute("BurnUntil") :: number?) or 0
				if now <= burnUntil then
					humanoid:TakeDamage(5)
					remotes.HitFeedback:FireAllClients(root.Position, 5, "Burn")
				end
			end
		end
	end)

	task.spawn(function()
		while model.Parent do
			if humanoid.Health <= 0 then
				setVisualState(model, humanoid, "Recovery", spec)
				local contributors = CombatService.ConsumeContributors(model)
				local recipients = PartyGuildService.GetCreditRecipients(contributors)
				if #recipients > 0 then
					ProgressionService.RecordEnemyDefeat(
						recipients,
						spec.Id,
						spec.RewardXP,
						spec.RewardAurels,
						spec.DropItemId
					)
				end

				if oneShot then
					return
				end

				task.wait(5.0)
				if model.Parent then
					humanoid.Health = humanoid.MaxHealth
					root.CFrame = CFrame.new(homePos)
					setVisualState(model, humanoid, "Idle", spec)
				end
				continue
			end

			local _, targetRoot = findNearestPlayer(root.Position, spec.AggroRange)
			if not targetRoot then
				setVisualState(model, humanoid, "Idle", spec)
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
			local isFrost = spec.AttackMode == "FrostPulse"

			humanoid:MoveTo(root.Position)
			setVisualState(model, humanoid, "Windup", spec)
			local targetPos = targetRoot.Position
			local strikeOrigin = if spec.AttackMode == "Lunge"
				then Vector3.new(targetPos.X, floorY, targetPos.Z)
				else Vector3.new(root.Position.X, floorY, root.Position.Z)

			local kind = if useCross then "BossCross" elseif isFrost then "FrostWindup" else "Windup"
			local windupTime = if os.clock()
					<= ((model:GetAttribute("FrostUntil") :: number?) or 0)
				then spec.WindupSeconds * 1.25
				else spec.WindupSeconds
			remotes.EnemyTelegraph:FireAllClients(kind, strikeOrigin, spec.SlamRadius, windupTime)
			task.wait(windupTime)

			if humanoid.Health <= 0 or not model.Parent then
				continue
			end

			setVisualState(model, humanoid, "Strike", spec)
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
			local wasParried = resolveStrikeDamage(
				remotes,
				strikeOrigin,
				spec.SlamRadius,
				spec.SlamDamage,
				useCross
			)
			task.wait(0.16)

			if humanoid.Health <= 0 or not model.Parent then
				continue
			end

			local exposedDuration = if wasParried
				then spec.ExposedSeconds + 0.6
				else spec.ExposedSeconds
			setVisualState(model, humanoid, "Exposed", spec)
			remotes.EnemyTelegraph:FireAllClients(
				"Exposed",
				Vector3.new(root.Position.X, floorY, root.Position.Z),
				spec.SlamRadius,
				exposedDuration
			)
			task.wait(exposedDuration)

			if humanoid.Health <= 0 or not model.Parent then
				continue
			end

			setVisualState(model, humanoid, "Recovery", spec)
			task.wait(spec.RecoverySeconds)
		end
	end)
end

return EnemyService
