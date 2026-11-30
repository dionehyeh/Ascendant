--!strict
--[[
	RacesConfig
	Data-driven race definitions.
	Phase 0: Contains only the baseline starter schema entry ('human') for config validation.
	Additional races and full traits are deferred to Phase 4.
]]

local ConfigRegistry = require(script.Parent.ConfigRegistry)
local ConfigTypes = require(script.Parent.Parent.Types.ConfigTypes)

export type RaceDefinition = ConfigTypes.RaceDefinition

local RAW_RACES: { [string]: RaceDefinition } = {
	human = {
		id = "human",
		displayName = "Human",
		description = "Adaptable inhabitants of the frontier realms with balanced potential across martial and arcane disciplines.",
		isStarterAvailable = true,
		startingTraits = { "adaptable_spirit" },
		naturalAffinities = { "Arcane" },
		factionModifiers = {},
		ascensionBranchIds = {},
	},
}

return ConfigRegistry.new(RAW_RACES, "RacesConfig")
