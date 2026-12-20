--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Net.Remotes)

local ProfileStoreService = require(script.Parent.Parent.Persistence.ProfileStoreService)

type RemotesTable = Remotes.RemotesTable

export type GuildRecord = {
	Id: string,
	Name: string,
	FactionId: string,
	LeaderName: string,
	Level: number,
	XP: number,
	Members: { string },
}

local FACTIONS: { { Id: string, Name: string, Color: Color3, Bonus: string } } = {
	{
		Id = "DawnVanguard",
		Name = "Vanguard of Dawn",
		Color = Color3.fromRGB(255, 190, 72),
		Bonus = "+10% Combat XP",
	},
	{
		Id = "ArcaneConcord",
		Name = "Arcane Concord",
		Color = Color3.fromRGB(88, 215, 255),
		Bonus = "+10% Skill Mastery",
	},
	{
		Id = "IronSyndicate",
		Name = "Iron Syndicate",
		Color = Color3.fromRGB(220, 110, 88),
		Bonus = "+10% Aurels Loot",
	},
}

local PartyGuildService = {}

local remotesRef: RemotesTable
local partyMembers: { [string]: { Player } } = {}
local playerParty: { [Player]: string } = {}
local nextPartyId = 1

local guilds: { [string]: GuildRecord } = {}
local nextGuildId = 1

local territories: { [string]: { Id: string, Name: string, OwnerGuild: string, FactionId: string } } =
	{
		ShrineBastion = {
			Id = "ShrineBastion",
			Name = "Shrine Bastion",
			OwnerGuild = "Unclaimed",
			FactionId = "",
		},
		FrostfangWatch = {
			Id = "FrostfangWatch",
			Name = "Frostfang Watch",
			OwnerGuild = "Unclaimed",
			FactionId = "",
		},
	}

local function broadcastPartySnapshot()
	local snapshot: { { Id: string, Leader: string, Members: { string } } } = {}
	for partyId, members in partyMembers do
		local names: { string } = {}
		for _, member in members do
			if member.Parent then
				table.insert(names, member.Name)
			end
		end
		if #names > 0 then
			table.insert(snapshot, {
				Id = partyId,
				Leader = names[1],
				Members = names,
			})
		end
	end
	remotesRef.PartyAction:FireAllClients("Sync", snapshot)
end

local function broadcastGuildSnapshot()
	local guildList: { GuildRecord } = {}
	for _, g in guilds do
		table.insert(guildList, g)
	end
	local terrList: { { Id: string, Name: string, OwnerGuild: string, FactionId: string } } = {}
	for _, t in territories do
		table.insert(terrList, t)
	end
	remotesRef.GuildAction:FireAllClients("Sync", {
		Guilds = guildList,
		Territories = terrList,
		Factions = FACTIONS,
	})
end

local function leaveCurrentParty(player: Player)
	local partyId = playerParty[player]
	if not partyId then
		return
	end
	playerParty[player] = nil
	local members = partyMembers[partyId]
	if members then
		local idx = table.find(members, player)
		if idx then
			table.remove(members, idx)
		end
		if #members == 0 then
			partyMembers[partyId] = nil
		end
	end
end

local function getFactionColor(factionId: string): Color3
	for _, f in FACTIONS do
		if f.Id == factionId then
			return f.Color
		end
	end
	return Color3.fromRGB(190, 196, 208)
end

function PartyGuildService.GetCreditRecipients(contributors: { [Player]: boolean }): { Player }
	local seen: { [Player]: boolean } = {}
	local out: { Player } = {}

	local function addPlayer(p: Player)
		if p.Parent and not seen[p] then
			seen[p] = true
			table.insert(out, p)
		end
	end

	for contributor in contributors do
		addPlayer(contributor)
		local partyId = playerParty[contributor]
		if partyId and partyMembers[partyId] then
			for _, member in partyMembers[partyId] do
				addPlayer(member)
			end
		end
	end

	return out
end

function PartyGuildService.ClaimTerritory(player: Player, territoryId: string)
	local terr = territories[territoryId]
	local profile = ProfileStoreService.Get(player)
	if not terr or not profile then
		return
	end

	local guild = if profile.GuildId then guilds[profile.GuildId] else nil
	local ownerName = if guild then guild.Name else (player.Name .. "'s Banner")
	local factionId = if guild
		then guild.FactionId
		elseif profile.FactionId then profile.FactionId
		else "DawnVanguard"

	terr.OwnerGuild = ownerName
	terr.FactionId = factionId

	local outpost = Workspace:FindFirstChild("VerdantOutpost")
	local flag = if outpost then outpost:FindFirstChild(territoryId .. "_Flag") else nil
	if flag and flag:IsA("BasePart") then
		flag.Color = getFactionColor(factionId)
	end

	remotesRef.NotifyToast:FireAllClients(string.format("%s claimed %s!", ownerName, terr.Name))
	broadcastGuildSnapshot()
end

