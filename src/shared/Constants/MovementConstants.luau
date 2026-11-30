--!strict
--[[
	MovementConstants
	Tunable movement, stamina, dodge, and block/parry parameters for Phase 1.
]]

local MovementConstants = {}

MovementConstants.TAGS = table.freeze({
	LOCKABLE_TARGET = "LockableTarget",
})

MovementConstants.ATTRIBUTES = table.freeze({
	COMBAT_STATE = "CombatState",
	IS_SPRINTING = "IsSprinting",
	IS_DODGING = "IsDodging",
	IS_BLOCKING = "IsBlocking",
})

MovementConstants.BASE_RESOURCES = table.freeze({
	MAX_HEALTH = 100,
	MAX_STAMINA = 100,
	MAX_MANA = 100,
	STAMINA_REGEN_PER_SEC = 18,
	STAMINA_REGEN_DELAY = 0.85,
	MANA_REGEN_PER_SEC = 8,
	MANA_REGEN_DELAY = 1.0,
})

MovementConstants.SPEEDS = table.freeze({
	WALK = 16,
	SPRINT = 26,
	BLOCK = 9,
})

MovementConstants.SPRINT = table.freeze({
	STAMINA_COST_PER_SEC = 14,
	MIN_STAMINA_TO_START = 10,
})

MovementConstants.DODGE = table.freeze({
	STAMINA_COST = 22,
	DURATION_SECONDS = 0.28,
	IFRAME_SECONDS = 0.24,
	COOLDOWN_SECONDS = 0.75,
	IMPULSE_SPEED = 56,
})

MovementConstants.BLOCK = table.freeze({
	PARRY_WINDOW_SECONDS = 0.22,
	BLOCK_DAMAGE_MULTIPLIER = 0.25,
	MIN_STAMINA_TO_START = 5,
})

MovementConstants.CAMERA = table.freeze({
	DEFAULT_OFFSET = Vector3.new(1.8, 1.4, 0),
	DEFAULT_FOV = 70,
	SPRINT_FOV = 78,
	LOCK_ON_MAX_DISTANCE = 55,
})

return table.freeze(MovementConstants)
