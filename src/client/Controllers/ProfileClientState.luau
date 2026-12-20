--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameTypes = require(Shared.Types.GameTypes)
local Remotes = require(Shared.Net.Remotes)

type PlayerProfile = GameTypes.PlayerProfile
type RemotesTable = Remotes.RemotesTable

export type PartySnapshot = { { Id: string, Leader: string, Members: { string } } }

local ProfileClientState = {}

local currentProfile: PlayerProfile? = nil
local currentParties: PartySnapshot = {}
local profileListeners: { (PlayerProfile) -> () } = {}
local partyListeners: { (PartySnapshot) -> () } = {}
local toastListeners: { (string) -> () } = {}

function ProfileClientState.GetProfile(): PlayerProfile?
	return currentProfile
end

function ProfileClientState.GetParties(): PartySnapshot
	return currentParties
end

function ProfileClientState.OnProfile(cb: (PlayerProfile) -> ())
	table.insert(profileListeners, cb)
	if currentProfile then
		cb(currentProfile)
	end
end

function ProfileClientState.OnParty(cb: (PartySnapshot) -> ())
	table.insert(partyListeners, cb)
	cb(currentParties)
end

function ProfileClientState.OnToast(cb: (string) -> ())
	table.insert(toastListeners, cb)
end

function ProfileClientState.Init(remotes: RemotesTable)
	remotes.ProfileSync.OnClientEvent:Connect(function(profile: PlayerProfile)
		currentProfile = profile
		for _, cb in profileListeners do
			cb(profile)
		end
	end)

	remotes.PartyAction.OnClientEvent:Connect(function(kind: string, snapshot: PartySnapshot)
		if kind == "Sync" then
			currentParties = snapshot or {}
			for _, cb in partyListeners do
				cb(currentParties)
			end
		end
	end)

	remotes.NotifyToast.OnClientEvent:Connect(function(message: string)
		for _, cb in toastListeners do
			cb(message)
		end
	end)
end

return ProfileClientState
