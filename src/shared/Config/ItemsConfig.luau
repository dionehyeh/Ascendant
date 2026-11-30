--!strict
--[[
	ItemsConfig
	Data-driven item, equipment, consumable, and monster-drop definitions.
]]

local ConfigRegistry = require(script.Parent.ConfigRegistry)
local RPGTypes = require(script.Parent.Parent.Types.RPGTypes)

export type ItemDefinition = RPGTypes.ItemDefinition

local RAW_ITEMS: { [string]: ItemDefinition } = {
	iron_broadsword = {
		id = "iron_broadsword",
		displayName = "Frontier Iron Blade",
		category = "Weapon",
		equipSlot = "weapon",
		maxStack = 1,
		description = "Balanced steel issued to Aethelgard initiates (+6 Melee Damage).",
		bonuses = {
			meleeDamage = 6,
		},
		valueCrowns = 35,
	},
	apprentice_staff = {
		id = "apprentice_staff",
		displayName = "Glade Runestaff",
		category = "Weapon",
		equipSlot = "weapon",
		maxStack = 1,
		description = "Channels ambient ether into sharper Arcane Bolts (+8 Magic Damage, +20 Max Mana).",
		bonuses = {
			magicDamage = 8,
			maxMana = 20,
		},
		valueCrowns = 45,
	},
	leather_brigandine = {
		id = "leather_brigandine",
		displayName = "Outpost Brigandine",
		category = "Armor",
		equipSlot = "armor",
		maxStack = 1,
		description = "Reinforced highland leather (+25 Max Health).",
		bonuses = {
			maxHealth = 25,
		},
		valueCrowns = 40,
	},
	minor_healing_draught = {
		id = "minor_healing_draught",
		displayName = "Minor Healing Draught",
		category = "Consumable",
		maxStack = 20,
		description = "Restores 40 Health immediately (Press 1 or click Use).",
		healAmount = 40,
		valueCrowns = 12,
	},
	boar_tusk = {
		id = "boar_tusk",
		displayName = "Ash-Horn Tusk",
		category = "Material",
		maxStack = 99,
		description = "Dense ivory trophy dropped by Ash-Horn Boars in Whispering Glade.",
		valueCrowns = 8,
	},
	rift_shard = {
		id = "rift_shard",
		displayName = "Rift Crystal Shard",
		category = "Material",
		maxStack = 99,
		description = "Humming arcane fragment salvaged from Rift Wisps.",
		valueCrowns = 14,
	},
}

return ConfigRegistry.new(RAW_ITEMS, "ItemsConfig")
