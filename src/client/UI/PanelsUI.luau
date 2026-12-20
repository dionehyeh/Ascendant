--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClassDefs = require(Shared.Definitions.ClassDefs)
local ItemDefs = require(Shared.Definitions.ItemDefs)
local QuestDefs = require(Shared.Definitions.QuestDefs)
local RaceDefs = require(Shared.Definitions.RaceDefs)
local RecipeDefs = require(Shared.Definitions.RecipeDefs)
local Remotes = require(Shared.Net.Remotes)

local ProfileClientState = require(script.Parent.Parent.Controllers.ProfileClientState)

type RemotesTable = Remotes.RemotesTable
type PanelKind = "Gear" | "Forge" | "Alchemy" | "Classes" | "Shop" | "Quests" | "Party"

local PanelsUI = {}

local function addCorner(parent: GuiObject, radiusPx: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radiusPx)
	corner.Parent = parent
end

local function clearContent(container: ScrollingFrame)
	for _, child in container:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local function addRow(
	parent: ScrollingFrame,
	order: number,
	title: string,
	subtitle: string,
	btnText: string?,
	onClick: (() -> ())?,
	secondBtnText: string?,
	onSecondClick: (() -> ())?
)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -8, 0, 58)
	row.LayoutOrder = order
	row.BackgroundColor3 = Color3.fromRGB(24, 30, 42)
	row.Parent = parent
	addCorner(row, 8)

	local rightPad = if secondBtnText then -194 elseif btnText then -104 else -16
	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1, rightPad, 1, -8)
	text.Position = UDim2.fromOffset(10, 4)
	text.BackgroundTransparency = 1
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.Font = Enum.Font.GothamMedium
	text.TextSize = 12
	text.TextWrapped = true
	text.TextColor3 = Color3.fromRGB(228, 238, 248)
	text.Text = title .. "\n" .. subtitle
	text.Parent = row

	local function makeBtn(label: string, offsetRight: number, color: Color3, cb: () -> ())
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(82, 34)
		btn.AnchorPoint = Vector2.new(1, 0.5)
		btn.Position = UDim2.new(1, offsetRight, 0.5, 0)
		btn.BackgroundColor3 = color
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 12
		btn.TextColor3 = Color3.fromRGB(240, 250, 255)
		btn.Text = label
		btn.Parent = row
		addCorner(btn, 6)
		btn.Activated:Connect(cb)
	end

	if btnText and onClick then
		makeBtn(btnText, -8, Color3.fromRGB(36, 98, 134), onClick)
	end
	if secondBtnText and onSecondClick then
		makeBtn(secondBtnText, -96, Color3.fromRGB(94, 72, 42), onSecondClick)
	end
end

