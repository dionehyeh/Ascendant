--!strict
--[[
	CombatTypes
	Shared data contracts for input intents, character resource pools,
	movement defense states, and combat feedback.
]]

export type InputAction =
	"Sprint"
	| "Dodge"
	| "Block"
	| "LightAttack"
	| "CastPrimary"
	| "LockOn"
	| "Interact"
	| "ToggleView"

export type MovementActionKind = "SprintStart" | "SprintEnd" | "Dodge" | "BlockStart" | "BlockEnd"

export type ResourceSnapshot = {
	health: number,
	maxHealth: number,
	stamina: number,
	maxStamina: number,
	mana: number,
	maxMana: number,
}

export type CombatState = "Idle" | "Sprinting" | "Dodging" | "Blocking" | "Attacking" | "Staggered" | "Dead"

export type CombatIntentKind = "LightAttack" | "CastPrimary" | "CastSkill"

export type CombatIntentPayload = {
	action: CombatIntentKind,
	skillId: string?,
	aimDirection: Vector3?,
}

export type CombatFeedbackKind =
	"MeleeSwing"
	| "BoltCast"
	| "SkillWave"
	| "HealPulse"
	| "Hit"
	| "BurnTick"
	| "Blocked"
	| "Parried"
	| "Dodged"
	| "TotemTelegraph"
	| "TotemPulse"

export type CombatFeedbackPayload = {
	kind: CombatFeedbackKind,
	attackerUserId: number?,
	targetUserId: number?,
	skillId: string?,
	origin: Vector3?,
	direction: Vector3?,
	position: Vector3?,
	comboStep: number?,
	damage: number?,
	radius: number?,
	duration: number?,
	color: Color3?,
}

return {}
