--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type RecipeSpec = GameTypes.RecipeSpec

local RECIPES: { RecipeSpec } = {
	-- Smithing Weapons & Armor
	{
		Id = "CraftTemperedBlade",
		Profession = "Smithing",
		ResultItemId = "TemperedBlade",
		ResultCount = 1,
		ProfessionXP = 45,
		RequiredLevel = 1,
		Ingredients = {
			{ ItemId = "IronOre", Count = 2 },
		},
	},
	{
		Id = "CraftOutpostMail",
		Profession = "Smithing",
		ResultItemId = "OutpostMail",
		ResultCount = 1,
		ProfessionXP = 55,
		RequiredLevel = 1,
		Ingredients = {
			{ ItemId = "IronOre", Count = 3 },
		},
	},
	{
		Id = "CraftFrostbrand",
		Profession = "Smithing",
		ResultItemId = "Frostbrand",
		ResultCount = 1,
		ProfessionXP = 90,
		RequiredLevel = 2,
		Ingredients = {
			{ ItemId = "IronOre", Count = 2 },
			{ ItemId = "FrostCore", Count = 1 },
		},
	},
	{
		Id = "CraftAstralEdge",
		Profession = "Smithing",
		ResultItemId = "AstralEdge",
		ResultCount = 1,
		ProfessionXP = 95,
		RequiredLevel = 2,
		Ingredients = {
			{ ItemId = "IronOre", Count = 3 },
			{ ItemId = "AstralShard", Count = 2 },
		},
	},
	{
		Id = "CraftAstralMantle",
		Profession = "Smithing",
		ResultItemId = "AstralMantle",
		ResultCount = 1,
		ProfessionXP = 115,
		RequiredLevel = 2,
		Ingredients = {
			{ ItemId = "AstralShard", Count = 3 },
			{ ItemId = "EmberCore", Count = 1 },
		},
	},
	{
		Id = "CraftSovereignBlade",
		Profession = "Smithing",
		ResultItemId = "SovereignClaymore",
		ResultCount = 1,
		ProfessionXP = 160,
		RequiredLevel = 3,
		Ingredients = {
			{ ItemId = "AstralShard", Count = 3 },
			{ ItemId = "ArchonCore", Count = 1 },
		},
	},
	-- Alchemy
	{
		Id = "BrewVitalityElixir",
		Profession = "Alchemy",
		ResultItemId = "VitalityElixir",
		ResultCount = 2,
		ProfessionXP = 35,
		RequiredLevel = 1,
		Ingredients = {
			{ ItemId = "Sunleaf", Count = 2 },
		},
	},
	{
		Id = "BrewAetherDraught",
		Profession = "Alchemy",
		ResultItemId = "AetherDraught",
		ResultCount = 2,
		ProfessionXP = 45,
		RequiredLevel = 1,
		Ingredients = {
			{ ItemId = "Sunleaf", Count = 1 },
			{ ItemId = "AstralShard", Count = 1 },
		},
	},
	{
		Id = "BrewFuryTonic",
		Profession = "Alchemy",
		ResultItemId = "FuryTonic",
		ResultCount = 1,
		ProfessionXP = 65,
		RequiredLevel = 2,
		Ingredients = {
			{ ItemId = "Sunleaf", Count = 2 },
			{ ItemId = "EmberCore", Count = 1 },
		},
	},
}

return RECIPES
