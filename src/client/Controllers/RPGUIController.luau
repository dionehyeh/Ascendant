--!strict
--[[
	RPGUIController
	Client RPG interface: Level/XP bar, Quick-Slot Potion (1), Quest Tracker,
	Toast notifications, Character/Attributes (C), Inventory (I), Quests (J), and NPC Dialogue.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ItemsConfig = require(Shared.Config.ItemsConfig)
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local PlayerTypes = require(Shared.Types.PlayerTypes)
local ProgressionConfig = require(Shared.Config.ProgressionConfig)
local QuestsConfig = require(Shared.Config.QuestsConfig)
local RPGTypes = require(Shared.Types.RPGTypes)
local SkillsConfig = require(Shared.Config.SkillsConfig)

local NetworkClient = require(script.Parent.Parent.Core.NetworkClient)
local CombatController = require(script.Parent.CombatController)

type PlayerProfile = PlayerTypes.PlayerProfile
type ItemDefinition = RPGTypes.ItemDefinition
type QuestDefinition = RPGTypes.QuestDefinition
type DialoguePayload = RPGTypes.DialoguePayload
type Phase3SkillDefinition = SkillsConfig.Phase3SkillDefinition

type SkillSlotUI = {
	skillId: string,
	cdLabel: TextLabel,
	accentBar: Frame,
}

local RPGUIController = {
	Name = "RPGUIController",
	Dependencies = { "NetworkClient", "CombatController" },
}

local localPlayer = Players.LocalPlayer
local currentProfile: PlayerProfile? = nil
local currentDialogue: DialoguePayload? = nil
local dialogueIndex = 1
local activePanel: "None" | "Character" | "Inventory" | "Quests" = "None"

-- UI References
local levelLabel: TextLabel
local xpFill: Frame
local crownsLabel: TextLabel
local potionButton: TextButton
local statsBadgeLabel: TextLabel
local questTrackerLabel: TextLabel
local skillSlotRefs: { SkillSlotUI } = {}

local toastFrame: Frame
local toastTitle: TextLabel
local toastMsg: TextLabel
local toastToken = 0

local panelFrame: Frame
local panelTitle: TextLabel
local panelScroll: ScrollingFrame

local dialogueFrame: Frame
local dialogueSpeaker: TextLabel
local dialogueBody: TextLabel
local dialogueActionBtn: TextButton
local dialogueCloseBtn: TextButton

local function addCorner(instance: GuiObject, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = instance
end

local function makeButton(parent: Instance, name: string, text: string, bgColor: Color3, size: UDim2): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = size
	btn.BackgroundColor3 = bgColor
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamBold
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(242, 246, 252)
	btn.TextSize = 12
	btn.AutoButtonColor = true
	btn.Parent = parent
	addCorner(btn, 6)
	return btn
end

local function showToast(title: string, message: string)
	toastToken += 1
	local myToken = toastToken
	toastTitle.Text = title
	toastMsg.Text = message
	toastFrame.Visible = true
	task.delay(3.2, function()
		if toastToken == myToken then
			toastFrame.Visible = false
		end
	end)
end

local function clearChildrenOfClass(container: Instance, className: string)
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA(className) then
			child:Destroy()
		end
	end
end

local function countItemInBag(profile: PlayerProfile, itemId: string): number
	local total = 0
	for _, stack in ipairs(profile.inventory) do
		if stack.itemId == itemId then
			total += stack.quantity
		end
	end
	return total
end

local function renderPanel()
	if activePanel == "None" or not currentProfile then
		panelFrame.Visible = false
		return
	end

	local profile = currentProfile :: PlayerProfile
	panelFrame.Visible = true
	clearChildrenOfClass(panelScroll, "Frame")

	if activePanel == "Character" then
		panelTitle.Text = `Character & Attributes (Pts: {profile.progression.unspentAttributePoints})`

		local equipCard = Instance.new("Frame")
		equipCard.Size = UDim2.new(1, -8, 0, 74)
		equipCard.BackgroundColor3 = Color3.fromRGB(24, 28, 40)
		equipCard.BorderSizePixel = 0
		equipCard.LayoutOrder = 0
		equipCard.Parent = panelScroll
		addCorner(equipCard, 6)

		local weaponDef = if profile.equipped.weapon
			then ItemsConfig:Get(profile.equipped.weapon) :: ItemDefinition?
			else nil
		local armorDef = if profile.equipped.armor
			then ItemsConfig:Get(profile.equipped.armor) :: ItemDefinition?
			else nil

		local eqLabel = Instance.new("TextLabel")
		eqLabel.Size = UDim2.new(1, -16, 1, -8)
		eqLabel.Position = UDim2.fromOffset(8, 4)
		eqLabel.BackgroundTransparency = 1
		eqLabel.Font = Enum.Font.GothamMedium
		eqLabel.TextXAlignment = Enum.TextXAlignment.Left
		eqLabel.TextYAlignment = Enum.TextYAlignment.Center
		eqLabel.TextSize = 12
		eqLabel.TextColor3 = Color3.fromRGB(220, 228, 245)
		eqLabel.Text = `Weapon: {if weaponDef then weaponDef.displayName else "None"}\nArmor: {if armorDef
			then armorDef.displayName
			else "None"}\nCrowns: {profile.currencies.crowns}`
		eqLabel.Parent = equipCard

		local attrOrder = {
			{ key = "vitality", label = "Vitality (+12 Max HP)" },
			{ key = "endurance", label = "Endurance (+8 Max Stamina)" },
			{ key = "strength", label = "Strength (+2 Melee Dmg)" },
			{ key = "agility", label = "Agility (+1 Melee Dmg)" },
			{ key = "intelligence", label = "Intelligence (+2.5 Magic Dmg)" },
			{ key = "spirit", label = "Spirit (+10 Max Mana)" },
		}

		local attrs = profile.progression.attributes :: { [string]: number }
		for idx, info in ipairs(attrOrder) do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 34)
			row.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
			row.BorderSizePixel = 0
			row.LayoutOrder = idx
			row.Parent = panelScroll
			addCorner(row, 6)

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -80, 1, 0)
			lbl.Position = UDim2.fromOffset(10, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.Text = `{info.label}: {attrs[info.key] or 0}`
			lbl.TextColor3 = Color3.fromRGB(235, 240, 250)
			lbl.TextSize = 12
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = row

			if profile.progression.unspentAttributePoints > 0 then
				local plusBtn = makeButton(row, "Plus", "+1", Color3.fromRGB(58, 134, 214), UDim2.fromOffset(48, 24))
				plusBtn.Position = UDim2.new(1, -56, 0.5, -12)
				plusBtn.Activated:Connect(function()
					NetworkClient.FireServer(NetworkConstants.CHANNELS.ATTRIBUTE_ALLOCATE.name, {
						attribute = info.key,
					})
				end)
			end
		end

		local masteryParts = {}
		for key, rank in pairs(profile.progression.combatMasteries) do
			table.insert(masteryParts, `{key}: Lv.{rank}`)
		end
		table.sort(masteryParts)

		local masteryCard = Instance.new("Frame")
		masteryCard.Size = UDim2.new(1, -8, 0, 52)
		masteryCard.BackgroundColor3 = Color3.fromRGB(24, 28, 40)
		masteryCard.BorderSizePixel = 0
		masteryCard.LayoutOrder = 99
		masteryCard.Parent = panelScroll
		addCorner(masteryCard, 6)

		local masteryLbl = Instance.new("TextLabel")
		masteryLbl.Size = UDim2.new(1, -16, 1, -8)
		masteryLbl.Position = UDim2.fromOffset(8, 4)
		masteryLbl.BackgroundTransparency = 1
		masteryLbl.Font = Enum.Font.GothamMedium
		masteryLbl.TextWrapped = true
		masteryLbl.TextXAlignment = Enum.TextXAlignment.Left
		masteryLbl.TextSize = 11
		masteryLbl.TextColor3 = Color3.fromRGB(165, 225, 255)
		masteryLbl.Text = if #masteryParts > 0
			then `Masteries: {table.concat(masteryParts, " · ")}`
			else "Masteries: Cast skills or land sword hits to train affinities."
		masteryLbl.Parent = masteryCard
	elseif activePanel == "Inventory" then
		panelTitle.Text = `Inventory ({#profile.inventory} Stacks) · {profile.currencies.crowns} Crowns`

		if #profile.inventory == 0 then
			local emptyCard = Instance.new("Frame")
			emptyCard.Size = UDim2.new(1, -8, 0, 44)
			emptyCard.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
			emptyCard.Parent = panelScroll
			addCorner(emptyCard, 6)

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamMedium
			lbl.Text = "Your bag is empty. Defeat Glade creatures or complete quests!"
			lbl.TextColor3 = Color3.fromRGB(170, 180, 200)
			lbl.TextSize = 12
			lbl.Parent = emptyCard
		else
			for idx, stack in ipairs(profile.inventory) do
				local def = ItemsConfig:Get(stack.itemId) :: ItemDefinition?
				if def then
					local row = Instance.new("Frame")
					row.Size = UDim2.new(1, -8, 0, 54)
					row.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
					row.BorderSizePixel = 0
					row.LayoutOrder = idx
					row.Parent = panelScroll
					addCorner(row, 6)

					local titleLbl = Instance.new("TextLabel")
					titleLbl.Size = UDim2.new(1, -96, 0, 20)
					titleLbl.Position = UDim2.fromOffset(10, 6)
					titleLbl.BackgroundTransparency = 1
					titleLbl.Font = Enum.Font.GothamBold
					titleLbl.Text = `{def.displayName} x{stack.quantity} [{def.category}]`
					titleLbl.TextColor3 = Color3.fromRGB(240, 244, 252)
					titleLbl.TextSize = 12
					titleLbl.TextXAlignment = Enum.TextXAlignment.Left
					titleLbl.Parent = row

					local descLbl = Instance.new("TextLabel")
					descLbl.Size = UDim2.new(1, -96, 0, 22)
					descLbl.Position = UDim2.fromOffset(10, 26)
					descLbl.BackgroundTransparency = 1
					descLbl.Font = Enum.Font.Gotham
					descLbl.Text = def.description
					descLbl.TextColor3 = Color3.fromRGB(175, 185, 204)
					descLbl.TextSize = 10
					descLbl.TextWrapped = true
					descLbl.TextXAlignment = Enum.TextXAlignment.Left
					descLbl.Parent = row

					if def.equipSlot then
						local equipBtn =
							makeButton(row, "Equip", "Equip", Color3.fromRGB(64, 152, 108), UDim2.fromOffset(66, 28))
						equipBtn.Position = UDim2.new(1, -76, 0.5, -14)
						equipBtn.Activated:Connect(function()
							NetworkClient.FireServer(NetworkConstants.CHANNELS.INVENTORY_ACTION.name, {
								kind = "Equip",
								target = def.id,
							})
						end)
					elseif def.category == "Consumable" then
						local useBtn =
							makeButton(row, "Use", "Use", Color3.fromRGB(58, 134, 214), UDim2.fromOffset(66, 28))
						useBtn.Position = UDim2.new(1, -76, 0.5, -14)
						useBtn.Activated:Connect(function()
							NetworkClient.FireServer(NetworkConstants.CHANNELS.INVENTORY_ACTION.name, {
								kind = "Use",
								target = def.id,
							})
						end)
					end
				end
			end
		end
	elseif activePanel == "Quests" then
		panelTitle.Text = "Quest Log"
		local count = 0
		for questId, record in pairs(profile.quests.active) do
			local def = QuestsConfig:Get(questId) :: QuestDefinition?
			if def then
				count += 1
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -8, 0, 68)
				row.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
				row.LayoutOrder = count
				row.Parent = panelScroll
				addCorner(row, 6)

				local lines = { def.title }
				for _, obj in ipairs(def.objectives) do
					local cur = record.progress[obj.id] or 0
					table.insert(lines, `- {obj.description}: {cur}/{obj.requiredCount}`)
				end

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, -16, 1, -8)
				lbl.Position = UDim2.fromOffset(8, 4)
				lbl.BackgroundTransparency = 1
				lbl.Font = Enum.Font.GothamMedium
				lbl.Text = table.concat(lines, "\n")
				lbl.TextColor3 = Color3.fromRGB(230, 236, 248)
				lbl.TextSize = 11
				lbl.TextWrapped = true
				lbl.TextXAlignment = Enum.TextXAlignment.Left
				lbl.Parent = row
			end
		end

		if count == 0 then
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 46)
			row.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
			row.Parent = panelScroll
			addCorner(row, 6)

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamMedium
			lbl.Text = "No active quests. Talk (R) to Instructor Kaelen or Warden Veylan!"
			lbl.TextColor3 = Color3.fromRGB(175, 185, 204)
			lbl.TextSize = 11
			lbl.Parent = row
		end
	end
