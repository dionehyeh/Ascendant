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
	SunRaysEnabled: boolean,
	ColorCorrectionEnabled: boolean,
	LightsEnabled: boolean,
	ParticleScale: number,
	MaxDetailTier: number,
}

export type RaceSpec = {
	Id: string,
	Name: string,
	Lore: string,
	BonusText: string,
	MaxHealthBonus: number,
	SpeedBonus: number,
	CooldownScale: number,
	AccentColor: Color3,
}

export type ClassSpec = {
	Id: string,
	Name: string,
	Rarity: "Common" | "Uncommon" | "Rare" | "Sovereign",
	Description: string,
	UnlockHint: string,
	PrimarySkillId: string,
	SecondarySkillId: string,
	UltimateSkillId: string?,
	AccentColor: Color3,
}

export type AbilitySpec = {
	Id: string,
	Slot: "Q" | "R" | "V",
	DisplayName: string,
	Purpose: string,
	Kind: "Wave" | "DashSlash" | "Bolt" | "Nova" | "Judgement",
	RangeStuds: number,
	WidthStuds: number,
	CooldownSeconds: number,
	WindupSeconds: number,
	TravelSpeed: number,
	BaseDamage: number,
	ManaCost: number,
	CounterMultiplier: number,
	Color: Color3,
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
	IsBoss: boolean,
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
	RewardAurels: number,
	DropItemId: string?,
	AttackMode: "Slam" | "Lunge" | "BossDual",
}

export type ItemSpec = {
	Id: string,
	Name: string,
	Kind: "Material" | "Weapon" | "Consumable",
	Description: string,
	DamageBonus: number,
	HealAmount: number?,
	ManaAmount: number?,
	SellPrice: number,
	BuyPrice: number?,
	BladeColor: Color3?,
	BladeMaterial: Enum.Material?,
}

export type RecipeSpec = {
	Id: string,
	Profession: "Smithing" | "Alchemy",
	ResultItemId: string,
	ResultCount: number,
	ProfessionXP: number,
	RequiredLevel: number,
	Ingredients: { { ItemId: string, Count: number } },
}

export type QuestSpec = {
	Id: string,
	Title: string,
	ObjectiveText: string,
	TargetType: "Discover" | "Craft" | "Defeat" | "UnlockClass",
	TargetId: string,
	RequiredCount: number,
	RewardXP: number,
	RewardAurels: number,
}

export type PlayerProfile = {
	SchemaVersion: number,
	RaceId: string,
	RaceChosen: boolean,
	ActiveClassId: string,
	UnlockedClasses: { [string]: boolean },
	Level: number,
	XP: number,
	Aurels: number,
	SmithingLevel: number,
	SmithingXP: number,
	AlchemyLevel: number,
	AlchemyXP: number,
	SkillMasteryRank: number,
	SkillMasteryXP: number,
	EquippedWeapon: string,
	Inventory: { [string]: number },
	Discoveries: { [string]: boolean },
	QuestProgress: { [string]: number },
	CompletedQuests: { [string]: boolean },
}

return {}
