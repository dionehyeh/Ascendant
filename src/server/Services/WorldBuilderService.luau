--!strict
--[[
	WorldBuilderService
	Constructs the Phase 1 greybox micro-region: Aethelgard Outpost (safe plaza,
	archway gate, lanterns, watchtower) and Whispering Glade (trees, boulders, ruin crystals).
]]

local Workspace = game:GetService("Workspace")

local WorldBuilderService = {
	Name = "WorldBuilderService",
	Dependencies = {},
}

local function makePart(
	parent: Instance,
	name: string,
	size: Vector3,
	cframe: CFrame,
	color: Color3,
	material: Enum.Material,
	canCollide: boolean?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanCollide = if canCollide ~= nil then canCollide else true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function buildLantern(parent: Instance, pos: Vector3)
	local model = Instance.new("Model")
	model.Name = "OutpostLantern"

	makePart(
		model,
		"Post",
		Vector3.new(0.6, 8, 0.6),
		CFrame.new(pos + Vector3.new(0, 4, 0)),
		Color3.fromRGB(64, 54, 46),
		Enum.Material.Wood
	)
	makePart(
		model,
		"Arm",
		Vector3.new(0.4, 0.4, 1.8),
		CFrame.new(pos + Vector3.new(0, 7.8, 0.7)),
		Color3.fromRGB(52, 56, 66),
		Enum.Material.Metal
	)
	local orb = makePart(
		model,
		"Flame",
		Vector3.new(0.9, 1.1, 0.9),
		CFrame.new(pos + Vector3.new(0, 7.0, 1.3)),
		Color3.fromRGB(255, 204, 112),
		Enum.Material.Neon,
		false
	)

	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 198, 108)
	light.Range = 22
	light.Brightness = 1.6
	light.Parent = orb

	model.Parent = parent
end

local function buildTree(parent: Instance, pos: Vector3, scale: number)
	local model = Instance.new("Model")
	model.Name = "HighlandTree"

	makePart(
		model,
		"Trunk",
		Vector3.new(1.6 * scale, 9 * scale, 1.6 * scale),
		CFrame.new(pos + Vector3.new(0, 4.5 * scale, 0)),
		Color3.fromRGB(92, 66, 48),
		Enum.Material.Wood
	)
	makePart(
		model,
		"CanopyLow",
		Vector3.new(8 * scale, 4.5 * scale, 8 * scale),
		CFrame.new(pos + Vector3.new(0, 9.5 * scale, 0)) * CFrame.Angles(0, math.rad(20), 0),
		Color3.fromRGB(52, 114, 72),
		Enum.Material.Grass
	)
	makePart(
		model,
		"CanopyTop",
		Vector3.new(5.5 * scale, 4 * scale, 5.5 * scale),
		CFrame.new(pos + Vector3.new(0, 13 * scale, 0)) * CFrame.Angles(0, math.rad(45), 0),
		Color3.fromRGB(68, 136, 86),
		Enum.Material.Grass
	)

	model.Parent = parent
end

local function buildGateArch(parent: Instance, pos: Vector3)
	local model = Instance.new("Model")
	model.Name = "OutpostGate"

	makePart(
		model,
		"PillarLeft",
		Vector3.new(3.5, 14, 3.5),
		CFrame.new(pos + Vector3.new(-8, 7, 0)),
		Color3.fromRGB(108, 112, 124),
		Enum.Material.Slate
	)
	makePart(
		model,
		"PillarRight",
		Vector3.new(3.5, 14, 3.5),
		CFrame.new(pos + Vector3.new(8, 7, 0)),
		Color3.fromRGB(108, 112, 124),
		Enum.Material.Slate
	)
	makePart(
		model,
		"Lintel",
		Vector3.new(20, 3, 4),
		CFrame.new(pos + Vector3.new(0, 14.5, 0)),
		Color3.fromRGB(92, 96, 108),
		Enum.Material.Slate
	)
	makePart(
		model,
		"RuneLeft",
		Vector3.new(0.6, 8, 3.7),
		CFrame.new(pos + Vector3.new(-8, 7, 0)),
		Color3.fromRGB(84, 212, 245),
		Enum.Material.Neon,
		false
	)
	makePart(
		model,
		"RuneRight",
		Vector3.new(0.6, 8, 3.7),
		CFrame.new(pos + Vector3.new(8, 7, 0)),
		Color3.fromRGB(84, 212, 245),
		Enum.Material.Neon,
		false
	)

	local signPart = makePart(
		model,
		"SignBoard",
		Vector3.new(10, 2, 0.5),
		CFrame.new(pos + Vector3.new(0, 12.5, 2.2)),
		Color3.fromRGB(64, 48, 36),
		Enum.Material.Wood,
		false
	)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.Parent = signPart

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.Text = "NORTH: WHISPERING GLADE"
	label.TextColor3 = Color3.fromRGB(244, 224, 158)
	label.TextScaled = true
	label.Parent = gui

	model.Parent = parent
end

