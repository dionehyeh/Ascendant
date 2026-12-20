--!strict

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTuning = require(Shared.Config.CombatTuning)
local GameTypes = require(Shared.Types.GameTypes)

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
		cc.Saturation = 0.12
		cc.Contrast = 0.06
		cc.TintColor = Color3.fromRGB(255, 250, 242)
		cc.Parent = Lighting
	end
end

local function buildResourceNodes(root: Folder)
	local makePart = WorldZones.MakePart
	local attachPrompt = WorldZones.AttachPrompt

	local oreSpots = {
		Vector3.new(-34, 1.2, -4),
		Vector3.new(-30, 1.2, -22),
		Vector3.new(34, 1.2, 12),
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
		Vector3.new(-12, 0.8, 36),
		Vector3.new(10, 0.8, 42),
		Vector3.new(38, 0.8, -10),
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
		Vector3.new(30, 1.6, -24),
		Vector3.new(-28, 1.6, -34),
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

local function buildStylizedTree(root: Folder, position: Vector3, scale: number, detailTier: number)
	local makePart = WorldZones.MakePart
	makePart({
		Name = "TreeTrunk",
		Size = Vector3.new(2.2 * scale, 10 * scale, 2.2 * scale),
		CFrame = CFrame.new(position + Vector3.new(0, 5 * scale, 0)),
		Color = Color3.fromRGB(112, 74, 48),
		DetailTier = detailTier,
		Parent = root,
	})
	makePart({
		Name = "TreeCanopy",
		Size = Vector3.new(11 * scale, 9 * scale, 11 * scale),
		CFrame = CFrame.new(position + Vector3.new(0, 12 * scale, 0)),
		Color = Color3.fromRGB(78, 152, 86),
		Shape = Enum.PartType.Ball,
		DetailTier = detailTier,
		Parent = root,
	})
end

local function weldParts(root: BasePart, child: BasePart)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = child
	weld.Parent = root
end

local function buildEnemyModel(
	root: Folder,
	spec: EnemyArchetypeSpec,
	position: Vector3,
	bodyColor: Color3,
	scale: number
): Model
	local makePart = WorldZones.MakePart
	local model = Instance.new("Model")
	model.Name = spec.Id .. "_TEMP_GREYBOX"
	model:SetAttribute("CombatTarget", true)
	model:SetAttribute("ArchetypeId", spec.Id)
	model:SetAttribute("IsBoss", spec.IsBoss)
	model:SetAttribute("EnemyState", "Idle")
	model:SetAttribute("Exposed", false)
	model:SetAttribute("DetailTier", 1)
	model:SetAttribute("HomePosition", position + Vector3.new(0, 3.6 * scale, 0))

	local torso = makePart({
		Name = "HumanoidRootPart",
		Size = Vector3.new(3.2 * scale, 4.8 * scale, 2.2 * scale),
		CFrame = CFrame.new(position + Vector3.new(0, 3.6 * scale, 0)),
		Color = bodyColor,
		Anchored = false,
		DetailTier = 1,
		Parent = model,
	})

	local core = makePart({
		Name = "CoreCrystal",
		Size = Vector3.new(1.4 * scale, 1.8 * scale, 2.4 * scale),
		CFrame = CFrame.new(position + Vector3.new(0, 3.8 * scale, 0)),
		Color = Color3.fromRGB(255, 110, 72),
		Material = Enum.Material.Neon,
		Anchored = false,
		CanCollide = false,
		DetailTier = 1,
		Parent = model,
	})
	weldParts(torso, core)

	local head = makePart({
		Name = "Head",
		Size = Vector3.new(2.0 * scale, 2.0 * scale, 2.0 * scale),
		CFrame = CFrame.new(position + Vector3.new(0, 7.2 * scale, 0)),
		Color = if spec.IsBoss then Color3.fromRGB(220, 175, 92) else Color3.fromRGB(154, 158, 168),
		Anchored = false,
		DetailTier = 1,
		Parent = model,
	})
	weldParts(torso, head)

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
	local makePart = WorldZones.MakePart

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
	spawn.CFrame = CFrame.new(0, 0.5, 34)
	spawn.Anchored = true
	spawn.Color = Color3.fromRGB(140, 148, 158)
	spawn.Material = Enum.Material.Slate
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Parent = root

	WorldZones.BuildTownAndBridge(root)
	WorldZones.BuildShrineAndSanctum(root)
	buildResourceNodes(root)

	local warden = buildEnemyModel(
		root,
		CombatTuning.Enemies.Warden,
		Vector3.new(0, 1.0, -22),
		Color3.fromRGB(112, 54, 62),
		1.08
	)
	local stalkerEast = buildEnemyModel(
		root,
		CombatTuning.Enemies.Stalker,
		Vector3.new(24, 1.0, -12),
		Color3.fromRGB(72, 62, 108),
		0.78
	)
	local stalkerWest = buildEnemyModel(
		root,
		CombatTuning.Enemies.Stalker,
		Vector3.new(-26, 1.0, -14),
		Color3.fromRGB(72, 62, 108),
		0.78
	)
	local archon = buildEnemyModel(
		root,
		CombatTuning.Enemies.Archon,
		Vector3.new(0, 82.0, -225),
		Color3.fromRGB(58, 36, 68),
		1.45
	)

	local treePlacements: { { pos: Vector3, scale: number, tier: number } } = {
		{ pos = Vector3.new(-44, 0, -10), scale = 1.1, tier = 1 },
		{ pos = Vector3.new(46, 0, -14), scale = 1.2, tier = 1 },
		{ pos = Vector3.new(-38, 0, 38), scale = 1.0, tier = 2 },
		{ pos = Vector3.new(44, 0, 44), scale = 1.05, tier = 2 },
		{ pos = Vector3.new(-68, 0, -56), scale = 1.35, tier = 3 },
		{ pos = Vector3.new(64, 0, -52), scale = 1.25, tier = 3 },
		{ pos = Vector3.new(-82, 0, 12), scale = 1.4, tier = 4 },
		{ pos = Vector3.new(84, 0, 18), scale = 1.4, tier = 4 },
	}
	for _, entry in treePlacements do
		buildStylizedTree(root, entry.pos, entry.scale, entry.tier)
	end

	local rockPlacements: { { pos: Vector3, size: Vector3, tier: number } } = {
		{ pos = Vector3.new(-24, 1.5, -4), size = Vector3.new(5, 3, 4), tier = 2 },
		{ pos = Vector3.new(26, 2, -2), size = Vector3.new(6, 4, 5), tier = 2 },
		{ pos = Vector3.new(-52, 2.5, -36), size = Vector3.new(8, 5, 7), tier = 3 },
		{ pos = Vector3.new(54, 3, -34), size = Vector3.new(9, 6, 7), tier = 4 },
	}
	for _, rock in rockPlacements do
		makePart({
			Name = "OutpostBoulder",
			Size = rock.size,
			CFrame = CFrame.new(rock.pos) * CFrame.Angles(0, rock.pos.X * 0.2, 0),
			Color = Color3.fromRGB(124, 130, 138),
			Material = Enum.Material.Slate,
			DetailTier = rock.tier,
			Parent = root,
		})
	end

	return root,
		{
			{ Model = warden, Spec = CombatTuning.Enemies.Warden },
			{ Model = stalkerEast, Spec = CombatTuning.Enemies.Stalker },
			{ Model = stalkerWest, Spec = CombatTuning.Enemies.Stalker },
			{ Model = archon, Spec = CombatTuning.Enemies.Archon },
		}
end

return WorldBuilderService
