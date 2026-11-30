--!strict
--[[
	NetworkConstants
	Authoritative registry of network channel descriptors and default rate limits.
	All Remote instances are created by Server/Core/NetworkRouter from this list.
]]

local NetworkTypes = require(script.Parent.Parent.Types.NetworkTypes)

export type ChannelDefinition = NetworkTypes.ChannelDefinition

local NetworkConstants = {}

NetworkConstants.REMOTES_FOLDER_NAME = "Remotes"

NetworkConstants.CHANNELS = table.freeze({
	SYSTEM_PING = {
		name = "SystemPing",
		kind = "Function",
		rateLimit = { capacity = 5, refillPerSecond = 1 },
		description = "Phase 0 diagnostic health check between client and server.",
	},
	SYSTEM_NOTICE = {
		name = "SystemNotice",
		kind = "Event",
		rateLimit = { capacity = 5, refillPerSecond = 2 },
		description = "Server-to-client structured system notification channel.",
	},
	MOVEMENT_INTENT = {
		name = "MovementIntent",
		kind = "Event",
		rateLimit = { capacity = 18, refillPerSecond = 12 },
		description = "Client-to-server sprint, dodge, and block intent notifications.",
	},
	RESOURCE_SYNC = {
		name = "ResourceSync",
		kind = "Event",
		rateLimit = { capacity = 30, refillPerSecond = 20 },
		description = "Server-to-client authoritative HP, Stamina, and Mana updates.",
	},
	COMBAT_INTENT = {
		name = "CombatIntent",
		kind = "Event",
		rateLimit = { capacity = 16, refillPerSecond = 8 },
		description = "Client-to-server light melee and primary spell intent requests.",
	},
	COMBAT_FEEDBACK = {
		name = "CombatFeedback",
		kind = "Event",
		rateLimit = { capacity = 40, refillPerSecond = 30 },
		description = "Server-to-clients compact VFX, hit confirmation, and telegraph cues.",
	},
	PROFILE_SYNC = {
		name = "ProfileSync",
		kind = "Event",
		rateLimit = { capacity = 20, refillPerSecond = 10 },
		description = "Server-to-client snapshot of progression, inventory, equipment, and quests.",
	},
	ATTRIBUTE_ALLOCATE = {
		name = "AttributeAllocate",
		kind = "Event",
		rateLimit = { capacity = 12, refillPerSecond = 6 },
		description = "Client-to-server attribute point allocation request.",
	},
	INVENTORY_ACTION = {
		name = "InventoryAction",
		kind = "Event",
		rateLimit = { capacity = 12, refillPerSecond = 6 },
		description = "Client-to-server equip, unequip, or consume item request.",
	},
	QUEST_ACTION = {
		name = "QuestAction",
		kind = "Event",
		rateLimit = { capacity = 10, refillPerSecond = 5 },
		description = "Client-to-server quest accept or turn-in request.",
	},
	NPC_DIALOGUE = {
		name = "NpcDialogue",
		kind = "Event",
		rateLimit = { capacity = 10, refillPerSecond = 5 },
		description = "Server-to-client structured NPC dialogue trigger.",
	},
} :: { [string]: ChannelDefinition })

return table.freeze(NetworkConstants)
