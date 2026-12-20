--!strict

local WorldArtHelper = require(script.Parent.WorldArtHelper)

local WorldZones = {}

local function buildWaystone(
	parent: Instance,
	pos: Vector3,
	id: string,
	title: string,
	color: Color3
)
	WorldArtHelper.MakePart({
		Name = id .. "_Base",
		Size = Vector3.new(5.5, 1.2, 5.5),
		CFrame = CFrame.new(pos + Vector3.new(0, 0.6, 0)),
		Color = Color3.fromRGB(98, 104, 116),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = parent,
	})
	local spire = WorldArtHelper.MakePart({
		Name = id,
		Size = Vector3.new(2.2, 8.2, 2.2),
		CFrame = CFrame.new(pos + Vector3.new(0, 5.2, 0)) * CFrame.Angles(0, math.rad(45), 0),
		Color = color,
		Material = Enum.Material.Neon,
		DetailTier = 1,
		Parent = parent,
	})
	spire:SetAttribute("AnimatedSpin", true)
	WorldArtHelper.AddLight(spire, color, 24, 1.5)
	WorldArtHelper.AttachPrompt(spire, "Waystone", title, {
		InteractKind = "Waystone",
		LandmarkId = id,
	})
end

local function buildTerritoryBanner(
	parent: Instance,
	pos: Vector3,
	territoryId: string,
	title: string
)
	WorldArtHelper.MakePart({
		Name = territoryId .. "_Pedestal",
		Size = Vector3.new(7, 1.0, 7),
		CFrame = CFrame.new(pos + Vector3.new(0, 0.5, 0)),
		Color = Color3.fromRGB(88, 94, 106),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = parent,
	})
	local pole = WorldArtHelper.MakePart({
		Name = territoryId .. "_Flag",
		Size = Vector3.new(1.4, 11, 1.4),
		CFrame = CFrame.new(pos + Vector3.new(0, 6.5, 0)),
		Color = Color3.fromRGB(190, 196, 208),
		Material = Enum.Material.Neon,
		DetailTier = 1,
		Parent = parent,
	})
	WorldArtHelper.AttachPrompt(pole, "Claim Banner", title .. " (Guild Territory)", {
		InteractKind = "TerritoryBanner",
		TerritoryId = territoryId,
		TerritoryName = title,
	})
end

