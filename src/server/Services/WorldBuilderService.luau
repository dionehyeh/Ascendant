--!strict

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTuning = require(Shared.Config.CombatTuning)
local GameTypes = require(Shared.Types.GameTypes)

type EnemyArchetypeSpec = GameTypes.EnemyArchetypeSpec

local WorldBuilderService = {}

local function makePart(props: {
	Name: string,
	Size: Vector3,
	CFrame: CFrame,
	Color: Color3,
	Material: Enum.Material?,
	Anchored: boolean?,
	CanCollide: boolean?,
	Shape: Enum.PartType?,
	DetailTier: number?,
	Parent: Instance,
}): Part
	local part = Instance.new("Part")
	part.Name = props.Name
	part.Size = props.Size
	part.CFrame = props.CFrame
	part.Color = props.Color
	part.Material = props.Material or Enum.Material.SmoothPlastic
	part.Anchored = if props.Anchored == nil then true else props.Anchored
	part.CanCollide = if props.CanCollide == nil then true else props.CanCollide
	if props.Shape then
		part.Shape = props.Shape
	end
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if props.DetailTier then
		part:SetAttribute("DetailTier", props.DetailTier)
	end
	part.Parent = props.Parent
	return part
end

local function weldParts(root: BasePart, child: BasePart)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = child
	weld.Parent = root
end

local function attachPrompt(
	parent: Instance,
	actionText: string,
	objectText: string,
	attrs: { [string]: any }
)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = actionText
	prompt.ObjectText = objectText
	prompt.HoldDuration = 0.25
	prompt.MaxActivationDistance = 11
	for k, v in attrs do
		prompt:SetAttribute(k, v)
	end
	prompt.Parent = parent
end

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
		bloom.Intensity = 0.35
		bloom.Size = 18
		bloom.Threshold = 1.05
		bloom.Parent = Lighting
	end
end

