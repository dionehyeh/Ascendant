--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AbilityDefs = require(Shared.Definitions.AbilityDefs)

local CameraController = require(script.Parent.CameraController)
local GraphicsController = require(script.Parent.GraphicsController)

local AbilityController = {}

type RemotesTable = {
	CastAbility: RemoteEvent,
	AbilityEffect: RemoteEvent,
	HitFeedback: RemoteEvent,
}

local remotesRef: RemotesTable
local cooldownEndsAt = 0
local castListeners: { (number) -> () } = {}

local function spawnWindupGlow(character: Model, duration: number)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return
	end

	-- Readable even on Potato settings (uses simple neon ring, not heavy post-processing)
	local ring = Instance.new("Part")
	ring.Name = "AstralWindupRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.2, 6, 6)
	ring.Orientation = Vector3.new(0, 0, 90)
	ring.Position = root.Position - Vector3.new(0, 2.5, 0)
	ring.Anchored = true
	ring.CanCollide = false
	ring.Material = Enum.Material.Neon
	ring.Color = Color3.fromRGB(56, 212, 255)
	ring.Transparency = 0.25
	ring.Parent = Workspace

	local tween = TweenService:Create(
		ring,
		TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.new(0.2, 9, 9), Transparency = 1 }
	)
	tween:Play()
	task.delay(duration + 0.05, function()
		ring:Destroy()
	end)
end

local function spawnAstralWaveVisual(origin: Vector3, dir: Vector3)
	local spec = AbilityDefs.AstralWave
	local travelTime = spec.RangeStuds / spec.TravelSpeed

	local wave = Instance.new("Part")
	wave.Name = "AstralWaveProjectile"
	wave.Size = Vector3.new(spec.WidthStuds, 2.8, 1.8)
	wave.CFrame = CFrame.lookAt(origin, origin + dir)
	wave.Anchored = true
	wave.CanCollide = false
	wave.Material = Enum.Material.Neon
	wave.Color = Color3.fromRGB(56, 212, 255)
	wave.Transparency = 0.15
	wave.Parent = Workspace

	local particleScale = GraphicsController.GetParticleScale()
	local emitter = Instance.new("ParticleEmitter")
	emitter.Color = ColorSequence.new(Color3.fromRGB(120, 240, 255), Color3.fromRGB(56, 150, 255))
	emitter.Size = NumberSequence.new(0.7, 0)
	emitter.Lifetime = NumberRange.new(0.2, 0.38)
	emitter.Speed = NumberRange.new(3, 8)
	emitter.Rate = math.max(8, math.floor(42 * particleScale))
	emitter.Parent = wave

	local endCFrame =
		CFrame.lookAt(origin + dir * spec.RangeStuds, origin + dir * (spec.RangeStuds + 5))
	local tween = TweenService:Create(
		wave,
		TweenInfo.new(travelTime, Enum.EasingStyle.Linear),
		{ CFrame = endCFrame, Transparency = 0.85 }
	)
	tween:Play()

	task.delay(travelTime + 0.15, function()
		emitter.Enabled = false
		wave.Transparency = 1
		task.delay(0.4, function()
			wave:Destroy()
		end)
	end)
end

local function spawnHitImpact(hitPos: Vector3, damage: number)
	local spark = Instance.new("Part")
	spark.Name = "AstralHitFlash"
	spark.Shape = Enum.PartType.Ball
	spark.Size = Vector3.new(2.5, 2.5, 2.5)
	spark.Position = hitPos
	spark.Anchored = true
	spark.CanCollide = false
	spark.Material = Enum.Material.Neon
	spark.Color = Color3.fromRGB(185, 245, 255)
	spark.Transparency = 0.1
	spark.Parent = Workspace

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(90, 36)
	billboard.StudsOffset = Vector3.new(0, 3.2, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = spark

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = string.format("-%d", damage)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(120, 235, 255)
	label.TextStrokeTransparency = 0.2
	label.Parent = billboard

	local tween = TweenService:Create(
		spark,
		TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.new(6.5, 6.5, 6.5), Transparency = 1 }
	)
	tween:Play()

	task.delay(0.65, function()
		spark:Destroy()
	end)
end

function AbilityController.TriggerAstralWave(): boolean
	local now = os.clock()
	if now < cooldownEndsAt then
		return false
	end

	local character = Players.LocalPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not character or not humanoid or humanoid.Health <= 0 then
		return false
	end

	local spec = AbilityDefs.AstralWave
	cooldownEndsAt = now + spec.CooldownSeconds
	for _, cb in castListeners do
		cb(spec.CooldownSeconds)
	end

	local aimDir = CameraController.GetFlatAimDirection()
	remotesRef.CastAbility:FireServer(spec.Id, aimDir)
	return true
end

function AbilityController.GetCooldownRemaining(): number
	return math.max(0, cooldownEndsAt - os.clock())
end

function AbilityController.OnCast(callback: (number) -> ())
	table.insert(castListeners, callback)
end

function AbilityController.Init(remotes: RemotesTable)
	remotesRef = remotes

	remotes.AbilityEffect.OnClientEvent:Connect(
		function(caster: Player, abilityId: string, origin: Vector3, dir: Vector3)
			if abilityId ~= "AstralWave" then
				return
			end
			local spec = AbilityDefs.AstralWave
			if caster.Character then
				spawnWindupGlow(caster.Character, spec.WindupSeconds)
			end
			task.delay(spec.WindupSeconds, function()
				spawnAstralWaveVisual(origin, dir)
			end)
		end
	)

	remotes.HitFeedback.OnClientEvent:Connect(function(hitPos: Vector3, damage: number)
		spawnHitImpact(hitPos, damage)
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if
			input.KeyCode == Enum.KeyCode.Q
			or input.KeyCode == Enum.KeyCode.One
			or input.KeyCode == Enum.KeyCode.ButtonR1
		then
			AbilityController.TriggerAstralWave()
		end
	end)
end

return AbilityController