function WorldZones.BuildCanyonCliffs(root: Folder)
	local makePart = WorldArtHelper.MakePart

	local cliffWalls = {
		{
			pos = Vector3.new(0, 14, 142),
			size = Vector3.new(280, 32, 16),
			color = Color3.fromRGB(86, 94, 102),
		},
		{
			pos = Vector3.new(-86, 14, -142),
			size = Vector3.new(108, 32, 16),
			color = Color3.fromRGB(86, 94, 102),
		},
		{
			pos = Vector3.new(86, 14, -142),
			size = Vector3.new(108, 32, 16),
			color = Color3.fromRGB(86, 94, 102),
		},
		{
			pos = Vector3.new(-262, 14, -25),
			size = Vector3.new(16, 32, 148),
			color = Color3.fromRGB(64, 54, 58),
		},
		{
			pos = Vector3.new(262, 14, -25),
			size = Vector3.new(16, 32, 148),
			color = Color3.fromRGB(168, 190, 212),
		},
	}
	for i, cw in cliffWalls do
		makePart({
			Name = "ValleyCliff_" .. tostring(i),
			Size = cw.size,
			CFrame = CFrame.new(cw.pos),
			Color = cw.color,
			Material = Enum.Material.Slate,
			DetailTier = 2,
			Parent = root,
		})
	end

	makePart({
		Name = "ManaWaterfallCliff",
		Size = Vector3.new(14, 28, 22),
		CFrame = CFrame.new(-136, 12, 6),
		Color = Color3.fromRGB(82, 90, 98),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	local fall = makePart({
		Name = "ManaWaterfallStream",
		Size = Vector3.new(2.2, 26, 11),
		CFrame = CFrame.new(-128.5, 13, 6),
		Color = Color3.fromRGB(80, 222, 255),
		Material = Enum.Material.Neon,
		Transparency = 0.25,
		CanCollide = false,
		DetailTier = 1,
		Parent = root,
	})
	WorldArtHelper.AddLight(fall, Color3.fromRGB(80, 222, 255), 26, 1.4)
end

function WorldZones.BuildTownAndBridge(root: Folder)
	local makePart = WorldArtHelper.MakePart
	local attachPrompt = WorldArtHelper.AttachPrompt

	makePart({
		Name = "TownPlazaStone",
		Size = Vector3.new(44, 0.4, 42),
		CFrame = CFrame.new(0, 0.2, 34),
		Color = Color3.fromRGB(128, 132, 142),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	makePart({
		Name = "TownCobbleRoad",
		Size = Vector3.new(12, 0.35, 58),
		CFrame = CFrame.new(0, 0.22, 20),
		Color = Color3.fromRGB(136, 140, 150),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})

	for _, xSide in { -8, 8 } do
		WorldArtHelper.BuildLanternPost(
			root,
			Vector3.new(xSide, 0, 22),
			Color3.fromRGB(255, 205, 115),
			2
		)
		WorldArtHelper.BuildLanternPost(
			root,
			Vector3.new(xSide, 0, 44),
			Color3.fromRGB(255, 205, 115),
			2
		)
	end

	makePart({
		Name = "ManaStream",
		Size = Vector3.new(258, 0.3, 12),
		CFrame = CFrame.new(0, 0.08, 6),
		Color = Color3.fromRGB(64, 196, 232),
		Material = Enum.Material.Glass,
		Transparency = 0.25,
		CanCollide = false,
		DetailTier = 1,
		Parent = root,
	})
	makePart({
		Name = "BridgeDeck",
		Size = Vector3.new(14, 1.1, 16),
		CFrame = CFrame.new(0, 0.7, 6),
		Color = Color3.fromRGB(148, 144, 136),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	for _, xSide in { -6.5, 6.5 } do
		makePart({
			Name = "BridgeRail",
			Size = Vector3.new(1.0, 2.4, 16),
			CFrame = CFrame.new(xSide, 2.2, 6),
			Color = Color3.fromRGB(118, 122, 132),
			Material = Enum.Material.Slate,
			DetailTier = 2,
			Parent = root,
		})
	end

	WorldArtHelper.BuildTimberBuilding(
		root,
		Vector3.new(26, 0, 38),
		Vector3.new(22, 11, 16),
		Color3.fromRGB(178, 92, 54)
	)
	local guildSteward = makePart({
		Name = "GuildSteward_TEMP_GREYBOX",
		Size = Vector3.new(2.2, 4.4, 1.3),
		CFrame = CFrame.new(17, 2.7, 32),
		Color = Color3.fromRGB(118, 136, 205),
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(guildSteward, "Guild Hall", "Guild & Faction Steward [G]", {
		InteractKind = "OpenGuild",
	})

	WorldArtHelper.BuildTimberBuilding(
		root,
		Vector3.new(14, 0, 22),
		Vector3.new(8, 5.5, 6),
		Color3.fromRGB(196, 76, 76)
	)
	local merchant = makePart({
		Name = "MerchantLyra_TEMP_GREYBOX",
		Size = Vector3.new(2.2, 4.4, 1.3),
		CFrame = CFrame.new(14, 2.7, 17.5),
		Color = Color3.fromRGB(195, 105, 138),
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(merchant, "Trade", "Merchant Lyra [M]", {
		InteractKind = "NpcMerchant",
	})

	makePart({
		Name = "ForgePad",
		Size = Vector3.new(26, 0.8, 22),
		CFrame = CFrame.new(-24, 0.4, 26),
		Color = Color3.fromRGB(118, 104, 92),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	local anvil = makePart({
		Name = "ForgeAnvil",
		Size = Vector3.new(3.4, 2.4, 2.0),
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
	WorldArtHelper.AddLight(embers, Color3.fromRGB(255, 145, 70), 22, 1.5)

	local cauldron = makePart({
		Name = "AlchemyCauldron",
		Size = Vector3.new(3.0, 2.6, 3.0),
		CFrame = CFrame.new(-24, 2.1, 31) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(72, 218, 145),
		Material = Enum.Material.Neon,
		Shape = Enum.PartType.Cylinder,
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(cauldron, "Brew Elixirs", "Alchemy Cauldron [B]", {
		InteractKind = "AlchemyCauldron",
	})
	WorldArtHelper.AddLight(cauldron, Color3.fromRGB(80, 235, 160), 18, 1.4)

	local enchantAltar = makePart({
		Name = "EnchantAltar",
		Size = Vector3.new(3.0, 3.2, 3.0),
		CFrame = CFrame.new(-31, 2.0, 26),
		Color = Color3.fromRGB(185, 112, 255),
		Material = Enum.Material.Neon,
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(enchantAltar, "Enchant Weapon", "Runic Enchanting Altar [N]", {
		InteractKind = "EnchantAltar",
	})
	WorldArtHelper.AddLight(enchantAltar, Color3.fromRGB(185, 112, 255), 20, 1.4)

	makePart({
		Name = "HousingPlotBase",
		Size = Vector3.new(20, 0.8, 18),
		CFrame = CFrame.new(-24, 0.4, 58),
		Color = Color3.fromRGB(132, 116, 98),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	local hearth = makePart({
		Name = "HousingHearth",
		Size = Vector3.new(3.0, 1.6, 3.0),
		CFrame = CFrame.new(-24, 1.6, 58),
		Color = Color3.fromRGB(255, 162, 72),
		Material = Enum.Material.Neon,
		DetailTier = 1,
		Parent = root,
	})
	WorldArtHelper.AddLight(hearth, Color3.fromRGB(255, 175, 92), 22, 1.5)
	attachPrompt(hearth, "Manage Sanctuary", "Player Sanctuary Plot [H]", {
		InteractKind = "OpenHousing",
	})

	local npcTorso = makePart({
		Name = "MasterKaelen_TEMP_GREYBOX",
		Size = Vector3.new(2.2, 4.4, 1.3),
		CFrame = CFrame.new(-15, 3.0, 24) * CFrame.Angles(0, math.rad(-35), 0),
		Color = Color3.fromRGB(172, 112, 62),
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(npcTorso, "Talk", "Master Kaelen (Mentor)", {
		InteractKind = "NpcSmith",
	})

	buildWaystone(
		root,
		Vector3.new(0, 0, 50),
		"OutpostWaystone",
		"Outpost Waystone [T]",
		Color3.fromRGB(80, 220, 255)
	)
end

function WorldZones.BuildShrineAndSanctum(root: Folder)
	local makePart = WorldArtHelper.MakePart
	local attachPrompt = WorldArtHelper.AttachPrompt

	makePart({
		Name = "ShrinePlaza",
		Size = Vector3.new(58, 1.2, 58),
		CFrame = CFrame.new(0, 0.4, -28),
		Color = Color3.fromRGB(118, 124, 136),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	local runeRing = makePart({
		Name = "ShrineRuneRing",
		Size = Vector3.new(0.25, 16, 16),
		CFrame = CFrame.new(0, 1.05, -24) * CFrame.Angles(0, 0, math.rad(90)),
		Color = Color3.fromRGB(56, 212, 255),
		Material = Enum.Material.Neon,
		CanCollide = false,
		Shape = Enum.PartType.Cylinder,
		DetailTier = 1,
		Parent = root,
	})
	runeRing:SetAttribute("AnimatedSpin", true)

	for _, xOffset in { -14, 14 } do
		WorldArtHelper.BuildRuinPillar(root, Vector3.new(xOffset, 1, -46), 14, 1)
	end
	makePart({
		Name = "ShrineLintel",
		Size = Vector3.new(34, 3.2, 4.4),
		CFrame = CFrame.new(0, 18.2, -46),
		Color = Color3.fromRGB(108, 116, 128),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})

	local obelisk = makePart({
		Name = "ShrineObelisk",
		Size = Vector3.new(2.8, 10.5, 2.8),
		CFrame = CFrame.new(-18, 5.7, -62),
		Color = Color3.fromRGB(72, 190, 225),
		Material = Enum.Material.Neon,
		DetailTier = 1,
		Parent = root,
	})
	WorldArtHelper.AddLight(obelisk, Color3.fromRGB(72, 210, 255), 26, 1.6)
	attachPrompt(obelisk, "Inspect", "Ancient Shrine Obelisk", {
		InteractKind = "Landmark",
		LandmarkId = "ShrineObelisk",
	})

	buildTerritoryBanner(root, Vector3.new(22, 1, -40), "ShrineBastion", "Shrine Bastion")

	-- Sky-Ruins Floating Archipelago ascending above East Shrine
	local skySteps = {
		Vector3.new(34, 5, -48),
		Vector3.new(42, 11, -56),
		Vector3.new(48, 18, -66),
		Vector3.new(42, 25, -76),
		Vector3.new(32, 32, -84),
	}
	for i, pos in skySteps do
		makePart({
			Name = "SkyArchStep_" .. tostring(i),
			Size = Vector3.new(9, 1.2, 9),
			CFrame = CFrame.new(pos),
			Color = Color3.fromRGB(145, 162, 188),
			Material = Enum.Material.Slate,
			DetailTier = 1,
			Parent = root,
		})
	end
	makePart({
		Name = "SkySanctuaryIsland",
		Size = Vector3.new(22, 2, 22),
		CFrame = CFrame.new(22, 37, -92),
		Color = Color3.fromRGB(122, 134, 158),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	local skyAltar = makePart({
		Name = "SkyRelicAltar",
		Size = Vector3.new(3.2, 6.0, 3.2),
		CFrame = CFrame.new(22, 41, -92),
		Color = Color3.fromRGB(255, 220, 105),
		Material = Enum.Material.Neon,
		DetailTier = 1,
		Parent = root,
	})
	skyAltar:SetAttribute("AnimatedSpin", true)
	WorldArtHelper.AddLight(skyAltar, Color3.fromRGB(255, 220, 105), 28, 1.7)
	attachPrompt(skyAltar, "Claim Sky Relic", "Celestial Sky-Ruins Altar (+110 XP, +80A)", {
		InteractKind = "Landmark",
		LandmarkId = "SkyRelicAltar",
	})

	local enterPortal = makePart({
		Name = "SanctumEnterPortal",
		Size = Vector3.new(8.5, 13, 1.8),
		CFrame = CFrame.new(18, 7.0, -62),
		Color = Color3.fromRGB(180, 96, 255),
		Material = Enum.Material.Neon,
		Transparency = 0.25,
		CanCollide = false,
		DetailTier = 1,
		Parent = root,
	})
	WorldArtHelper.AddLight(enterPortal, Color3.fromRGB(190, 110, 255), 28, 1.6)
	attachPrompt(enterPortal, "Enter Dungeon", "Shattered Sanctum (Archon Boss)", {
		InteractKind = "SanctumPortal",
		Destination = Vector3.new(0, 86, -180),
		ArrivalMessage = "Entered Shattered Sanctum — Challenge the Archon of Ash!",
	})

	local spirePortal = makePart({
		Name = "AbyssalSpirePortal",
		Size = Vector3.new(7.5, 12, 1.8),
		CFrame = CFrame.new(-34, 6.5, -62),
		Color = Color3.fromRGB(255, 165, 68),
		Material = Enum.Material.Neon,
		Transparency = 0.25,
		CanCollide = false,
		DetailTier = 1,
		Parent = root,
	})
	WorldArtHelper.AddLight(spirePortal, Color3.fromRGB(255, 165, 68), 26, 1.5)
	attachPrompt(spirePortal, "Enter Spire", "Abyssal Spire (Endless Trial)", {
		InteractKind = "OpenSpire",
	})

	makePart({
		Name = "SanctumArenaFloor",
		Size = Vector3.new(94, 4, 94),
		CFrame = CFrame.new(0, 80, -210),
		Color = Color3.fromRGB(58, 62, 74),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	for i = 0, 5 do
		local ang = (i / 6) * math.pi * 2
		local px = math.cos(ang) * 40
		local pz = -210 + math.sin(ang) * 40
		WorldArtHelper.BuildRuinPillar(root, Vector3.new(px, 82, pz), 16, 2)
	end
	local exitPortal = makePart({
		Name = "SanctumExitPortal",
		Size = Vector3.new(6.5, 11, 1.8),
		CFrame = CFrame.new(0, 87, -170),
		Color = Color3.fromRGB(72, 220, 255),
		Material = Enum.Material.Neon,
		Transparency = 0.25,
		CanCollide = false,
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(exitPortal, "Return", "Return to Verdant Outpost", {
		InteractKind = "SanctumPortal",
		Destination = Vector3.new(0, 4, 34),
		ArrivalMessage = "Returned to Verdant Outpost.",
	})

	makePart({
		Name = "SpireArenaFloor",
		Size = Vector3.new(84, 4, 84),
		CFrame = CFrame.new(0, 140, -210),
		Color = Color3.fromRGB(48, 44, 62),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	local spireExit = makePart({
		Name = "SpireExitPortal",
		Size = Vector3.new(6, 10, 1.8),
		CFrame = CFrame.new(0, 147, -174),
		Color = Color3.fromRGB(255, 180, 75),
		Material = Enum.Material.Neon,
		Transparency = 0.25,
		CanCollide = false,
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(spireExit, "Exit Spire", "Return to Verdant Outpost", {
		InteractKind = "SanctumPortal",
		Destination = Vector3.new(0, 4, 34),
		ArrivalMessage = "Exited Abyssal Spire.",
	})
end

function WorldZones.BuildFrostEmberAndColosseum(root: Folder)
	local makePart = WorldArtHelper.MakePart
	local attachPrompt = WorldArtHelper.AttachPrompt

	makePart({
		Name = "FrostBridge",
		Size = Vector3.new(44, 1.5, 14),
		CFrame = CFrame.new(118, 0.5, -18),
		Color = Color3.fromRGB(145, 185, 212),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	makePart({
		Name = "FrostPlateau",
		Size = Vector3.new(130, 4, 140),
		CFrame = CFrame.new(195, -2, -25),
		Color = Color3.fromRGB(208, 228, 245),
		Material = Enum.Material.Snow,
		DetailTier = 1,
		Parent = root,
	})
	buildWaystone(
		root,
		Vector3.new(152, 0, -18),
		"FrostWaystone",
		"Frostfang Waystone [T]",
		Color3.fromRGB(130, 232, 255)
	)
	buildTerritoryBanner(root, Vector3.new(186, 0, 8), "FrostfangWatch", "Frostfang Watch")

	makePart({
		Name = "ChronoAltar",
		Size = Vector3.new(40, 1.2, 40),
		CFrame = CFrame.new(210, 0.5, -66),
		Color = Color3.fromRGB(88, 108, 138),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	for _, ox in { -14, 14 } do
		WorldArtHelper.BuildRuinPillar(root, Vector3.new(210 + ox, 1, -80), 12, 2)
	end

	makePart({
		Name = "EmberBridge",
		Size = Vector3.new(44, 1.5, 14),
		CFrame = CFrame.new(-118, 0.5, -18),
		Color = Color3.fromRGB(92, 82, 84),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	makePart({
		Name = "EmberPlateau",
		Size = Vector3.new(130, 4, 140),
		CFrame = CFrame.new(-195, -2, -25),
		Color = Color3.fromRGB(68, 56, 62),
		Material = Enum.Material.Basalt,
		DetailTier = 1,
		Parent = root,
	})
	makePart({
		Name = "CalderaLavaPool",
		Size = Vector3.new(46, 0.4, 24),
		CFrame = CFrame.new(-215, 0.1, -60),
		Color = Color3.fromRGB(255, 98, 36),
		Material = Enum.Material.Neon,
		CanCollide = false,
		DetailTier = 1,
		Parent = root,
	})
	local emberAltar = makePart({
		Name = "EmberAltar",
		Size = Vector3.new(3.2, 7.5, 3.2),
		CFrame = CFrame.new(-168, 4.2, -45),
		Color = Color3.fromRGB(255, 110, 48),
		Material = Enum.Material.Neon,
		DetailTier = 1,
		Parent = root,
	})
	WorldArtHelper.AddLight(emberAltar, Color3.fromRGB(255, 115, 52), 26, 1.5)
	attachPrompt(emberAltar, "Attune", "Emberpeak Shadow Altar", {
		InteractKind = "Landmark",
		LandmarkId = "EmberAltar",
	})
	buildWaystone(
		root,
		Vector3.new(-152, 0, -18),
		"EmberWaystone",
		"Emberpeak Waystone [T]",
		Color3.fromRGB(255, 128, 58)
	)

	makePart({
		Name = "ColosseumFloor",
		Size = Vector3.new(54, 1.2, 54),
		CFrame = CFrame.new(72, 0.4, 52),
		Color = Color3.fromRGB(116, 110, 124),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = root,
	})
	local pvpPost = makePart({
		Name = "ColosseumPvpPillar",
		Size = Vector3.new(2.6, 6.5, 2.6),
		CFrame = CFrame.new(50, 3.6, 52),
		Color = Color3.fromRGB(235, 72, 92),
		Material = Enum.Material.Neon,
		DetailTier = 1,
		Parent = root,
	})
	attachPrompt(pvpPost, "Toggle Duel PvP", "Aetherial Duel Ring (Opt-In)", {
		InteractKind = "TogglePvp",
	})
end

return WorldZones
