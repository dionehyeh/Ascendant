--!strict

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTuning = require(Shared.Config.CombatTuning)
local GameTypes = require(Shared.Types.GameTypes)

local WorldArtHelper = require(script.Parent.WorldArtHelper)
local WorldZones = require(script.Parent.WorldZones)

type EnemyArchetypeSpec = GameTypes.EnemyArchetypeSpec

local WorldBuilderService = {}

local function setupAtmosphere()
	if not Lighting:FindFirstChildOfClass("Atmosphere") then
		local atmosphere = Instance.new("Atmosphere")
		atmosphere.Name = "OutpostAtmosphere"
		atmosphere.Density = 0.24
		atmosphere.Offset = 0.15
		atmosphere.Color = Color3.fromRGB(168, 206, 232)
		atmosphere.Decay = Color3.fromRGB(122, 152, 190)
		atmosphere.Glare = 0.15
		atmosphere.Haze = 1.0
		atmosphere.Parent = Lighting
	end

	if not Lighting:FindFirstChildOfClass("BloomEffect") then
		local bloom = Instance.new("BloomEffect")
		bloom.Name = "OutpostBloom"
		bloom.Enabled = false
		bloom.Intensity = 0.32
		bloom.Size = 18
		bloom.Threshold = 1.05
		bloom.Parent = Lighting
	end

	if not Lighting:FindFirstChildOfClass("SunRaysEffect") then
		local rays = Instance.new("SunRaysEffect")
		rays.Name = "OutpostSunRays"
		rays.Enabled = false
		rays.Intensity = 0.08
		rays.Spread = 0.6
		rays.Parent = Lighting
	end

	if not Lighting:FindFirstChildOfClass("ColorCorrectionEffect") then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "OutpostColorCorrection"
		cc.Enabled = true
		cc.Saturation = 0.14
		cc.Contrast = 0.08
		cc.TintColor = Color3.fromRGB(255, 250, 242)
		cc.Parent = Lighting
	end
end

local function buildResourceNodes(root: Folder)
	local makePart = WorldArtHelper.MakePart
	local attachPrompt = WorldArtHelper.AttachPrompt

	local oreSpots = {
		Vector3.new(-36, 1.2, -4),
		Vector3.new(-32, 1.2, -22),
		Vector3.new(36, 1.2, 12),
		Vector3.new(-170, 1.2, -10),
	}
	for i, pos in oreSpots do
		local vein = makePart({
			Name = "IronVein_" .. tostring(i),
			Size = Vector3.new(3.2, 2.4, 3.0),
			CFrame = CFrame.new(pos) * CFrame.Angles(0, i * 0.8, 0),
			Color = Color3.fromRGB(145, 165, 185),
			Material = Enum.Material.Metal,
			DetailTier = 1,
			Parent = root,
		})
		attachPrompt(vein, "Mine", "Verdant Iron Vein", {
			InteractKind = "ResourceNode",
			DropItemId = "IronOre",
		})
	end

	local herbSpots = {
		Vector3.new(-12, 0.8, 40),
		Vector3.new(10, 0.8, 46),
		Vector3.new(38, 0.8, -10),
		Vector3.new(162, 0.8, 12),
	}
	for i, pos in herbSpots do
		local herb = makePart({
			Name = "SunleafBush_" .. tostring(i),
			Size = Vector3.new(2.2, 1.6, 2.2),
			CFrame = CFrame.new(pos),
			Color = Color3.fromRGB(235, 205, 76),
			Shape = Enum.PartType.Ball,
			DetailTier = 1,
			Parent = root,
		})
		attachPrompt(herb, "Pick", "Sunleaf Herb", {
			InteractKind = "ResourceNode",
			DropItemId = "Sunleaf",
		})
	end

	local shardSpots = {
		Vector3.new(32, 1.6, -24),
		Vector3.new(-30, 1.6, -34),
		Vector3.new(178, 1.6, -42),
	}
	for i, pos in shardSpots do
		local crystal = makePart({
			Name = "AstralCrystal_" .. tostring(i),
			Size = Vector3.new(1.8, 3.6, 1.8),
			CFrame = CFrame.new(pos) * CFrame.Angles(0.2, i * 1.1, 0.15),
			Color = Color3.fromRGB(68, 225, 255),
			Material = Enum.Material.Neon,
			DetailTier = 1,
			Parent = root,
		})
		attachPrompt(crystal, "Harvest", "Astral Crystal", {
			InteractKind = "ResourceNode",
			DropItemId = "AstralShard",
		})
	end
