--!strict
--[[
	TargetDummyService
	Spawns Phase 1 Training Dolls with overhead health bars and auto-reset,
	plus a Sparring Pulse Totem that emits telegraphed shockwaves for testing Dodge and Block/Parry.
]]

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatConstants = require(Shared.Constants.CombatConstants)
local MovementConstants = require(Shared.Constants.MovementConstants)
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local Signal = require(Shared.Utils.Signal)

local NetworkRouter = require(script.Parent.Parent.Core.NetworkRouter)
local GroundFinder = require(script.Parent.Parent.Core.GroundFinder)

type DummyEntry = {
	model: Model,
	humanoid: Humanoid,
	rootPart: BasePart,
	hpFill: Frame,
	hpLabel: TextLabel,
	lastDamagedAt: number,
	downedAt: number?,
	lastHealth: number,
}

local DUMMY_CFG = CombatConstants.TRAINING_DUMMY
local TOTEM_CFG = CombatConstants.SPARRING_TOTEM
local FEEDBACK_CHANNEL = NetworkConstants.CHANNELS.COMBAT_FEEDBACK.name

local TargetDummyService = {
	Name = "TargetDummyService",
	Dependencies = { "NetworkRouter", "WorldBuilderService" },
	PulseFired = Signal.new() :: Signal.Signal<Vector3, number, number>,
}

local dummies: { DummyEntry } = {}
local totemPosition = Vector3.new(0, 0.5, -28)

