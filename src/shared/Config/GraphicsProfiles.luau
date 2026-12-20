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
		AtmosphereDensity = 0.15,
		AtmosphereHaze = 0.5,
		BloomEnabled = false,
		BloomIntensity = 0,
		ParticleScale = 0.25,
		MaxDetailTier = 1,
	},
	Balanced = {
		Name = "Balanced",
		GlobalShadows = true,
		ShadowSoftness = 0.1,
		EnvironmentDiffuseScale = 0.55,
		EnvironmentSpecularScale = 0.3,
		AtmosphereDensity = 0.24,
		AtmosphereHaze = 1.0,
		BloomEnabled = false,
		BloomIntensity = 0,
		ParticleScale = 0.55,
		MaxDetailTier = 2,
	},
	High = {
		Name = "High",
		GlobalShadows = true,
		ShadowSoftness = 0.25,
		EnvironmentDiffuseScale = 0.7,
		EnvironmentSpecularScale = 0.5,
		AtmosphereDensity = 0.3,
		AtmosphereHaze = 1.4,
		BloomEnabled = true,
		BloomIntensity = 0.35,
		ParticleScale = 1.0,
		MaxDetailTier = 3,
	},
	Ultra = {
		Name = "Ultra",
		GlobalShadows = true,
		ShadowSoftness = 0.4,
		EnvironmentDiffuseScale = 0.85,
		EnvironmentSpecularScale = 0.7,
		AtmosphereDensity = 0.34,
		AtmosphereHaze = 1.8,
		BloomEnabled = true,
		BloomIntensity = 0.55,
		ParticleScale = 1.3,
		MaxDetailTier = 4,
	},
}

return {
	Order = ORDER,
	Profiles = PROFILES,
	Default = "Balanced" :: GraphicsProfileName,
}
