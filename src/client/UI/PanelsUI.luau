--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClassDefs = require(Shared.Definitions.ClassDefs)
local CombatTuning = require(Shared.Config.CombatTuning)
local EnchantDefs = require(Shared.Definitions.EnchantDefs)
local ItemDefs = require(Shared.Definitions.ItemDefs)
local QuestDefs = require(Shared.Definitions.QuestDefs)
local RaceDefs = require(Shared.Definitions.RaceDefs)
local RecipeDefs = require(Shared.Definitions.RecipeDefs)
local Remotes = require(Shared.Net.Remotes)
local TalentDefs = require(Shared.Definitions.TalentDefs)
local TitleDefs = require(Shared.Definitions.TitleDefs)

local ProfileClientState = require(script.Parent.Parent.Controllers.ProfileClientState)
local SocialPanelsUI = require(script.Parent.SocialPanelsUI)
local UIStyle = require(script.Parent.UIStyle)

type RemotesTable = Remotes.RemotesTable
type PanelKind =
	"Gear"
	| "Forge"
	| "Alchemy"
	| "Enchant"
	| "Classes"
	| "Shop"
	| "Quests"
	| "Party"
	| "Guild"
	| "Trade"
	| "Waystones"
	| "Housing"
	| "Spire"

local PanelsUI = {}

local function getAvailableTalentPoints(profile: any): number
	local spent = 0
	for _, r in profile.Talents do
		spent += r
	end
	return math.max(0, (profile.Level - 1) - spent)
end

