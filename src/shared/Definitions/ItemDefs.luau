--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type ItemSpec = GameTypes.ItemSpec

local ITEMS: { [string]: ItemSpec } = {
	IronOre = {
		Id = "IronOre",
		Name = "Verdant Iron Ore",
		Kind = "Material",
		Description = "Dense iron mined from outpost stone veins.",
		DamageBonus = 0,
	},
	AstralShard = {
		Id = "AstralShard",
		Name = "Astral Shard",
		Kind = "Material",
		Description = "Crystallized mana dropped by constructs or harvested at crystal clusters.",
		DamageBonus = 0,
	},
	StarterBlade = {
		Id = "StarterBlade",
		Name = "Traveler's Iron Blade",
		Kind = "Weapon",
		Description = "Balanced steel edge for outpost scouts.",
		DamageBonus = 0,
		BladeColor = Color3.fromRGB(200, 208, 220),
		BladeMaterial = Enum.Material.Metal,
	},
	TemperedBlade = {
		Id = "TemperedBlade",
		Name = "Tempered Outpost Blade",
		Kind = "Weapon",
		Description = "Hand-forged heavy iron blade (+6 attack power).",
		DamageBonus = 6,
		BladeColor = Color3.fromRGB(165, 205, 235),
		BladeMaterial = Enum.Material.Metal,
	},
	AstralEdge = {
		Id = "AstralEdge",
		Name = "Astral Edge",
		Kind = "Weapon",
		Description = "Mana-infused blade forged with Astral Shards (+14 attack power).",
		DamageBonus = 14,
		BladeColor = Color3.fromRGB(72, 225, 255),
		BladeMaterial = Enum.Material.Neon,
	},
}

return ITEMS
