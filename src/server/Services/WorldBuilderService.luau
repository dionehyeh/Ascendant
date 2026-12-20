--!strict

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTuning = require(Shared.Config.CombatTuning)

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
	-- [TEMP_GREYBOX] Central stone plaza + twin archway ruin (Core tier = 1)
	makePart({
		Name = "ShrinePlaza",
		Size = Vector3.new(44, 1.2, 44),
		CFrame = CFrame.new(0, 0.4, -24),
		Color = Color3.fromRGB(122, 130, 142),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})

	local ring = makePart({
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
	ring.Name = "ShrineRuneRing"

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

local function buildWardenConstruct(root: Folder, position: Vector3): Model
	-- [TEMP_GREYBOX] Phase 2 telegraphed melee enemy construct
	local model = Instance.new("Model")
	model.Name = "WardenConstruct_TEMP_GREYBOX"
	model:SetAttribute("CombatTarget", true)
	model:SetAttribute("EnemyState", "Idle")
	model:SetAttribute("Exposed", false)
	model:SetAttribute("DetailTier", 1)
	model:SetAttribute("HomePosition", position + Vector3.new(0, 3.8, 0))

	local torso = makePart({
		Name = "HumanoidRootPart",
		Size = Vector3.new(3.6, 5.2, 2.4),
		CFrame = CFrame.new(position + Vector3.new(0, 3.8, 0)),
		Color = Color3.fromRGB(112, 54, 62),
		Anchored = false,
		DetailTier = 1,
		Parent = model,
	})

	local core = makePart({
		Name = "CoreCrystal",
		Size = Vector3.new(1.5, 2.0, 2.6),
		CFrame = CFrame.new(position + Vector3.new(0, 4.1, 0)),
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
		Size = Vector3.new(2.2, 2.2, 2.2),
		CFrame = CFrame.new(position + Vector3.new(0, 7.8, 0)),
		Color = Color3.fromRGB(154, 158, 168),
		Anchored = false,
		DetailTier = 1,
		Parent = model,
	})
	weldParts(torso, head)

	for _, side in { -2.6, 2.6 } do
		local arm = makePart({
			Name = if side < 0 then "LeftArm" else "RightArm",
			Size = Vector3.new(1.2, 4.4, 1.2),
			CFrame = CFrame.new(position + Vector3.new(side, 4.0, 0)),
			Color = Color3.fromRGB(130, 134, 144),
			Anchored = false,
			CanCollide = false,
			DetailTier = 1,
			Parent = model,
		})
		weldParts(torso, arm)
	end

	local humanoid = Instance.new("Humanoid")
	humanoid.MaxHealth = CombatTuning.Enemy.WardenMaxHealth
	humanoid.Health = CombatTuning.Enemy.WardenMaxHealth
	humanoid.WalkSpeed = 9
	humanoid.JumpPower = 0
	humanoid.DisplayName = "[TEMP_GREYBOX] Warden Construct"
	humanoid.Parent = model

	model.PrimaryPart = torso
	model.Parent = root
	return model
end

function WorldBuilderService.Build(): Model
	setupAtmosphere()

	local existing = Workspace:FindFirstChild("VerdantOutpost")
	if existing then
		local warden = existing:FindFirstChild("WardenConstruct_TEMP_GREYBOX")
		if warden and warden:IsA("Model") then
			return warden
		end
	end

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
	local warden = buildWardenConstruct(root, Vector3.new(0, 1.0, -14))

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

	return warden
end

return WorldBuilderService