local function createPart(
	parent: Instance,
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanCollide = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function updateDummyOverhead(entry: DummyEntry)
	local ratio = math.clamp(entry.humanoid.Health / math.max(1, entry.humanoid.MaxHealth), 0, 1)
	entry.hpFill.Size = UDim2.new(ratio, 0, 1, 0)
	entry.hpFill.BackgroundColor3 = Color3.fromRGB(220, 65, 75):Lerp(Color3.fromRGB(72, 204, 114), ratio)
	entry.hpLabel.Text = `{math.ceil(entry.humanoid.Health)} / {math.floor(entry.humanoid.MaxHealth)}`
end

local function setDummyVisualState(entry: DummyEntry, isDowned: boolean)
	for _, descendant in ipairs(entry.model:GetDescendants()) do
		if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
			descendant.Transparency = if isDowned then 0.65 else 0
		end
	end
end

local function spawnTrainingDummy(parent: Folder, displayName: string, basePos: Vector3, accentColor: Color3)
	local model = Instance.new("Model")
	model.Name = displayName

	local rootCFrame = CFrame.new(basePos + Vector3.new(0, 3, 0))
	local root =
		createPart(model, "HumanoidRootPart", Vector3.new(2, 2, 1), rootCFrame, accentColor, Enum.Material.WoodPlanks)
	root.Transparency = 1
	root.CanCollide = false

	local torso = createPart(
		model,
		"DummyBody",
		Vector3.new(2.2, 2.4, 1.1),
		rootCFrame,
		Color3.fromRGB(168, 134, 96),
		Enum.Material.WoodPlanks
	)
	createPart(
		model,
		"Head",
		Vector3.new(1.3, 1.3, 1.3),
		rootCFrame * CFrame.new(0, 1.95, 0),
		Color3.fromRGB(205, 174, 132),
		Enum.Material.WoodPlanks
	)
	createPart(
		model,
		"CoreRune",
		Vector3.new(0.8, 0.8, 1.2),
		rootCFrame * CFrame.new(0, 0.1, 0),
		accentColor,
		Enum.Material.Neon
	)
	createPart(
		model,
		"StandPost",
		Vector3.new(0.6, 2.0, 0.6),
		rootCFrame * CFrame.new(0, -2.0, 0),
		Color3.fromRGB(88, 72, 58),
		Enum.Material.Wood
	)
	createPart(
		model,
		"StandBase",
		Vector3.new(2.8, 0.4, 2.8),
		CFrame.new(basePos + Vector3.new(0, 0.2, 0)),
		Color3.fromRGB(70, 74, 84),
		Enum.Material.Slate
	)

	local humanoid = Instance.new("Humanoid")
	humanoid.RequiresNeck = false
	humanoid.BreakJointsOnDeath = false
	humanoid.EvaluateStateMachine = false
	humanoid.MaxHealth = DUMMY_CFG.MAX_HEALTH
	humanoid.Health = DUMMY_CFG.MAX_HEALTH
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.Parent = model

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "HealthOverhead"
	billboard.Size = UDim2.fromOffset(150, 44)
	billboard.StudsOffset = Vector3.new(0, 4.2, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 80
	billboard.Adornee = torso
	billboard.Parent = model

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
	bg.BackgroundTransparency = 0.25
	bg.BorderSizePixel = 0
	bg.Parent = billboard

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = bg

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, -8, 0, 18)
	nameLabel.Position = UDim2.fromOffset(4, 2)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Text = displayName
	nameLabel.TextColor3 = Color3.fromRGB(240, 244, 252)
	nameLabel.TextSize = 12
	nameLabel.Parent = bg

	local barTrack = Instance.new("Frame")
	barTrack.Size = UDim2.new(1, -12, 0, 14)
	barTrack.Position = UDim2.fromOffset(6, 23)
	barTrack.BackgroundColor3 = Color3.fromRGB(32, 36, 46)
	barTrack.BorderSizePixel = 0
	barTrack.Parent = bg

	local barCorner = Instance.new("UICorner")
	barCorner.CornerRadius = UDim.new(0, 4)
	barCorner.Parent = barTrack

	local hpFill = Instance.new("Frame")
	hpFill.Size = UDim2.fromScale(1, 1)
	hpFill.BackgroundColor3 = Color3.fromRGB(72, 204, 114)
	hpFill.BorderSizePixel = 0
	hpFill.Parent = barTrack

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 4)
	fillCorner.Parent = hpFill

	local hpLabel = Instance.new("TextLabel")
	hpLabel.Size = UDim2.fromScale(1, 1)
	hpLabel.BackgroundTransparency = 1
	hpLabel.Font = Enum.Font.GothamBold
	hpLabel.Text = `{DUMMY_CFG.MAX_HEALTH} / {DUMMY_CFG.MAX_HEALTH}`
	hpLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	hpLabel.TextSize = 10
	hpLabel.ZIndex = 2
	hpLabel.Parent = barTrack

	model.PrimaryPart = root
	model:SetAttribute("TargetKind", "TrainingDummy")
	model.Parent = parent

	CollectionService:AddTag(model, CombatConstants.TAGS.COMBAT_TARGET)
	CollectionService:AddTag(model, MovementConstants.TAGS.LOCKABLE_TARGET)

	local entry: DummyEntry = {
		model = model,
		humanoid = humanoid,
		rootPart = root,
		hpFill = hpFill,
		hpLabel = hpLabel,
		lastDamagedAt = 0,
		downedAt = nil,
		lastHealth = humanoid.Health,
	}

	humanoid.HealthChanged:Connect(function(newHealth: number)
		if newHealth < entry.lastHealth then
			entry.lastDamagedAt = os.clock()
		end
		entry.lastHealth = newHealth

		if newHealth <= 0 and not entry.downedAt then
			entry.downedAt = os.clock()
			setDummyVisualState(entry, true)
		end

		updateDummyOverhead(entry)
	end)

	table.insert(dummies, entry)
end

