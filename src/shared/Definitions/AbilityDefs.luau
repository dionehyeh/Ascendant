--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type AbilitySpec = GameTypes.AbilitySpec

local ABILITIES: { [string]: AbilitySpec } = {
	AstralWave = {
		Id = "AstralWave",
		DisplayName = "Astral Wave",
		Purpose = "Projects a sweeping astral crescent along your aim vector. Deals 1.5x Counter damage to Exposed enemies.",
		RangeStuds = 44,
		WidthStuds = 9,
		CooldownSeconds = 6.0,
		WindupSeconds = 0.18,
		TravelSpeed = 76,
		BaseDamage = 28,
		CounterMultiplier = 1.5,
		Limitation = "Linear ground-level wave; brief 0.18s windup leaves you exposed if mistimed.",
	},
}

return ABILITIES
