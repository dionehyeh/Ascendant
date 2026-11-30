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

export type PlayerProfile = {
	schemaVersion: number,
	userId: number,
	raceId: string,
	activeAscensionId: string?,
	activeRegionId: string,
	progression: ProgressionSnapshot,
	currencies: {
		crowns: number,
	},
	createdAt: number,
	lastLoginAt: number,
}

return {}
