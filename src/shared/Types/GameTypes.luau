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
	MaxDetailTier: number,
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
	CounterMultiplier: number,
	Limitation: string,
}

export type LightStepSpec = {
	Step: number,
	Damage: number,
	RangeStuds: number,
	WidthStuds: number,
	CooldownSeconds: number,
	StepImpulse: number,
	CounterMultiplier: number,
}

export type EnemyState = "Idle" | "Windup" | "Strike" | "Exposed" | "Recovery"

export type EnemyArchetypeSpec = {
	Id: string,
	DisplayName: string,
	MaxHealth: number,
	WalkSpeed: number,
	AggroRange: number,
	AttackRange: number,
	SlamRadius: number,
	SlamDamage: number,
	WindupSeconds: number,
	ExposedSeconds: number,
	RecoverySeconds: number,
	RewardXP: number,
	DropItemId: string?,
	AttackMode: "Slam" | "Lunge",
}

export type ItemSpec = {
	Id: string,
	Name: string,
	Kind: "Material" | "Weapon",
	Description: string,
	DamageBonus: number,
	BladeColor: Color3?,
	BladeMaterial: Enum.Material?,
}

export type RecipeSpec = {
	Id: string,
	ResultItemId: string,
	SmithingXP: number,
	RequiredLevel: number,
	Ingredients: { { ItemId: string, Count: number } },
}

export type QuestSpec = {
	Id: string,
	Title: string,
	ObjectiveText: string,
	TargetType: "Discover" | "Craft" | "Defeat",
	TargetId: string,
	RequiredCount: number,
	RewardXP: number,
}

export type PlayerProfile = {
	SchemaVersion: number,
	Level: number,
	XP: number,
	SmithingLevel: number,
	SmithingXP: number,
	AstralMasteryRank: number,
	AstralMasteryXP: number,
	EquippedWeapon: string,
	Inventory: { [string]: number },
	Discoveries: { [string]: boolean },
	QuestProgress: { [string]: number },
	CompletedQuests: { [string]: boolean },
}

return {}
