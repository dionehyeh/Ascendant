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
		Description = "Flame mage inflicting Burn DoT with Ember Lances and Solar Novas.",
		UnlockHint = "Inspect the Ancient Shrine Obelisk behind the ruins.",
		PrimarySkillId = "AetherBolt",
		SecondarySkillId = "SolarNova",
		UltimateSkillId = nil,
		AccentColor = Color3.fromRGB(255, 145, 62),
	},
	{
		Id = "Frostwarden",
		Name = "Frostwarden",
		Rarity = "Rare",
		Description = "Cryo sentinel slowing foes with Frostbite while raising Aegis Wards.",
		UnlockHint = "Inspect the Frostfang Waystone in the eastern snowy ridge.",
		PrimarySkillId = "GlacialSpear",
		SecondarySkillId = "AegisBastion",
		UltimateSkillId = nil,
		AccentColor = Color3.fromRGB(125, 225, 255),
	},
	{
		Id = "Shadowstalker",
		Name = "Shadowstalker",
		Rarity = "Rare",
		Description = "High-tempo assassin blinking behind targets for rapid crescent strikes.",
		UnlockHint = "Defeat a Ruin Stalker or inspect the Emberpeak Altar.",
		PrimarySkillId = "PhantomBlink",
		SecondarySkillId = "CrescentFlurry",
		UltimateSkillId = nil,
		AccentColor = Color3.fromRGB(168, 108, 255),
	},
	{
		Id = "AstralSovereign",
		Name = "Astral Sovereign",
		Rarity = "Sovereign",
		Description = "Mythic hybrid path wielding Sovereign Judgement Ultimate.",
		UnlockHint = "Forge Astral Edge OR defeat Archon of Ash / Chrono Titan.",
		PrimarySkillId = "AstralWave",
		SecondarySkillId = "TempestDash",
		UltimateSkillId = "SovereignJudgement",
		AccentColor = Color3.fromRGB(230, 145, 255),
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
