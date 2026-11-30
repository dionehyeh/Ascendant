--!strict
--[[
	SkillsConfig
	Data-driven Phase 3 active skill definitions for the 4-slot action bar.
]]

local ConfigRegistry = require(script.Parent.ConfigRegistry)
local ConfigTypes = require(script.Parent.Parent.Types.ConfigTypes)

export type MagicAffinity = ConfigTypes.MagicAffinity

export type Phase3SkillDefinition = {
	id: string,
	slot: number,
	keyHint: string,
	displayName: string,
	affinity: MagicAffinity,
	kind: "Projectile" | "Cone" | "Nova" | "Heal",
	manaCost: number,
	staminaCost: number,
	cooldownSeconds: number,
	baseDamage: number,
	healAmount: number?,
	range: number,
	radius: number,
	burnDamagePerTick: number?,
	burnTicks: number?,
	accentColor: Color3,
	description: string,
}

local RAW_SKILLS: { [string]: Phase3SkillDefinition } = {
	arcane_bolt = {
		id = "arcane_bolt",
		slot = 1,
		keyHint = "1 / E",
		displayName = "Arcane Bolt",
		affinity = "Arcane",
		kind = "Projectile",
		manaCost = 15,
		staminaCost = 0,
		cooldownSeconds = 1.2,
		baseDamage = 26,
		range = 64,
		radius = 3.2,
		accentColor = Color3.fromRGB(92, 198, 255),
		description = "Launches a piercing bolt of pure ether along your aim.",
	},
	ember_cleave = {
		id = "ember_cleave",
		slot = 2,
		keyHint = "2",
		displayName = "Ember Cleave",
		affinity = "Fire",
		kind = "Cone",
		manaCost = 20,
		staminaCost = 6,
		cooldownSeconds = 3.5,
		baseDamage = 32,
		range = 13,
		radius = 5.5,
		burnDamagePerTick = 6,
		burnTicks = 3,
		accentColor = Color3.fromRGB(255, 118, 56),
		description = "Sweeps a wide wave of flame that ignites enemies (Burn DoT).",
	},
	tempest_surge = {
		id = "tempest_surge",
		slot = 3,
		keyHint = "3",
		displayName = "Tempest Surge",
		affinity = "Lightning",
		kind = "Nova",
		manaCost = 24,
		staminaCost = 8,
		cooldownSeconds = 5.0,
		baseDamage = 38,
		range = 0,
		radius = 13,
		accentColor = Color3.fromRGB(165, 232, 255),
		description = "Unleashes a crackling shockwave around you hitting all nearby foes.",
	},
	sanctuary_mend = {
		id = "sanctuary_mend",
		slot = 4,
		keyHint = "4",
		displayName = "Sanctuary Mend",
		affinity = "Light",
		kind = "Heal",
		manaCost = 26,
		staminaCost = 0,
		cooldownSeconds = 7.5,
		baseDamage = 0,
		healAmount = 42,
		range = 0,
		radius = 8,
		accentColor = Color3.fromRGB(255, 224, 118),
		description = "Channels radiant Light to restore 42 Health immediately.",
	},
}

return ConfigRegistry.new(RAW_SKILLS, "SkillsConfig")
