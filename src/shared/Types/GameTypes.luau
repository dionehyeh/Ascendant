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
	EvolvedName: string,
	Lore: string,
	BonusText: string,
	EvolvedBonusText: string,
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
	Kind: "Wave" | "DashSlash" | "Bolt" | "Nova" | "Judgement" | "ShieldBurst" | "BlinkStrike",
	RangeStuds: number,
	WidthStuds: number,
	CooldownSeconds: number,
	WindupSeconds: number,
	TravelSpeed: number,
	BaseDamage: number,
	ManaCost: number,
	CounterMultiplier: number,
	StatusEffect: ("Burn" | "Frostbite" | "Ward")?,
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
	AttackMode: "Slam" | "Lunge" | "BossDual" | "FrostPulse",
}

export type ItemSpec = {
	Id: string,
	Name: string,
	Kind: "Material" | "Weapon" | "Armor" | "Consumable",
	Rarity: "Common" | "Uncommon" | "Rare" | "Sovereign",
	Description: string,
	DamageBonus: number,
	HealthBonus: number?,
	HealAmount: number?,
	ManaAmount: number?,
	FurySeconds: number?,
	SellPrice: number,
	BuyPrice: number?,
	BladeColor: Color3?,
	BladeMaterial: Enum.Material?,
}

export type EnchantSpec = {
	Id: string,
	Name: string,
	Description: string,
	IngredientId: string,
	IngredientCount: number,
	AurelsCost: number,
	GlowColor: Color3,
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
	TargetType: "Discover" | "Craft" | "Defeat",
	TargetId: string,
	RequiredCount: number,
	RewardXP: number,
	RewardAurels: number,
}

export type TitleSpec = {
	Id: string,
	Name: string,
	RequirementText: string,
	Color: Color3,
}

export type TalentSpec = {
	Id: string,
	Name: string,
	Description: string,
	MaxRank: number,
	Color: Color3,
}

export type PlayerProfile = {
	SchemaVersion: number,
	RaceId: string,
	RaceChosen: boolean,
	RaceEvolved: boolean,
	ActiveClassId: string,
	UnlockedClasses: { [string]: boolean },
	FactionId: string?,
	GuildId: string?,
	EquippedTitle: string,
	UnlockedTitles: { [string]: boolean },
	Talents: { [string]: number },
	MasterworkBonus: number,
	HousingTier: number,
	HighestSpireFloor: number,
	CompanionActive: boolean,
	ParryCount: number,
	Level: number,
	XP: number,
	Aurels: number,
	SmithingLevel: number,
	SmithingXP: number,
	AlchemyLevel: number,
	AlchemyXP: number,
	EnchantingLevel: number,
	EnchantingXP: number,
	SkillMasteryRank: number,
	SkillMasteryXP: number,
	EquippedWeapon: string,
	EquippedArmor: string?,
	WeaponEnchant: string?,
	Inventory: { [string]: number },
	Discoveries: { [string]: boolean },
	QuestProgress: { [string]: number },
	CompletedQuests: { [string]: boolean },
}

return {}
