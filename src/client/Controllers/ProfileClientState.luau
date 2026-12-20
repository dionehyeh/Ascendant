--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameTypes = require(Shared.Types.GameTypes)
local Remotes = require(Shared.Net.Remotes)

type PlayerProfile = GameTypes.PlayerProfile
type RemotesTable = Remotes.RemotesTable

export type PartySnapshot = { { Id: string, Leader: string, Members: { string } } }
export type GuildSnapshot = {
	Guilds: {
		{
			Id: string,
			Name: string,
			FactionId: string,
			LeaderName: string,
			Level: number,
			Members: { string },
		}
	},
	Territories: { { Id: string, Name: string, OwnerGuild: string, FactionId: string } },
	Factions: { { Id: string, Name: string, Color: Color3, Bonus: string } },
}

local ProfileClientState = {}

local currentProfile: PlayerProfile? = nil
local currentParties: PartySnapshot = {}
local currentGuilds: GuildSnapshot = { Guilds = {}, Territories = {}, Factions = {} }
local currentTrade: any = nil
local currentWorldEvent = ""

local profileListeners: { (PlayerProfile) -> () } = {}
local partyListeners: { (PartySnapshot) -> () } = {}
local guildListeners: { (GuildSnapshot) -> () } = {}
local tradeListeners: { (any) -> () } = {}
local toastListeners: { (string) -> () } = {}

function ProfileClientState.GetProfile(): PlayerProfile?
	return currentProfile
end

function ProfileClientState.GetParties(): PartySnapshot
	return currentParties
end

function ProfileClientState.GetGuildSnapshot(): GuildSnapshot
	return currentGuilds
end

function ProfileClientState.GetTradeSession(): any
	return currentTrade
end

function ProfileClientState.GetWorldEvent(): string
	return currentWorldEvent
end

function ProfileClientState.GetZoneName(pos: Vector3?): string
	if not pos then
		return "Verdant Outpost"
	end
	if pos.Y > 125 and pos.Z < -140 then
		return "Abyssal Spire Arena"
	elseif pos.Y > 60 and pos.Z < -140 then
		return "Shattered Sanctum (Boss)"
	elseif pos.X > 110 then
		return "Frostfang Ridge"
	elseif pos.X < -110 then
		return "Emberpeak Caldera"
	elseif pos.X > 42 and pos.Z > 22 then
		return "Aetherial Duel Ring"
	elseif pos.Z < -5 then
		return "Ruined Shrine Plaza"
	end
	return "Verdant Outpost"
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

function ProfileClientState.OnGuild(cb: (GuildSnapshot) -> ())
	table.insert(guildListeners, cb)
	cb(currentGuilds)
end

function ProfileClientState.OnTrade(cb: (any) -> ())
	table.insert(tradeListeners, cb)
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

	remotes.GuildAction.OnClientEvent:Connect(function(kind: string, snapshot: GuildSnapshot)
		if kind == "Sync" then
			currentGuilds = snapshot or { Guilds = {}, Territories = {}, Factions = {} }
			for _, cb in guildListeners do
				cb(currentGuilds)
			end
		end
	end)

	remotes.PlayerTrade.OnClientEvent:Connect(function(kind: string, data: any)
		if kind == "Sync" then
			currentTrade = data
		elseif kind == "Closed" then
			currentTrade = nil
		end
		for _, cb in tradeListeners do
			cb(currentTrade)
		end
	end)

	remotes.WorldEventSync.OnClientEvent:Connect(function(banner: string)
		currentWorldEvent = banner or ""
	end)

	remotes.NotifyToast.OnClientEvent:Connect(function(message: string)
		for _, cb in toastListeners do
			cb(message)
		end
	end)
end

return ProfileClientState
