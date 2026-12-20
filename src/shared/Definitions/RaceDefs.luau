--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type RaceSpec = GameTypes.RaceSpec

local RACES: { RaceSpec } = {
	{
		Id = "Sylvan",
		Name = "Sylvan",
		Lore = "Swift wind-walkers of the emerald canopy.",
		BonusText = "+3 WalkSpeed agility",
		MaxHealthBonus = 0,
		SpeedBonus = 3,
		CooldownScale = 1.0,
		AccentColor = Color3.fromRGB(108, 224, 138),
	},
	{
		Id = "Drakkin",
		Name = "Drakkin",
		Lore = "Ember-blooded vanguard forged in ancient valleys.",
		BonusText = "+25 Max Health fortitude",
		MaxHealthBonus = 25,
		SpeedBonus = 0,
		CooldownScale = 1.0,
		AccentColor = Color3.fromRGB(255, 128, 72),
	},
	{
		Id = "Astralborn",
		Name = "Astralborn",
		Lore = "Scholars attuned to star-mana and shrine ley-lines.",
		BonusText = "12% faster skill cooldowns",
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
