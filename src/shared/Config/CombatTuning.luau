--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type LightStepSpec = GameTypes.LightStepSpec
type EnemyArchetypeSpec = GameTypes.EnemyArchetypeSpec

local LIGHT_COMBO: { LightStepSpec } = {
	{
		Step = 1,
		Damage = 14,
		RangeStuds = 8.5,
		WidthStuds = 6.5,
		CooldownSeconds = 0.26,
		StepImpulse = 16,
		CounterMultiplier = 1.0,
	},
	{
		Step = 2,
		Damage = 17,
		RangeStuds = 9.0,
		WidthStuds = 7.0,
		CooldownSeconds = 0.26,
		StepImpulse = 18,
		CounterMultiplier = 1.0,
	},
	{
		Step = 3,
		Damage = 26,
		RangeStuds = 11.0,
		WidthStuds = 8.0,
		CooldownSeconds = 0.42,
		StepImpulse = 28,
		CounterMultiplier = 1.5,
	},
}

local ENEMIES: { [string]: EnemyArchetypeSpec } = {
	Stalker = {
		Id = "Stalker",
		DisplayName = "Ruin Stalker",
		IsBoss = false,
		MaxHealth = 115,
		WalkSpeed = 14,
		AggroRange = 28,
		AttackRange = 14,
		SlamRadius = 7.5,
		SlamDamage = 14,
		WindupSeconds = 0.55,
		ExposedSeconds = 1.2,
		RecoverySeconds = 0.9,
		RewardXP = 40,
		RewardAurels = 18,
		DropItemId = "IronOre",
		AttackMode = "Lunge",
	},
	Warden = {
		Id = "Warden",
		DisplayName = "Warden Construct",
		IsBoss = false,
		MaxHealth = 190,
		WalkSpeed = 9,
		AggroRange = 24,
		AttackRange = 9,
		SlamRadius = 11.5,
		SlamDamage = 22,
		WindupSeconds = 0.75,
		ExposedSeconds = 1.4,
		RecoverySeconds = 1.15,
		RewardXP = 65,
		RewardAurels = 30,
		DropItemId = "AstralShard",
		AttackMode = "Slam",
	},
	Archon = {
		Id = "Archon",
		DisplayName = "Archon of Ash (Sanctum Boss)",
		IsBoss = true,
		MaxHealth = 420,
		WalkSpeed = 11,
		AggroRange = 36,
		AttackRange = 15,
		SlamRadius = 14.5,
		SlamDamage = 28,
		WindupSeconds = 0.85,
		ExposedSeconds = 1.75,
		RecoverySeconds = 1.1,
		RewardXP = 160,
		RewardAurels = 85,
		DropItemId = "ArchonCore",
		AttackMode = "BossDual",
	},
}

local function xpForNextLevel(level: number): number
	return 100 + (level - 1) * 60
end

return {
	Movement = {
		BaseWalkSpeed = 18,
		DashSpeed = 62,
		DashDuration = 0.2,
		DashCooldown = 0.95,
		DodgeIframeSeconds = 0.3,
	},
	Mana = {
		MaxMana = 100,
		RegenPerSecond = 8,
	},
	Camera = {
		ShoulderOffset = Vector3.new(2.2, 2.1, 0),
		DefaultDistance = 11.5,
		MinDistance = 6,
		MaxDistance = 20,
		PitchMinDeg = -55,
		PitchMaxDeg = 70,
		MouseSensitivity = 0.28,
		TouchSensitivity = 0.35,
		PositionDamping = 18,
		LockDistance = 56,
	},
	Combat = {
		ComboResetSeconds = 0.95,
		LightCombo = LIGHT_COMBO,
	},
	Enemies = ENEMIES,
	Progression = {
		XpForNextLevel = xpForNextLevel,
		ProfessionXpPerLevel = 80,
		SkillMasteryXpPerRank = 60,
		GatherCooldownSeconds = 10,
	},
	Security = {
		MinRequestInterval = 0.14,
		CooldownGraceSeconds = 0.08,
		MaxInteractDistance = 20,
	},
}
