--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClassDefs = require(Shared.Definitions.ClassDefs)
local CombatTuning = require(Shared.Config.CombatTuning)
local EnchantDefs = require(Shared.Definitions.EnchantDefs)
local QuestDefs = require(Shared.Definitions.QuestDefs)
local RaceDefs = require(Shared.Definitions.RaceDefs)
local Remotes = require(Shared.Net.Remotes)

local AbilityController = require(script.Parent.Parent.Controllers.AbilityController)
local CameraController = require(script.Parent.Parent.Controllers.CameraController)
local CombatController = require(script.Parent.Parent.Controllers.CombatController)
local GraphicsController = require(script.Parent.Parent.Controllers.GraphicsController)
local MovementController = require(script.Parent.Parent.Controllers.MovementController)
local ProceduralAnimController = require(script.Parent.Parent.Controllers.ProceduralAnimController)
local ProfileClientState = require(script.Parent.Parent.Controllers.ProfileClientState)
local PanelsUI = require(script.Parent.PanelsUI)
local UIStyle = require(script.Parent.UIStyle)

type RemotesTable = Remotes.RemotesTable

local PrototypeHUD = {}

local function createBar(
	parent: Instance,
	pos: UDim2,
	size: UDim2,
	fillColor: Color3
): (Frame, Frame, TextLabel)
	local bg = Instance.new("Frame")
	bg.Size = size
	bg.Position = pos
	bg.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	bg.BackgroundTransparency = 0.1
	bg.Parent = parent
	UIStyle.AddCorner(bg, 6)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = fillColor
	fill.BorderSizePixel = 0
	fill.Parent = bg
	UIStyle.AddCorner(fill, 6)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 11
	label.TextColor3 = Color3.fromRGB(240, 246, 255)
	label.TextStrokeTransparency = 0.35
	label.Parent = bg

	return bg, fill, label
end

local function findActiveEnemyDisplay(playerPos: Vector3?): Model?
	local locked = CameraController.GetLockedTarget()
	if locked then
		return locked
	end
	local outpost = Workspace:FindFirstChild("VerdantOutpost")
	if not outpost or not playerPos then
		return nil
	end
	local best: Model? = nil
	local bestDist = 42
	for _, child in outpost:GetChildren() do
		if
			child:IsA("Model")
			and child:GetAttribute("CombatTarget") == true
			and child.PrimaryPart
		then
			if math.abs(child.PrimaryPart.Position.Y - playerPos.Y) < 22 then
				local d = (child.PrimaryPart.Position - playerPos).Magnitude
				if d < bestDist then
					bestDist = d
					best = child
				end
			end
		end
	end
	return best
end

