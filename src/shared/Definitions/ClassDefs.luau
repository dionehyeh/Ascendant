--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type ClassSpec = GameTypes.ClassSpec

local CLASSES: { ClassSpec } = {
	{
		Id = "Bladeweaver",
		Name = "Bladeweaver",
		Rarity = "Common",
		Description = "Mobile anime swordsman chaining rapid steps with Astral waves.",
		UnlockHint = "Starter Combat Path",
		PrimarySkillId = "AstralWave",
		SecondarySkillId = "TempestDash",
		UltimateSkillId = nil,
		AccentColor = Color3.fromRGB(72, 220, 255),
	},
	{
		Id = "Pyromancer",
		Name = "Arcane Pyromancer",
		Rarity = "Uncommon",
		Description = "Mid-range spellcaster unleashing piercing bolts and solar bursts.",
		UnlockHint = "Discover the Ancient Shrine Obelisk behind the ruins.",
		PrimarySkillId = "AetherBolt",
		SecondarySkillId = "SolarNova",
		UltimateSkillId = nil,
		AccentColor = Color3.fromRGB(255, 145, 62),
	},
	{
		Id = "AstralSovereign",
		Name = "Astral Sovereign",
		Rarity = "Sovereign",
		Description = "Rare hybrid path blending blade mastery and Sovereign Judgement.",
		UnlockHint = "Forge Astral Edge OR defeat the Archon of Ash in the Sanctum.",
		PrimarySkillId = "AstralWave",
		SecondarySkillId = "TempestDash",
		UltimateSkillId = "SovereignJudgement",
		AccentColor = Color3.fromRGB(205, 130, 255),
	},
}

local BY_ID: { [string]: ClassSpec } = {}
for _, c in CLASSES do
	BY_ID[c.Id] = c
end

return {
	List = CLASSES,
	ById = BY_ID,
}
