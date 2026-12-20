--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type RecipeSpec = GameTypes.RecipeSpec

local RECIPES: { RecipeSpec } = {
	-- Smithing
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
		Id = "CraftAstralEdge",
		Profession = "Smithing",
		ResultItemId = "AstralEdge",
		ResultCount = 1,
		ProfessionXP = 85,
		RequiredLevel = 2,
		Ingredients = {
			{ ItemId = "IronOre", Count = 3 },
			{ ItemId = "AstralShard", Count = 2 },
		},
	},
	{
		Id = "CraftSovereignBlade",
		Profession = "Smithing",
		ResultItemId = "SovereignClaymore",
		ResultCount = 1,
		ProfessionXP = 140,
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
}

return RECIPES
