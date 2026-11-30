--!strict
--[[
	QuestsConfig
	Data-driven starter quests for Aethelgard Outpost and Whispering Glade.
]]

local ConfigRegistry = require(script.Parent.ConfigRegistry)
local RPGTypes = require(script.Parent.Parent.Types.RPGTypes)

export type QuestDefinition = RPGTypes.QuestDefinition

local RAW_QUESTS: { [string]: QuestDefinition } = {
	prove_your_mettle = {
		id = "prove_your_mettle",
		title = "Prove Your Mettle",
		giverNpcId = "instructor_kaelen",
		description = "Test your blade and arcane bolt on the Training Dolls, then return to Instructor Kaelen.",
		objectives = {
			{
				id = "hit_dummies",
				kind = "HitTarget",
				targetTagOrId = "TrainingDummy",
				requiredCount = 5,
				description = "Land 5 hits on Training Dolls",
			},
		},
		rewards = {
			xp = 120,
			crowns = 50,
			items = {
				{ itemId = "apprentice_staff", quantity = 1 },
				{ itemId = "minor_healing_draught", quantity = 2 },
			},
		},
	},
	glade_culling = {
		id = "glade_culling",
		title = "Whispering Glade Threat",
		giverNpcId = "warden_veylan",
		description = "Venture north through the outpost gate and defeat 3 hostile creatures in the Whispering Glade.",
		objectives = {
			{
				id = "defeat_creatures",
				kind = "KillCreature",
				targetTagOrId = "GladeCreature",
				requiredCount = 3,
				description = "Defeat 3 Glade Creatures",
			},
		},
		rewards = {
			xp = 240,
			crowns = 110,
			items = {
				{ itemId = "leather_brigandine", quantity = 1 },
				{ itemId = "minor_healing_draught", quantity = 3 },
			},
		},
	},
}

return ConfigRegistry.new(RAW_QUESTS, "QuestsConfig")
