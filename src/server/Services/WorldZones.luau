--!strict

local WorldZones = {}

function WorldZones.MakePart(props: {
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

function WorldZones.AttachPrompt(
	parent: Instance,
	actionText: string,
	objectText: string,
	attrs: { [string]: any }
)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = actionText
	prompt.ObjectText = objectText
	prompt.HoldDuration = 0.2
	prompt.MaxActivationDistance = 12
	for k, v in attrs do
		prompt:SetAttribute(k, v)
	end
	prompt.Parent = parent
end

local function addLanternLight(parent: Instance, color: Color3, range: number)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = 1.6
	light:SetAttribute("GraphicsLight", true)
	light.Parent = parent
end

function WorldZones.BuildTownAndBridge(root: Folder)
	local makePart = WorldZones.MakePart
	local attachPrompt = WorldZones.AttachPrompt

	-- Cobblestone walkway linking Spawn -> Bridge -> Shrine
	makePart({
		Name = "TownCobbleRoad",
		Size = Vector3.new(12, 0.35, 62),
		CFrame = CFrame.new(0, 0.2, 26),
		Color = Color3.fromRGB(132, 136, 146),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})

	-- Shimmering Mana Stream cutting across Z = 6
	makePart({
		Name = "ManaStream",
		Size = Vector3.new(276, 0.3, 10),
		CFrame = CFrame.new(0, 0.08, 6),
		Color = Color3.fromRGB(64, 196, 232),
		Material = Enum.Material.Glass,
		CanCollide = false,
		DetailTier = 1,
		Parent = root,
	}).Transparency =
		0.25

	-- Stone Bridge over Mana Stream
	makePart({
		Name = "BridgeDeck",
		Size = Vector3.new(14, 1.0, 14),
		CFrame = CFrame.new(0, 0.65, 6),
		Color = Color3.fromRGB(148, 144, 136),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	for _, xSide in { -6.5, 6.5 } do
		makePart({
			Name = "BridgeRail",
			Size = Vector3.new(1.0, 2.2, 14),
			CFrame = CFrame.new(xSide, 2.0, 6),
			Color = Color3.fromRGB(118, 122, 132),
			Material = Enum.Material.Slate,
			DetailTier = 2,
			Parent = root,
		})
	end

	-- Outpost Timber Hall (East of Spawn)
	makePart({
		Name = "OutpostHallBase",
		Size = Vector3.new(24, 1.0, 18),
		CFrame = CFrame.new(26, 0.5, 36),
		Color = Color3.fromRGB(122, 114, 104),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	makePart({
		Name = "OutpostHallWalls",
		Size = Vector3.new(20, 10, 14),
		CFrame = CFrame.new(26, 6.0, 36),
		Color = Color3.fromRGB(224, 212, 190),
		DetailTier = 1,
		Parent = root,
	})
	makePart({
		Name = "OutpostHallRoof",
		Size = Vector3.new(24, 4.5, 18),
		CFrame = CFrame.new(26, 13.0, 36),
		Color = Color3.fromRGB(186, 112, 64),
		DetailTier = 1,
		Parent = root,
	})

	-- Merchant Stall (Lyra)
	makePart({
		Name = "MerchantAwning",
		Size = Vector3.new(10, 0.6, 7),
		CFrame = CFrame.new(14, 6.5, 25),
		Color = Color3.fromRGB(205, 92, 82),
		DetailTier = 2,
		Parent = root,
	})
	local merchant = makePart({
		Name = "MerchantLyra_TEMP_GREYBOX",
		Size = Vector3.new(2.2, 4.4, 1.3),
		CFrame = CFrame.new(14, 2.7, 25),
		Color = Color3.fromRGB(195, 105, 138),
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(merchant, "Trade", "Merchant Lyra (Shop)", {
		InteractKind = "NpcMerchant",
	})

	-- Forge & Alchemy Courtyard (West of Spawn)
	makePart({
		Name = "ForgePad",
		Size = Vector3.new(22, 0.8, 18),
		CFrame = CFrame.new(-22, 0.4, 24),
		Color = Color3.fromRGB(118, 104, 92),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	local anvil = makePart({
		Name = "ForgeAnvil",
		Size = Vector3.new(3.2, 2.4, 2.0),
		CFrame = CFrame.new(-20, 2.0, 22),
		Color = Color3.fromRGB(64, 70, 80),
		Material = Enum.Material.Metal,
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(anvil, "Open Forge", "Blacksmith Anvil [C]", {
		InteractKind = "ForgeAnvil",
	})
	local embers = makePart({
		Name = "ForgeEmbers",
		Size = Vector3.new(2.8, 1.4, 2.8),
		CFrame = CFrame.new(-25, 1.5, 22),
		Color = Color3.fromRGB(255, 128, 48),
		Material = Enum.Material.Neon,
		DetailTier = 1,
		Parent = root,
	})
	addLanternLight(embers, Color3.fromRGB(255, 145, 70), 22)

	-- Alchemy Cauldron
	local cauldron = makePart({
		Name = "AlchemyCauldron",
		Size = Vector3.new(3.0, 2.6, 3.0),
		CFrame = CFrame.new(-24, 2.1, 30),
		Color = Color3.fromRGB(72, 218, 145),
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Cylinder,
		DetailTier = 1,
		Parent = root,
	})
	cauldron.Orientation = Vector3.new(0, 0, 90)
	attachPrompt(cauldron, "Brew Elixirs", "Alchemy Cauldron [B]", {
		InteractKind = "AlchemyCauldron",
	})
	addLanternLight(cauldron, Color3.fromRGB(80, 235, 160), 18)

	local npcTorso = makePart({
		Name = "MasterKaelen_TEMP_GREYBOX",
		Size = Vector3.new(2.2, 4.4, 1.3),
		CFrame = CFrame.new(-15, 3.0, 25) * CFrame.Angles(0, math.rad(-35), 0),
		Color = Color3.fromRGB(172, 112, 62),
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(npcTorso, "Talk", "Master Kaelen (Smith)", {
		InteractKind = "NpcSmith",
	})
end

function WorldZones.BuildShrineAndSanctum(root: Folder)
	local makePart = WorldZones.MakePart
	local attachPrompt = WorldZones.AttachPrompt

	-- Shrine Plaza
	makePart({
		Name = "ShrinePlaza",
		Size = Vector3.new(52, 1.2, 52),
		CFrame = CFrame.new(0, 0.4, -26),
		Color = Color3.fromRGB(122, 130, 142),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	makePart({
		Name = "ShrineRuneRing",
		Size = Vector3.new(0.25, 14, 14),
		CFrame = CFrame.new(0, 1.05, -24) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(56, 212, 255),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Shape = Enum.PartType.Cylinder,
		DetailTier = 1,
		Parent = root,
	})

	for _, xOffset in { -11, 11 } do
		makePart({
			Name = "ShrinePillar",
			Size = Vector3.new(3.5, 16, 3.5),
			CFrame = CFrame.new(xOffset, 8.8, -42),
			Color = Color3.fromRGB(115, 122, 134),
			Material = Enum.Material.Slate,
			DetailTier = 1,
			Parent = root,
		})
	end
	makePart({
		Name = "ShrineLintel",
		Size = Vector3.new(28, 3.2, 4.2),
		CFrame = CFrame.new(0, 18.2, -42),
		Color = Color3.fromRGB(108, 116, 128),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})

	local obelisk = makePart({
		Name = "ShrineObelisk",
		Size = Vector3.new(2.8, 9.5, 2.8),
		CFrame = CFrame.new(-16, 5.2, -56),
		Color = Color3.fromRGB(72, 190, 225),
		Material = Enum.Material.Neon,
		DetailTier = 1,
		Parent = root,
	})
	addLanternLight(obelisk, Color3.fromRGB(72, 210, 255), 24)
	attachPrompt(obelisk, "Inspect", "Ancient Shrine Obelisk", {
		InteractKind = "Landmark",
		LandmarkId = "ShrineObelisk",
	})

	-- Sanctum Portal Gate (North-East behind Shrine)
	local enterPortal = makePart({
		Name = "SanctumEnterPortal",
		Size = Vector3.new(8, 12, 1.8),
		CFrame = CFrame.new(16, 6.5, -56),
		Color = Color3.fromRGB(180, 96, 255),
		Material = Enum.Material.Neon,
		CanCollide = false,
		DetailTier = 1,
		Parent = root,
	})
	enterPortal.Transparency = 0.25
	addLanternLight(enterPortal, Color3.fromRGB(190, 110, 255), 28)
	attachPrompt(enterPortal, "Enter Dungeon", "Shattered Sanctum (Boss)", {
		InteractKind = "SanctumPortal",
		Destination = Vector3.new(0, 86, -180),
		ArrivalMessage = "Entered Shattered Sanctum — Challenge the Archon of Ash!",
	})

	-- Elevated Shattered Sanctum Boss Arena (Y = 80, Z = -210)
	makePart({
		Name = "SanctumArenaFloor",
		Size = Vector3.new(90, 4, 90),
		CFrame = CFrame.new(0, 80, -210),
		Color = Color3.fromRGB(62, 66, 78),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	for i = 0, 5 do
		local ang = (i / 6) * math.pi * 2
		local px = math.cos(ang) * 38
		local pz = -210 + math.sin(ang) * 38
		local pillar = makePart({
			Name = "SanctumRuinPillar",
			Size = Vector3.new(4, 18, 4),
			CFrame = CFrame.new(px, 91, pz),
			Color = Color3.fromRGB(84, 88, 102),
			Material = Enum.Material.Slate,
			DetailTier = 2,
			Parent = root,
		})
		if i % 2 == 0 then
			addLanternLight(pillar, Color3.fromRGB(255, 110, 72), 26)
		end
	end

	local exitPortal = makePart({
		Name = "SanctumExitPortal",
		Size = Vector3.new(6, 10, 1.8),
		CFrame = CFrame.new(0, 87, -172),
		Color = Color3.fromRGB(72, 220, 255),
		Material = Enum.Material.Neon,
		CanCollide = false,
		DetailTier = 1,
		Parent = root,
	})
	exitPortal.Transparency = 0.25
	attachPrompt(exitPortal, "Return", "Return to Verdant Outpost", {
		InteractKind = "SanctumPortal",
		Destination = Vector3.new(0, 4, 24),
		ArrivalMessage = "Returned to Verdant Outpost.",
	})
end

return WorldZones
