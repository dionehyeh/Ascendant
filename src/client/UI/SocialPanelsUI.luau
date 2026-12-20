--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ItemDefs = require(Shared.Definitions.ItemDefs)
local Remotes = require(Shared.Net.Remotes)

local ProfileClientState = require(script.Parent.Parent.Controllers.ProfileClientState)
local UIStyle = require(script.Parent.UIStyle)

type RemotesTable = Remotes.RemotesTable

local SocialPanelsUI = {}

local WAYSTONES = {
	{
		Id = "OutpostWaystone",
		Name = "Verdant Outpost Plaza",
		Desc = "Guild Hall, Forge, Alchemy, Enchanting & Lyra's Market",
	},
	{
		Id = "FrostWaystone",
		Name = "Frostfang Ridge",
		Desc = "Frost Sentinels, Astral Crystals & Chrono Titan Bluff",
	},
	{
		Id = "EmberWaystone",
		Name = "Emberpeak Caldera",
		Desc = "Caldera Ashhounds, Iron Veins & Shadow Altar",
	},
}

local HOUSING_NAMES = {
	"Tier 1: Adventurer Campfire",
	"Tier 2: Timber Sanctuary Cabin",
	"Tier 3: Celestial Astral Manor",
}

function SocialPanelsUI.RenderParty(scroll: ScrollingFrame, remotes: RemotesTable)
	local addRow = UIStyle.AddRow
	addRow(
		scroll,
		1,
		"Form New Party",
		"Share enemy XP, Aurels, and quest credit with party allies.",
		"Create",
		function()
			remotes.PartyAction:FireServer("Create")
		end
	)
	addRow(
		scroll,
		2,
		"Leave Current Party",
		"Return to solo progression credit.",
		"Leave",
		function()
			remotes.PartyAction:FireServer("Leave")
		end
	)
	for idx, p in ProfileClientState.GetParties() do
		addRow(
			scroll,
			2 + idx,
			string.format("Party %s (Leader: %s)", p.Id, p.Leader),
			"Members: " .. table.concat(p.Members, ", "),
			"Join",
			function()
				remotes.PartyAction:FireServer("Join", p.Id)
			end
		)
	end
end

function SocialPanelsUI.RenderGuilds(scroll: ScrollingFrame, remotes: RemotesTable)
	local addRow = UIStyle.AddRow
	local profile = ProfileClientState.GetProfile()
	local snap = ProfileClientState.GetGuildSnapshot()
	local order = 1

	for _, f in snap.Factions do
		local active = profile and profile.FactionId == f.Id
		addRow(
			scroll,
			order,
			"Faction: " .. f.Name,
			f.Bonus,
			if active then "Aligned" else "Align",
			if active
				then nil
				else function()
					remotes.GuildAction:FireServer("SetFaction", f.Id)
				end,
			nil,
			nil,
			f.Color
		)
		order += 1
	end

	local myName = Players.LocalPlayer.Name
	addRow(
		scroll,
		order,
		"Found New Guild (" .. myName .. " Order)",
		"Creates a Guild under your chosen Faction for territory control.",
		"Found",
		function()
			remotes.GuildAction:FireServer(
				"CreateGuild",
				myName .. " Order",
				if profile then profile.FactionId else nil
			)
		end
	)
	order += 1

	for _, t in snap.Territories do
		addRow(scroll, order, "Territory: " .. t.Name, "Controlled by: " .. t.OwnerGuild, nil, nil)
		order += 1
	end

	for _, g in snap.Guilds do
		local inGuild = profile and profile.GuildId == g.Id
		addRow(
			scroll,
			order,
			string.format("Guild: %s (Lv.%d)", g.Name, g.Level),
			"Members: " .. table.concat(g.Members, ", "),
			if inGuild then "Joined" else "Join",
			if inGuild
				then nil
				else function()
					remotes.GuildAction:FireServer("JoinGuild", g.Id)
				end
		)
		order += 1
	end
end