local function spawnSparringTotem(parent: Folder, basePos: Vector3)
	local model = Instance.new("Model")
	model.Name = "SparringPulseTotem"

	createPart(
		model,
		"Pedestal",
		Vector3.new(4, 1, 4),
		CFrame.new(basePos),
		Color3.fromRGB(58, 62, 74),
		Enum.Material.Slate
	)
	local pillar = createPart(
		model,
		"Pillar",
		Vector3.new(1.8, 6, 1.8),
		CFrame.new(basePos + Vector3.new(0, 3.5, 0)),
		Color3.fromRGB(72, 76, 90),
		Enum.Material.SmoothPlastic
	)
	createPart(
		model,
		"Crystal",
		Vector3.new(1.5, 1.5, 1.5),
		CFrame.new(basePos + Vector3.new(0, 7.6, 0)) * CFrame.Angles(math.rad(45), math.rad(45), 0),
		Color3.fromRGB(238, 92, 82),
		Enum.Material.Neon
	)

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(180, 32)
	billboard.StudsOffset = Vector3.new(0, 5.2, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 75
	billboard.Adornee = pillar
	billboard.Parent = model

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
	label.BackgroundTransparency = 0.3
	label.Font = Enum.Font.GothamBold
	label.Text = "Sparring Totem (Dodge / Block Test)"
	label.TextColor3 = Color3.fromRGB(255, 175, 145)
	label.TextSize = 11
	label.Parent = billboard

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 5)
	corner.Parent = label

	model.Parent = parent
end

function TargetDummyService:Init()
	local folder = Workspace:FindFirstChild("TrainingGround")
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "TrainingGround"
		created.Parent = Workspace
		folder = created
	end

	local trainingFolder = folder :: Folder
	local dollLeftPos = GroundFinder.SnapToGround(GroundFinder.BuildRelativeOffset(18, -7))
	local dollRightPos = GroundFinder.SnapToGround(GroundFinder.BuildRelativeOffset(18, 7))
	totemPosition = GroundFinder.SnapToGround(GroundFinder.BuildRelativeOffset(28, 0)) + Vector3.new(0, 0.5, 0)

	spawnTrainingDummy(trainingFolder, "Ashwood Training Doll", dollLeftPos, Color3.fromRGB(92, 198, 255))
	spawnTrainingDummy(trainingFolder, "Ironbark Training Doll", dollRightPos, Color3.fromRGB(255, 176, 78))
	spawnSparringTotem(trainingFolder, totemPosition)
end

function TargetDummyService:Start()
	print(`[TargetDummyService] Spawned {#dummies} Training Dolls + Sparring Totem`)
	RunService.Heartbeat:Connect(function(dt: number)
		local now = os.clock()
		for _, entry in ipairs(dummies) do
			if entry.downedAt then
				if (now - entry.downedAt) >= DUMMY_CFG.RESPAWN_DELAY_SECONDS then
					entry.downedAt = nil
					entry.humanoid.Health = entry.humanoid.MaxHealth
					setDummyVisualState(entry, false)
					updateDummyOverhead(entry)
				end
			elseif
				entry.humanoid.Health < entry.humanoid.MaxHealth
				and (now - entry.lastDamagedAt) >= DUMMY_CFG.REGEN_DELAY_SECONDS
			then
				entry.humanoid.Health =
					math.min(entry.humanoid.MaxHealth, entry.humanoid.Health + DUMMY_CFG.REGEN_PER_SEC * dt)
			end
		end
	end)

	task.spawn(function()
		while true do
			task.wait(TOTEM_CFG.INTERVAL_SECONDS - TOTEM_CFG.TELEGRAPH_SECONDS)

			NetworkRouter.FireAllClients(FEEDBACK_CHANNEL, {
				kind = "TotemTelegraph",
				position = totemPosition,
				radius = TOTEM_CFG.PULSE_RADIUS,
				duration = TOTEM_CFG.TELEGRAPH_SECONDS,
			})

			task.wait(TOTEM_CFG.TELEGRAPH_SECONDS)

			NetworkRouter.FireAllClients(FEEDBACK_CHANNEL, {
				kind = "TotemPulse",
				position = totemPosition,
				radius = TOTEM_CFG.PULSE_RADIUS,
			})

			TargetDummyService.PulseFired:Fire(totemPosition, TOTEM_CFG.PULSE_RADIUS, TOTEM_CFG.PULSE_DAMAGE)
		end
	end)
end

return TargetDummyService