end

local function togglePanel(targetPanel: "Character" | "Inventory" | "Quests")
	if activePanel == targetPanel then
		activePanel = "None"
	else
		activePanel = targetPanel
	end
	renderPanel()
end

local function refreshSummaryHUD()
	if not currentProfile then
		return
	end
	local profile = currentProfile :: PlayerProfile
	local prog = profile.progression
	local xpNeeded = ProgressionConfig.GetXPRequiredForLevel(prog.level)
	local ratio = math.clamp(prog.experience / math.max(1, xpNeeded), 0, 1)

	levelLabel.Text = `LV.{prog.level}  ({prog.experience}/{xpNeeded} XP)`
	xpFill.Size = UDim2.new(ratio, 0, 1, 0)
	crownsLabel.Text = `{profile.currencies.crowns} Crowns`

	local pts = prog.unspentAttributePoints
	statsBadgeLabel.Text = if pts > 0 then `[C] Stats (+{pts})` else `[C] Stats`

	local potionCount = countItemInBag(profile, "minor_healing_draught")
	potionButton.Text = `[H] Potion ({potionCount})`

	local trackerLines = {}
	for questId, record in pairs(profile.quests.active) do
		local def = QuestsConfig:Get(questId) :: QuestDefinition?
		if def then
			table.insert(trackerLines, `◆ {def.title}`)
			for _, obj in ipairs(def.objectives) do
				local cur = record.progress[obj.id] or 0
				local tag = if cur >= obj.requiredCount then " (Return!)" else ""
				table.insert(trackerLines, `  {obj.description}: {cur}/{obj.requiredCount}{tag}`)
			end
		end
	end

	if #trackerLines == 0 then
		questTrackerLabel.Text = "ACTIVE QUESTS\nTalk (R) to Kaelen or Veylan"
	else
		questTrackerLabel.Text = `ACTIVE QUESTS\n{table.concat(trackerLines, "\n")}`
	end

	renderPanel()
