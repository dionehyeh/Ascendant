--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTuning = require(Shared.Config.CombatTuning)
local Remotes = require(Shared.Net.Remotes)

local CameraController = require(script.Parent.CameraController)
local GraphicsController = require(script.Parent.GraphicsController)
local MovementController = require(script.Parent.MovementController)
local ProceduralAnimController = require(script.Parent.ProceduralAnimController)
local VfxDirector = require(script.Parent.VfxDirector)

type RemotesTable = Remotes.RemotesTable

local CombatController = {}

local remotesRef: RemotesTable
local comboStep = 0
local lastAttackAt = 0
local nextAttackAt = 0
local nextHeavyAt = 0
local hitChainCount = 0
local hitChainExpiresAt = 0
local flashListeners: { (Color3) -> () } = {}

local SLASH_ANGLES_DEG = { 32, -8, 90, 90 }

local function emitFlash(color: Color3)
	for _, cb in flashListeners do
		cb(color)
	end
end

local function spawnSlashArc(origin: Vector3, dir: Vector3, stepIndex: number)
	local isHeavy = stepIndex == 4
	local width = if isHeavy
		then CombatTuning.Combat.HeavyWidth
		else CombatTuning.Combat.LightCombo[stepIndex].WidthStuds
	local range = if isHeavy
		then CombatTuning.Combat.HeavyRange
		else CombatTuning.Combat.LightCombo[stepIndex].RangeStuds
	local roll = SLASH_ANGLES_DEG[stepIndex] or 0
	local color = if isHeavy
		then Color3.fromRGB(255, 210, 88)
		elseif stepIndex >= 2 then Color3.fromRGB(88, 228, 255)
		else Color3.fromRGB(165, 235, 255)

	VfxDirector.SpawnLayeredSlash(origin, dir, width, range, roll, color)
	if isHeavy or stepIndex == 3 then
		VfxDirector.SpawnShockwaveRing(
			origin + dir * 3 - Vector3.new(0, 2.2, 0),
			color,
			width * 1.9,
			0.28
		)
	end
end

local function spawnCallout(pos: Vector3, text: string, color: Color3, punch: number)
	if punch > 0 then
		CameraController.AddMicroPunch(punch)
	end

	local anchor = Instance.new("Part")
	anchor.Name = "CombatFeedbackAnchor"
	anchor.Shape = Enum.PartType.Ball
	anchor.Size = Vector3.new(2.0, 2.0, 2.0)
	anchor.Position = pos
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.Material = Enum.Material.Neon
	anchor.Color = color
	anchor.Transparency = 0.15
	anchor.Parent = Workspace

	local particleScale = GraphicsController.GetParticleScale()
	local burst = Instance.new("ParticleEmitter")
	burst.Color = ColorSequence.new(color)
	burst.Size = NumberSequence.new(0.45, 0)
	burst.Lifetime = NumberRange.new(0.18, 0.3)
	burst.Speed = NumberRange.new(6, 14)
	burst.Enabled = false
	burst.Parent = anchor
	burst:Emit(math.max(4, math.floor(14 * particleScale)))

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(175, 44)
	billboard.StudsOffset = Vector3.new(0, 3.4, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = anchor

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.15
	label.Parent = billboard

	TweenService:Create(
		anchor,
		TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.new(5.5, 5.5, 5.5), Transparency = 1 }
	):Play()

	task.delay(0.68, function()
		anchor:Destroy()
	end)
end

local function spawnCrossBeam(
	origin: Vector3,
	length: number,
	color: Color3,
	transp: number,
	duration: number
)
	for _, rotY in { 0, 90 } do
		local beam = Instance.new("Part")
		beam.Name = "BossCrossTelegraph"
		beam.Size = Vector3.new(9, 0.28, length)
		beam.CFrame = CFrame.new(origin) * CFrame.Angles(0, math.rad(rotY), 0)
		beam.Anchored = true
		beam.CanCollide = false
		beam.Material = Enum.Material.Neon
		beam.Color = color
		beam.Transparency = transp
		beam.Parent = Workspace
		task.delay(duration, function()
			beam:Destroy()
		end)
	end
