--!strict
--[[
	CombatTypes
	Shared data contracts for input intents, character resource pools,
	movement defense states, and combat feedback.
]]

export type InputAction = "Sprint" | "Dodge" | "Block" | "LightAttack" | "CastPrimary" | "LockOn" | "Interact"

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

return {}
