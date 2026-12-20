--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type AbilitySpec = GameTypes.AbilitySpec

local ABILITIES: { [string]: AbilitySpec } = {
	AstralWave = {
		Id = "AstralWave",
		DisplayName = "Astral Wave",
		Purpose = "Projects a sweeping crescent of astral mana along your aim vector.",
		RangeStuds = 44,
		WidthStuds = 9,
		CooldownSeconds = 6.0,
		WindupSeconds = 0.18,
		TravelSpeed = 76,
		BaseDamage = 28,
		Limitation = "Linear ground-level wave; brief windup leaves you exposed if mistimed.",
	},
}

return ABILITIES
