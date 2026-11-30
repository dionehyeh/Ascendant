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
} :: { [string]: ChannelDefinition })

return table.freeze(NetworkConstants)
