--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type EnchantSpec = GameTypes.EnchantSpec

local ENCHANTS: { EnchantSpec } = {
	{
		Id = "EmberEdge",
		Name = "Ember Edge Rune",
		Description = "Weapon hits apply Burn DoT (15 dmg over 1.8s).",
		IngredientId = "EmberCore",
		IngredientCount = 1,
		AurelsCost = 35,
		GlowColor = Color3.fromRGB(255, 118, 52),
	},
	{
		Id = "FrostRune",
		Name = "Frostbite Rune",
		Description = "Weapon hits chill enemies, slowing movement by 35%.",
		IngredientId = "FrostCore",
		IngredientCount = 1,
		AurelsCost = 35,
		GlowColor = Color3.fromRGB(115, 225, 255),
	},
	{
		Id = "VampiricAether",
		Name = "Aether Leech Rune",
		Description = "Weapon hits restore 4 HP & 4 Mana per strike.",
		IngredientId = "AstralShard",
		IngredientCount = 2,
		AurelsCost = 40,
		GlowColor = Color3.fromRGB(185, 110, 255),
	},
}

local BY_ID: { [string]: EnchantSpec } = {}
for _, e in ENCHANTS do
	BY_ID[e.Id] = e
end

return {
	List = ENCHANTS,
	ById = BY_ID,
}
