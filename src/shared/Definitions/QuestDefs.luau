--!strict

local GameTypes = require(script.Parent.Parent.Types.GameTypes)

type QuestSpec = GameTypes.QuestSpec

local QUESTS: { QuestSpec } = {
	{
		Id = "DiscoverShrine",
		Title = "Echoes of the Outpost",
		ObjectiveText = "Inspect the Ancient Shrine Obelisk behind the ruins (unlocks Pyromancer).",
		TargetType = "Discover",
		TargetId = "ShrineObelisk",
		RequiredCount = 1,
		RewardXP = 75,
		RewardAurels = 40,
	},
	{
		Id = "ForgeBlade",
		Title = "Smith's First Trial",
		ObjectiveText = "Mine Verdant Iron Ore and forge a Tempered Outpost Blade at the Anvil.",
		TargetType = "Craft",
		TargetId = "TemperedBlade",
		RequiredCount = 1,
		RewardXP = 90,
		RewardAurels = 55,
	},
	{
		Id = "BrewPotion",
		Title = "Alchemist's Remedy",
		ObjectiveText = "Gather Sunleaf Herbs and brew Vitality Elixirs at the Cauldron.",
		TargetType = "Craft",
		TargetId = "VitalityElixir",
		RequiredCount = 1,
		RewardXP = 75,
		RewardAurels = 45,
	},
	{
		Id = "ClearWarden",
		Title = "Break the Warden",
		ObjectiveText = "Defeat the Warden Construct on the Shrine Plaza.",
		TargetType = "Defeat",
		TargetId = "Warden",
		RequiredCount = 1,
		RewardXP = 110,
		RewardAurels = 65,
	},
	{
		Id = "ExploreFrostfang",
		Title = "Expedition to Frostfang",
		ObjectiveText = "Travel east to Frostfang Ridge and inspect the Frostfang Waystone.",
		TargetType = "Discover",
		TargetId = "FrostWaystone",
		RequiredCount = 1,
		RewardXP = 120,
		RewardAurels = 70,
	},
	{
		Id = "SlayArchon",
		Title = "Trial of the Shattered Sanctum",
		ObjectiveText = "Enter the Sanctum Portal and defeat the Archon of Ash.",
		TargetType = "Defeat",
		TargetId = "Archon",
		RequiredCount = 1,
		RewardXP = 240,
		RewardAurels = 160,
	},
}

return QUESTS
