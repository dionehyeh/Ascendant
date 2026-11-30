--!strict
--[[
	NetworkRouter
	Centralized server authority for RemoteEvent / RemoteFunction / UnreliableRemoteEvent
	creation, per-player rate limiting, and optional runtime payload validation.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local NetworkTypes = require(Shared.Types.NetworkTypes)
local RateLimiter = require(Shared.Utils.RateLimiter)

export type ChannelDefinition = NetworkTypes.ChannelDefinition
export type PayloadValidator = (...unknown) -> boolean
export type EventHandler = (player: Player, ...unknown) -> ()
export type InvokeHandler = (player: Player, ...unknown) -> ...unknown

type ChannelEntry = {
	definition: ChannelDefinition,
	instance: Instance,
	limiter: RateLimiter.RateLimiter,
}

local NetworkRouter = {
	Name = "NetworkRouter",
	Dependencies = {},
}

local remotesFolder: Folder? = nil
local channels: { [string]: ChannelEntry } = {}

local function createRemoteInstance(definition: ChannelDefinition, parent: Folder): Instance
	local remote: Instance
	if definition.kind == "Event" then
		remote = Instance.new("RemoteEvent")
	elseif definition.kind == "Function" then
		remote = Instance.new("RemoteFunction")
	elseif definition.kind == "UnreliableEvent" then
		remote = Instance.new("UnreliableRemoteEvent")
	else
		error(`[NetworkRouter] Unsupported RemoteKind '{tostring(definition.kind)}' for '{definition.name}'`)
	end

	remote.Name = definition.name
	remote.Parent = parent
	return remote
end

function NetworkRouter:Init()
	local existing = ReplicatedStorage:FindFirstChild(NetworkConstants.REMOTES_FOLDER_NAME)
	if existing and existing:IsA("Folder") then
		remotesFolder = existing
	else
		local folder = Instance.new("Folder")
		folder.Name = NetworkConstants.REMOTES_FOLDER_NAME
		folder.Parent = ReplicatedStorage
		remotesFolder = folder
	end

	assert(remotesFolder ~= nil, "[NetworkRouter] Failed to initialize Remotes folder")

	for _, definition in pairs(NetworkConstants.CHANNELS) do
		if not channels[definition.name] then
			local remote = createRemoteInstance(definition, remotesFolder :: Folder)
			local limiter = RateLimiter.new(definition.rateLimit.capacity, definition.rateLimit.refillPerSecond)
			channels[definition.name] = {
				definition = definition,
				instance = remote,
				limiter = limiter,
			}
		end
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		for _, entry in pairs(channels) do
			entry.limiter:Reset(player.UserId)
		end
	end)
end

local function requireChannel(channelName: string): ChannelEntry
	local entry = channels[channelName]
	assert(entry ~= nil, `[NetworkRouter] Unknown network channel '{channelName}'`)
	return entry
end

function NetworkRouter.OnEvent(channelName: string, handler: EventHandler, validator: PayloadValidator?)
	local entry = requireChannel(channelName)
	local instance = entry.instance

	if instance:IsA("RemoteEvent") then
		instance.OnServerEvent:Connect(function(player: Player, ...: unknown)
			if not entry.limiter:Consume(player.UserId) then
				return
			end
			if validator and not validator(...) then
				return
			end
			handler(player, ...)
		end)
	elseif instance:IsA("UnreliableRemoteEvent") then
		instance.OnServerEvent:Connect(function(player: Player, ...: unknown)
			if not entry.limiter:Consume(player.UserId) then
				return
			end
			if validator and not validator(...) then
				return
			end
			handler(player, ...)
		end)
	else
		error(`[NetworkRouter] Channel '{channelName}' is not an Event or UnreliableEvent`)
	end
end

function NetworkRouter.OnInvoke(channelName: string, handler: InvokeHandler, validator: PayloadValidator?)
	local entry = requireChannel(channelName)
	local instance = entry.instance
	assert(instance:IsA("RemoteFunction"), `[NetworkRouter] Channel '{channelName}' is not a RemoteFunction`)

	instance.OnServerInvoke = function(player: Player, ...: unknown): ...unknown
		if not entry.limiter:Consume(player.UserId) then
			return nil
		end
		if validator and not validator(...) then
			return nil
		end
		return handler(player, ...)
	end
end

function NetworkRouter.FireClient(channelName: string, player: Player, ...: unknown)
	local entry = requireChannel(channelName)
	local instance = entry.instance
	if instance:IsA("RemoteEvent") then
		instance:FireClient(player, ...)
	elseif instance:IsA("UnreliableRemoteEvent") then
		instance:FireClient(player, ...)
	else
		error(`[NetworkRouter] Channel '{channelName}' cannot FireClient`)
	end
end

function NetworkRouter.FireAllClients(channelName: string, ...: unknown)
	local entry = requireChannel(channelName)
	local instance = entry.instance
	if instance:IsA("RemoteEvent") then
		instance:FireAllClients(...)
	elseif instance:IsA("UnreliableRemoteEvent") then
		instance:FireAllClients(...)
	else
		error(`[NetworkRouter] Channel '{channelName}' cannot FireAllClients`)
	end
end

return NetworkRouter
