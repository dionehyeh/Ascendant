--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type TalentSpec = GameTypes.TalentSpec

local TALENTS: { TalentSpec } = {
	{
		Id = "KeenEdge",
		Name = "Keen Edge",
		Description = "+8% weapon & combo attack damage per rank.",
		MaxRank = 5,
		Color = Color3.fromRGB(255, 130, 88),
	},
	{
		Id = "ArcaneFlow",
		Name = "Arcane Flow",
		Description = "+15 Max Mana and +2 Mana/s regen per rank.",
		MaxRank = 5,
		Color = Color3.fromRGB(88, 205, 255),
	},
	{
		Id = "ShadowStep",
		Name = "Shadow Step",
		Description = "-8% Dodge cooldown & +0.05s i-frames per rank.",
		MaxRank = 3,
		Color = Color3.fromRGB(145, 240, 195),
	},
	{
		Id = "CounterMastery",
		Name = "Counter Mastery",
		Description = "+15% extra damage on EXPOSED Counters & Parries per rank.",
		MaxRank = 3,
		Color = Color3.fromRGB(255, 218, 95),
	},
}

local BY_ID: { [string]: TalentSpec } = {}
for _, t in TALENTS do
	BY_ID[t.Id] = t
end

return {
	List = TALENTS,
	ById = BY_ID,
}
