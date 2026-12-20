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
		CooldownSeconds = 0.28,
		StepImpulse = 16,
		CounterMultiplier = 1.0,
	},
	{
		Step = 2,
		Damage = 16,
		RangeStuds = 9.0,
		WidthStuds = 7.0,
		CooldownSeconds = 0.28,
		StepImpulse = 18,
		CounterMultiplier = 1.0,
	},
	{
		Step = 3,
		Damage = 24,
		RangeStuds = 10.5,
		WidthStuds = 7.5,
		CooldownSeconds = 0.44,
		StepImpulse = 26,
		CounterMultiplier = 1.5,
	},
}

local ENEMIES: { [string]: EnemyArchetypeSpec } = {
	Warden = {
		Id = "Warden",
		DisplayName = "[TEMP_GREYBOX] Warden Construct",
		MaxHealth = 180,
		WalkSpeed = 9,
		AggroRange = 24,
		AttackRange = 9,
		SlamRadius = 11.5,
		SlamDamage = 22,
		WindupSeconds = 0.75,
		ExposedSeconds = 1.4,
		RecoverySeconds = 1.15,
		RewardXP = 55,
		DropItemId = "AstralShard",
		AttackMode = "Slam",
	},
	Stalker = {
		Id = "Stalker",
		DisplayName = "[TEMP_GREYBOX] Ruin Stalker",
		MaxHealth = 110,
		WalkSpeed = 14,
		AggroRange = 28,
		AttackRange = 14,
		SlamRadius = 7.5,
		SlamDamage = 15,
		WindupSeconds = 0.55,
		ExposedSeconds = 1.15,
		RecoverySeconds = 0.9,
		RewardXP = 35,
		DropItemId = "IronOre",
		AttackMode = "Lunge",
	},
}

local function xpForNextLevel(level: number): number
	return 100 + (level - 1) * 60
end

return {
	Movement = {
		BaseWalkSpeed = 18,
		DashSpeed = 60,
		DashDuration = 0.2,
		DashCooldown = 1.0,
		DodgeIframeSeconds = 0.28,
	},
	Camera = {
		ShoulderOffset = Vector3.new(2.2, 2.1, 0),
		DefaultDistance = 11,
		MinDistance = 6,
		MaxDistance = 18,
		PitchMinDeg = -55,
		PitchMaxDeg = 70,
		MouseSensitivity = 0.28,
		TouchSensitivity = 0.35,
		PositionDamping = 18,
		LockDistance = 52,
	},
	Combat = {
		ComboResetSeconds = 0.9,
		LightCombo = LIGHT_COMBO,
	},
	Enemies = ENEMIES,
	Progression = {
		XpForNextLevel = xpForNextLevel,
		SmithingXpPerLevel = 80,
		AstralMasteryXpPerRank = 60,
		GatherCooldownSeconds = 12,
	},
	Security = {
		MinRequestInterval = 0.16,
		CooldownGraceSeconds = 0.08,
		MaxInteractDistance = 18,
	},
}