end

local function spawnTelegraphVisual(kind: string, origin: Vector3, radius: number, duration: number)
	if kind == "BossCross" then
		spawnCrossBeam(origin, radius * 2.9, Color3.fromRGB(255, 68, 48), 0.52, duration)
		return
	elseif kind == "BossCrossStrike" then
		spawnCrossBeam(origin, radius * 2.9, Color3.fromRGB(255, 220, 120), 0.18, duration)
		return
	end

	local color = if kind == "Exposed"
		then Color3.fromRGB(64, 232, 255)
		elseif kind == "FrostWindup" then Color3.fromRGB(115, 200, 255)
		elseif kind == "Strike" then Color3.fromRGB(255, 220, 120)
		else Color3.fromRGB(255, 62, 46)

	local zone = Instance.new("Part")
	zone.Name = "EnemyTelegraphZone"
	zone.Shape = Enum.PartType.Cylinder
	zone.Size = Vector3.new(0.2, radius * 2, radius * 2)
	zone.CFrame = CFrame.new(origin) * CFrame.Angles(0, 0, math.rad(90))
	zone.Anchored = true
	zone.CanCollide = false
	zone.Material = Enum.Material.Neon
	zone.Color = color
	zone.Transparency = if kind == "Strike" then 0.2 else 0.62
	zone.Parent = Workspace

	if kind == "Windup" or kind == "FrostWindup" then
		local fill = zone:Clone()
		fill.Size = Vector3.new(0.24, 1, 1)
		fill.Transparency = 0.42
		fill.Parent = Workspace
		TweenService:Create(
			fill,
			TweenInfo.new(duration, Enum.EasingStyle.Linear),
			{ Size = Vector3.new(0.24, radius * 2, radius * 2) }
		):Play()
		task.delay(duration + 0.05, function()
			fill:Destroy()
		end)
	end

	task.delay(duration, function()
		zone:Destroy()
	end)
end

function CombatController.TriggerLightAttack(): boolean
	local now = os.clock()
	if now < nextAttackAt then
		return false
	end

	local character = Players.LocalPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if
		not character
		or not humanoid
		or humanoid.Health <= 0
		or not root
		or not root:IsA("BasePart")
	then
		return false
	end

	if (now - lastAttackAt) > CombatTuning.Combat.ComboResetSeconds or comboStep >= 3 then
		comboStep = 1
	else
		comboStep += 1
	end

	local stepSpec = CombatTuning.Combat.LightCombo[comboStep]
	lastAttackAt = now
	nextAttackAt = now + stepSpec.CooldownSeconds

	local aimDir = CameraController.GetFlatAimDirection(root.Position)
	root.CFrame = CFrame.lookAt(root.Position, root.Position + aimDir)
	MovementController.ApplyPlaneImpulse(aimDir, stepSpec.StepImpulse, 0.12)
	remotesRef.LightAttack:FireServer(comboStep, aimDir)
	return true
end

function CombatController.TriggerHeavyAttack(): boolean
	local now = os.clock()
	if now < nextHeavyAt then
		return false
	end
	local character = Players.LocalPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if
		not character
		or not humanoid
		or humanoid.Health <= 0
		or not root
		or not root:IsA("BasePart")
	then
		return false
	end

	nextHeavyAt = now + CombatTuning.Combat.HeavyCooldown
	local aimDir = CameraController.GetFlatAimDirection(root.Position)
	root.CFrame = CFrame.lookAt(root.Position, root.Position + aimDir)
	MovementController.ApplyPlaneImpulse(aimDir, 34, 0.16)
	VfxDirector.SpawnAfterimages(character, Color3.fromRGB(255, 215, 95), 2, 0.05)
	remotesRef.HeavyAttack:FireServer(aimDir)
	return true
end

function CombatController.GetHeavyCooldownRemaining(): number
	return math.max(0, nextHeavyAt - os.clock())
