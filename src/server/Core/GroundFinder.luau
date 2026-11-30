--!strict
--[[
	GroundFinder
	Resolves the active map's SpawnLocation frame and raycasts downward to place
	NPCs, Training Dolls, and AI creatures flush on any map or Terrain surface.
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local GroundFinder = {}

local DEFAULT_IGNORE_NAMES: { [string]: boolean } = {
	TrainingGround = true,
	OutpostNPCs = true,
	GladeCreatures = true,
	ClientVFXPool = true,
}

function GroundFinder.GetSpawnOrigin(): (Vector3, Vector3, Vector3)
	local spawnLoc = Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	if spawnLoc then
		local cf = spawnLoc.CFrame
		local flatLook = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
		local forward = if flatLook.Magnitude > 0.05 then flatLook.Unit else Vector3.new(0, 0, -1)
		local right = Vector3.new(-forward.Z, 0, forward.X)
		local topY = spawnLoc.Position.Y + (spawnLoc.Size.Y * 0.5)
		return Vector3.new(spawnLoc.Position.X, topY, spawnLoc.Position.Z), forward, right
	end

	return Vector3.new(0, 0, 0), Vector3.new(0, 0, -1), Vector3.new(1, 0, 0)
end

function GroundFinder.BuildRelativeOffset(forwardDist: number, rightDist: number): Vector3
	local origin, forward, right = GroundFinder.GetSpawnOrigin()
	return origin + forward * forwardDist + right * rightDist
end

function GroundFinder.SnapToGround(xzPos: Vector3, extraExclude: { Instance }?): Vector3
	local exclude: { Instance } = {}
	for _, child in ipairs(Workspace:GetChildren()) do
		if DEFAULT_IGNORE_NAMES[child.Name] then
			table.insert(exclude, child)
		end
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character then
			table.insert(exclude, player.Character)
		end
	end
	if extraExclude then
		for _, inst in ipairs(extraExclude) do
			table.insert(exclude, inst)
		end
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = exclude
	params.IgnoreWater = true

	-- First probe from slightly above reference height to avoid hitting high roofs/canopies.
	local lowOrigin = Vector3.new(xzPos.X, xzPos.Y + 14, xzPos.Z)
	local hit = Workspace:Raycast(lowOrigin, Vector3.new(0, -160, 0), params)
	if hit then
		return hit.Position
	end

	-- Fallback probe from high altitude for steep cliffs or hills above spawn.
	local highOrigin = Vector3.new(xzPos.X, xzPos.Y + 120, xzPos.Z)
	local highHit = Workspace:Raycast(highOrigin, Vector3.new(0, -320, 0), params)
	if highHit then
		return highHit.Position
	end

	return xzPos
end

return GroundFinder
