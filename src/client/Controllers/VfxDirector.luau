--!strict

local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local GraphicsController = require(script.Parent.GraphicsController)

local VfxDirector = {}

function VfxDirector.SpawnAfterimages(
	character: Model,
	color: Color3,
	count: number,
	interval: number
)
	if GraphicsController.GetCurrent() == "Potato" then
		return
	end

	task.spawn(function()
		for i = 1, count do
			if not character.Parent then
				return
			end
			for _, part in character:GetChildren() do
				if
					part:IsA("BasePart")
					and part.Name ~= "HumanoidRootPart"
					and part.Transparency < 0.9
				then
					local ghost = Instance.new("Part")
					ghost.Name = "AfterimageGhost"
					ghost.Size = part.Size
					ghost.CFrame = part.CFrame
					ghost.Anchored = true
					ghost.CanCollide = false
					ghost.Material = Enum.Material.Neon
					ghost.Color = color
					ghost.Transparency = 0.58
					ghost.Parent = Workspace

					TweenService:Create(
						ghost,
						TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ Transparency = 1 }
					):Play()
					task.delay(0.26, function()
						ghost:Destroy()
					end)
				end
			end
			if i < count then
				task.wait(interval)
			end
		end
	end)
end

function VfxDirector.SpawnShockwaveRing(
	pos: Vector3,
	color: Color3,
	endDiameter: number,
	duration: number
)
	local ring = Instance.new("Part")
	ring.Name = "AnimeShockwaveRing"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.24, 3, 3)
	ring.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
	ring.Anchored = true
	ring.CanCollide = false
	ring.Material = Enum.Material.Neon
	ring.Color = color
	ring.Transparency = 0.15
	ring.Parent = Workspace

	TweenService:Create(
		ring,
		TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = Vector3.new(0.18, endDiameter, endDiameter), Transparency = 1 }
	):Play()

	task.delay(duration + 0.05, function()
		ring:Destroy()
	end)
end

function VfxDirector.SpawnLayeredSlash(
	origin: Vector3,
	dir: Vector3,
	width: number,
	range: number,
	rollDeg: number,
	color: Color3
)
	local baseCf = CFrame.lookAt(origin + dir * (range * 0.45), origin + dir * 20)
		* CFrame.Angles(0, 0, math.rad(rollDeg))

	-- Outer elemental ribbon + inner bright core
	local outer = Instance.new("Part")
	outer.Name = "AnimeSlashOuter"
	outer.Size = Vector3.new(width * 1.15, 0.55, range * 0.65)
	outer.CFrame = baseCf
	outer.Anchored = true
	outer.CanCollide = false
	outer.Material = Enum.Material.Neon
	outer.Color = color
	outer.Transparency = 0.22
	outer.Parent = Workspace

	local inner = Instance.new("Part")
	inner.Name = "AnimeSlashCore"
	inner.Size = Vector3.new(width * 0.85, 0.25, range * 0.35)
	inner.CFrame = baseCf * CFrame.new(0, 0, -0.4)
	inner.Anchored = true
	inner.CanCollide = false
	inner.Material = Enum.Material.Neon
	inner.Color = Color3.new(1, 1, 1)
	inner.Transparency = 0.08
	inner.Parent = Workspace

	TweenService:Create(
		outer,
		TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = outer.Size + Vector3.new(2.2, 0, 1.5), Transparency = 1 }
	):Play()
	TweenService:Create(
		inner,
		TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = inner.Size + Vector3.new(1.5, 0, 1.0), Transparency = 1 }
	):Play()

	task.delay(0.2, function()
		outer:Destroy()
		inner:Destroy()
	end)
end

return VfxDirector