end

function CombatController.GetComboChain(): number
	if os.clock() > hitChainExpiresAt then
		hitChainCount = 0
	end
	return hitChainCount
end

function CombatController.OnScreenFlash(cb: (Color3) -> ())
	table.insert(flashListeners, cb)
end

function CombatController.Init(remotes: RemotesTable)
	remotesRef = remotes

	MovementController.OnDash(function()
		nextAttackAt = 0
		comboStep = 0
	end)

	remotes.AttackEffect.OnClientEvent:Connect(
		function(caster: Player, stepIndex: number, origin: Vector3, dir: Vector3)
			if caster.Character then
				ProceduralAnimController.PlaySlash(caster.Character, stepIndex)
			end
			spawnSlashArc(origin, dir, stepIndex)
		end
	)

	remotes.HitFeedback.OnClientEvent:Connect(function(pos: Vector3, damage: number, tag: string)
		if tag == "Counter" or tag == "Hit" then
			hitChainCount += 1
			hitChainExpiresAt = os.clock() + 3.2
		end

		if tag == "Counter" then
			CameraController.AddFovPulse(5)
			emitFlash(Color3.fromRGB(72, 232, 255))
			VfxDirector.SpawnShockwaveRing(pos, Color3.fromRGB(90, 240, 255), 14, 0.3)
			spawnCallout(
				pos,
				string.format("COUNTER! -%d", damage),
				Color3.fromRGB(90, 240, 255),
				0.75
			)
		elseif tag == "Parried" then
			CameraController.AddFovPulse(7)
			emitFlash(Color3.fromRGB(255, 224, 96))
			VfxDirector.SpawnShockwaveRing(pos, Color3.fromRGB(255, 224, 96), 16, 0.32)
			spawnCallout(pos, "PERFECT PARRY!", Color3.fromRGB(255, 224, 96), 0.7)
		elseif tag == "Guarded" then
			spawnCallout(
				pos,
				string.format("BLOCKED -%d", damage),
				Color3.fromRGB(165, 200, 235),
				0.25
			)
		elseif tag == "Dodged" then
			spawnCallout(pos, "DODGED!", Color3.fromRGB(160, 255, 195), 0.25)
		elseif tag == "Burn" then
			spawnCallout(pos, string.format("BURN -%d", damage), Color3.fromRGB(255, 138, 56), 0)
		elseif tag == "Frost" then
			spawnCallout(pos, "FROSTBITE!", Color3.fromRGB(130, 232, 255), 0)
		elseif tag == "PlayerHit" then
			emitFlash(Color3.fromRGB(255, 70, 62))
			spawnCallout(pos, string.format("-%d", damage), Color3.fromRGB(255, 92, 82), 0.55)
		else
			spawnCallout(pos, string.format("-%d", damage), Color3.fromRGB(240, 245, 255), 0.35)
		end
	end)

	remotes.EnemyTelegraph.OnClientEvent:Connect(
		function(kind: string, origin: Vector3, radius: number, duration: number)
			spawnTelegraphVisual(kind, origin, radius, duration)
		end
	)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.KeyCode == Enum.KeyCode.ButtonX
		then
			CombatController.TriggerLightAttack()
		elseif input.KeyCode == Enum.KeyCode.X then
			CombatController.TriggerHeavyAttack()
		elseif input.KeyCode == Enum.KeyCode.Z or input.KeyCode == Enum.KeyCode.ButtonL2 then
			remotesRef.GuardState:FireServer(true)
			if Players.LocalPlayer.Character then
				ProceduralAnimController.PlayGuard(Players.LocalPlayer.Character, true)
			end
		end
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.KeyCode == Enum.KeyCode.Z or input.KeyCode == Enum.KeyCode.ButtonL2 then
			remotesRef.GuardState:FireServer(false)
			if Players.LocalPlayer.Character then
				ProceduralAnimController.PlayGuard(Players.LocalPlayer.Character, false)
			end
		end
	end)
end

return CombatController
