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

export type CombatIntentKind = "LightAttack" | "CastPrimary"

export type CombatIntentPayload = {
	action: CombatIntentKind,
	aimDirection: Vector3?,
}

export type CombatFeedbackKind =
	"MeleeSwing"
	| "BoltCast"
	| "Hit"
	| "Blocked"
	| "Parried"
	| "Dodged"
	| "TotemTelegraph"
	| "TotemPulse"

export type CombatFeedbackPayload = {
	kind: CombatFeedbackKind,
	attackerUserId: number?,
	targetUserId: number?,
	origin: Vector3?,
	direction: Vector3?,
	position: Vector3?,
	comboStep: number?,
	damage: number?,
	radius: number?,
	duration: number?,
}

return {}
