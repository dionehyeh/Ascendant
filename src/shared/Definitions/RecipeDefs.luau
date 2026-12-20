--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type RecipeSpec = GameTypes.RecipeSpec

local RECIPES: { RecipeSpec } = {
	{
		Id = "CraftTemperedBlade",
		ResultItemId = "TemperedBlade",
		SmithingXP = 45,
		RequiredLevel = 1,
		Ingredients = {
			{ ItemId = "IronOre", Count = 2 },
		},
	},
	{
		Id = "CraftAstralEdge",
		ResultItemId = "AstralEdge",
		SmithingXP = 85,
		RequiredLevel = 2,
		Ingredients = {
			{ ItemId = "IronOre", Count = 3 },
			{ ItemId = "AstralShard", Count = 2 },
		},
	},
}

return RECIPES
