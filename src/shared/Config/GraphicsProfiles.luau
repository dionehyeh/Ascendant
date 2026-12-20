--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type GraphicsProfileName = GameTypes.GraphicsProfileName
type GraphicsProfileSpec = GameTypes.GraphicsProfileSpec

local ORDER: { GraphicsProfileName } = { "Potato", "Balanced", "High", "Ultra" }

local PROFILES: { [GraphicsProfileName]: GraphicsProfileSpec } = {
	Potato = {
		Name = "Potato",
		GlobalShadows = false,
		ShadowSoftness = 0,
		EnvironmentDiffuseScale = 0.35,
		EnvironmentSpecularScale = 0.1,
		AtmosphereDensity = 0.14,
		AtmosphereHaze = 0.4,
		BloomEnabled = false,
		BloomIntensity = 0,
		SunRaysEnabled = false,
		ColorCorrectionEnabled = false,
		LightsEnabled = false,
		ParticleScale = 0.25,
		MaxDetailTier = 1,
	},
	Balanced = {
		Name = "Balanced",
		GlobalShadows = true,
		ShadowSoftness = 0.12,
		EnvironmentDiffuseScale = 0.58,
		EnvironmentSpecularScale = 0.32,
		AtmosphereDensity = 0.24,
		AtmosphereHaze = 1.0,
		BloomEnabled = false,
		BloomIntensity = 0,
		SunRaysEnabled = false,
		ColorCorrectionEnabled = true,
		LightsEnabled = true,
		ParticleScale = 0.6,
		MaxDetailTier = 2,
	},
	High = {
		Name = "High",
		GlobalShadows = true,
		ShadowSoftness = 0.28,
		EnvironmentDiffuseScale = 0.72,
		EnvironmentSpecularScale = 0.52,
		AtmosphereDensity = 0.3,
		AtmosphereHaze = 1.4,
		BloomEnabled = true,
		BloomIntensity = 0.32,
		SunRaysEnabled = true,
		ColorCorrectionEnabled = true,
		LightsEnabled = true,
		ParticleScale = 1.0,
		MaxDetailTier = 3,
	},
	Ultra = {
		Name = "Ultra",
		GlobalShadows = true,
		ShadowSoftness = 0.42,
		EnvironmentDiffuseScale = 0.88,
		EnvironmentSpecularScale = 0.72,
		AtmosphereDensity = 0.34,
		AtmosphereHaze = 1.8,
		BloomEnabled = true,
		BloomIntensity = 0.5,
		SunRaysEnabled = true,
		ColorCorrectionEnabled = true,
		LightsEnabled = true,
		ParticleScale = 1.35,
		MaxDetailTier = 4,
	},
}

return {
	Order = ORDER,
	Profiles = PROFILES,
	Default = "Balanced" :: GraphicsProfileName,
}
