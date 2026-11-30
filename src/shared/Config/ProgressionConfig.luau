--!strict
--[[
	ProgressionConfig
	Experience curve, attribute scaling formulas, and level-up rewards.
]]

local PlayerTypes = require(script.Parent.Parent.Types.PlayerTypes)

type AttributeSet = PlayerTypes.AttributeSet

local ProgressionConfig = {}

ProgressionConfig.MAX_LEVEL = 100
ProgressionConfig.ATTRIBUTE_POINTS_PER_LEVEL = 3

ProgressionConfig.BASE_ATTRIBUTES = table.freeze({
	vitality = 5,
	endurance = 5,
	strength = 5,
	agility = 5,
	intelligence = 5,
	spirit = 5,
} :: AttributeSet)

function ProgressionConfig.GetXPRequiredForLevel(level: number): number
	local safeLevel = math.max(1, math.floor(level))
	return math.floor(100 * (safeLevel ^ 1.45))
end

function ProgressionConfig.ComputeDerivedBonuses(attributes: AttributeSet): {
	maxHealthBonus: number,
	maxStaminaBonus: number,
	maxManaBonus: number,
	meleeDamageBonus: number,
	magicDamageBonus: number,
}
	return {
		maxHealthBonus = math.max(0, attributes.vitality - 5) * 12,
		maxStaminaBonus = math.max(0, attributes.endurance - 5) * 8,
		maxManaBonus = math.max(0, attributes.spirit - 5) * 10,
		meleeDamageBonus = math.max(0, attributes.strength - 5) * 2 + math.max(0, attributes.agility - 5) * 1,
		magicDamageBonus = math.max(0, attributes.intelligence - 5) * 2.5,
	}
end

return table.freeze(ProgressionConfig)