end

local function renderDialogue()
	if not currentDialogue then
		dialogueFrame.Visible = false
		return
	end

	local payload = currentDialogue :: DialoguePayload
	local line = payload.lines[dialogueIndex]
	if not line then
		currentDialogue = nil
		dialogueFrame.Visible = false
		return
	end

	dialogueFrame.Visible = true
	dialogueSpeaker.Text = `{line.speaker} · {payload.npcRole}`
	dialogueBody.Text = line.text

	local isLastLine = dialogueIndex >= #payload.lines
	if not isLastLine then
		dialogueActionBtn.Text = "Next"
		dialogueActionBtn.BackgroundColor3 = Color3.fromRGB(58, 134, 214)
	elseif payload.questStatus == "Available" then
		dialogueActionBtn.Text = "Accept Quest"
		dialogueActionBtn.BackgroundColor3 = Color3.fromRGB(64, 156, 108)
	elseif payload.questStatus == "ReadyToTurnIn" then
		dialogueActionBtn.Text = "Complete Quest"
		dialogueActionBtn.BackgroundColor3 = Color3.fromRGB(214, 156, 48)
	else
		dialogueActionBtn.Text = "Done"
		dialogueActionBtn.BackgroundColor3 = Color3.fromRGB(72, 82, 102)
	end
