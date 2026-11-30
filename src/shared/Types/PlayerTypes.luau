--!strict
--[[
	PlayerTypes
	Shared data contracts for player profiles, progression dimensions, and rankings.
	Note: Actual persistence and progression math are deferred to Phase 2+.
]]

export type RankTier = "F" | "E" | "D" | "C" | "B" | "A" | "S" | "SS" | "SSS" | "EX"

export type OrganizationId =
	"AdventurerGuild"
	| "MerchantGuild"
	| "BlacksmithAssociation"
	| "AlchemistAssociation"
	| "MageAcademy"
	| "ExplorerSociety"
	| "MercenaryOrder"

export type AttributeSet = {
	vitality: number,
	endurance: number,
	strength: number,
	agility: number,
	intelligence: number,
	spirit: number,
}

export type ProgressionSnapshot = {
	level: number,
	experience: number,
	unspentAttributePoints: number,
	attributes: AttributeSet,
	combatMasteries: { [string]: number },
	professionMasteries: { [string]: number },
	organizationRanks: { [OrganizationId]: RankTier },
	reputation: { [string]: number },
	titles: { string },
	unlockedAscensions: { string },
}

export type EquipmentSlots = {
	weapon: string?,
	armor: string?,
}

export type InventoryItemStack = {
	itemId: string,
	quantity: number,
}

export type QuestProgressRecord = {
	questId: string,
	progress: { [string]: number },
}

export type QuestStateSnapshot = {
	active: { [string]: QuestProgressRecord },
	completed: { [string]: boolean },
}

export type PlayerProfile = {
	schemaVersion: number,
	userId: number,
	raceId: string,
	activeAscensionId: string?,
	activeRegionId: string,
	progression: ProgressionSnapshot,
	inventory: { InventoryItemStack },
	equipped: EquipmentSlots,
	quests: QuestStateSnapshot,
	currencies: {
		crowns: number,
	},
	createdAt: number,
	lastLoginAt: number,
}

return {}