local function buildShrine(root: Folder)
	makePart({
		Name = "ShrinePlaza",
		Size = Vector3.new(44, 1.2, 44),
		CFrame = CFrame.new(0, 0.4, -24),
		Color = Color3.fromRGB(122, 130, 142),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})

	makePart({
		Name = "ShrineRuneRing",
		Size = Vector3.new(0.25, 12, 12),
		CFrame = CFrame.new(0, 1.05, -24) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(56, 212, 255),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Shape = Enum.PartType.Cylinder,
		DetailTier = 1,
		Parent = root,
	})

	for _, xOffset in { -10, 10 } do
		makePart({
			Name = "ShrinePillar",
			Size = Vector3.new(3.5, 16, 3.5),
			CFrame = CFrame.new(xOffset, 8.8, -38),
			Color = Color3.fromRGB(115, 122, 134),
			Material = Enum.Material.Slate,
			DetailTier = 1,
			Parent = root,
		})
	end

	makePart({
		Name = "ShrineLintel",
		Size = Vector3.new(26, 3.2, 4.2),
		CFrame = CFrame.new(0, 18.2, -38),
		Color = Color3.fromRGB(108, 116, 128),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})

	-- Exploration landmark behind shrine archway
	local obelisk = makePart({
		Name = "ShrineObelisk",
		Size = Vector3.new(2.8, 9.5, 2.8),
		CFrame = CFrame.new(0, 5.2, -52),
		Color = Color3.fromRGB(72, 190, 225),
		Material = Enum.Material.Neon,
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(obelisk, "Inspect", "Ancient Shrine Obelisk", {
		InteractKind = "Landmark",
		LandmarkId = "ShrineObelisk",
	})
end

local function buildForgeAndNpc(root: Folder)
	-- Safe Forge station near spawn
	local forgePad = makePart({
		Name = "ForgePad",
		Size = Vector3.new(18, 0.8, 14),
		CFrame = CFrame.new(-18, 0.4, 22),
		Color = Color3.fromRGB(118, 104, 92),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	forgePad.Name = "ForgePad"

	local anvil = makePart({
		Name = "ForgeAnvil",
		Size = Vector3.new(3.2, 2.4, 2.0),
		CFrame = CFrame.new(-18, 2.0, 22),
		Color = Color3.fromRGB(64, 70, 80),
		Material = Enum.Material.Metal,
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(anvil, "Open Forge", "Blacksmith Anvil [C]", {
		InteractKind = "ForgeAnvil",
	})

	makePart({
		Name = "ForgeEmbers",
		Size = Vector3.new(2.6, 1.4, 2.6),
		CFrame = CFrame.new(-22.5, 1.5, 22),
		Color = Color3.fromRGB(255, 128, 48),
		Material = Enum.Material.Neon,
		DetailTier = 1,
		Parent = root,
	})

	-- NPC Mentor / Smith Master Kaelen [TEMP_GREYBOX]
	local npcTorso = makePart({
		Name = "MasterKaelen_TEMP_GREYBOX",
		Size = Vector3.new(2.2, 4.4, 1.3),
		CFrame = CFrame.new(-14, 3.0, 24) * CFrame.Angles(0, math.rad(-35), 0),
		Color = Color3.fromRGB(172, 112, 62),
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(npcTorso, "Talk", "Master Kaelen (Smith)", {
		InteractKind = "NpcSmith",
	})
end

local function buildResourceNodes(root: Folder)
	local oreSpots = {
		Vector3.new(-32, 1.2, 6),
		Vector3.new(-28, 1.2, -16),
		Vector3.new(32, 1.2, 10),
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

	local shardSpots = {
		Vector3.new(28, 1.6, -24),
		Vector3.new(-26, 1.6, -34),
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

local function buildEnemyModel(
	root: Folder,
	spec: EnemyArchetypeSpec,
	position: Vector3,
	bodyColor: Color3,
	scale: number
): Model
	local model = Instance.new("Model")
	model.Name = spec.Id .. "_TEMP_GREYBOX"
	model:SetAttribute("CombatTarget", true)
	model:SetAttribute("ArchetypeId", spec.Id)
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
		Color = Color3.fromRGB(154, 158, 168),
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
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.CFrame = CFrame.new(0, 0.5, 24)
	spawn.Anchored = true
	spawn.Color = Color3.fromRGB(140, 148, 158)
	spawn.Material = Enum.Material.Slate
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Parent = root

	buildShrine(root)
	buildForgeAndNpc(root)
	buildResourceNodes(root)

	local warden = buildEnemyModel(
		root,
		CombatTuning.Enemies.Warden,
		Vector3.new(0, 1.0, -14),
		Color3.fromRGB(112, 54, 62),
		1.05
	)
	local stalker = buildEnemyModel(
		root,
		CombatTuning.Enemies.Stalker,
		Vector3.new(24, 1.0, -6),
		Color3.fromRGB(72, 62, 108),
		0.78
	)

	local treePlacements: { { pos: Vector3, scale: number, tier: number } } = {
		{ pos = Vector3.new(-42, 0, -10), scale = 1.1, tier = 1 },
		{ pos = Vector3.new(44, 0, -14), scale = 1.2, tier = 1 },
		{ pos = Vector3.new(-36, 0, 32), scale = 1.0, tier = 2 },
		{ pos = Vector3.new(38, 0, 28), scale = 1.05, tier = 2 },
		{ pos = Vector3.new(-68, 0, -56), scale = 1.35, tier = 3 },
		{ pos = Vector3.new(64, 0, -52), scale = 1.25, tier = 3 },
		{ pos = Vector3.new(-82, 0, 12), scale = 1.4, tier = 4 },
		{ pos = Vector3.new(84, 0, 18), scale = 1.4, tier = 4 },
	}
	for _, entry in treePlacements do
		buildStylizedTree(root, entry.pos, entry.scale, entry.tier)
	end

	local rockPlacements: { { pos: Vector3, size: Vector3, tier: number } } = {
		{ pos = Vector3.new(-22, 1.5, -6), size = Vector3.new(5, 3, 4), tier = 2 },
		{ pos = Vector3.new(24, 2, -2), size = Vector3.new(6, 4, 5), tier = 2 },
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
			{ Model = stalker, Spec = CombatTuning.Enemies.Stalker },
		}
end

return WorldBuilderService