function PrototypeHUD.Init(remotes: RemotesTable)
	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer:WaitForChild("PlayerGui") :: PlayerGui
	local screen = Instance.new("ScreenGui")
	screen.Name = "AscendantPrototypeHUD"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.Parent = playerGui

	-- Screen-edge vignette flash overlay
	local edgeFlash = Instance.new("Frame")
	edgeFlash.Size = UDim2.fromScale(1, 1)
	edgeFlash.BackgroundTransparency = 1
	edgeFlash.ZIndex = 1
	edgeFlash.Parent = screen
	local edgeStroke = Instance.new("UIStroke")
	edgeStroke.Thickness = 14
	edgeStroke.Transparency = 1
	edgeStroke.Color = Color3.fromRGB(72, 232, 255)
	edgeStroke.Parent = edgeFlash

	CombatController.OnScreenFlash(function(color: Color3)
		edgeStroke.Color = color
		edgeStroke.Transparency = 0.25
		TweenService
			:Create(
				edgeStroke,
				TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{
					Transparency = 1,
				}
			)
			:Play()
	end)

	PanelsUI.Init(screen, remotes)

	local badge = Instance.new("Frame")
	badge.Size = UDim2.fromOffset(355, 102)
	badge.Position = UDim2.fromOffset(16, 16)
	badge.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	badge.Parent = screen
	UIStyle.StylePanel(badge, 8, Color3.fromRGB(85, 185, 232))

	local identityLabel = Instance.new("TextLabel")
	identityLabel.Size = UDim2.new(1, -16, 0, 22)
	identityLabel.Position = UDim2.fromOffset(8, 6)
	identityLabel.BackgroundTransparency = 1
	identityLabel.TextXAlignment = Enum.TextXAlignment.Left
	identityLabel.Font = Enum.Font.GothamBold
	identityLabel.TextSize = 12
	identityLabel.TextColor3 = Color3.fromRGB(120, 232, 255)
	identityLabel.Parent = badge

	local zoneLabel = Instance.new("TextLabel")
	zoneLabel.Size = UDim2.new(1, -16, 0, 18)
	zoneLabel.Position = UDim2.fromOffset(8, 28)
	zoneLabel.BackgroundTransparency = 1
	zoneLabel.TextXAlignment = Enum.TextXAlignment.Left
	zoneLabel.Font = Enum.Font.GothamBold
	zoneLabel.TextSize = 11
	zoneLabel.TextColor3 = Color3.fromRGB(255, 212, 118)
	zoneLabel.Parent = badge

	local questLabel = Instance.new("TextLabel")
	questLabel.Size = UDim2.new(1, -16, 0, 48)
	questLabel.Position = UDim2.fromOffset(8, 48)
	questLabel.BackgroundTransparency = 1
	questLabel.TextXAlignment = Enum.TextXAlignment.Left
	questLabel.TextYAlignment = Enum.TextYAlignment.Top
	questLabel.TextWrapped = true
	questLabel.Font = Enum.Font.Gotham
	questLabel.TextSize = 11
	questLabel.TextColor3 = Color3.fromRGB(220, 232, 244)
	questLabel.Parent = badge

	-- Combo Chain Counter (right-mid)
	local comboLabel = Instance.new("TextLabel")
	comboLabel.Size = UDim2.fromOffset(180, 42)
	comboLabel.AnchorPoint = Vector2.new(1, 0.5)
	comboLabel.Position = UDim2.new(1, -24, 0.45, 0)
	comboLabel.BackgroundTransparency = 1
	comboLabel.TextXAlignment = Enum.TextXAlignment.Right
	comboLabel.Font = Enum.Font.GothamBold
	comboLabel.TextSize = 22
	comboLabel.TextColor3 = Color3.fromRGB(110, 238, 255)
	comboLabel.TextStrokeTransparency = 0.2
	comboLabel.Visible = false
	comboLabel.Parent = screen

	local eventBanner = Instance.new("TextLabel")
	eventBanner.Size = UDim2.fromOffset(380, 24)
	eventBanner.AnchorPoint = Vector2.new(0.5, 0)
	eventBanner.Position = UDim2.new(0.5, 0, 0, 86)
	eventBanner.BackgroundColor3 = Color3.fromRGB(58, 28, 76)
	eventBanner.Font = Enum.Font.GothamBold
	eventBanner.TextSize = 11
	eventBanner.TextColor3 = Color3.fromRGB(235, 195, 255)
	eventBanner.Visible = false
	eventBanner.Parent = screen
	UIStyle.StylePanel(eventBanner, 6, Color3.fromRGB(205, 125, 255))

	local enemyBg, enemyFill, enemyLabel = createBar(
		screen,
		UDim2.new(0.5, -175, 0, 16),
		UDim2.fromOffset(350, 26),
		Color3.fromRGB(210, 72, 68)
	)
	enemyBg.Visible = false

	local _, xpFill, xpLabel = createBar(
		screen,
		UDim2.new(0, 16, 1, -116),
		UDim2.fromOffset(226, 18),
		Color3.fromRGB(145, 118, 245)
	)
	local _, hpFill, hpLabel = createBar(
		screen,
		UDim2.new(0, 16, 1, -92),
		UDim2.fromOffset(226, 22),
		Color3.fromRGB(72, 198, 120)
	)
	local _, manaFill, manaLabel = createBar(
		screen,
		UDim2.new(0, 16, 1, -64),
		UDim2.fromOffset(226, 20),
		Color3.fromRGB(56, 178, 255)
	)
	local _, dashFill, dashLabel = createBar(
		screen,
		UDim2.new(0, 16, 1, -36),
		UDim2.fromOffset(176, 18),
		Color3.fromRGB(120, 235, 220)
	)

	local qualityButton = Instance.new("TextButton")
	qualityButton.Size = UDim2.fromOffset(186, 34)
	qualityButton.AnchorPoint = Vector2.new(1, 0)
	qualityButton.Position = UDim2.new(1, -16, 0, 16)
	qualityButton.BackgroundColor3 = Color3.fromRGB(18, 24, 34)
	qualityButton.Font = Enum.Font.GothamBold
	qualityButton.TextSize = 12
	qualityButton.TextColor3 = Color3.fromRGB(80, 220, 255)
	qualityButton.Parent = screen
	UIStyle.StylePanel(qualityButton, 8, Color3.fromRGB(80, 185, 225))

	local currentFps = 60
	local frameCount = 0
	local elapsed = 0

	local function refreshQualityText()
		qualityButton.Text =
			string.format("%s [F2] · %d FPS", GraphicsController.GetCurrent(), currentFps)
	end
	refreshQualityText()

	qualityButton.Activated:Connect(function()
		GraphicsController.Cycle()
		refreshQualityText()
	end)
	GraphicsController.OnChanged(refreshQualityText)
	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if not gameProcessed and input.KeyCode == Enum.KeyCode.F2 then
			GraphicsController.Cycle()
			refreshQualityText()
		end
	end)

	local actionBar = Instance.new("Frame")
	actionBar.Size = UDim2.fromOffset(796, 58)
	actionBar.AnchorPoint = Vector2.new(0.5, 1)
	actionBar.Position = UDim2.new(0.5, 0, 1, -16)
	actionBar.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	actionBar.Parent = screen
	UIStyle.StylePanel(actionBar, 10, Color3.fromRGB(82, 175, 222))

	local barLayout = Instance.new("UIListLayout")
	barLayout.FillDirection = Enum.FillDirection.Horizontal
	barLayout.Padding = UDim.new(0, 5)
	barLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	barLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	barLayout.Parent = actionBar

	local function makeActionBtn(
		width: number,
		bgColor: Color3,
		text: string,
		cb: () -> ()
	): TextButton
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.fromOffset(width, 46)
		btn.BackgroundColor3 = bgColor
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 10
		btn.TextWrapped = true
		btn.TextColor3 = Color3.fromRGB(236, 248, 255)
		btn.Text = text
		btn.Parent = actionBar
		UIStyle.AddCorner(btn, 7)
		btn.Activated:Connect(cb)
		return btn
	end

	local lockBtn = makeActionBtn(54, Color3.fromRGB(34, 42, 56), "Lock\n[F]", function()
		local t = CameraController.ToggleLock()
		if t and localPlayer.Character then
			ProceduralAnimController.MarkCombatActive(localPlayer.Character, 6.0)
		end
	end)
	local heavyBtn = makeActionBtn(62, Color3.fromRGB(72, 56, 36), "Break\n[X]", function()
		CombatController.TriggerHeavyAttack()
	end)
	makeActionBtn(54, Color3.fromRGB(48, 58, 78), "Parry\n[Z]", function()
		remotes.GuardState:FireServer(true)
		task.delay(0.32, function()
			remotes.GuardState:FireServer(false)
		end)
	end)
	local qBtn = makeActionBtn(98, Color3.fromRGB(28, 72, 98), "Skill [Q]", function()
		AbilityController.TriggerSlot("Q")
	end)
	local rBtn = makeActionBtn(98, Color3.fromRGB(38, 66, 98), "Skill [R]", function()
		AbilityController.TriggerSlot("R")
	end)
	local vBtn = makeActionBtn(90, Color3.fromRGB(86, 46, 118), "Ult [V]", function()
		AbilityController.TriggerSlot("V")
	end)
	vBtn.Visible = false
	local wispBtn = makeActionBtn(54, Color3.fromRGB(42, 58, 86), "Wisp\n[U]", function()
		remotes.ToggleCompanion:FireServer()
	end)
	local hpPotBtn = makeActionBtn(50, Color3.fromRGB(40, 88, 62), "HP [1]", function()
		remotes.UseItem:FireServer("VitalityElixir")
	end)
	local mpPotBtn = makeActionBtn(50, Color3.fromRGB(36, 74, 108), "MP [2]", function()
		remotes.UseItem:FireServer("AetherDraught")
	end)
	local furyPotBtn = makeActionBtn(50, Color3.fromRGB(102, 58, 36), "Fury [3]", function()
		remotes.UseItem:FireServer("FuryTonic")
	end)

	local infoCard = Instance.new("Frame")
	infoCard.Size = UDim2.fromOffset(410, 195)
	infoCard.AnchorPoint = Vector2.new(0.5, 1)
	infoCard.Position = UDim2.new(0.5, 0, 1, -84)
	infoCard.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
	infoCard.Visible = false
	infoCard.Parent = screen
	UIStyle.StylePanel(infoCard, 10, Color3.fromRGB(95, 200, 245))

	local infoText = Instance.new("TextLabel")
	infoText.Size = UDim2.new(1, -18, 1, -14)
	infoText.Position = UDim2.fromOffset(9, 7)
	infoText.BackgroundTransparency = 1
	infoText.TextXAlignment = Enum.TextXAlignment.Left
	infoText.TextYAlignment = Enum.TextYAlignment.Top
	infoText.TextWrapped = true
	infoText.Font = Enum.Font.Gotham
	infoText.TextSize = 11
	infoText.TextColor3 = Color3.fromRGB(220, 232, 245)
	infoText.Parent = infoCard

	makeActionBtn(30, Color3.fromRGB(34, 42, 56), "?", function()
		infoCard.Visible = not infoCard.Visible
	end)

	if UserInputService.TouchEnabled then
		local atkBtn = Instance.new("TextButton")
		atkBtn.Size = UDim2.fromOffset(80, 80)
		atkBtn.AnchorPoint = Vector2.new(1, 1)
		atkBtn.Position = UDim2.new(1, -20, 1, -92)
		atkBtn.BackgroundColor3 = Color3.fromRGB(48, 88, 128)
		atkBtn.Font = Enum.Font.GothamBold
		atkBtn.TextSize = 15
		atkBtn.TextColor3 = Color3.fromRGB(235, 248, 255)
		atkBtn.Text = "ATK"
		atkBtn.Parent = screen
		UIStyle.AddCorner(atkBtn, 40)
		atkBtn.Activated:Connect(function()
			CombatController.TriggerLightAttack()
		end)

		local dashBtn = Instance.new("TextButton")
		dashBtn.Size = UDim2.fromOffset(76, 46)
		dashBtn.AnchorPoint = Vector2.new(1, 1)
		dashBtn.Position = UDim2.new(1, -22, 1, -22)
		dashBtn.BackgroundColor3 = Color3.fromRGB(24, 34, 48)
		dashBtn.Font = Enum.Font.GothamBold
		dashBtn.TextSize = 13
		dashBtn.TextColor3 = Color3.fromRGB(225, 242, 255)
		dashBtn.Text = "DODGE"
		dashBtn.Parent = screen
		UIStyle.AddCorner(dashBtn, 12)
		dashBtn.Activated:Connect(function()
			MovementController.TriggerDash()
		end)
	end

	RunService.RenderStepped:Connect(function(dt: number)
		frameCount += 1
		elapsed += dt
		if elapsed >= 0.5 then
			currentFps = math.floor((frameCount / elapsed) + 0.5)
			frameCount = 0
			elapsed = 0
			refreshQualityText()
		end

		local char = localPlayer.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		local playerPos = if root and root:IsA("BasePart") then root.Position else nil

		local ev = ProfileClientState.GetWorldEvent()
		eventBanner.Visible = ev ~= ""
		eventBanner.Text = ev

		local chain = CombatController.GetComboChain()
		if chain >= 2 then
			comboLabel.Visible = true
			comboLabel.Text = string.format("%d HITS!", chain)
		else
			comboLabel.Visible = false
		end

		local profile = ProfileClientState.GetProfile()
		if profile then
			local race = RaceDefs.ById[profile.RaceId]
			local raceName = if race
				then (if profile.RaceEvolved then race.EvolvedName else race.Name)
				else profile.RaceId
			local cls = ClassDefs.ById[profile.ActiveClassId]
			local ench = if profile.WeaponEnchant and EnchantDefs.ById[profile.WeaponEnchant]
				then (" · " .. EnchantDefs.ById[profile.WeaponEnchant].Name)
				else ""
			identityLabel.Text = string.format(
				"%s %s · Lv.%d · %dA%s",
				raceName,
				if cls then cls.Name else profile.ActiveClassId,
				profile.Level,
				profile.Aurels,
				ench
			)

			local pvpFlag = if localPlayer:GetAttribute("PvpOptIn") == true
				then " · [DUEL PVP ON]"
				else ""
			local zone = if playerPos
					and playerPos.Y > 24
					and playerPos.Y < 60
				then "Sky-Ruins Archipelago"
				else ProfileClientState.GetZoneName(playerPos)
			zoneLabel.Text = zone .. pvpFlag

			local nextQuestText = "All Trials Complete — Challenge Abyssal Spire or Chrono Titan!"
			for _, q in QuestDefs do
				if not profile.CompletedQuests[q.Id] then
					nextQuestText = string.format("Quest: %s\n%s", q.Title, q.ObjectiveText)
					break
				end
			end
			questLabel.Text = nextQuestText

			local reqXp = CombatTuning.Progression.XpForNextLevel(profile.Level)
			xpFill.Size = UDim2.fromScale(math.clamp(profile.XP / reqXp, 0, 1), 1)
			xpLabel.Text = string.format(
				"Lv.%d · XP %d/%d · Mastery R%d",
				profile.Level,
				profile.XP,
				reqXp,
				profile.SkillMasteryRank
			)

			wispBtn.BackgroundColor3 = if profile.CompanionActive
				then Color3.fromRGB(45, 118, 152)
				else Color3.fromRGB(34, 42, 56)
			hpPotBtn.Text = string.format("HP [1]\nx%d", profile.Inventory.VitalityElixir or 0)
			mpPotBtn.Text = string.format("MP [2]\nx%d", profile.Inventory.AetherDraught or 0)
			furyPotBtn.Text = string.format("Fury[3]\nx%d", profile.Inventory.FuryTonic or 0)
		end

		if hum then
			hpFill.Size =
				UDim2.fromScale(math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1), 1)
			hpLabel.Text =
				string.format("HP %d / %d", math.ceil(hum.Health), math.floor(hum.MaxHealth))
		end
		local maxMana = (localPlayer:GetAttribute("MaxMana") :: number?)
			or CombatTuning.Mana.MaxMana
		if char then
			local mana = (char:GetAttribute("Mana") :: number?) or maxMana
			manaFill.Size = UDim2.fromScale(math.clamp(mana / maxMana, 0, 1), 1)
			manaLabel.Text = string.format("Mana %d / %d", math.floor(mana), maxMana)
		end

		local dashRem = MovementController.GetDashCooldownRemaining()
		dashFill.Size = UDim2.fromScale(math.clamp(1 - dashRem, 0, 1), 1)
		dashLabel.Text = if dashRem > 0
			then string.format("Dodge %.1fs", dashRem)
			else "Dodge Ready [Shift]"

		local heavyRem = CombatController.GetHeavyCooldownRemaining()
		heavyBtn.Text = if heavyRem > 0
			then string.format("Break\n%.1fs", heavyRem)
			else "Break\n[X]"

		local qSpec, rSpec, vSpec = AbilityController.GetActiveClassSkills()
		local function updateSkillBtn(btn: TextButton, spec: any, key: string)
			local rem = AbilityController.GetCooldownRemaining(spec.Id)
			btn.Text = if rem > 0
				then string.format("%s\n(%.1fs)", spec.DisplayName, rem)
				else string.format("%s [%s]\n%d MP", spec.DisplayName, key, spec.ManaCost)
			btn.BackgroundColor3 = if rem > 0
				then Color3.fromRGB(36, 42, 52)
				else Color3.fromRGB(28, 72, 98)
		end
		updateSkillBtn(qBtn, qSpec, "Q")
		updateSkillBtn(rBtn, rSpec, "R")
		if vSpec then
			vBtn.Visible = true
			updateSkillBtn(vBtn, vSpec, "V")
		else
			vBtn.Visible = false
		end

		if infoCard.Visible then
			infoText.Text = string.format(
				"[Z] Hold Guard / Tap at impact for PERFECT PARRY (extends EXPOSED!).\n[X] Heavy Breaker: 1.75x Counter on EXPOSED.\n[U] Toggle Astral Wisp Companion.\n\n[Q] %s (%d MP): %s\n[R] %s (%d MP): %s%s",
				qSpec.DisplayName,
				qSpec.ManaCost,
				qSpec.Purpose,
				rSpec.DisplayName,
				rSpec.ManaCost,
				rSpec.Purpose,
				if vSpec then ("\n[V] " .. vSpec.DisplayName .. ": " .. vSpec.Purpose) else ""
			)
		end

		local locked = CameraController.GetLockedTarget()
		if locked and char then
			ProceduralAnimController.MarkCombatActive(char, 0.5)
		end
		lockBtn.BackgroundColor3 = if locked
			then Color3.fromRGB(45, 130, 168)
			else Color3.fromRGB(34, 42, 56)
		lockBtn.Text = if locked then "Locked\n[F]" else "Lock\n[F]"

		local displayTarget = findActiveEnemyDisplay(playerPos)
		if displayTarget then
			local eHum = displayTarget:FindFirstChildOfClass("Humanoid")
			if eHum then
				enemyBg.Visible = true
				enemyFill.Size =
					UDim2.fromScale(math.clamp(eHum.Health / math.max(1, eHum.MaxHealth), 0, 1), 1)
				local state = (displayTarget:GetAttribute("EnemyState") :: string?) or "Idle"
				local arch = (displayTarget:GetAttribute("ArchetypeId") :: string?) or "Enemy"
				if state == "Windup" then
					enemyFill.BackgroundColor3 = Color3.fromRGB(255, 62, 46)
					enemyLabel.Text = arch .. " · WINDUP (DODGE or PARRY [Z]!)"
				elseif state == "Exposed" then
					enemyFill.BackgroundColor3 = Color3.fromRGB(72, 232, 255)
					enemyLabel.Text = arch .. " · EXPOSED (COUNTER!)"
				else
					enemyFill.BackgroundColor3 = Color3.fromRGB(210, 72, 68)
					enemyLabel.Text = string.format(
						"%s %d / %d",
						arch,
						math.ceil(eHum.Health),
						math.floor(eHum.MaxHealth)
					)
				end
			end
		else
			enemyBg.Visible = false
		end
	end)
end

return PrototypeHUD