end

local function buildUI()
	local playerGui = localPlayer:WaitForChild("PlayerGui")

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "AscendantRPGUI"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	-- Top-center notification toast
	toastFrame = Instance.new("Frame")
	toastFrame.Size = UDim2.fromOffset(340, 54)
	toastFrame.Position = UDim2.new(0.5, -170, 0, 18)
	toastFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
	toastFrame.BackgroundTransparency = 0.12
	toastFrame.Visible = false
	toastFrame.Parent = screenGui
	addCorner(toastFrame, 8)

	toastTitle = Instance.new("TextLabel")
	toastTitle.Size = UDim2.new(1, -16, 0, 22)
	toastTitle.Position = UDim2.fromOffset(8, 4)
	toastTitle.BackgroundTransparency = 1
	toastTitle.Font = Enum.Font.GothamBlack
	toastTitle.TextColor3 = Color3.fromRGB(255, 212, 102)
	toastTitle.TextSize = 14
	toastTitle.Parent = toastFrame

	toastMsg = Instance.new("TextLabel")
	toastMsg.Size = UDim2.new(1, -16, 0, 22)
	toastMsg.Position = UDim2.fromOffset(8, 26)
	toastMsg.BackgroundTransparency = 1
	toastMsg.Font = Enum.Font.GothamMedium
	toastMsg.TextColor3 = Color3.fromRGB(232, 238, 250)
	toastMsg.TextSize = 12
	toastMsg.Parent = toastFrame

	-- Top-right Quest Tracker
	local trackerBox = Instance.new("Frame")
	trackerBox.Size = UDim2.fromOffset(255, 96)
	trackerBox.Position = UDim2.new(1, -272, 0, 16)
	trackerBox.BackgroundColor3 = Color3.fromRGB(12, 14, 22)
	trackerBox.BackgroundTransparency = 0.25
	trackerBox.Parent = screenGui
	addCorner(trackerBox, 8)

	questTrackerLabel = Instance.new("TextLabel")
	questTrackerLabel.Size = UDim2.new(1, -16, 1, -12)
	questTrackerLabel.Position = UDim2.fromOffset(8, 6)
	questTrackerLabel.BackgroundTransparency = 1
	questTrackerLabel.Font = Enum.Font.GothamMedium
	questTrackerLabel.Text = "ACTIVE QUESTS\nTalk (R) to Kaelen or Veylan"
	questTrackerLabel.TextColor3 = Color3.fromRGB(224, 232, 248)
	questTrackerLabel.TextSize = 11
	questTrackerLabel.TextWrapped = true
	questTrackerLabel.TextXAlignment = Enum.TextXAlignment.Left
	questTrackerLabel.TextYAlignment = Enum.TextYAlignment.Top
	questTrackerLabel.Parent = trackerBox

	-- Bottom-center RPG Bar
	local bottomBar = Instance.new("Frame")
	bottomBar.Size = UDim2.fromOffset(420, 62)
	bottomBar.Position = UDim2.new(0.5, -210, 1, -76)
	bottomBar.BackgroundColor3 = Color3.fromRGB(12, 14, 22)
	bottomBar.BackgroundTransparency = 0.2
	bottomBar.Parent = screenGui
	addCorner(bottomBar, 8)

	levelLabel = Instance.new("TextLabel")
	levelLabel.Size = UDim2.new(0.65, -12, 0, 16)
	levelLabel.Position = UDim2.fromOffset(10, 4)
	levelLabel.BackgroundTransparency = 1
	levelLabel.Font = Enum.Font.GothamBold
	levelLabel.Text = "LV.1  (0/100 XP)"
	levelLabel.TextColor3 = Color3.fromRGB(235, 240, 250)
	levelLabel.TextSize = 11
	levelLabel.TextXAlignment = Enum.TextXAlignment.Left
	levelLabel.Parent = bottomBar

	crownsLabel = Instance.new("TextLabel")
	crownsLabel.Size = UDim2.new(0.35, -10, 0, 16)
	crownsLabel.Position = UDim2.new(0.65, 0, 0, 4)
	crownsLabel.BackgroundTransparency = 1
	crownsLabel.Font = Enum.Font.GothamBold
	crownsLabel.Text = "25 Crowns"
	crownsLabel.TextColor3 = Color3.fromRGB(255, 214, 102)
	crownsLabel.TextSize = 11
	crownsLabel.TextXAlignment = Enum.TextXAlignment.Right
	crownsLabel.Parent = bottomBar

	local xpTrack = Instance.new("Frame")
	xpTrack.Size = UDim2.new(1, -20, 0, 6)
	xpTrack.Position = UDim2.fromOffset(10, 22)
	xpTrack.BackgroundColor3 = Color3.fromRGB(32, 36, 48)
	xpTrack.BorderSizePixel = 0
	xpTrack.Parent = bottomBar
	addCorner(xpTrack, 3)

	xpFill = Instance.new("Frame")
	xpFill.Size = UDim2.new(0, 0, 1, 0)
	xpFill.BackgroundColor3 = Color3.fromRGB(145, 118, 255)
	xpFill.BorderSizePixel = 0
	xpFill.Parent = xpTrack
	addCorner(xpFill, 3)

	local btnRow = Instance.new("Frame")
	btnRow.Size = UDim2.new(1, -20, 0, 26)
	btnRow.Position = UDim2.fromOffset(10, 32)
	btnRow.BackgroundTransparency = 1
	btnRow.Parent = bottomBar

	local btnLayout = Instance.new("UIListLayout")
	btnLayout.FillDirection = Enum.FillDirection.Horizontal
	btnLayout.Padding = UDim.new(0, 6)
	btnLayout.Parent = btnRow

	local statsBtn = makeButton(btnRow, "StatsBtn", "[C] Stats", Color3.fromRGB(44, 52, 72), UDim2.fromOffset(96, 25))
	statsBadgeLabel = statsBtn
	statsBtn.Activated:Connect(function()
		togglePanel("Character")
	end)

	local bagBtn = makeButton(btnRow, "BagBtn", "[I] Bag", Color3.fromRGB(44, 52, 72), UDim2.fromOffset(88, 25))
	bagBtn.Activated:Connect(function()
		togglePanel("Inventory")
	end)

	local questBtn = makeButton(btnRow, "QuestBtn", "[J] Quests", Color3.fromRGB(44, 52, 72), UDim2.fromOffset(92, 25))
	questBtn.Activated:Connect(function()
		togglePanel("Quests")
	end)

	potionButton =
		makeButton(btnRow, "PotionBtn", "[H] Potion (3)", Color3.fromRGB(152, 58, 72), UDim2.fromOffset(106, 25))
	potionButton.Activated:Connect(function()
		NetworkClient.FireServer(NetworkConstants.CHANNELS.INVENTORY_ACTION.name, {
			kind = "Use",
			target = "minor_healing_draught",
		})
	end)

	-- 4-Slot Phase 3 Skill Bar above Bottom Bar
	local skillBar = Instance.new("Frame")
	skillBar.Name = "SkillBar"
	skillBar.Size = UDim2.fromOffset(420, 50)
	skillBar.Position = UDim2.new(0.5, -210, 1, -132)
	skillBar.BackgroundColor3 = Color3.fromRGB(12, 14, 22)
	skillBar.BackgroundTransparency = 0.2
	skillBar.Parent = screenGui
	addCorner(skillBar, 8)

	local skillLayout = Instance.new("UIListLayout")
	skillLayout.FillDirection = Enum.FillDirection.Horizontal
	skillLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	skillLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	skillLayout.Padding = UDim.new(0, 6)
	skillLayout.Parent = skillBar

	local orderedSkills: { Phase3SkillDefinition } = {}
	for _, def in pairs(SkillsConfig:GetAll()) do
		table.insert(orderedSkills, def :: Phase3SkillDefinition)
	end
	table.sort(orderedSkills, function(a, b)
		return a.slot < b.slot
	end)

	for _, skill in ipairs(orderedSkills) do
		local slotBtn = Instance.new("TextButton")
		slotBtn.Name = `SkillSlot_{skill.slot}`
		slotBtn.Size = UDim2.fromOffset(98, 40)
		slotBtn.BackgroundColor3 = Color3.fromRGB(24, 28, 40)
		slotBtn.BorderSizePixel = 0
		slotBtn.Text = ""
		slotBtn.AutoButtonColor = true
		slotBtn.Parent = skillBar
		addCorner(slotBtn, 6)

		local accent = Instance.new("Frame")
		accent.Size = UDim2.new(1, 0, 0, 3)
		accent.BackgroundColor3 = skill.accentColor
		accent.BorderSizePixel = 0
		accent.Parent = slotBtn

		local keyLbl = Instance.new("TextLabel")
		keyLbl.Size = UDim2.new(0.55, 0, 0, 14)
		keyLbl.Position = UDim2.fromOffset(5, 4)
		keyLbl.BackgroundTransparency = 1
		keyLbl.Font = Enum.Font.GothamBold
		keyLbl.Text = `[{skill.keyHint}]`
		keyLbl.TextColor3 = skill.accentColor
		keyLbl.TextSize = 9
		keyLbl.TextXAlignment = Enum.TextXAlignment.Left
		keyLbl.Parent = slotBtn

		local costLbl = Instance.new("TextLabel")
		costLbl.Size = UDim2.new(0.45, -5, 0, 14)
		costLbl.Position = UDim2.new(0.55, 0, 0, 4)
		costLbl.BackgroundTransparency = 1
		costLbl.Font = Enum.Font.GothamMedium
		costLbl.Text = `{skill.manaCost} MP`
		costLbl.TextColor3 = Color3.fromRGB(145, 205, 255)
		costLbl.TextSize = 9
		costLbl.TextXAlignment = Enum.TextXAlignment.Right
		costLbl.Parent = slotBtn

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -8, 0, 18)
		nameLbl.Position = UDim2.fromOffset(4, 19)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.Text = skill.displayName
		nameLbl.TextColor3 = Color3.fromRGB(238, 242, 252)
		nameLbl.TextSize = 10
		nameLbl.Parent = slotBtn

		local cdLabel = Instance.new("TextLabel")
		cdLabel.Size = UDim2.fromScale(1, 1)
		cdLabel.BackgroundColor3 = Color3.fromRGB(8, 10, 16)
		cdLabel.BackgroundTransparency = 0.25
		cdLabel.Font = Enum.Font.GothamBlack
		cdLabel.Text = ""
		cdLabel.TextColor3 = Color3.fromRGB(255, 224, 120)
		cdLabel.TextSize = 13
		cdLabel.Visible = false
		cdLabel.ZIndex = 3
		cdLabel.Parent = slotBtn
		addCorner(cdLabel, 6)

		slotBtn.Activated:Connect(function()
			CombatController.CastSkill(skill.id)
		end)

		table.insert(skillSlotRefs, {
			skillId = skill.id,
			cdLabel = cdLabel,
			accentBar = accent,
		})
	end

	-- Center Modal Panel (Stats / Bag / Quests)
	panelFrame = Instance.new("Frame")
	panelFrame.Size = UDim2.fromOffset(420, 310)
	panelFrame.Position = UDim2.new(0.5, -210, 0.5, -175)
	panelFrame.BackgroundColor3 = Color3.fromRGB(14, 16, 24)
	panelFrame.BackgroundTransparency = 0.08
	panelFrame.Visible = false
	panelFrame.Parent = screenGui
	addCorner(panelFrame, 10)

	panelTitle = Instance.new("TextLabel")
	panelTitle.Size = UDim2.new(1, -54, 0, 34)
	panelTitle.Position = UDim2.fromOffset(14, 4)
	panelTitle.BackgroundTransparency = 1
	panelTitle.Font = Enum.Font.GothamBlack
	panelTitle.Text = "Panel"
	panelTitle.TextColor3 = Color3.fromRGB(242, 246, 252)
	panelTitle.TextSize = 14
	panelTitle.TextXAlignment = Enum.TextXAlignment.Left
	panelTitle.Parent = panelFrame

	local closePanelBtn = makeButton(panelFrame, "Close", "X", Color3.fromRGB(145, 52, 62), UDim2.fromOffset(28, 26))
	closePanelBtn.Position = UDim2.new(1, -36, 0, 8)
	closePanelBtn.Modal = true
	closePanelBtn.Activated:Connect(function()
		activePanel = "None"
		renderPanel()
	end)

	panelScroll = Instance.new("ScrollingFrame")
	panelScroll.Size = UDim2.new(1, -20, 1, -46)
	panelScroll.Position = UDim2.fromOffset(10, 40)
	panelScroll.BackgroundTransparency = 1
	panelScroll.BorderSizePixel = 0
	panelScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	panelScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	panelScroll.ScrollBarThickness = 5
	panelScroll.Parent = panelFrame

	local scrollLayout = Instance.new("UIListLayout")
	scrollLayout.SortOrder = Enum.SortOrder.LayoutOrder
	scrollLayout.Padding = UDim.new(0, 6)
	scrollLayout.Parent = panelScroll

	-- NPC Dialogue Box
	dialogueFrame = Instance.new("Frame")
	dialogueFrame.Size = UDim2.fromOffset(500, 138)
	dialogueFrame.Position = UDim2.new(0.5, -250, 1, -280)
	dialogueFrame.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
	dialogueFrame.BackgroundTransparency = 0.08
	dialogueFrame.Visible = false
	dialogueFrame.Parent = screenGui
	addCorner(dialogueFrame, 10)

	dialogueSpeaker = Instance.new("TextLabel")
	dialogueSpeaker.Size = UDim2.new(1, -24, 0, 24)
	dialogueSpeaker.Position = UDim2.fromOffset(14, 8)
	dialogueSpeaker.BackgroundTransparency = 1
	dialogueSpeaker.Font = Enum.Font.GothamBlack
	dialogueSpeaker.TextColor3 = Color3.fromRGB(132, 218, 255)
	dialogueSpeaker.TextSize = 14
	dialogueSpeaker.TextXAlignment = Enum.TextXAlignment.Left
	dialogueSpeaker.Parent = dialogueFrame

	dialogueBody = Instance.new("TextLabel")
	dialogueBody.Size = UDim2.new(1, -28, 0, 58)
	dialogueBody.Position = UDim2.fromOffset(14, 34)
	dialogueBody.BackgroundTransparency = 1
	dialogueBody.Font = Enum.Font.GothamMedium
	dialogueBody.TextColor3 = Color3.fromRGB(238, 242, 252)
	dialogueBody.TextSize = 13
	dialogueBody.TextWrapped = true
	dialogueBody.TextXAlignment = Enum.TextXAlignment.Left
	dialogueBody.TextYAlignment = Enum.TextYAlignment.Top
	dialogueBody.Parent = dialogueFrame

	dialogueActionBtn =
		makeButton(dialogueFrame, "Action", "Next", Color3.fromRGB(58, 134, 214), UDim2.fromOffset(132, 30))
	dialogueActionBtn.Position = UDim2.new(1, -228, 1, -38)
	dialogueActionBtn.Modal = true
	dialogueActionBtn.Activated:Connect(function()
		if not currentDialogue then
			return
		end
		local payload = currentDialogue :: DialoguePayload
		if dialogueIndex < #payload.lines then
			dialogueIndex += 1
			renderDialogue()
			return
		end
		if payload.questId and payload.questStatus == "Available" then
			NetworkClient.FireServer(NetworkConstants.CHANNELS.QUEST_ACTION.name, {
				kind = "Accept",
				questId = payload.questId,
			})
		elseif payload.questId and payload.questStatus == "ReadyToTurnIn" then
			NetworkClient.FireServer(NetworkConstants.CHANNELS.QUEST_ACTION.name, {
				kind = "TurnIn",
				questId = payload.questId,
			})
		end
		currentDialogue = nil
		renderDialogue()
	end)

	dialogueCloseBtn = makeButton(dialogueFrame, "Close", "Close", Color3.fromRGB(70, 76, 94), UDim2.fromOffset(78, 30))
	dialogueCloseBtn.Position = UDim2.new(1, -88, 1, -38)
	dialogueCloseBtn.Activated:Connect(function()
		currentDialogue = nil
		renderDialogue()
	end)
