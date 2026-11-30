--!strict
--[[
	RegionsConfig
	Data-driven region definitions for the modular multi-region / multi-place architecture.
	Phase 0: Contains only the Phase 1 target micro-region metadata shell.
]]

local ConfigRegistry = require(script.Parent.ConfigRegistry)
local ConfigTypes = require(script.Parent.Parent.Types.ConfigTypes)

export type RegionDefinition = ConfigTypes.RegionDefinition

local RAW_REGIONS: { [string]: RegionDefinition } = {
	aethelgard_outpost = {
		id = "aethelgard_outpost",
		displayName = "Aethelgard Outpost",
		continentId = "valen_frontier",
		placeId = nil, -- Populated when dedicated Place IDs are published
		climate = "Temperate Highlands",
		recommendedLevelRange = { min = 1, max = 5 },
		isSafeZoneDefault = true,
		description = "A frontier watch-town bordering the Whispering Glade where new travelers gather.",
	},
}

return ConfigRegistry.new(RAW_REGIONS, "RegionsConfig")
