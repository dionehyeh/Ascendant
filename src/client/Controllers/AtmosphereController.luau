--!strict

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ProfileClientState = require(script.Parent.ProfileClientState)

local AtmosphereController = {}

local ZONE_MOODS: { [string]: { ClockTime: number, AtmoColor: Color3, Decay: Color3, Tint: Color3 } } =
	{
		["Verdant Outpost"] = {
			ClockTime = 14.5,
			AtmoColor = Color3.fromRGB(168, 206, 232),
			Decay = Color3.fromRGB(122, 152, 190),
			Tint = Color3.fromRGB(255, 250, 242),
		},
		["Ruined Shrine Plaza"] = {
			ClockTime = 15.8,
			AtmoColor = Color3.fromRGB(148, 188, 224),
			Decay = Color3.fromRGB(108, 138, 180),
			Tint = Color3.fromRGB(246, 248, 255),
		},
		["Frostfang Ridge"] = {
			ClockTime = 11.5,
			AtmoColor = Color3.fromRGB(185, 224, 255),
			Decay = Color3.fromRGB(130, 178, 225),
			Tint = Color3.fromRGB(230, 245, 255),
		},
		["Emberpeak Caldera"] = {
			ClockTime = 17.6,
			AtmoColor = Color3.fromRGB(238, 148, 102),
			Decay = Color3.fromRGB(165, 86, 62),
			Tint = Color3.fromRGB(255, 226, 208),
		},
		["Shattered Sanctum (Boss)"] = {
			ClockTime = 20.5,
			AtmoColor = Color3.fromRGB(138, 105, 195),
			Decay = Color3.fromRGB(76, 52, 128),
			Tint = Color3.fromRGB(235, 218, 255),
		},
		["Abyssal Spire Arena"] = {
			ClockTime = 21.2,
			AtmoColor = Color3.fromRGB(190, 120, 88),
			Decay = Color3.fromRGB(85, 48, 92),
			Tint = Color3.fromRGB(255, 222, 232),
		},
	}

function AtmosphereController.Init()
	RunService.RenderStepped:Connect(function(dt: number)
		local char = Players.LocalPlayer.Character
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local pos = if root and root:IsA("BasePart") then root.Position else nil
		local zone = ProfileClientState.GetZoneName(pos)
		local mood = ZONE_MOODS[zone] or ZONE_MOODS["Verdant Outpost"]
		local alpha = math.min(1, dt * 2.2)

		Lighting.ClockTime = Lighting.ClockTime + (mood.ClockTime - Lighting.ClockTime) * alpha
		local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
		if atmo then
			atmo.Color = atmo.Color:Lerp(mood.AtmoColor, alpha)
			atmo.Decay = atmo.Decay:Lerp(mood.Decay, alpha)
		end
		local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
		if cc then
			cc.TintColor = cc.TintColor:Lerp(mood.Tint, alpha)
		end
	end)
end

return AtmosphereController
