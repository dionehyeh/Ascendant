--!strict
--[[
	CombatConstants
	Tunable Phase 1 combat parameters: 3-hit melee combo, starter Arcane Bolt,
	training dummy tags, and sparring pulse totem timings.
]]

local CombatConstants = {}

CombatConstants.TAGS = table.freeze({
	COMBAT_TARGET = "CombatTarget",
})

CombatConstants.MELEE = table.freeze({
	COMBO_DAMAGE = table.freeze({ 14, 18, 28 }),
	SWING_COOLDOWN_SECONDS = 0.34,
	COMBO_RESET_SECONDS = 1.15,
	STAMINA_COST = 6,
	RANGE = 8.5,
	MIN_DOT = 0.25,
	HIT_RADIUS = 3.5,
})

CombatConstants.ARCANE_BOLT = table.freeze({
	DAMAGE = 26,
	MANA_COST = 18,
	COOLDOWN_SECONDS = 1.4,
	SPEED = 85,
	RANGE = 60,
	HIT_RADIUS = 3.2,
})

CombatConstants.TRAINING_DUMMY = table.freeze({
	MAX_HEALTH = 150,
	REGEN_DELAY_SECONDS = 4.0,
	REGEN_PER_SEC = 45,
	RESPAWN_DELAY_SECONDS = 2.5,
})

CombatConstants.SPARRING_TOTEM = table.freeze({
	INTERVAL_SECONDS = 5.5,
	TELEGRAPH_SECONDS = 1.25,
	PULSE_RADIUS = 16,
	PULSE_DAMAGE = 20,
})

return table.freeze(CombatConstants)