local function buildRacePicker(screen: ScreenGui, remotes: RemotesTable): Frame
	local modal = Instance.new("Frame")
	modal.Size = UDim2.fromOffset(470, 265)
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	modal.Position = UDim2.fromScale(0.5, 0.5)
	modal.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
	modal.BackgroundTransparency = 0.04
	modal.Visible = false
	modal.ZIndex = 20
	modal.Parent = screen
	addCorner(modal, 12)

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, -24, 0, 38)
	header.Position = UDim2.fromOffset(12, 8)
	header.BackgroundTransparency = 1
	header.Font = Enum.Font.GothamBold
	header.TextSize = 16
	header.TextColor3 = Color3.fromRGB(120, 232, 255)
	header.Text = "CHOOSE YOUR LINEAGE — ASCENDANT: REALMS OF ETERNITY"
	header.ZIndex = 21
	header.Parent = modal

	for i, race in RaceDefs.List do
		local card = Instance.new("Frame")
		card.Size = UDim2.fromOffset(142, 198)
		card.Position = UDim2.fromOffset(12 + (i - 1) * 152, 54)
		card.BackgroundColor3 = Color3.fromRGB(22, 28, 40)
		card.ZIndex = 21
		card.Parent = modal
		addCorner(card, 8)

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -12, 0, 26)
		title.Position = UDim2.fromOffset(6, 8)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBold
		title.TextSize = 14
		title.TextColor3 = race.AccentColor
		title.Text = race.Name
		title.ZIndex = 22
		title.Parent = card

		local desc = Instance.new("TextLabel")
		desc.Size = UDim2.new(1, -12, 0, 112)
		desc.Position = UDim2.fromOffset(6, 36)
		desc.BackgroundTransparency = 1
		desc.TextWrapped = true
		desc.TextYAlignment = Enum.TextYAlignment.Top
		desc.Font = Enum.Font.Gotham
		desc.TextSize = 11
		desc.TextColor3 = Color3.fromRGB(220, 232, 244)
		desc.Text = race.Lore .. "\n\nTrait:\n" .. race.BonusText
		desc.ZIndex = 22
		desc.Parent = card

		local pick = Instance.new("TextButton")
		pick.Size = UDim2.new(1, -16, 0, 32)
		pick.Position = UDim2.new(0, 8, 1, -40)
		pick.BackgroundColor3 = Color3.fromRGB(36, 98, 134)
		pick.Font = Enum.Font.GothamBold
		pick.TextSize = 12
		pick.TextColor3 = Color3.fromRGB(240, 250, 255)
		pick.Text = "Select"
		pick.ZIndex = 22
		pick.Parent = card
		addCorner(pick, 6)
		pick.Activated:Connect(function()
			remotes.SelectRace:FireServer(race.Id)
			modal.Visible = false
		end)
	end

	return modal
end

