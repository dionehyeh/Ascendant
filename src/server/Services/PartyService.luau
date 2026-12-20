--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Net.Remotes)

type RemotesTable = Remotes.RemotesTable

local PartyService = {}

local remotesRef: RemotesTable
local partyMembers: { [string]: { Player } } = {}
local playerParty: { [Player]: string } = {}
local nextPartyId = 1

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

function PartyService.GetCreditRecipients(contributors: { [Player]: boolean }): { Player }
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

function PartyService.Init(remotes: RemotesTable)
	remotesRef = remotes

	Players.PlayerAdded:Connect(function()
		task.defer(broadcastPartySnapshot)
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
end

return PartyService
