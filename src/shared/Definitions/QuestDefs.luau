--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type QuestSpec = GameTypes.QuestSpec

local QUESTS: { QuestSpec } = {
	{
		Id = "DiscoverShrine",
		Title = "Echoes of the Outpost",
		ObjectiveText = "Inspect the Ancient Shrine Obelisk behind the ruins.",
		TargetType = "Discover",
		TargetId = "ShrineObelisk",
		RequiredCount = 1,
		RewardXP = 70,
	},
	{
		Id = "ForgeBlade",
		Title = "Smith's First Trial",
		ObjectiveText = "Gather Verdant Iron Ore and forge a Tempered Outpost Blade at the Anvil.",
		TargetType = "Craft",
		TargetId = "TemperedBlade",
		RequiredCount = 1,
		RewardXP = 90,
	},
	{
		Id = "ClearWarden",
		Title = "Break the Warden",
		ObjectiveText = "Defeat the Warden Construct using dodges and counter windows.",
		TargetType = "Defeat",
		TargetId = "Warden",
		RequiredCount = 1,
		RewardXP = 120,
	},
}

return QUESTS
