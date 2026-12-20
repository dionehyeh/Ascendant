--!strict

local WorldArtHelper = {}

function WorldArtHelper.MakePart(props: {
	Name: string,
	Size: Vector3,
	CFrame: CFrame,
	Color: Color3,
	Material: Enum.Material?,
	Anchored: boolean?,
	CanCollide: boolean?,
	Shape: Enum.PartType?,
	Transparency: number?,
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
	if props.Transparency then
		part.Transparency = props.Transparency
	end
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if props.DetailTier then
		part:SetAttribute("DetailTier", props.DetailTier)
	end
	part.Parent = props.Parent
	return part
end

function WorldArtHelper.AttachPrompt(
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

function WorldArtHelper.AddLight(
	parent: Instance,
	color: Color3,
	range: number,
	brightness: number?
)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = brightness or 1.6
	light:SetAttribute("GraphicsLight", true)
	light.Parent = parent
end

function WorldArtHelper.BuildLanternPost(
	parent: Instance,
	basePos: Vector3,
	glowColor: Color3,
	detailTier: number
)
	WorldArtHelper.MakePart({
		Name = "LanternPole",
		Size = Vector3.new(0.6, 8.5, 0.6),
		CFrame = CFrame.new(basePos + Vector3.new(0, 4.25, 0)),
		Color = Color3.fromRGB(54, 58, 68),
		Material = Enum.Material.Metal,
		DetailTier = detailTier,
		Parent = parent,
	})
	WorldArtHelper.MakePart({
		Name = "LanternArm",
		Size = Vector3.new(2.2, 0.4, 0.4),
		CFrame = CFrame.new(basePos + Vector3.new(0.9, 8.3, 0)),
		Color = Color3.fromRGB(54, 58, 68),
		Material = Enum.Material.Metal,
		DetailTier = detailTier,
		Parent = parent,
	})
	local lamp = WorldArtHelper.MakePart({
		Name = "LanternCrystal",
		Size = Vector3.new(1.1, 1.4, 1.1),
		CFrame = CFrame.new(basePos + Vector3.new(1.8, 7.4, 0)),
		Color = glowColor,
		Material = Enum.Material.Neon,
		DetailTier = detailTier,
		Parent = parent,
	})
	WorldArtHelper.AddLight(lamp, glowColor, 20, 1.4)
end

function WorldArtHelper.BuildTree(
	parent: Instance,
	pos: Vector3,
	scale: number,
	leafColor: Color3,
	detailTier: number
)
	-- Tapered two-segment trunk + 3 asymmetric foliage clusters (no single-ball lollipop)
	WorldArtHelper.MakePart({
		Name = "TreeBase",
		Size = Vector3.new(2.4 * scale, 4.5 * scale, 2.4 * scale),
		CFrame = CFrame.new(pos + Vector3.new(0, 2.25 * scale, 0)),
		Color = Color3.fromRGB(98, 64, 42),
		DetailTier = detailTier,
		Parent = parent,
	})
	WorldArtHelper.MakePart({
		Name = "TreeUpperTrunk",
		Size = Vector3.new(1.5 * scale, 6.5 * scale, 1.5 * scale),
		CFrame = CFrame.new(pos + Vector3.new(0, 7.0 * scale, 0))
			* CFrame.Angles(0.06, pos.X * 0.1, -0.05),
		Color = Color3.fromRGB(112, 74, 48),
		DetailTier = detailTier,
		Parent = parent,
	})

	local clusters = {
		{ offset = Vector3.new(0, 12.2, 0), size = Vector3.new(10.5, 7.2, 10.5) },
		{ offset = Vector3.new(-3.2, 10.4, 2.1), size = Vector3.new(7.4, 5.6, 7.4) },
		{ offset = Vector3.new(3.0, 10.8, -2.0), size = Vector3.new(7.2, 5.4, 7.2) },
	}
	for _, c in clusters do
		WorldArtHelper.MakePart({
			Name = "TreeCanopyCluster",
			Size = c.size * scale,
			CFrame = CFrame.new(pos + c.offset * scale),
			Color = leafColor,
			Shape = Enum.PartType.Ball,
			DetailTier = detailTier,
			Parent = parent,
		})
	end
end

function WorldArtHelper.BuildRuinPillar(
	parent: Instance,
	basePos: Vector3,
	height: number,
	detailTier: number
)
	WorldArtHelper.MakePart({
		Name = "PillarPlinth",
		Size = Vector3.new(4.6, 1.6, 4.6),
		CFrame = CFrame.new(basePos + Vector3.new(0, 0.8, 0)),
		Color = Color3.fromRGB(102, 108, 120),
		Material = Enum.Material.Slate,
		DetailTier = detailTier,
		Parent = parent,
	})
	WorldArtHelper.MakePart({
		Name = "PillarShaft",
		Size = Vector3.new(3.2, height, 3.2),
		CFrame = CFrame.new(basePos + Vector3.new(0, 1.6 + height * 0.5, 0)),
		Color = Color3.fromRGB(124, 130, 142),
		Material = Enum.Material.Slate,
		DetailTier = detailTier,
		Parent = parent,
	})
	WorldArtHelper.MakePart({
		Name = "PillarCapital",
		Size = Vector3.new(4.2, 1.4, 4.2),
		CFrame = CFrame.new(basePos + Vector3.new(0, 2.3 + height, 0)),
		Color = Color3.fromRGB(108, 114, 126),
		Material = Enum.Material.Slate,
		DetailTier = detailTier,
		Parent = parent,
	})
end

function WorldArtHelper.BuildTimberBuilding(
	parent: Instance,
	center: Vector3,
	size: Vector3,
	roofColor: Color3
)
	-- Stone foundation + plaster walls + corner timber beams + overhanging pitched roof + glowing windows
	WorldArtHelper.MakePart({
		Name = "BuildingPlinth",
		Size = Vector3.new(size.X + 3, 1.4, size.Z + 3),
		CFrame = CFrame.new(center + Vector3.new(0, 0.7, 0)),
		Color = Color3.fromRGB(110, 114, 124),
		Material = Enum.Material.Slate,
		DetailTier = 1,
		Parent = parent,
	})
	WorldArtHelper.MakePart({
		Name = "BuildingWalls",
		Size = size,
		CFrame = CFrame.new(center + Vector3.new(0, 1.4 + size.Y * 0.5, 0)),
		Color = Color3.fromRGB(228, 216, 194),
		DetailTier = 1,
		Parent = parent,
	})

	for _, sx in { -size.X * 0.5, size.X * 0.5 } do
		for _, sz in { -size.Z * 0.5, size.Z * 0.5 } do
			WorldArtHelper.MakePart({
				Name = "CornerBeam",
				Size = Vector3.new(1.1, size.Y + 0.4, 1.1),
				CFrame = CFrame.new(center + Vector3.new(sx, 1.4 + size.Y * 0.5, sz)),
				Color = Color3.fromRGB(96, 62, 38),
				DetailTier = 2,
				Parent = parent,
			})
		end
	end

	-- Twin sloped gable roof plates
	local roofY = center.Y + 1.4 + size.Y + 1.8
	for _, side in { -1, 1 } do
		WorldArtHelper.MakePart({
			Name = "GableRoof",
			Size = Vector3.new((size.X * 0.58) + 2.2, 0.9, size.Z + 3.4),
			CFrame = CFrame.new(center.X + side * (size.X * 0.25), roofY, center.Z)
				* CFrame.Angles(0, 0, math.rad(-side * 24)),
			Color = roofColor,
			DetailTier = 1,
			Parent = parent,
		})
	end

	-- Warm recessed front windows
	for _, wx in { -size.X * 0.28, size.X * 0.28 } do
		local win = WorldArtHelper.MakePart({
			Name = "HallWindow",
			Size = Vector3.new(2.8, 3.2, 0.3),
			CFrame = CFrame.new(center + Vector3.new(wx, 1.4 + size.Y * 0.55, -size.Z * 0.5 - 0.1)),
			Color = Color3.fromRGB(255, 206, 118),
			Material = Enum.Material.Neon,
			DetailTier = 2,
			Parent = parent,
		})
		WorldArtHelper.AddLight(win, Color3.fromRGB(255, 195, 105), 16, 1.0)
	end
end

return WorldArtHelper
