--!strict
--[[
	NetworkClient
	Client-side accessor for server-created Remotes under ReplicatedStorage.Remotes.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local NetworkConstants = require(Shared.Constants.NetworkConstants)

local NetworkClient = {
	Name = "NetworkClient",
	Dependencies = {},
}

local remotesFolder: Folder? = nil

function NetworkClient:Init()
	local folder = ReplicatedStorage:WaitForChild(NetworkConstants.REMOTES_FOLDER_NAME)
	assert(folder:IsA("Folder"), "[NetworkClient] ReplicatedStorage.Remotes must be a Folder")
	remotesFolder = folder
end

local function requireRemote(channelName: string): Instance
	assert(remotesFolder ~= nil, "[NetworkClient] NetworkClient not initialized")
	local remote = (remotesFolder :: Folder):WaitForChild(channelName)
	return remote
end

function NetworkClient.GetEvent(channelName: string): RemoteEvent
	local remote = requireRemote(channelName)
	assert(remote:IsA("RemoteEvent"), `[NetworkClient] '{channelName}' is not a RemoteEvent`)
	return remote
end

function NetworkClient.GetUnreliableEvent(channelName: string): UnreliableRemoteEvent
	local remote = requireRemote(channelName)
	assert(remote:IsA("UnreliableRemoteEvent"), `[NetworkClient] '{channelName}' is not an UnreliableRemoteEvent`)
	return remote
end

function NetworkClient.FireServer(channelName: string, ...: unknown)
	local remote = requireRemote(channelName)
	if remote:IsA("RemoteEvent") then
		remote:FireServer(...)
	elseif remote:IsA("UnreliableRemoteEvent") then
		remote:FireServer(...)
	else
		error(`[NetworkClient] Channel '{channelName}' cannot FireServer`)
	end
end

function NetworkClient.InvokeServer(channelName: string, ...: unknown): ...unknown
	local remote = requireRemote(channelName)
	assert(remote:IsA("RemoteFunction"), `[NetworkClient] '{channelName}' is not a RemoteFunction`)
	return remote:InvokeServer(...)
end

return NetworkClient