end

local function weldParts(root: BasePart, child: BasePart)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = child
	weld.Parent = root
end

local function attachEnemyPlate(head: BasePart, spec: EnemyArchetypeSpec)
	local gui = Instance.new("BillboardGui")
	gui.Name = "EnemyOverheadPlate"
	gui.Size = UDim2.fromOffset(170, 38)
	gui.StudsOffset = Vector3.new(0, 2.4, 0)
	gui.MaxDistance = 68
	gui.Parent = head

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "NameLabel"
	nameLabel.Size = UDim2.new(1, 0, 0, 16)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextScaled = true
	nameLabel.TextColor3 = if spec.IsBoss
		then Color3.fromRGB(255, 195, 92)
		else Color3.fromRGB(235, 240, 248)
	nameLabel.TextStrokeTransparency = 0.2
	nameLabel.Text = spec.DisplayName
	nameLabel.Parent = gui

	local hpBg = Instance.new("Frame")
	hpBg.Size = UDim2.new(1, -10, 0, 8)
	hpBg.Position = UDim2.fromOffset(5, 20)
	hpBg.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	hpBg.BorderSizePixel = 0
	hpBg.Parent = gui

	local hpFill = Instance.new("Frame")
	hpFill.Name = "HpFill"
	hpFill.Size = UDim2.fromScale(1, 1)
	hpFill.BackgroundColor3 = Color3.fromRGB(215, 72, 68)
	hpFill.BorderSizePixel = 0
	hpFill.Parent = hpBg
end

