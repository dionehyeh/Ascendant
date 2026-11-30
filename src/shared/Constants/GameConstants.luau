--!strict
--[[
	GameConstants
	Immutable game-wide constants, rank ordering, and baseline limits.
]]

local PlayerTypes = require(script.Parent.Parent.Types.PlayerTypes)

export type RankTier = PlayerTypes.RankTier

local GameConstants = {}

GameConstants.GAME_TITLE = "Ascendant: Realms of Eternity"
GameConstants.GAME_VERSION = "0.1.0-phase0"
GameConstants.PROFILE_SCHEMA_VERSION = 1

GameConstants.DEFAULT_REGION_ID = "aethelgard_outpost"
GameConstants.DEFAULT_RACE_ID = "human"

GameConstants.RANK_ORDER = table.freeze({
	"F",
	"E",
	"D",
	"C",
	"B",
	"A",
	"S",
	"SS",
	"SSS",
	"EX",
} :: { RankTier })

GameConstants.RANK_INDEX = table.freeze({
	F = 1,
	E = 2,
	D = 3,
	C = 4,
	B = 5,
	A = 6,
	S = 7,
	SS = 8,
	SSS = 9,
	EX = 10,
} :: { [RankTier]: number })

GameConstants.LIMITS = table.freeze({
	MAX_PARTY_SIZE = 6,
	MAX_SKILL_SLOTS = 8,
	MAX_TITLE_LENGTH = 48,
})

return table.freeze(GameConstants)