function PanelsUI.Init(screen: ScreenGui, remotes: RemotesTable)
	local activePanel: PanelKind? = nil
	local raceModal = buildRacePicker(screen, remotes)

	local toast = Instance.new("TextLabel")
	toast.Size = UDim2.fromOffset(480, 32)
	toast.AnchorPoint = Vector2.new(0.5, 0)
	toast.Position = UDim2.new(0.5, 0, 0, 50)
	toast.BackgroundColor3 = Color3.fromRGB(16, 26, 38)
	toast.BackgroundTransparency = 0.12
	toast.Font = Enum.Font.GothamBold
	toast.TextSize = 13
	toast.TextColor3 = Color3.fromRGB(110, 238, 255)
	toast.Visible = false
	toast.Parent = screen
	addCorner(toast, 8)

	local toastSeq = 0
	local function showToast(msg: string)
		toastSeq += 1
		local seq = toastSeq
		toast.Text = msg
		toast.Visible = true
		task.delay(3.2, function()
			if toastSeq == seq then
				toast.Visible = false
			end
		end)
	end

	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromOffset(450, 330)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.48)
	panel.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
	panel.BackgroundTransparency = 0.06
	panel.Visible = false
	panel.Parent = screen
	addCorner(panel, 10)

	local titleBar = Instance.new("TextLabel")
	titleBar.Size = UDim2.new(1, -50, 0, 36)
	titleBar.Position = UDim2.fromOffset(12, 6)
	titleBar.BackgroundTransparency = 1
	titleBar.TextXAlignment = Enum.TextXAlignment.Left
	titleBar.Font = Enum.Font.GothamBold
	titleBar.TextSize = 15
	titleBar.TextColor3 = Color3.fromRGB(110, 230, 255)
	titleBar.Parent = panel

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(30, 30)
	closeBtn.AnchorPoint = Vector2.new(1, 0)
	closeBtn.Position = UDim2.new(1, -8, 0, 8)
	closeBtn.BackgroundColor3 = Color3.fromRGB(48, 30, 36)
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 14
	closeBtn.TextColor3 = Color3.fromRGB(255, 195, 195)
	closeBtn.Text = "X"
	closeBtn.Parent = panel
	addCorner(closeBtn, 6)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -20, 1, -54)
	scroll.Position = UDim2.fromOffset(10, 46)
	scroll.BackgroundTransparency = 1
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollBarThickness = 5
	scroll.Parent = panel

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 8)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = scroll

	local function renderRecipes(profession: "Smithing" | "Alchemy")
		local profile = ProfileClientState.GetProfile()
		local profLv = if profile
			then (if profession == "Alchemy" then profile.AlchemyLevel else profile.SmithingLevel)
			else 1
		titleBar.Text = string.format("%s Station · Lv.%d", profession, profLv)
		local order = 1
		for _, recipe in RecipeDefs do
			if recipe.Profession == profession then
				local result = ItemDefs[recipe.ResultItemId]
				local parts: { string } = {}
				for _, ing in recipe.Ingredients do
					local owned = if profile then (profile.Inventory[ing.ItemId] or 0) else 0
					table.insert(
						parts,
						string.format("%s %d/%d", ItemDefs[ing.ItemId].Name, owned, ing.Count)
					)
				end
				addRow(
					scroll,
					order,
					string.format(
						"%s x%d (Req Lv.%d)",
						result.Name,
						recipe.ResultCount,
						recipe.RequiredLevel
					),
					table.concat(parts, " · "),
					if profession == "Alchemy" then "Brew" else "Forge",
					function()
						remotes.CraftRecipe:FireServer(recipe.Id)
					end
				)
				order += 1
			end
		end
	end

	local function render()
		if not activePanel then
			panel.Visible = false
			return
		end
		panel.Visible = true
		clearContent(scroll)

		local profile = ProfileClientState.GetProfile()
		if activePanel == "Gear" then
			titleBar.Text = "Gear & Bag [I]"
			if not profile then
				return
			end
			local order = 1
			for itemId, count in profile.Inventory do
				local item = ItemDefs[itemId]
				if count > 0 and item then
					local btnLabel: string? = nil
					local cb: (() -> ())? = nil
					if item.Kind == "Weapon" then
						local equipped = profile.EquippedWeapon == itemId
						btnLabel = if equipped then "Equipped" else "Equip"
						if not equipped then
							cb = function()
								remotes.EquipItem:FireServer(itemId)
							end
						end
					elseif item.Kind == "Consumable" then
						btnLabel = "Use"
						cb = function()
							remotes.UseItem:FireServer(itemId)
						end
					end
					addRow(
						scroll,
						order,
						string.format("%s x%d", item.Name, count),
						item.Description,
						btnLabel,
						cb
					)
					order += 1
				end
			end
		elseif activePanel == "Forge" then
			renderRecipes("Smithing")
		elseif activePanel == "Alchemy" then
			renderRecipes("Alchemy")
		elseif activePanel == "Classes" then
			titleBar.Text = "Combat Paths & Discovery [K]"
			for i, cls in ClassDefs.List do
				local unlocked = profile and profile.UnlockedClasses[cls.Id] == true
				local active = profile and profile.ActiveClassId == cls.Id
				local sub = if unlocked then cls.Description else ("LOCKED — " .. cls.UnlockHint)
				local btnText = if active then "Active" elseif unlocked then "Switch" else nil
				addRow(
					scroll,
					i,
					string.format("%s [%s]", cls.Name, cls.Rarity),
					sub,
					btnText,
					if unlocked and not active
						then function()
							remotes.SwitchClass:FireServer(cls.Id)
						end
						else nil
				)
			end
		elseif activePanel == "Shop" then
			local aurels = if profile then profile.Aurels else 0
			titleBar.Text = string.format("Merchant Lyra [M] · %d Aurels", aurels)
			local order = 1
			for itemId, item in ItemDefs do
				local owned = if profile then (profile.Inventory[itemId] or 0) else 0
				if item.BuyPrice or (item.SellPrice > 0 and owned > 0) then
					local sub = string.format(
						"Owned: %d · %s%s",
						owned,
						if item.BuyPrice then ("Buy " .. tostring(item.BuyPrice) .. "A ") else "",
						if item.SellPrice > 0
							then ("Sell " .. tostring(item.SellPrice) .. "A")
							else ""
					)
					addRow(
						scroll,
						order,
						item.Name,
						sub,
						if item.BuyPrice then "Buy" else nil,
						if item.BuyPrice
							then function()
								remotes.TradeShop:FireServer("Buy", itemId)
							end
							else nil,
						if item.SellPrice > 0 and owned > 0 then "Sell" else nil,
						if item.SellPrice > 0 and owned > 0
							then function()
								remotes.TradeShop:FireServer("Sell", itemId)
							end
							else nil
					)
					order += 1
				end
			end
		elseif activePanel == "Quests" then
			titleBar.Text = "Quests & Discoveries [J]"
			for i, quest in QuestDefs do
				local done = profile and profile.CompletedQuests[quest.Id] == true
				local prog = if profile then (profile.QuestProgress[quest.Id] or 0) else 0
				local status = if done
					then "COMPLETED"
					else string.format(
						"%d/%d (+%d XP, +%dA)",
						prog,
						quest.RequiredCount,
						quest.RewardXP,
						quest.RewardAurels
					)
				addRow(scroll, i, quest.Title .. " · " .. status, quest.ObjectiveText, nil, nil)
			end
		elseif activePanel == "Party" then
			titleBar.Text = "Party & Multiplayer [P]"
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
	end

	local function togglePanel(kind: PanelKind)
		activePanel = if activePanel == kind then nil else kind
		render()
	end

	closeBtn.Activated:Connect(function()
		activePanel = nil
		render()
	end)

	-- Menu rail pinned under top-right quality button
	local rail = Instance.new("Frame")
	rail.Size = UDim2.fromOffset(396, 66)
	rail.AnchorPoint = Vector2.new(1, 0)
	rail.Position = UDim2.new(1, -16, 0, 60)
	rail.BackgroundTransparency = 1
	rail.Parent = screen

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(94, 28)
	grid.CellPadding = UDim2.fromOffset(6, 6)
	grid.HorizontalAlignment = Enum.HorizontalAlignment.Right
	grid.Parent = rail

	local buttons: { { Kind: PanelKind, Label: string, Key: Enum.KeyCode } } = {
		{ Kind = "Gear", Label = "Bag [I]", Key = Enum.KeyCode.I },
		{ Kind = "Forge", Label = "Forge [C]", Key = Enum.KeyCode.C },
		{ Kind = "Alchemy", Label = "Alchemy [B]", Key = Enum.KeyCode.B },
		{ Kind = "Classes", Label = "Classes [K]", Key = Enum.KeyCode.K },
		{ Kind = "Shop", Label = "Shop [M]", Key = Enum.KeyCode.M },
		{ Kind = "Quests", Label = "Quests [J]", Key = Enum.KeyCode.J },
		{ Kind = "Party", Label = "Party [P]", Key = Enum.KeyCode.P },
	}

	for _, entry in buttons do
		local btn = Instance.new("TextButton")
		btn.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
		btn.BackgroundTransparency = 0.12
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 11
		btn.TextColor3 = Color3.fromRGB(215, 232, 248)
		btn.Text = entry.Label
		btn.Parent = rail
		addCorner(btn, 6)
		btn.Activated:Connect(function()
			togglePanel(entry.Kind)
		end)
	end

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		for _, entry in buttons do
			if input.KeyCode == entry.Key then
				togglePanel(entry.Kind)
				return
			end
		end
	end)

	ProfileClientState.OnProfile(function(profile)
		if not profile.RaceChosen then
			raceModal.Visible = true
		end
		if activePanel then
			render()
		end
	end)
	ProfileClientState.OnParty(function()
		if activePanel == "Party" then
			render()
		end
	end)
	ProfileClientState.OnToast(function(msg: string)
		if msg == "OPEN_FORGE" then
			activePanel = "Forge"
			render()
		elseif msg == "OPEN_ALCHEMY" then
			activePanel = "Alchemy"
			render()
		elseif msg == "OPEN_SHOP" then
			activePanel = "Shop"
			render()
		else
			showToast(msg)
		end
	end)
end

return PanelsUI
