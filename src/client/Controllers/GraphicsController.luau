--!strict

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GraphicsProfiles = require(Shared.Config.GraphicsProfiles)
local GameTypes = require(Shared.Types.GameTypes)

type GraphicsProfileName = GameTypes.GraphicsProfileName

local GraphicsController = {}

local currentProfile: GraphicsProfileName = GraphicsProfiles.Default
local listeners: { (GraphicsProfileName) -> () } = {}

local function applyDetailTier(maxTier: number, lightsEnabled: boolean)
	local outpost = Workspace:FindFirstChild("VerdantOutpost")
	if not outpost then
		return
	end

	for _, desc in outpost:GetDescendants() do
		if desc:IsA("BasePart") then
			local tier = desc:GetAttribute("DetailTier")
			if typeof(tier) == "number" then
				if desc:GetAttribute("OrigTransparency") == nil then
					desc:SetAttribute("OrigTransparency", desc.Transparency)
					desc:SetAttribute("OrigCanCollide", desc.CanCollide)
				end

				local visible = tier <= maxTier
				local origTrans = desc:GetAttribute("OrigTransparency") :: number
				local origCollide = desc:GetAttribute("OrigCanCollide") :: boolean
				desc.Transparency = if visible then origTrans else 1
				desc.CanCollide = if visible then origCollide else false
			end
		elseif desc:IsA("PointLight") and desc:GetAttribute("GraphicsLight") == true then
			desc.Enabled = lightsEnabled
		end
	end
end

function GraphicsController.Apply(profileName: GraphicsProfileName)
	local spec = GraphicsProfiles.Profiles[profileName]
	if not spec then
		return
	end

	currentProfile = profileName
	Lighting.GlobalShadows = spec.GlobalShadows
	Lighting.ShadowSoftness = spec.ShadowSoftness
	Lighting.EnvironmentDiffuseScale = spec.EnvironmentDiffuseScale
	Lighting.EnvironmentSpecularScale = spec.EnvironmentSpecularScale

	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmosphere then
		atmosphere.Density = spec.AtmosphereDensity
		atmosphere.Haze = spec.AtmosphereHaze
	end

	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if bloom then
		bloom.Enabled = spec.BloomEnabled
		bloom.Intensity = spec.BloomIntensity
	end

	local rays = Lighting:FindFirstChildOfClass("SunRaysEffect")
	if rays then
		rays.Enabled = spec.SunRaysEnabled
	end

	local cc = Lighting:FindFirstChildOfClass("ColorCorrectionEffect")
	if cc then
		cc.Enabled = spec.ColorCorrectionEnabled
	end

	applyDetailTier(spec.MaxDetailTier, spec.LightsEnabled)

	for _, callback in listeners do
		callback(profileName)
	end
end

function GraphicsController.Cycle(): GraphicsProfileName
	local order = GraphicsProfiles.Order
	local idx = table.find(order, currentProfile) or 1
	local nextIdx = (idx % #order) + 1
	local nextProfile = order[nextIdx]
	GraphicsController.Apply(nextProfile)
	return nextProfile
end

function GraphicsController.GetCurrent(): GraphicsProfileName
	return currentProfile
end

function GraphicsController.GetParticleScale(): number
	return GraphicsProfiles.Profiles[currentProfile].ParticleScale
end

function GraphicsController.OnChanged(callback: (GraphicsProfileName) -> ())
	table.insert(listeners, callback)
end

function GraphicsController.Init()
	GraphicsController.Apply(currentProfile)
end

return GraphicsController
