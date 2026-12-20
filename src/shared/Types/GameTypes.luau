--!strict

export type GraphicsProfileName = "Potato" | "Balanced" | "High" | "Ultra"

export type GraphicsProfileSpec = {
	Name: GraphicsProfileName,
	GlobalShadows: boolean,
	ShadowSoftness: number,
	EnvironmentDiffuseScale: number,
	EnvironmentSpecularScale: number,
	AtmosphereDensity: number,
	AtmosphereHaze: number,
	BloomEnabled: boolean,
	BloomIntensity: number,
	ParticleScale: number,
	MaxDetailTier: number, -- 1 = Potato (Core only), 2 = Balanced, 3 = High, 4 = Ultra
}

export type AbilitySpec = {
	Id: string,
	DisplayName: string,
	Purpose: string,
	RangeStuds: number,
	WidthStuds: number,
	CooldownSeconds: number,
	WindupSeconds: number,
	TravelSpeed: number,
	BaseDamage: number,
	Limitation: string,
}

return {}