function WorldBuilderService.SpawnEnemyModel(
	root: Folder,
	spec: EnemyArchetypeSpec,
	position: Vector3,
	bodyColor: Color3,
	accentColor: Color3,
	scale: number
): Model
	local makePart = WorldArtHelper.MakePart
	local model = Instance.new("Model")
	model.Name = spec.Id .. "_TEMP_GREYBOX"
	model:SetAttribute("CombatTarget", true)
	model:SetAttribute("ArchetypeId", spec.Id)
	model:SetAttribute("IsBoss", spec.IsBoss)
	model:SetAttribute("EnemyState", "Idle")
	model:SetAttribute("Exposed", false)
	model:SetAttribute("DetailTier", 1)
	model:SetAttribute("HomePosition", position + Vector3.new(0, 4.4 * scale, 0))

	local torso = makePart({
		Name = "HumanoidRootPart",
		Size = Vector3.new(2.8 * scale, 3.4 * scale, 1.8 * scale),
		CFrame = CFrame.new(position + Vector3.new(0, 4.4 * scale, 0)),
		Color = bodyColor,
		Anchored = false,
		DetailTier = 1,
		Parent = model,
	})

	-- Articulated legs
	for _, side in { -0.75, 0.75 } do
		local leg = makePart({
			Name = if side < 0 then "LeftLeg" else "RightLeg",
			Size = Vector3.new(1.0 * scale, 2.7 * scale, 1.1 * scale),
			CFrame = CFrame.new(position + Vector3.new(side * scale, 1.35 * scale, 0)),
			Color = bodyColor,
			Anchored = false,
			DetailTier = 1,
			Parent = model,
		})
		weldParts(torso, leg)
	end

	-- Glowing core & head + visor
	local core = makePart({
		Name = "CoreCrystal",
		Size = Vector3.new(1.2 * scale, 1.6 * scale, 2.0 * scale),
		CFrame = CFrame.new(position + Vector3.new(0, 4.5 * scale, 0)),
		Color = accentColor,
		Material = Enum.Material.Neon,
		Anchored = false,
		CanCollide = false,
		DetailTier = 1,
		Parent = model,
	})
	weldParts(torso, core)

	local head = makePart({
		Name = "Head",
		Size = Vector3.new(1.8 * scale, 1.8 * scale, 1.8 * scale),
		CFrame = CFrame.new(position + Vector3.new(0, 7.1 * scale, 0)),
		Color = if spec.IsBoss then Color3.fromRGB(220, 175, 92) else Color3.fromRGB(154, 158, 168),
		Anchored = false,
		DetailTier = 1,
		Parent = model,
	})
	weldParts(torso, head)
	attachEnemyPlate(head, spec)

	-- Pauldrons & Left Arm
	for _, side in { -1, 1 } do
		local pauldron = makePart({
			Name = if side < 0 then "LeftPauldron" else "RightPauldron",
			Size = Vector3.new(1.4 * scale, 1.2 * scale, 2.1 * scale),
			CFrame = CFrame.new(position + Vector3.new(side * 2.1 * scale, 5.7 * scale, 0))
				* CFrame.Angles(0, 0, math.rad(-side * 16)),
			Color = accentColor,
			Anchored = false,
			CanCollide = false,
			DetailTier = 1,
			Parent = model,
		})
		weldParts(torso, pauldron)
	end

	local leftArm = makePart({
		Name = "LeftArm",
		Size = Vector3.new(0.95 * scale, 3.0 * scale, 0.95 * scale),
		CFrame = CFrame.new(position + Vector3.new(-2.1 * scale, 3.8 * scale, 0)),
		Color = bodyColor,
		Anchored = false,
		CanCollide = false,
		DetailTier = 1,
		Parent = model,
	})
	weldParts(torso, leftArm)

	-- Articulated Right Weapon Arm driven by Motor6D for windup/slam animation
	local rightArm = makePart({
		Name = "RightArm",
		Size = Vector3.new(0.95 * scale, 3.0 * scale, 0.95 * scale),
		CFrame = CFrame.new(position + Vector3.new(2.1 * scale, 3.8 * scale, 0)),
		Color = bodyColor,
		Anchored = false,
		CanCollide = false,
		DetailTier = 1,
		Parent = model,
	})
	local armMotor = Instance.new("Motor6D")
	armMotor.Name = "WeaponArmMotor"
	armMotor.Part0 = torso
	armMotor.Part1 = rightArm
	armMotor.C0 = CFrame.new(2.1 * scale, 0.6 * scale, 0)
	armMotor.C1 = CFrame.new(0, 1.2 * scale, 0)
	armMotor.Parent = torso

	local weaponBlade = makePart({
		Name = "EnemyGreatsword",
		Size = Vector3.new(0.35 * scale, 4.6 * scale, 0.75 * scale),
		CFrame = rightArm.CFrame
			* CFrame.new(0, -1.6 * scale, -2.1 * scale)
			* CFrame.Angles(math.rad(-90), 0, 0),
		Color = accentColor,
		Material = Enum.Material.Neon,
		Anchored = false,
		CanCollide = false,
		DetailTier = 1,
		Parent = model,
	})
	weldParts(rightArm, weaponBlade)

	if spec.IsBoss then
		local halo = makePart({
			Name = "BossCrownHalo",
			Size = Vector3.new(0.4 * scale, 4.6 * scale, 4.6 * scale),
			CFrame = CFrame.new(position + Vector3.new(0, 7.6 * scale, 1.3 * scale))
				* CFrame.Angles(0, math.rad(90), 0),
			Color = accentColor,
			Material = Enum.Material.Neon,
			Shape = Enum.PartType.Cylinder,
			Transparency = 0.25,
			Anchored = false,
			CanCollide = false,
			DetailTier = 1,
			Parent = model,
		})
		weldParts(torso, halo)
	end

	local humanoid = Instance.new("Humanoid")
	humanoid.MaxHealth = spec.MaxHealth
	humanoid.Health = spec.MaxHealth
	humanoid.WalkSpeed = spec.WalkSpeed
	humanoid.JumpPower = 0
	humanoid.DisplayName = spec.DisplayName
	humanoid.Parent = model

	model.PrimaryPart = torso
	model.Parent = root
	return model
end

