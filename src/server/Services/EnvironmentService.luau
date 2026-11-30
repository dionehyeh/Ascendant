--!strict
--[[
	EnvironmentService
	Configures anime-fantasy Lighting / Atmosphere defaults (only when not already
	provided by a custom map) and initializes ReplicatedStorage.Assets folders for model swapping.
]]

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EnvironmentService = {
	Name = "EnvironmentService",
	Dependencies = {},
}

local function ensureFolder(parent: Instance, name: string): Folder
	local existing = parent:FindFirstChild(name)
	if existing and existing:IsA("Folder") then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

function EnvironmentService:Init()
	local assets = ensureFolder(ReplicatedStorage, "Assets")
	ensureFolder(assets, "Weapons")
	ensureFolder(assets, "Enemies")
	ensureFolder(assets, "NPCs")
	ensureFolder(assets, "Dummies")

	-- Skip overriding if a custom map already configured an Atmosphere.
	if Lighting:FindFirstChildOfClass("Atmosphere") then
		return
	end

	Lighting.ClockTime = 16.4
	Lighting.Brightness = 2.2
	Lighting.Ambient = Color3.fromRGB(68, 74, 96)
	Lighting.OutdoorAmbient = Color3.fromRGB(110, 118, 140)
	Lighting.GlobalShadows = true

	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Density = 0.26
	atmosphere.Offset = 0.1
	atmosphere.Color = Color3.fromRGB(184, 208, 240)
	atmosphere.Decay = Color3.fromRGB(118, 146, 198)
	atmosphere.Glare = 0.25
	atmosphere.Haze = 1.4
	atmosphere.Parent = Lighting

	if not Lighting:FindFirstChildOfClass("BloomEffect") then
		local bloom = Instance.new("BloomEffect")
		bloom.Intensity = 0.45
		bloom.Size = 18
		bloom.Threshold = 1.05
		bloom.Parent = Lighting
	end

	if not Lighting:FindFirstChildOfClass("ColorCorrectionEffect") then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Contrast = 0.08
		cc.Saturation = 0.14
		cc.TintColor = Color3.fromRGB(255, 248, 242)
		cc.Parent = Lighting
	end

	if not Lighting:FindFirstChildOfClass("SunRaysEffect") then
		local sunRays = Instance.new("SunRaysEffect")
		sunRays.Intensity = 0.08
		sunRays.Spread = 0.65
		sunRays.Parent = Lighting
	end
end

return EnvironmentService
