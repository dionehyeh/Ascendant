--!strict
--[[
	RPGTypes
	Shared contracts for items, equipment, quests, and NPC dialogue interactions.
]]

export type ItemCategory = "Weapon" | "Armor" | "Consumable" | "Material"
export type EquipSlotName = "weapon" | "armor"

export type ItemStatBonuses = {
	meleeDamage: number?,
	magicDamage: number?,
	maxHealth: number?,
	maxMana: number?,
	damageReduction: number?,
}

export type ItemDefinition = {
	id: string,
	displayName: string,
	category: ItemCategory,
	equipSlot: EquipSlotName?,
	maxStack: number,
	description: string,
	bonuses: ItemStatBonuses?,
	healAmount: number?,
	valueCrowns: number,
}

export type QuestObjectiveKind = "HitTarget" | "KillCreature" | "TalkNPC"

export type QuestObjective = {
	id: string,
	kind: QuestObjectiveKind,
	targetTagOrId: string,
	requiredCount: number,
	description: string,
}

export type QuestReward = {
	xp: number,
	crowns: number,
	items: { { itemId: string, quantity: number } }?,
}

export type QuestDefinition = {
	id: string,
	title: string,
	giverNpcId: string,
	description: string,
	objectives: { QuestObjective },
	rewards: QuestReward,
}

export type DialogueLine = {
	speaker: string,
	text: string,
}

export type DialoguePayload = {
	npcId: string,
	npcName: string,
	npcRole: string,
	lines: { DialogueLine },
	questId: string?,
	questStatus: "Available" | "InProgress" | "ReadyToTurnIn" | "Completed" | nil,
}

return {}