function WorldBuilderService.Build(): (Folder, { { Model: Model, Spec: EnemyArchetypeSpec } })
	setupAtmosphere()
	local makePart = WorldArtHelper.MakePart

	local root = Instance.new("Folder")
	root.Name = "VerdantOutpost"
	root.Parent = Workspace

	makePart({
		Name = "PlateauGround",
		Size = Vector3.new(280, 4, 280),
		CFrame = CFrame.new(0, -2, 0),
		Color = Color3.fromRGB(75, 143, 86),
		Material = Enum.Material.Grass,
		DetailTier = 1,
		Parent = root,
	})

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "OutpostSpawn"
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.CFrame = CFrame.new(0, 0.5, 36)
	spawn.Anchored = true
	spawn.Color = Color3.fromRGB(140, 148, 158)
	spawn.Material = Enum.Material.Slate
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Parent = root

	WorldZones.BuildCanyonCliffs(root)
	WorldZones.BuildTownAndBridge(root)
	WorldZones.BuildShrineAndSanctum(root)
	WorldZones.BuildFrostEmberAndColosseum(root)
	buildResourceNodes(root)

	local enemies = {
		{
			Model = WorldBuilderService.SpawnEnemyModel(
				root,
				CombatTuning.Enemies.Warden,
				Vector3.new(0, 1.0, -22),
				Color3.fromRGB(112, 54, 62),
				Color3.fromRGB(255, 110, 72),
				1.08
			),
			Spec = CombatTuning.Enemies.Warden,
		},
		{
			Model = WorldBuilderService.SpawnEnemyModel(
				root,
				CombatTuning.Enemies.Stalker,
				Vector3.new(26, 1.0, -12),
				Color3.fromRGB(72, 62, 108),
				Color3.fromRGB(178, 110, 255),
				0.78
			),
			Spec = CombatTuning.Enemies.Stalker,
		},
		{
			Model = WorldBuilderService.SpawnEnemyModel(
				root,
				CombatTuning.Enemies.Stalker,
				Vector3.new(-28, 1.0, -14),
				Color3.fromRGB(72, 62, 108),
				Color3.fromRGB(178, 110, 255),
				0.78
			),
			Spec = CombatTuning.Enemies.Stalker,
		},
		{
			Model = WorldBuilderService.SpawnEnemyModel(
				root,
				CombatTuning.Enemies.FrostGolem,
				Vector3.new(205, 1.0, -16),
				Color3.fromRGB(120, 165, 205),
				Color3.fromRGB(125, 232, 255),
				1.18
			),
			Spec = CombatTuning.Enemies.FrostGolem,
		},
		{
			Model = WorldBuilderService.SpawnEnemyModel(
				root,
				CombatTuning.Enemies.EmberHound,
				Vector3.new(-192, 1.0, -24),
				Color3.fromRGB(92, 48, 44),
				Color3.fromRGB(255, 128, 52),
				0.88
			),
			Spec = CombatTuning.Enemies.EmberHound,
		},
		{
			Model = WorldBuilderService.SpawnEnemyModel(
				root,
				CombatTuning.Enemies.Archon,
				Vector3.new(0, 82.0, -225),
				Color3.fromRGB(58, 36, 68),
				Color3.fromRGB(220, 115, 255),
				1.45
			),
			Spec = CombatTuning.Enemies.Archon,
		},
		{
			Model = WorldBuilderService.SpawnEnemyModel(
				root,
				CombatTuning.Enemies.ChronoTitan,
				Vector3.new(210, 1.0, -66),
				Color3.fromRGB(48, 64, 96),
				Color3.fromRGB(120, 235, 255),
				1.65
			),
			Spec = CombatTuning.Enemies.ChronoTitan,
		},
	}

	local treePlacements: { { pos: Vector3, scale: number, leaf: Color3, tier: number } } = {
		{
			pos = Vector3.new(-44, 0, -10),
			scale = 1.1,
			leaf = Color3.fromRGB(78, 152, 86),
			tier = 1,
		},
		{
			pos = Vector3.new(46, 0, -14),
			scale = 1.2,
			leaf = Color3.fromRGB(78, 152, 86),
			tier = 1,
		},
		{
			pos = Vector3.new(-42, 0, 42),
			scale = 1.05,
			leaf = Color3.fromRGB(94, 168, 96),
			tier = 2,
		},
		{
			pos = Vector3.new(48, 0, 48),
			scale = 1.05,
			leaf = Color3.fromRGB(94, 168, 96),
			tier = 2,
		},
		{
			pos = Vector3.new(-68, 0, -56),
			scale = 1.35,
			leaf = Color3.fromRGB(68, 142, 82),
			tier = 3,
		},
		{
			pos = Vector3.new(64, 0, -52),
			scale = 1.25,
			leaf = Color3.fromRGB(68, 142, 82),
			tier = 3,
		},
		{
			pos = Vector3.new(172, 0, 24),
			scale = 1.2,
			leaf = Color3.fromRGB(185, 224, 245),
			tier = 2,
		},
		{
			pos = Vector3.new(236, 0, -40),
			scale = 1.3,
			leaf = Color3.fromRGB(185, 224, 245),
			tier = 3,
		},
	}
	for _, entry in treePlacements do
		WorldArtHelper.BuildTree(root, entry.pos, entry.scale, entry.leaf, entry.tier)
	end

	return root, enemies
end

return WorldBuilderService
