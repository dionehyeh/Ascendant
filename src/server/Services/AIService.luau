--!strict
--[[
	AIService
	Spawns and simulates hostile Whispering Glade creatures (Ash-Horn Boars & Rift Wisp)
	with deterministic CFrame steering, telegraphed attacks, and automatic respawns.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetResolver = require(Shared.Utils.AssetResolver)
local CombatConstants = require(Shared.Constants.CombatConstants)
local MovementConstants = require(Shared.Constants.MovementConstants)
local NetworkConstants = require(Shared.Constants.NetworkConstants)

local NetworkRouter = require(script.Parent.Parent.Core.NetworkRouter)
local GroundFinder = require(script.Parent.Parent.Core.GroundFinder)
local CombatService = require(script.Parent.CombatService)

type CreatureKind = "Boar" | "Wisp" | "Boss"
type AIState = "Idle" | "Chase" | "Windup" | "Cooldown" | "Dead"

type CreatureSpec = {
	name: string,
	assetName: string,
	kind: CreatureKind,
	level: number,
	forwardOffset: number,
	rightOffset: number,
	maxHealth: number,
	moveSpeed: number,
	aggroRadius: number,
	attackRange: number,
	attackRadius: number,
	attackDamage: number,
	windupSeconds: number,
	cooldownSeconds: number,
	xpReward: number,
	crownsReward: number,
	dropItemId: string,
}

type CreatureInstance = {
	spec: CreatureSpec,
	spawnPos: Vector3,
	model: Model,
	root: Part,
	humanoid: Humanoid,
	hpFill: Frame,
	hpLabel: TextLabel,
	phaseTwoActive: boolean,
	corePart: Part?,
	state: AIState,
	stateEndsAt: number,
	targetPos: Vector3,
	respawnAt: number,
}

local FEEDBACK_CHANNEL = NetworkConstants.CHANNELS.COMBAT_FEEDBACK.name

local CREATURE_SPECS: { CreatureSpec } = {
	{
		name = "Ash-Horn Boar",
		assetName = "AshHornBoar",
		kind = "Boar",
		level = 2,
		forwardOffset = 44,
		rightOffset = -10,
		maxHealth = 120,
		moveSpeed = 12,
		aggroRadius = 28,
		attackRange = 8,
		attackRadius = 9,
		attackDamage = 18,
		windupSeconds = 0.85,
		cooldownSeconds = 2.0,
		xpReward = 55,
		crownsReward = 20,
		dropItemId = "boar_tusk",
	},
	{
		name = "Ash-Horn Boar",
		assetName = "AshHornBoar",
		kind = "Boar",
		level = 2,
		forwardOffset = 52,
		rightOffset = 12,
		maxHealth = 120,
		moveSpeed = 12,
		aggroRadius = 28,
		attackRange = 8,
		attackRadius = 9,
		attackDamage = 18,
		windupSeconds = 0.85,
		cooldownSeconds = 2.0,
		xpReward = 55,
		crownsReward = 20,
		dropItemId = "boar_tusk",
	},
	{
		name = "Rift Wisp",
		assetName = "RiftWisp",
		kind = "Wisp",
		level = 3,
		forwardOffset = 62,
		rightOffset = 0,
		maxHealth = 95,
		moveSpeed = 10,
		aggroRadius = 32,
		attackRange = 14,
		attackRadius = 11,
		attackDamage = 22,
		windupSeconds = 1.0,
		cooldownSeconds = 2.5,
		xpReward = 75,
		crownsReward = 28,
		dropItemId = "rift_shard",
	},
	{
		name = "Aethel-Drakon [BOSS]",
		assetName = "RiftSentinelBoss",
		kind = "Boss",
		level = 6,
		forwardOffset = 78,
		rightOffset = 0,
		maxHealth = 450,
		moveSpeed = 9,
		aggroRadius = 36,
		attackRange = 12,
		attackRadius = 12,
		attackDamage = 24,
		windupSeconds = 1.05,
		cooldownSeconds = 2.4,
		xpReward = 240,
		crownsReward = 95,
		dropItemId = "rift_shard",
	},
}

local AIService = {
	Name = "AIService",
	Dependencies = { "NetworkRouter", "CombatService", "WorldBuilderService" },
}

local creatures: { CreatureInstance } = {}

local function makePart(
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
	part.CanCollide = false
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function updateOverhead(entry: CreatureInstance)
	local ratio = math.clamp(entry.humanoid.Health / math.max(1, entry.humanoid.MaxHealth), 0, 1)
	entry.hpFill.Size = UDim2.new(ratio, 0, 1, 0)
	entry.hpLabel.Text = `{math.ceil(entry.humanoid.Health)} / {math.floor(entry.humanoid.MaxHealth)}`
end

local function setVisualVisible(entry: CreatureInstance, visible: boolean)
	for _, desc in ipairs(entry.model:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Name ~= "HumanoidRootPart" then
			desc.Transparency = if visible then 0 else 1
		elseif desc:IsA("BillboardGui") then
			desc.Enabled = visible
		end
	end
end

local function getCreatureRootHeight(kind: CreatureKind): number
	if kind == "Wisp" then
		return 3.5
	elseif kind == "Boss" then
		return 4.0
	end
	return 2.0
end

local function buildCreatureModel(parent: Folder, spec: CreatureSpec): CreatureInstance
	local spawnPos = GroundFinder.SnapToGround(GroundFinder.BuildRelativeOffset(spec.forwardOffset, spec.rightOffset))
	local rootHeight = getCreatureRootHeight(spec.kind)
	local baseCFrame = CFrame.new(spawnPos + Vector3.new(0, rootHeight, 0))

	local customModel = AssetResolver.TryCloneModel("Enemies", spec.assetName)
	local model = customModel or Instance.new("Model")
	model.Name = `Lv.{spec.level} {spec.name}`

	local root: Part
	local adornee: Part
	local corePart: Part? = nil

	if customModel then
		local existingRoot = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
		if existingRoot and existingRoot:IsA("Part") then
			root = existingRoot
		else
			root = makePart(
				model,
				"HumanoidRootPart",
				Vector3.new(3, 3, 3),
				baseCFrame,
				Color3.new(1, 1, 1),
				Enum.Material.SmoothPlastic
			)
			root.Transparency = 1
			model.PrimaryPart = root
		end
		for _, desc in ipairs(model:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Anchored = true
			end
		end
		adornee = root
		model:PivotTo(baseCFrame)
	else
		root = makePart(
			model,
			"HumanoidRootPart",
			Vector3.new(3, 2.6, 4),
			baseCFrame,
			Color3.new(1, 1, 1),
			Enum.Material.SmoothPlastic
		)
		root.Transparency = 1

		if spec.kind == "Boar" then
			adornee = makePart(
				model,
				"Body",
				Vector3.new(2.8, 2.2, 4.2),
				baseCFrame,
				Color3.fromRGB(76, 54, 48),
				Enum.Material.Slate
			)
			makePart(
				model,
				"Head",
				Vector3.new(2.0, 1.8, 1.8),
				baseCFrame * CFrame.new(0, 0.2, -2.5),
				Color3.fromRGB(58, 42, 38),
				Enum.Material.Slate
			)
			makePart(
				model,
				"HornLeft",
				Vector3.new(0.4, 0.4, 1.4),
				baseCFrame * CFrame.new(-0.8, 0.4, -3.5),
				Color3.fromRGB(255, 110, 78),
				Enum.Material.Neon
			)
			makePart(
				model,
				"HornRight",
				Vector3.new(0.4, 0.4, 1.4),
				baseCFrame * CFrame.new(0.8, 0.4, -3.5),
				Color3.fromRGB(255, 110, 78),
				Enum.Material.Neon
			)
		elseif spec.kind == "Boss" then
			adornee = makePart(
				model,
				"SentinelBody",
				Vector3.new(4.2, 5.0, 2.6),
				baseCFrame,
				Color3.fromRGB(36, 32, 48),
				Enum.Material.Granite
			)
			corePart = makePart(
				model,
				"SentinelCore",
				Vector3.new(1.6, 1.6, 2.9),
				baseCFrame * CFrame.new(0, 0.4, 0),
				Color3.fromRGB(168, 86, 255),
				Enum.Material.Neon
			)
			makePart(
				model,
				"SentinelHelm",
				Vector3.new(2.4, 2.2, 2.4),
				baseCFrame * CFrame.new(0, 3.6, 0),
				Color3.fromRGB(48, 44, 64),
				Enum.Material.Granite
			)
			makePart(
				model,
				"CrownLeft",
				Vector3.new(0.6, 2.2, 0.6),
				baseCFrame * CFrame.new(-1.2, 4.9, 0) * CFrame.Angles(0, 0, math.rad(18)),
				Color3.fromRGB(220, 96, 255),
				Enum.Material.Neon
			)
			makePart(
				model,
				"CrownRight",
				Vector3.new(0.6, 2.2, 0.6),
				baseCFrame * CFrame.new(1.2, 4.9, 0) * CFrame.Angles(0, 0, math.rad(-18)),
				Color3.fromRGB(220, 96, 255),
				Enum.Material.Neon
			)
			makePart(
				model,
				"PauldronLeft",
				Vector3.new(2.0, 2.0, 2.4),
				baseCFrame * CFrame.new(-3.0, 1.6, 0),
				Color3.fromRGB(64, 58, 82),
				Enum.Material.Slate
			)
			makePart(
				model,
				"PauldronRight",
				Vector3.new(2.0, 2.0, 2.4),
				baseCFrame * CFrame.new(3.0, 1.6, 0),
				Color3.fromRGB(64, 58, 82),
				Enum.Material.Slate
			)
		else
			adornee = makePart(
				model,
				"Core",
				Vector3.new(2.2, 2.2, 2.2),
				baseCFrame * CFrame.Angles(math.rad(45), math.rad(45), 0),
				Color3.fromRGB(168, 92, 255),
				Enum.Material.Neon
			)
			makePart(
				model,
				"ShardLeft",
				Vector3.new(0.7, 1.5, 0.7),
				baseCFrame * CFrame.new(-1.8, 0.4, 0),
				Color3.fromRGB(115, 225, 255),
				Enum.Material.Neon
			)
			makePart(
				model,
				"ShardRight",
				Vector3.new(0.7, 1.5, 0.7),
				baseCFrame * CFrame.new(1.8, 0.4, 0),
				Color3.fromRGB(115, 225, 255),
				Enum.Material.Neon
			)
		end
	end

	local humanoid = Instance.new("Humanoid")
	humanoid.RequiresNeck = false
	humanoid.BreakJointsOnDeath = false
	humanoid.EvaluateStateMachine = false
	humanoid.MaxHealth = spec.maxHealth
	humanoid.Health = spec.maxHealth
	humanoid.WalkSpeed = 0
	humanoid.JumpPower = 0
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.Parent = model

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(165, 44)
	billboard.StudsOffset = Vector3.new(0, 3.4, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 85
	billboard.Adornee = adornee
	billboard.Parent = model

	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromRGB(18, 14, 20)
	bg.BackgroundTransparency = 0.2
	bg.BorderSizePixel = 0
	bg.Parent = billboard

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = bg

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -8, 0, 18)
	title.Position = UDim2.fromOffset(4, 2)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.Text = `Lv.{spec.level} {spec.name}`
	title.TextColor3 = Color3.fromRGB(255, 165, 158)
	title.TextSize = 11
	title.Parent = bg

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -12, 0, 14)
	track.Position = UDim2.fromOffset(6, 23)
	track.BackgroundColor3 = Color3.fromRGB(38, 28, 34)
	track.BorderSizePixel = 0
	track.Parent = bg

	local trackCorner = Instance.new("UICorner")
	trackCorner.CornerRadius = UDim.new(0, 4)
	trackCorner.Parent = track

	local hpFill = Instance.new("Frame")
	hpFill.Size = UDim2.fromScale(1, 1)
	hpFill.BackgroundColor3 = Color3.fromRGB(224, 74, 82)
	hpFill.BorderSizePixel = 0
	hpFill.Parent = track

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 4)
	fillCorner.Parent = hpFill

	local hpLabel = Instance.new("TextLabel")
	hpLabel.Size = UDim2.fromScale(1, 1)
	hpLabel.BackgroundTransparency = 1
	hpLabel.Font = Enum.Font.GothamBold
	hpLabel.Text = `{spec.maxHealth} / {spec.maxHealth}`
	hpLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	hpLabel.TextSize = 10
	hpLabel.ZIndex = 2
	hpLabel.Parent = track

	model.PrimaryPart = root
	model:SetAttribute("TargetKind", "GladeCreature")
	model:SetAttribute("XpReward", spec.xpReward)
	model:SetAttribute("CrownsReward", spec.crownsReward)
	model:SetAttribute("DropItemId", spec.dropItemId)
	model.Parent = parent

	local entry: CreatureInstance = {
		spec = spec,
		spawnPos = spawnPos,
		model = model,
		root = root,
		humanoid = humanoid,
		hpFill = hpFill,
		hpLabel = hpLabel,
		phaseTwoActive = false,
		corePart = corePart,
		state = "Idle",
		stateEndsAt = 0,
		targetPos = spawnPos,
		respawnAt = 0,
	}

	CollectionService:AddTag(model, CombatConstants.TAGS.COMBAT_TARGET)
	CollectionService:AddTag(model, MovementConstants.TAGS.LOCKABLE_TARGET)

	humanoid.HealthChanged:Connect(function(newHp: number)
		updateOverhead(entry)
		if spec.kind == "Boss" and not entry.phaseTwoActive and newHp > 0 and newHp <= (spec.maxHealth * 0.5) then
			entry.phaseTwoActive = true
			if entry.corePart then
				entry.corePart.Color = Color3.fromRGB(255, 58, 72)
			end
			NetworkRouter.FireAllClients(NetworkConstants.CHANNELS.SYSTEM_NOTICE.name, {
				title = "BOSS PHASE 2",
				message = "Aethel-Drakon unleashes Rift Surge!",
			})
		end
		if newHp <= 0 and entry.state ~= "Dead" then
			entry.state = "Dead"
			entry.respawnAt = os.clock() + (if spec.kind == "Boss" then 14.0 else 8.0)
			setVisualVisible(entry, false)
			CollectionService:RemoveTag(model, CombatConstants.TAGS.COMBAT_TARGET)
			CollectionService:RemoveTag(model, MovementConstants.TAGS.LOCKABLE_TARGET)
		end
	end)

	return entry
end

local function findNearestPlayer(origin: Vector3, maxDist: number): (Player?, Vector3?)
	local bestPlayer: Player? = nil
	local bestPos: Vector3? = nil
	local bestDist = maxDist

	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if hum and hum.Health > 0 and root and root:IsA("BasePart") then
			local dist = (root.Position - origin).Magnitude
			if dist <= bestDist then
				bestDist = dist
				bestPlayer = player
				bestPos = root.Position
			end
		end
	end

	return bestPlayer, bestPos
end

local function steerTowards(entry: CreatureInstance, goalPos: Vector3, dt: number)
	local currentPos = entry.root.Position
	local flatGoal = Vector3.new(goalPos.X, currentPos.Y, goalPos.Z)
	local delta = flatGoal - currentPos
	local dist = delta.Magnitude
	if dist < 0.2 then
		return
	end

	local speed = if entry.phaseTwoActive then entry.spec.moveSpeed * 1.45 else entry.spec.moveSpeed
	local step = math.min(dist, speed * dt)
	local nextXZ = currentPos + delta.Unit * step
	local ground = GroundFinder.SnapToGround(nextXZ)
	local rootHeight = getCreatureRootHeight(entry.spec.kind)
	local nextPos = Vector3.new(nextXZ.X, ground.Y + rootHeight, nextXZ.Z)
	local lookGoal = Vector3.new(flatGoal.X, nextPos.Y, flatGoal.Z)
	local nextCFrame = CFrame.lookAt(nextPos, lookGoal)
	entry.model:PivotTo(nextCFrame)
end

function AIService:Init()
	local folder = Workspace:FindFirstChild("GladeCreatures")
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "GladeCreatures"
		created.Parent = Workspace
		folder = created
	end

	for _, spec in ipairs(CREATURE_SPECS) do
		table.insert(creatures, buildCreatureModel(folder :: Folder, spec))
	end
end

function AIService:Start()
	print(`[AIService] Spawned {#creatures} Whispering Glade creatures`)
	RunService.Heartbeat:Connect(function(dt: number)
		local now = os.clock()
		for _, entry in ipairs(creatures) do
			if entry.state == "Dead" then
				if now >= entry.respawnAt then
					entry.state = "Idle"
					entry.phaseTwoActive = false
					if entry.corePart then
						entry.corePart.Color = Color3.fromRGB(168, 86, 255)
					end
					entry.humanoid.Health = entry.spec.maxHealth
					local rootHeight = getCreatureRootHeight(entry.spec.kind)
					entry.model:PivotTo(CFrame.new(entry.spawnPos + Vector3.new(0, rootHeight, 0)))
					setVisualVisible(entry, true)
					updateOverhead(entry)
					CollectionService:AddTag(entry.model, CombatConstants.TAGS.COMBAT_TARGET)
					CollectionService:AddTag(entry.model, MovementConstants.TAGS.LOCKABLE_TARGET)
				end
			elseif entry.state == "Windup" then
				if now >= entry.stateEndsAt then
					local strikePos = GroundFinder.SnapToGround(entry.targetPos) + Vector3.new(0, 0.15, 0)
					local radius = if entry.phaseTwoActive then entry.spec.attackRadius + 4 else entry.spec.attackRadius
					local damage = if entry.phaseTwoActive then entry.spec.attackDamage + 8 else entry.spec.attackDamage
					local cd = if entry.phaseTwoActive
						then entry.spec.cooldownSeconds * 0.65
						else entry.spec.cooldownSeconds
					NetworkRouter.FireAllClients(FEEDBACK_CHANNEL, {
						kind = "TotemPulse",
						position = strikePos,
						radius = radius,
					})
					CombatService.ApplyAreaAttackOnPlayers(strikePos, radius, damage)
					entry.state = "Cooldown"
					entry.stateEndsAt = now + cd
				end
			elseif entry.state == "Cooldown" then
				if now >= entry.stateEndsAt then
					entry.state = "Idle"
				end
			else
				local _, playerPos = findNearestPlayer(entry.root.Position, entry.spec.aggroRadius)
				if playerPos then
					local dist = (Vector3.new(playerPos.X, entry.root.Position.Y, playerPos.Z) - entry.root.Position).Magnitude
					if dist <= entry.spec.attackRange then
						entry.state = "Windup"
						local windup = if entry.phaseTwoActive
							then entry.spec.windupSeconds * 0.8
							else entry.spec.windupSeconds
						local radius = if entry.phaseTwoActive
							then entry.spec.attackRadius + 4
							else entry.spec.attackRadius
						entry.stateEndsAt = now + windup
						entry.targetPos = if entry.spec.kind == "Wisp" then playerPos else entry.root.Position
						local telegraphPos = GroundFinder.SnapToGround(entry.targetPos) + Vector3.new(0, 0.15, 0)
						NetworkRouter.FireAllClients(FEEDBACK_CHANNEL, {
							kind = "TotemTelegraph",
							position = telegraphPos,
							radius = radius,
							duration = windup,
						})
					else
						entry.state = "Chase"
						steerTowards(entry, playerPos, dt)
					end
				else
					entry.state = "Idle"
					steerTowards(entry, entry.spawnPos, dt)
				end
			end
		end
	end)
end

return AIService