function SocialPanelsUI.RenderTrade(scroll: ScrollingFrame, remotes: RemotesTable)
	local addRow = UIStyle.AddRow
	local session = ProfileClientState.GetTradeSession()
	local localName = Players.LocalPlayer.Name
	local profile = ProfileClientState.GetProfile()

	if not session then
		local order = 1
		local found = false
		for _, p in Players:GetPlayers() do
			if p ~= Players.LocalPlayer then
				found = true
				addRow(
					scroll,
					order,
					"Trade with " .. p.Name,
					"Atomic server-validated item & Aurels swap.",
					"Request",
					function()
						remotes.PlayerTrade:FireServer("Request", p.Name)
					end
				)
				order += 1
			end
		end
		if not found then
			addRow(
				scroll,
				1,
				"No Other Players Online",
				"Start a 2-player Local Server in Studio to test Player Trade.",
				nil,
				nil
			)
		end
		return
	end

	local isA = session.NameA == localName
	local myOffer = if isA then session.OfferA else session.OfferB
	local otherOffer = if isA then session.OfferB else session.OfferA
	local otherName = if isA then session.NameB else session.NameA

	local function fmtOffer(offer: any): string
		local parts = { tostring(offer.Aurels or 0) .. "A" }
		for itemId, qty in offer.Items do
			local item = ItemDefs[itemId]
			table.insert(parts, string.format("%s x%d", if item then item.Name else itemId, qty))
		end
		return table.concat(parts, ", ")
			.. (
				if offer.Confirmed
					then " [CONFIRMED]"
					elseif offer.Locked then " [LOCKED]"
					else " [OPEN]"
			)
	end

	addRow(
		scroll,
		1,
		"Your Offer",
		fmtOffer(myOffer),
		if myOffer.Locked then "Unlock" else "Lock",
		function()
			remotes.PlayerTrade:FireServer("Lock")
		end,
		"Cancel",
		function()
			remotes.PlayerTrade:FireServer("Cancel")
		end
	)

	addRow(
		scroll,
		2,
		otherName .. "'s Offer",
		fmtOffer(otherOffer),
		if session.OfferA.Locked and session.OfferB.Locked then "Confirm" else nil,
		function()
			remotes.PlayerTrade:FireServer("Confirm")
		end
	)

	addRow(
		scroll,
		3,
		"Offer +25 Aurels",
		"Adds 25 Aurels to your side of the trade.",
		"+25A",
		function()
			remotes.PlayerTrade:FireServer("SetAurels", (myOffer.Aurels or 0) + 25)
		end
	)

	if profile then
		local order = 4
		for itemId, qty in profile.Inventory do
			local item = ItemDefs[itemId]
			if item and qty > 0 and itemId ~= profile.EquippedWeapon then
				addRow(
					scroll,
					order,
					"Offer " .. item.Name,
					"Available: x" .. tostring(qty),
					"+1",
					function()
						remotes.PlayerTrade:FireServer(
							"AddItem",
							itemId,
							(myOffer.Items[itemId] or 0) + 1
						)
					end
				)
				order += 1
			end
		end
	end
end

function SocialPanelsUI.RenderWaystones(
	scroll: ScrollingFrame,
	remotes: RemotesTable,
	closeFn: () -> ()
)
	for i, w in WAYSTONES do
		UIStyle.AddRow(scroll, i, w.Name, w.Desc, "Travel", function()
			remotes.FastTravel:FireServer(w.Id)
			closeFn()
		end)
	end
end

function SocialPanelsUI.RenderHousing(scroll: ScrollingFrame, remotes: RemotesTable)
	local profile = ProfileClientState.GetProfile()
	local tier = if profile then profile.HousingTier else 1
	local currentName = HOUSING_NAMES[tier] or HOUSING_NAMES[1]
	if tier < 3 then
		local nextTier = tier + 1
		local costA = nextTier * 65
		local costOre = nextTier * 2
		UIStyle.AddRow(
			scroll,
			1,
			currentName,
			string.format(
				"Upgrade to %s (%d Aurels, %d Iron Ore)",
				HOUSING_NAMES[nextTier],
				costA,
				costOre
			),
			"Upgrade",
			function()
				remotes.HousingAction:FireServer("Upgrade")
			end
		)
	else
		UIStyle.AddRow(
			scroll,
			1,
			currentName,
			"Maximum Sanctuary Tier reached in Verdant Outpost.",
			"Max",
			nil
		)
	end
end

function SocialPanelsUI.RenderSpire(
	scroll: ScrollingFrame,
	remotes: RemotesTable,
	closeFn: () -> ()
)
	local profile = ProfileClientState.GetProfile()
	local highest = if profile then profile.HighestSpireFloor else 0
	local nextFloor = highest + 1
	UIStyle.AddRow(
		scroll,
		1,
		"Abyssal Spire — Highest Cleared: Floor " .. tostring(highest),
		"Escalating solo/party boss trial with bonus XP and Aurels.",
		"Floor " .. tostring(nextFloor),
		function()
			remotes.SpireAction:FireServer("StartFloor", nextFloor)
			closeFn()
		end
	)
	if highest >= 1 then
		UIStyle.AddRow(scroll, 2, "Replay Floor 1", "Warm-up trial floor.", "Enter F1", function()
			remotes.SpireAction:FireServer("StartFloor", 1)
			closeFn()
		end)
	end
end

return SocialPanelsUI