end

function RPGUIController:Init()
	buildUI()

	local profileEvent = NetworkClient.GetEvent(NetworkConstants.CHANNELS.PROFILE_SYNC.name)
	profileEvent.OnClientEvent:Connect(function(rawProfile: unknown)
		if type(rawProfile) ~= "table" then
			return
		end
		currentProfile = rawProfile :: PlayerProfile
		refreshSummaryHUD()
	end)

	local noticeEvent = NetworkClient.GetEvent(NetworkConstants.CHANNELS.SYSTEM_NOTICE.name)
	noticeEvent.OnClientEvent:Connect(function(rawNotice: unknown)
		if type(rawNotice) ~= "table" then
			return
		end
		local notice = rawNotice :: { title: unknown, message: unknown }
		showToast(tostring(notice.title or "NOTICE"), tostring(notice.message or ""))
	end)

	local dialogueEvent = NetworkClient.GetEvent(NetworkConstants.CHANNELS.NPC_DIALOGUE.name)
	dialogueEvent.OnClientEvent:Connect(function(rawPayload: unknown)
		if type(rawPayload) ~= "table" then
			return
		end
		currentDialogue = rawPayload :: DialoguePayload
		dialogueIndex = 1
		renderDialogue()
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.C then
			togglePanel("Character")
		elseif input.KeyCode == Enum.KeyCode.I then
			togglePanel("Inventory")
		elseif input.KeyCode == Enum.KeyCode.J then
			togglePanel("Quests")
		elseif input.KeyCode == Enum.KeyCode.H or input.KeyCode == Enum.KeyCode.DPadDown then
			NetworkClient.FireServer(NetworkConstants.CHANNELS.INVENTORY_ACTION.name, {
				kind = "Use",
				target = "minor_healing_draught",
			})
		end
	end)

	RunService.Heartbeat:Connect(function()
		for _, slotRef in ipairs(skillSlotRefs) do
			local rem = CombatController.GetSkillCooldownRemaining(slotRef.skillId)
			if rem > 0.05 then
				slotRef.cdLabel.Visible = true
				slotRef.cdLabel.Text = string.format("%.1fs", rem)
			else
				slotRef.cdLabel.Visible = false
			end
		end
	end)
end

function RPGUIController:Start()
	NetworkClient.FireServer(NetworkConstants.CHANNELS.PROFILE_SYNC.name)
end

return RPGUIController
