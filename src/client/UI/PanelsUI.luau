--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ItemDefs = require(Shared.Definitions.ItemDefs)
local QuestDefs = require(Shared.Definitions.QuestDefs)
local RecipeDefs = require(Shared.Definitions.RecipeDefs)
local Remotes = require(Shared.Net.Remotes)

local ProfileClientState = require(script.Parent.Parent.Controllers.ProfileClientState)

type RemotesTable = Remotes.RemotesTable
type PanelKind = "Gear" | "Forge" | "Quests" | "Party"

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
	onClick: (() -> ())?
)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -8, 0, 56)
	row.LayoutOrder = order
	row.BackgroundColor3 = Color3.fromRGB(24, 30, 42)
	row.Parent = parent
	addCorner(row, 8)

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1, if btnText then -106 else -16, 1, -8)
	text.Position = UDim2.fromOffset(10, 4)
	text.BackgroundTransparency = 1
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.Font = Enum.Font.GothamMedium
	text.TextSize = 12
	text.TextWrapped = true
	text.TextColor3 = Color3.fromRGB(228, 238, 248)
	text.Text = title .. "\n" .. subtitle
	text.Parent = row

	if btnText and onClick then
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(88, 36)
		btn.AnchorPoint = Vector2.new(1, 0.5)
		btn.Position = UDim2.new(1, -8, 0.5, 0)
		btn.BackgroundColor3 = Color3.fromRGB(36, 98, 134)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 12
		btn.TextColor3 = Color3.fromRGB(240, 250, 255)
		btn.Text = btnText
		btn.Parent = row
		addCorner(btn, 6)
		btn.Activated:Connect(onClick)
	end
end

function PanelsUI.Init(screen: ScreenGui, remotes: RemotesTable)
	local activePanel: PanelKind? = nil

	-- Toast banner (center-top below enemy bar)
	local toast = Instance.new("TextLabel")
	toast.Size = UDim2.fromOffset(440, 32)
	toast.AnchorPoint = Vector2.new(0.5, 0)
	toast.Position = UDim2.new(0.5, 0, 0, 52)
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
		task.delay(3.0, function()
			if toastSeq == seq then
				toast.Visible = false
			end
		end)
	end

	-- Drawer panel
	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromOffset(410, 310)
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
				if count > 0 and ItemDefs[itemId] then
					local item = ItemDefs[itemId]
					local equipped = profile.EquippedWeapon == itemId
					local btnLabel = if item.Kind == "Weapon"
						then (if equipped then "Equipped" else "Equip")
						else nil
					addRow(
						scroll,
						order,
						string.format("%s x%d", item.Name, count),
						item.Description,
						btnLabel,
						if item.Kind == "Weapon" and not equipped
							then function()
								remotes.EquipItem:FireServer(itemId)
							end
							else nil
					)
					order += 1
				end
			end
		elseif activePanel == "Forge" then
			titleBar.Text = if profile
				then string.format("Aetherforge Anvil [C] · Smithing Lv.%d", profile.SmithingLevel)
				else "Aetherforge Anvil [C]"
			for i, recipe in RecipeDefs do
				local result = ItemDefs[recipe.ResultItemId]
				local parts: { string } = {}
				for _, ing in recipe.Ingredients do
					local owned = if profile then (profile.Inventory[ing.ItemId] or 0) else 0
					table.insert(
						parts,
						string.format("%s %d/%d", ItemDefs[ing.ItemId].Name, owned, ing.Count)
					)
				end
				addRow(scroll, i, result.Name, table.concat(parts, " · "), "Forge", function()
					remotes.CraftRecipe:FireServer(recipe.Id)
				end)
			end
		elseif activePanel == "Quests" then
			titleBar.Text = "Quests & Discoveries [J]"
			for i, quest in QuestDefs do
				local done = profile and profile.CompletedQuests[quest.Id] == true
				local prog = if profile then (profile.QuestProgress[quest.Id] or 0) else 0
				local status = if done
					then "COMPLETED"
					else string.format(
						"%d/%d (+%d XP)",
						prog,
						quest.RequiredCount,
						quest.RewardXP
					)
				addRow(scroll, i, quest.Title .. " · " .. status, quest.ObjectiveText, nil, nil)
			end
		elseif activePanel == "Party" then
			titleBar.Text = "Party & Multiplayer [P]"
			addRow(
				scroll,
				1,
				"Form New Party",
				"Share enemy XP and quest credit with nearby party allies.",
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
			local parties = ProfileClientState.GetParties()
			for idx, p in parties do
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

	-- Compact left-mid menu rail for one-click access (mouse & touch friendly)
	local rail = Instance.new("Frame")
	rail.Size = UDim2.fromOffset(276, 34)
	rail.Position = UDim2.fromOffset(16, 78)
	rail.BackgroundTransparency = 1
	rail.Parent = screen

	local railLayout = Instance.new("UIListLayout")
	railLayout.FillDirection = Enum.FillDirection.Horizontal
	railLayout.Padding = UDim.new(0, 6)
	railLayout.Parent = rail

	local buttons: { { Kind: PanelKind, Label: string, Key: Enum.KeyCode } } = {
		{ Kind = "Gear", Label = "Bag [I]", Key = Enum.KeyCode.I },
		{ Kind = "Forge", Label = "Forge [C]", Key = Enum.KeyCode.C },
		{ Kind = "Quests", Label = "Quests [J]", Key = Enum.KeyCode.J },
		{ Kind = "Party", Label = "Party [P]", Key = Enum.KeyCode.P },
	}

	for _, entry in buttons do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(64, 30)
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

	ProfileClientState.OnProfile(function()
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
		else
			showToast(msg)
		end
	end)
end

return PanelsUI