local function buildRacePicker(screen: ScreenGui, remotes: RemotesTable): Frame
	local modal = Instance.new("Frame")
	modal.Size = UDim2.fromOffset(486, 275)
	modal.AnchorPoint = Vector2.new(0.5, 0.5)
	modal.Position = UDim2.fromScale(0.5, 0.5)
	modal.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
	modal.Visible = false
	modal.ZIndex = 20
	modal.Parent = screen
	UIStyle.StylePanel(modal, 12, Color3.fromRGB(100, 215, 255))

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, -24, 0, 38)
	header.Position = UDim2.fromOffset(12, 8)
	header.BackgroundTransparency = 1
	header.Font = Enum.Font.GothamBold
	header.TextSize = 15
	header.TextColor3 = Color3.fromRGB(120, 232, 255)
	header.Text = "CHOOSE YOUR LINEAGE — ASCENDANT: REALMS OF ETERNITY"
	header.ZIndex = 21
	header.Parent = modal

	for i, race in RaceDefs.List do
		local card = Instance.new("Frame")
		card.Size = UDim2.fromOffset(148, 206)
		card.Position = UDim2.fromOffset(12 + (i - 1) * 156, 54)
		card.BackgroundColor3 = Color3.fromRGB(22, 28, 40)
		card.ZIndex = 21
		card.Parent = modal
		UIStyle.AddCorner(card, 8)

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
		desc.Size = UDim2.new(1, -12, 0, 120)
		desc.Position = UDim2.fromOffset(6, 36)
		desc.BackgroundTransparency = 1
		desc.TextWrapped = true
		desc.TextYAlignment = Enum.TextYAlignment.Top
		desc.Font = Enum.Font.Gotham
		desc.TextSize = 11
		desc.TextColor3 = Color3.fromRGB(220, 232, 244)
		desc.Text = string.format(
			"%s\n\nTrait: %s\n\nLv.4 Evo: %s",
			race.Lore,
			race.BonusText,
			race.EvolvedName
		)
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
		UIStyle.AddCorner(pick, 6)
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
	toast.Size = UDim2.fromOffset(500, 32)
	toast.AnchorPoint = Vector2.new(0.5, 0)
	toast.Position = UDim2.new(0.5, 0, 0, 50)
	toast.BackgroundColor3 = Color3.fromRGB(16, 26, 38)
	toast.BackgroundTransparency = 0.08
	toast.Font = Enum.Font.GothamBold
	toast.TextSize = 13
	toast.TextColor3 = Color3.fromRGB(110, 238, 255)
	toast.Visible = false
	toast.Parent = screen
	UIStyle.StylePanel(toast, 8, Color3.fromRGB(85, 200, 245))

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
	panel.Size = UDim2.fromOffset(490, 370)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.48)
	panel.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
	panel.Visible = false
	panel.Parent = screen
	UIStyle.StylePanel(panel, 10, Color3.fromRGB(92, 186, 235))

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
	UIStyle.AddCorner(closeBtn, 6)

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

	local function closePanel()
		activePanel = nil
		panel.Visible = false
	end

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
				UIStyle.AddRow(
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
					end,
					nil,
					nil,
					UIStyle.RarityColors[result.Rarity]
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
		UIStyle.ClearChildren(scroll)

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
					if item.Kind == "Weapon" or item.Kind == "Armor" then
						local equipped = profile.EquippedWeapon == itemId
							or profile.EquippedArmor == itemId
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
					UIStyle.AddRow(
						scroll,
						order,
						string.format("%s x%d", item.Name, count),
						item.Description,
						btnLabel,
						cb,
						nil,
						nil,
						UIStyle.RarityColors[item.Rarity]
					)
					order += 1
				end
			end
		elseif activePanel == "Forge" then
			renderRecipes("Smithing")
		elseif activePanel == "Alchemy" then
			renderRecipes("Alchemy")
		elseif activePanel == "Enchant" then
			titleBar.Text = if profile
				then string.format("Runic Enchanting [N] · Lv.%d", profile.EnchantingLevel)
				else "Runic Enchanting [N]"
			for i, e in EnchantDefs.List do
				local owned = if profile then (profile.Inventory[e.IngredientId] or 0) else 0
				local active = profile and profile.WeaponEnchant == e.Id
				UIStyle.AddRow(
					scroll,
					i,
					e.Name .. (if active then " [ACTIVE]" else ""),
					string.format(
						"%s (%s %d/%d, %dA)",
						e.Description,
						ItemDefs[e.IngredientId].Name,
						owned,
						e.IngredientCount,
						e.AurelsCost
					),
					if active then "Active" else "Imbue",
					if active
						then nil
						else function()
							remotes.EnchantWeapon:FireServer(e.Id)
						end,
					nil,
					nil,
					e.GlowColor
				)
			end
		elseif activePanel == "Classes" then
			local pts = if profile then getAvailableTalentPoints(profile) else 0
			titleBar.Text = string.format("Classes, Talents & Titles [K] · %d Talent Pts", pts)
			local order = 1
			if profile then
				local race = RaceDefs.ById[profile.RaceId]
				local evoText = if profile.RaceEvolved
					then ("EVOLVED: " .. race.EvolvedName .. " — " .. race.EvolvedBonusText)
					else string.format(
						"Evolve %s -> %s (Requires Lv.%d)",
						race.Name,
						race.EvolvedName,
						CombatTuning.Progression.EvolutionRequiredLevel
					)
				UIStyle.AddRow(
					scroll,
					order,
					"Lineage Evolution",
					evoText,
					if profile.RaceEvolved then "Max" else "Evolve",
					if profile.RaceEvolved
						then nil
						else function()
							remotes.EvolveRace:FireServer()
						end,
					nil,
					nil,
					race.AccentColor
				)
				order += 1
			end
			for _, tal in TalentDefs.List do
				local cur = if profile then (profile.Talents[tal.Id] or 0) else 0
				local maxed = cur >= tal.MaxRank
				UIStyle.AddRow(
					scroll,
					order,
					string.format("Talent: %s (%d/%d)", tal.Name, cur, tal.MaxRank),
					tal.Description,
					if maxed then "Max" elseif pts > 0 then "+1 Pt" else nil,
					if not maxed and pts > 0
						then function()
							remotes.UpgradeTalent:FireServer(tal.Id)
						end
						else nil,
					nil,
					nil,
					tal.Color
				)
				order += 1
			end
			for _, cls in ClassDefs.List do
				local unlocked = profile and profile.UnlockedClasses[cls.Id] == true
				local active = profile and profile.ActiveClassId == cls.Id
				local sub = if unlocked then cls.Description else ("LOCKED — " .. cls.UnlockHint)
				local btnText = if active then "Active" elseif unlocked then "Switch" else nil
				UIStyle.AddRow(
					scroll,
					order,
					string.format("%s [%s]", cls.Name, cls.Rarity),
					sub,
					btnText,
					if unlocked and not active
						then function()
							remotes.SwitchClass:FireServer(cls.Id)
						end
						else nil,
					nil,
					nil,
					cls.AccentColor
				)
				order += 1
			end
			for _, t in TitleDefs.List do
				local unlocked = profile and profile.UnlockedTitles[t.Id] == true
				local eq = profile and profile.EquippedTitle == t.Id
				UIStyle.AddRow(
					scroll,
					order,
					"Title: [" .. t.Name .. "]",
					t.RequirementText,
					if eq then "Equipped" elseif unlocked then "Equip" else nil,
					if unlocked and not eq
						then function()
							remotes.EquipTitle:FireServer(t.Id)
						end
						else nil,
					nil,
					nil,
					t.Color
				)
				order += 1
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
					UIStyle.AddRow(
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
							else nil,
						UIStyle.RarityColors[item.Rarity]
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
				UIStyle.AddRow(
					scroll,
					i,
					quest.Title .. " · " .. status,
					quest.ObjectiveText,
					nil,
					nil
				)
			end
		elseif activePanel == "Party" then
			titleBar.Text = "Party [P]"
			SocialPanelsUI.RenderParty(scroll, remotes)
		elseif activePanel == "Guild" then
			titleBar.Text = "Guilds, Factions & Territory [G]"
			SocialPanelsUI.RenderGuilds(scroll, remotes)
		elseif activePanel == "Trade" then
			titleBar.Text = "Player Trade Escrow [Y]"
			SocialPanelsUI.RenderTrade(scroll, remotes)
		elseif activePanel == "Waystones" then
			titleBar.Text = "Waystone Fast Travel [T]"
			SocialPanelsUI.RenderWaystones(scroll, remotes, closePanel)
		elseif activePanel == "Housing" then
			titleBar.Text = "Player Sanctuary Plot [H]"
			SocialPanelsUI.RenderHousing(scroll, remotes)
		elseif activePanel == "Spire" then
			titleBar.Text = "Abyssal Spire Trial"
			SocialPanelsUI.RenderSpire(scroll, remotes, closePanel)
		end
	end

	local function togglePanel(kind: PanelKind)
		activePanel = if activePanel == kind then nil else kind
		render()
	end

	closeBtn.Activated:Connect(closePanel)

	local rail = Instance.new("Frame")
	rail.Size = UDim2.fromOffset(396, 134)
	rail.AnchorPoint = Vector2.new(1, 0)
	rail.Position = UDim2.new(1, -16, 0, 58)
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
		{ Kind = "Enchant", Label = "Enchant [N]", Key = Enum.KeyCode.N },
		{ Kind = "Classes", Label = "Class [K]", Key = Enum.KeyCode.K },
		{ Kind = "Shop", Label = "Shop [M]", Key = Enum.KeyCode.M },
		{ Kind = "Quests", Label = "Quests [J]", Key = Enum.KeyCode.J },
		{ Kind = "Party", Label = "Party [P]", Key = Enum.KeyCode.P },
		{ Kind = "Guild", Label = "Guild [G]", Key = Enum.KeyCode.G },
		{ Kind = "Trade", Label = "Trade [Y]", Key = Enum.KeyCode.Y },
		{ Kind = "Waystones", Label = "Travel [T]", Key = Enum.KeyCode.T },
		{ Kind = "Housing", Label = "House [H]", Key = Enum.KeyCode.H },
	}

	for _, entry in buttons do
		local btn = Instance.new("TextButton")
		btn.BackgroundColor3 = Color3.fromRGB(20, 26, 38)
		btn.BackgroundTransparency = 0.1
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 11
		btn.TextColor3 = Color3.fromRGB(215, 232, 248)
		btn.Text = entry.Label
		btn.Parent = rail
		UIStyle.AddCorner(btn, 6)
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
	ProfileClientState.OnGuild(function()
		if activePanel == "Guild" then
			render()
		end
	end)
	ProfileClientState.OnTrade(function(session)
		if session and not activePanel then
			activePanel = "Trade"
		end
		if activePanel == "Trade" then
			render()
		end
	end)
	ProfileClientState.OnToast(function(msg: string)
		local map: { [string]: PanelKind } = {
			OPEN_FORGE = "Forge",
			OPEN_ALCHEMY = "Alchemy",
			OPEN_ENCHANT = "Enchant",
			OPEN_SHOP = "Shop",
			OPEN_GUILD = "Guild",
			OPEN_WAYSTONES = "Waystones",
			OPEN_HOUSING = "Housing",
			OPEN_SPIRE = "Spire",
		}
		if map[msg] then
			activePanel = map[msg]
			render()
		else
			showToast(msg)
		end
	end)
end

return PanelsUI