local function buildWatchtower(parent: Instance, pos: Vector3)
	local model = Instance.new("Model")
	model.Name = "OutpostWatchtower"

	makePart(
		model,
		"Base",
		Vector3.new(10, 14, 10),
		CFrame.new(pos + Vector3.new(0, 7, 0)),
		Color3.fromRGB(112, 116, 126),
		Enum.Material.Cobblestone
	)
	makePart(
		model,
		"Deck",
		Vector3.new(12, 1, 12),
		CFrame.new(pos + Vector3.new(0, 14.5, 0)),
		Color3.fromRGB(108, 78, 52),
		Enum.Material.WoodPlanks
	)
	makePart(
		model,
		"Roof",
		Vector3.new(13, 2.5, 13),
		CFrame.new(pos + Vector3.new(0, 21, 0)) * CFrame.Angles(0, math.rad(45), 0),
		Color3.fromRGB(58, 86, 124),
		Enum.Material.Slate
	)

	for _, offset in ipairs({
		Vector3.new(-5, 17.5, -5),
		Vector3.new(5, 17.5, -5),
		Vector3.new(-5, 17.5, 5),
		Vector3.new(5, 17.5, 5),
	}) do
		makePart(
			model,
			"Support",
			Vector3.new(1, 5.5, 1),
			CFrame.new(pos + offset),
			Color3.fromRGB(82, 58, 40),
			Enum.Material.Wood
		)
	end

	model.Parent = parent
end

local BUILTIN_WORKSPACE_CHILDREN: { [string]: boolean } = {
	Camera = true,
	Terrain = true,
	Baseplate = true,
	SpawnLocation = true,
	WorldRegions = true,
	TrainingGround = true,
	OutpostNPCs = true,
	GladeCreatures = true,
	ClientVFXPool = true,
}

local function hasCustomMapInWorkspace(): boolean
	if Workspace.Terrain:CountCells() > 0 then
		return true
	end
	for _, child in ipairs(Workspace:GetChildren()) do
		if not BUILTIN_WORKSPACE_CHILDREN[child.Name] then
			return true
		end
	end
	return false
end

function WorldBuilderService:Init()
	if hasCustomMapInWorkspace() then
		print("[WorldBuilderService] Custom map detected in Workspace; skipping greybox plaza.")
		return
	end

	local regionsFolder = Workspace:FindFirstChild("WorldRegions")
	if not regionsFolder then
		local created = Instance.new("Folder")
		created.Name = "WorldRegions"
		created.Parent = Workspace
		regionsFolder = created
	end

	local region = Instance.new("Folder")
	region.Name = "AethelgardOutpost"
	region.Parent = regionsFolder

	-- Safe Outpost Stone Plaza + Road leading North (-Z) to Whispering Glade
	makePart(
		region,
		"OutpostPlaza",
		Vector3.new(56, 0.2, 46),
		CFrame.new(0, 0.1, -2),
		Color3.fromRGB(134, 136, 144),
		Enum.Material.Cobblestone
	)
	makePart(
		region,
		"NorthRoad",
		Vector3.new(12, 0.16, 48),
		CFrame.new(0, 0.08, -46),
		Color3.fromRGB(122, 118, 112),
		Enum.Material.Slate
	)

	buildWatchtower(region, Vector3.new(-22, 0, 8))
	buildGateArch(region, Vector3.new(0, 0, -40))

	for _, pos in ipairs({
		Vector3.new(-14, 0, 10),
		Vector3.new(14, 0, 10),
		Vector3.new(-14, 0, -10),
		Vector3.new(14, 0, -10),
		Vector3.new(-9, 0, -34),
		Vector3.new(9, 0, -34),
	}) do
		buildLantern(region, pos)
	end

	-- Glade trees & boulders framing Whispering Glade
	for _, treeSpec in ipairs({
		{ pos = Vector3.new(-30, 0, -52), scale = 1.2 },
		{ pos = Vector3.new(30, 0, -54), scale = 1.1 },
		{ pos = Vector3.new(-34, 0, -76), scale = 1.35 },
		{ pos = Vector3.new(34, 0, -78), scale = 1.25 },
		{ pos = Vector3.new(-22, 0, -98), scale = 1.3 },
		{ pos = Vector3.new(22, 0, -100), scale = 1.4 },
		{ pos = Vector3.new(0, 0, -108), scale = 1.5 },
	}) do
		buildTree(region, treeSpec.pos, treeSpec.scale)
	end

	for idx, boulderPos in ipairs({
		Vector3.new(-20, 1.5, -62),
		Vector3.new(22, 1.8, -68),
		Vector3.new(-16, 1.4, -88),
		Vector3.new(18, 2.0, -90),
	}) do
		makePart(
			region,
			`GladeBoulder_{idx}`,
			Vector3.new(5.5, 3.6, 4.8),
			CFrame.new(boulderPos) * CFrame.Angles(0, math.rad(idx * 35), 0),
			Color3.fromRGB(96, 102, 112),
			Enum.Material.Rock
		)
	end

	-- Ancient rune monolith in the Glade
	makePart(
		region,
		"GladeRuinCrystal",
		Vector3.new(2.2, 6.5, 2.2),
		CFrame.new(0, 3.25, -98) * CFrame.Angles(0, math.rad(45), 0),
		Color3.fromRGB(116, 210, 255),
		Enum.Material.Neon
	)
end

return WorldBuilderService
