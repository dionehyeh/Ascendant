--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type RaceSpec = GameTypes.RaceSpec

local RACES: { RaceSpec } = {
	{
		Id = "Sylvan",
		Name = "Sylvan",
		EvolvedName = "High-Sylvan Tempest",
		Lore = "Swift wind-walkers of the emerald canopy.",
		BonusText = "+3 WalkSpeed agility",
		EvolvedBonusText = "+6 WalkSpeed & +15 HP",
		MaxHealthBonus = 0,
		SpeedBonus = 3,
		CooldownScale = 1.0,
		AccentColor = Color3.fromRGB(108, 224, 138),
	},
	{
		Id = "Drakkin",
		Name = "Drakkin",
		EvolvedName = "Infernal Dragonkin",
		Lore = "Ember-blooded vanguard forged in ancient valleys.",
		BonusText = "+25 Max Health fortitude",
		EvolvedBonusText = "+55 Max Health & +2 Speed",
		MaxHealthBonus = 25,
		SpeedBonus = 0,
		CooldownScale = 1.0,
		AccentColor = Color3.fromRGB(255, 128, 72),
	},
	{
		Id = "Astralborn",
		Name = "Astralborn",
		EvolvedName = "Celestial Starborn",
		Lore = "Scholars attuned to star-mana and shrine ley-lines.",
		BonusText = "12% faster skill cooldowns",
		EvolvedBonusText = "22% faster cooldowns & +20 HP",
		MaxHealthBonus = 0,
		SpeedBonus = 1,
		CooldownScale = 0.88,
		AccentColor = Color3.fromRGB(88, 220, 255),
	},
}

local BY_ID: { [string]: RaceSpec } = {}
for _, r in RACES do
	BY_ID[r.Id] = r
end

return {
	List = RACES,
	ById = BY_ID,
}