function PartyGuildService.GrantGuildXP(player: Player, amount: number)
	local profile = ProfileStoreService.Get(player)
	if not profile or not profile.GuildId or not guilds[profile.GuildId] then
		return
	end
	local guild = guilds[profile.GuildId]
	guild.XP += amount
	local req = 250 * guild.Level
	if guild.XP >= req then
		guild.XP -= req
		guild.Level += 1
		remotesRef.NotifyToast:FireAllClients(
			string.format("Guild %s reached Level %d!", guild.Name, guild.Level)
		)
	end
	broadcastGuildSnapshot()
end

function PartyGuildService.TogglePvp(player: Player)
	local current = player:GetAttribute("PvpOptIn") == true
	local nextState = not current
	player:SetAttribute("PvpOptIn", nextState)
	remotesRef.NotifyToast:FireClient(
		player,
		if nextState then "Duel PvP ENABLED (Aetherial Ring)" else "Duel PvP DISABLED (Safe PvE)"
	)
end

function PartyGuildService.ArePvpOpponents(a: Player, b: Player): boolean
	if a == b then
		return false
	end
	if a:GetAttribute("PvpOptIn") ~= true or b:GetAttribute("PvpOptIn") ~= true then
		return false
	end
	local pa = playerParty[a]
	if pa and pa == playerParty[b] then
		return false
	end
	return true
end

function PartyGuildService.Init(remotes: RemotesTable)
	remotesRef = remotes

	Players.PlayerAdded:Connect(function()
		task.defer(function()
			broadcastPartySnapshot()
			broadcastGuildSnapshot()
		end)
	end)

	Players.PlayerRemoving:Connect(function(player: Player)
		leaveCurrentParty(player)
		broadcastPartySnapshot()
	end)

	remotes.PartyAction.OnServerEvent:Connect(
		function(player: Player, action: unknown, targetPartyId: unknown)
			if action == "Create" then
				leaveCurrentParty(player)
				local partyId = "P" .. tostring(nextPartyId)
				nextPartyId += 1
				partyMembers[partyId] = { player }
				playerParty[player] = partyId
				remotes.NotifyToast:FireClient(player, "Party created (" .. partyId .. ")")
				broadcastPartySnapshot()
			elseif action == "Join" and typeof(targetPartyId) == "string" then
				local members = partyMembers[targetPartyId]
				if not members or #members >= 4 then
					return
				end
				leaveCurrentParty(player)
				table.insert(members, player)
				playerParty[player] = targetPartyId
				remotes.NotifyToast:FireClient(player, "Joined party " .. targetPartyId)
				broadcastPartySnapshot()
			elseif action == "Leave" then
				leaveCurrentParty(player)
				remotes.NotifyToast:FireClient(player, "Left party")
				broadcastPartySnapshot()
			end
		end
	)

	remotes.GuildAction.OnServerEvent:Connect(
		function(player: Player, action: unknown, arg1: unknown, arg2: unknown)
			local profile = ProfileStoreService.Get(player)
			if not profile then
				return
			end

			if action == "SetFaction" and typeof(arg1) == "string" then
				for _, f in FACTIONS do
					if f.Id == arg1 then
						profile.FactionId = f.Id
						remotes.NotifyToast:FireClient(
							player,
							"Aligned with " .. f.Name .. " (" .. f.Bonus .. ")"
						)
						ProfileStoreService.Sync(player)
						broadcastGuildSnapshot()
						return
					end
				end
			elseif action == "CreateGuild" and typeof(arg1) == "string" then
				local trimmed = string.sub(arg1, 1, 20)
				if #trimmed < 3 then
					remotes.NotifyToast:FireClient(player, "Guild name needs 3+ characters.")
					return
				end
				local gid = "G" .. tostring(nextGuildId)
				nextGuildId += 1
				local faction = if typeof(arg2) == "string"
					then arg2
					else (profile.FactionId or "DawnVanguard")
				guilds[gid] = {
					Id = gid,
					Name = trimmed,
					FactionId = faction,
					LeaderName = player.Name,
					Level = 1,
					XP = 0,
					Members = { player.Name },
				}
				profile.GuildId = gid
				profile.FactionId = faction
				remotes.NotifyToast:FireClient(player, "Founded Guild: " .. trimmed)
				ProfileStoreService.Sync(player)
				broadcastGuildSnapshot()
			elseif action == "JoinGuild" and typeof(arg1) == "string" and guilds[arg1] then
				local g = guilds[arg1]
				if not table.find(g.Members, player.Name) then
					table.insert(g.Members, player.Name)
				end
				profile.GuildId = arg1
				profile.FactionId = g.FactionId
				remotes.NotifyToast:FireClient(player, "Joined Guild: " .. g.Name)
				ProfileStoreService.Sync(player)
				broadcastGuildSnapshot()
			end
		end
	)

	remotes.PvpToggle.OnServerEvent:Connect(function(player: Player)
		PartyGuildService.TogglePvp(player)
	end)
end

return PartyGuildService
