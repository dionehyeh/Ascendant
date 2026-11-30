--!strict
--[[
	ConfigTypes
	Data-driven schemas for races, regions, combat disciplines, magic affinities,
	items, organizations, and Ascension branches.
]]

export type MagicAffinity =
	"Fire"
	| "Water"
	| "Wind"
	| "Earth"
	| "Lightning"
	| "Ice"
	| "Light"
	| "Darkness"
	| "Nature"
	| "Space"
	| "Time"
	| "Spirit"
	| "Arcane"

export type RaceDefinition = {
	id: string,
	displayName: string,
	description: string,
	isStarterAvailable: boolean,
	startingTraits: { string },
	naturalAffinities: { MagicAffinity },
	factionModifiers: { [string]: number },
	ascensionBranchIds: { string },
}

export type RegionDefinition = {
	id: string,
	displayName: string,
	continentId: string,
	placeId: number?,
	climate: string,
	recommendedLevelRange: { min: number, max: number },
	isSafeZoneDefault: boolean,
	description: string,
}

export type AscensionRequirement = {
	minLevel: number?,
	requiredRaceId: string?,
	requiredMasteries: { [string]: number }?,
	requiredQuestId: string?,
}

export type AscensionDefinition = {
	id: string,
	displayName: string,
	tier: number,
	description: string,
	requirements: AscensionRequirement,
	grantedSkillIds: { string },
	passiveTraitIds: { string },
}

export type SkillDefinition = {
	id: string,
	displayName: string,
	discipline: string,
	affinity: MagicAffinity?,
	staminaCost: number,
	manaCost: number,
	cooldownSeconds: number,
	castTimeSeconds: number,
	description: string,
}

return {}
