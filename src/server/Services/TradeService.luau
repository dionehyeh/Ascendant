--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ItemDefs = require(Shared.Definitions.ItemDefs)
local Remotes = require(Shared.Net.Remotes)

local ProfileStoreService = require(script.Parent.Parent.Persistence.ProfileStoreService)

type RemotesTable = Remotes.RemotesTable

type TradeOffer = {
	Items: { [string]: number },
	Aurels: number,
	Locked: boolean,
	Confirmed: boolean,
}

type TradeSession = {
	Id: string,
	PlayerA: Player,
	PlayerB: Player,
	OfferA: TradeOffer,
	OfferB: TradeOffer,
}

local TradeService = {}

local remotesRef: RemotesTable
local playerSession: { [Player]: TradeSession } = {}
local nextSessionId = 1

local function emptyOffer(): TradeOffer
	return {
		Items = {},
		Aurels = 0,
		Locked = false,
		Confirmed = false,
	}
end

local function syncSession(session: TradeSession)
	local payload = {
		Id = session.Id,
		NameA = session.PlayerA.Name,
		NameB = session.PlayerB.Name,
		OfferA = session.OfferA,
		OfferB = session.OfferB,
	}
	remotesRef.PlayerTrade:FireClient(session.PlayerA, "Sync", payload)
	remotesRef.PlayerTrade:FireClient(session.PlayerB, "Sync", payload)
end

local function closeSession(session: TradeSession, reason: string)
	playerSession[session.PlayerA] = nil
	playerSession[session.PlayerB] = nil
	if session.PlayerA.Parent then
		remotesRef.PlayerTrade:FireClient(session.PlayerA, "Closed", reason)
	end
	if session.PlayerB.Parent then
		remotesRef.PlayerTrade:FireClient(session.PlayerB, "Closed", reason)
	end
end

local function validateOfferOwnership(player: Player, offer: TradeOffer): boolean
	local profile = ProfileStoreService.Get(player)
	if not profile or offer.Aurels < 0 or profile.Aurels < offer.Aurels then
		return false
	end
	for itemId, qty in offer.Items do
		if qty < 0 or (profile.Inventory[itemId] or 0) < qty then
			return false
		end
		if itemId == profile.EquippedWeapon and (profile.Inventory[itemId] or 0) - qty < 1 then
			return false
		end
	end
	return true
end

local function applyAtomicTransfer(session: TradeSession)
	if
		not validateOfferOwnership(session.PlayerA, session.OfferA)
		or not validateOfferOwnership(session.PlayerB, session.OfferB)
	then
		closeSession(session, "Trade failed validation (inventory changed).")
		return
	end

	local profA = ProfileStoreService.Get(session.PlayerA)
	local profB = ProfileStoreService.Get(session.PlayerB)
	if not profA or not profB then
		closeSession(session, "Trade cancelled.")
		return
	end

	profA.Aurels = profA.Aurels - session.OfferA.Aurels + session.OfferB.Aurels
	profB.Aurels = profB.Aurels - session.OfferB.Aurels + session.OfferA.Aurels

	for itemId, qty in session.OfferA.Items do
		profA.Inventory[itemId] -= qty
		profB.Inventory[itemId] = (profB.Inventory[itemId] or 0) + qty
	end
	for itemId, qty in session.OfferB.Items do
		profB.Inventory[itemId] -= qty
		profA.Inventory[itemId] = (profA.Inventory[itemId] or 0) + qty
	end

	ProfileStoreService.Sync(session.PlayerA)
	ProfileStoreService.Sync(session.PlayerB)
	remotesRef.NotifyToast:FireClient(session.PlayerA, "Trade completed!")
	remotesRef.NotifyToast:FireClient(session.PlayerB, "Trade completed!")
	closeSession(session, "Completed")
end

function TradeService.Init(remotes: RemotesTable)
	remotesRef = remotes

	Players.PlayerRemoving:Connect(function(player: Player)
		local s = playerSession[player]
		if s then
			closeSession(s, player.Name .. " disconnected.")
		end
	end)

	remotes.PlayerTrade.OnServerEvent:Connect(
		function(player: Player, action: unknown, arg1: unknown, arg2: unknown)
			if action == "Request" and typeof(arg1) == "string" then
				if playerSession[player] then
					return
				end
				local target = Players:FindFirstChild(arg1)
				if
					not target
					or not target:IsA("Player")
					or target == player
					or playerSession[target]
				then
					remotes.NotifyToast:FireClient(player, "Player unavailable for trade.")
					return
				end
				local session: TradeSession = {
					Id = "T" .. tostring(nextSessionId),
					PlayerA = player,
					PlayerB = target,
					OfferA = emptyOffer(),
					OfferB = emptyOffer(),
				}
				nextSessionId += 1
				playerSession[player] = session
				playerSession[target] = session
				remotes.NotifyToast:FireClient(
					target,
					player.Name .. " opened a Trade [T/Trade] with you!"
				)
				syncSession(session)
				return
			end

			local session = playerSession[player]
			if not session then
				return
			end

			local isA = session.PlayerA == player
			local myOffer = if isA then session.OfferA else session.OfferB

			if action == "Cancel" then
				closeSession(session, "Trade cancelled.")
			elseif
				action == "AddItem"
				and typeof(arg1) == "string"
				and typeof(arg2) == "number"
			then
				if myOffer.Locked or not ItemDefs[arg1] then
					return
				end
				local qty = math.max(0, math.floor(arg2))
				myOffer.Items[arg1] = if qty > 0 then qty else nil
				session.OfferA.Confirmed = false
				session.OfferB.Confirmed = false
				if validateOfferOwnership(player, myOffer) then
					syncSession(session)
				else
					myOffer.Items[arg1] = nil
					remotes.NotifyToast:FireClient(player, "Insufficient unequipped quantity.")
				end
			elseif action == "SetAurels" and typeof(arg1) == "number" then
				if myOffer.Locked then
					return
				end
				myOffer.Aurels = math.max(0, math.floor(arg1))
				session.OfferA.Confirmed = false
				session.OfferB.Confirmed = false
				if validateOfferOwnership(player, myOffer) then
					syncSession(session)
				else
					myOffer.Aurels = 0
					remotes.NotifyToast:FireClient(player, "Not enough Aurels.")
				end
			elseif action == "Lock" then
				myOffer.Locked = not myOffer.Locked
				myOffer.Confirmed = false
				syncSession(session)
			elseif action == "Confirm" then
				if not session.OfferA.Locked or not session.OfferB.Locked then
					remotes.NotifyToast:FireClient(player, "Both players must Lock first.")
					return
				end
				myOffer.Confirmed = true
				if session.OfferA.Confirmed and session.OfferB.Confirmed then
					applyAtomicTransfer(session)
				else
					syncSession(session)
				end
			end
		end
	)
end

return TradeService
