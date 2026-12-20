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
		SellPrice = 12,
	},
	Sunleaf = {
		Id = "Sunleaf",
		Name = "Sunleaf Herb",
		Kind = "Material",
		Description = "Golden restorative herb growing near meadow trees.",
		DamageBonus = 0,
		SellPrice = 10,
	},
	AstralShard = {
		Id = "AstralShard",
		Name = "Astral Shard",
		Kind = "Material",
		Description = "Crystallized mana harvested at crystal clusters or constructs.",
		DamageBonus = 0,
		SellPrice = 24,
	},
	ArchonCore = {
		Id = "ArchonCore",
		Name = "Ashen Archon Core",
		Kind = "Material",
		Description = "Rare relic dropped by the Archon of Ash in the Sanctum.",
		DamageBonus = 0,
		SellPrice = 75,
	},
	VitalityElixir = {
		Id = "VitalityElixir",
		Name = "Vitality Elixir",
		Kind = "Consumable",
		Description = "Restores 55 HP instantly [Key 1].",
		DamageBonus = 0,
		HealAmount = 55,
		SellPrice = 15,
		BuyPrice = 30,
	},
	AetherDraught = {
		Id = "AetherDraught",
		Name = "Aether Draught",
		Kind = "Consumable",
		Description = "Restores 60 Mana instantly [Key 2].",
		DamageBonus = 0,
		ManaAmount = 60,
		SellPrice = 15,
		BuyPrice = 30,
	},
	StarterBlade = {
		Id = "StarterBlade",
		Name = "Traveler's Iron Blade",
		Kind = "Weapon",
		Description = "Balanced steel edge for outpost scouts.",
		DamageBonus = 0,
		SellPrice = 0,
		BladeColor = Color3.fromRGB(200, 208, 220),
		BladeMaterial = Enum.Material.Metal,
	},
	TemperedBlade = {
		Id = "TemperedBlade",
		Name = "Tempered Outpost Blade",
		Kind = "Weapon",
		Description = "Hand-forged iron blade (+6 attack power).",
		DamageBonus = 6,
		SellPrice = 35,
		BuyPrice = 75,
		BladeColor = Color3.fromRGB(165, 205, 235),
		BladeMaterial = Enum.Material.Metal,
	},
	AstralEdge = {
		Id = "AstralEdge",
		Name = "Astral Edge",
		Kind = "Weapon",
		Description = "Mana-infused blade (+14 attack power). Unlocks Astral Sovereign.",
		DamageBonus = 14,
		SellPrice = 85,
		BladeColor = Color3.fromRGB(72, 225, 255),
		BladeMaterial = Enum.Material.Neon,
	},
	SovereignClaymore = {
		Id = "SovereignClaymore",
		Name = "Sovereign Starlight Blade",
		Kind = "Weapon",
		Description = "Masterwork relic forged from the Archon Core (+24 attack power).",
		DamageBonus = 24,
		SellPrice = 160,
		BladeColor = Color3.fromRGB(205, 130, 255),
		BladeMaterial = Enum.Material.Neon,
	},
}

return ITEMS
