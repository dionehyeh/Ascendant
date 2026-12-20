--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClassDefs = require(Shared.Definitions.ClassDefs)
local CombatTuning = require(Shared.Config.CombatTuning)
local QuestDefs = require(Shared.Definitions.QuestDefs)
local RaceDefs = require(Shared.Definitions.RaceDefs)
local Remotes = require(Shared.Net.Remotes)

local AbilityController = require(script.Parent.Parent.Controllers.AbilityController)
local CameraController = require(script.Parent.Parent.Controllers.CameraController)
local CombatController = require(script.Parent.Parent.Controllers.CombatController)
local GraphicsController = require(script.Parent.Parent.Controllers.GraphicsController)
local MovementController = require(script.Parent.Parent.Controllers.MovementController)
local ProfileClientState = require(script.Parent.Parent.Controllers.ProfileClientState)
local PanelsUI = require(script.Parent.PanelsUI)

type RemotesTable = Remotes.RemotesTable

local PrototypeHUD = {}

local function addCorner(parent: GuiObject, radiusPx: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radiusPx)
	corner.Parent = parent
end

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
	bg.BackgroundTransparency = 0.15
	bg.Parent = parent
	addCorner(bg, 6)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = fillColor
	fill.BorderSizePixel = 0
	fill.Parent = bg
	addCorner(fill, 6)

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

	PanelsUI.Init(screen, remotes)

	-- Top-left Character Identity + Active Quest Tracker
	local badge = Instance.new("Frame")
	badge.Size = UDim2.fromOffset(330, 86)
	badge.Position = UDim2.fromOffset(16, 16)
	badge.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	badge.BackgroundTransparency = 0.16
	badge.Parent = screen
	addCorner(badge, 8)

	local identityLabel = Instance.new("TextLabel")
	identityLabel.Size = UDim2.new(1, -16, 0, 26)
	identityLabel.Position = UDim2.fromOffset(8, 6)
	identityLabel.BackgroundTransparency = 1
	identityLabel.TextXAlignment = Enum.TextXAlignment.Left
	identityLabel.Font = Enum.Font.GothamBold
	identityLabel.TextSize = 13
	identityLabel.TextColor3 = Color3.fromRGB(120, 232, 255)
	identityLabel.Text = "Sylvan Bladeweaver · Lv.1 · 40 Aurels"
	identityLabel.Parent = badge

	local questLabel = Instance.new("TextLabel")
	questLabel.Size = UDim2.new(1, -16, 0, 48)
	questLabel.Position = UDim2.fromOffset(8, 32)
	questLabel.BackgroundTransparency = 1
	questLabel.TextXAlignment = Enum.TextXAlignment.Left
	questLabel.TextYAlignment = Enum.TextYAlignment.Top
	questLabel.TextWrapped = true
	questLabel.Font = Enum.Font.Gotham
	questLabel.TextSize = 11
	questLabel.TextColor3 = Color3.fromRGB(220, 232, 244)
	questLabel.Parent = badge

	-- Top-center Target/Boss Bar
	local enemyBg, enemyFill, enemyLabel = createBar(
		screen,
		UDim2.new(0.5, -165, 0, 16),
		UDim2.fromOffset(330, 26),
		Color3.fromRGB(210, 72, 68)
	)
	enemyBg.Visible = false

	-- Bottom-left Bars (XP, HP, Mana, Dodge)
	local _, xpFill, xpLabel = createBar(
		screen,
		UDim2.new(0, 16, 1, -116),
		UDim2.fromOffset(220, 18),
		Color3.fromRGB(145, 118, 245)
	)
	local _, hpFill, hpLabel = createBar(
		screen,
		UDim2.new(0, 16, 1, -92),
		UDim2.fromOffset(220, 22),
		Color3.fromRGB(72, 198, 120)
	)
	local _, manaFill, manaLabel = createBar(
		screen,
		UDim2.new(0, 16, 1, -64),
		UDim2.fromOffset(220, 20),
		Color3.fromRGB(56, 178, 255)
	)
	local _, dashFill, dashLabel = createBar(
		screen,
		UDim2.new(0, 16, 1, -36),
		UDim2.fromOffset(170, 18),
		Color3.fromRGB(120, 235, 220)
	)

	-- Top-right Quality + FPS
	local qualityButton = Instance.new("TextButton")
	qualityButton.Size = UDim2.fromOffset(186, 36)
	qualityButton.AnchorPoint = Vector2.new(1, 0)
	qualityButton.Position = UDim2.new(1, -16, 0, 16)
	qualityButton.BackgroundColor3 = Color3.fromRGB(18, 24, 34)
	qualityButton.BackgroundTransparency = 0.15
	qualityButton.Font = Enum.Font.GothamBold
	qualityButton.TextSize = 13
	qualityButton.TextColor3 = Color3.fromRGB(80, 220, 255)
	qualityButton.Parent = screen
	addCorner(qualityButton, 8)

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

	-- Bottom-center Action Bar
	local actionBar = Instance.new("Frame")
	actionBar.Size = UDim2.fromOffset(568, 58)
	actionBar.AnchorPoint = Vector2.new(0.5, 1)
	actionBar.Position = UDim2.new(0.5, 0, 1, -18)
	actionBar.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	actionBar.BackgroundTransparency = 0.14
	actionBar.Parent = screen
	addCorner(actionBar, 10)

	local barLayout = Instance.new("UIListLayout")
	barLayout.FillDirection = Enum.FillDirection.Horizontal
	barLayout.Padding = UDim.new(0, 6)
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
		btn.TextSize = 11
		btn.TextWrapped = true
		btn.TextColor3 = Color3.fromRGB(236, 248, 255)
		btn.Text = text
		btn.Parent = actionBar
		addCorner(btn, 8)
		btn.Activated:Connect(cb)
		return btn
	end

	local lockBtn = makeActionBtn(64, Color3.fromRGB(34, 42, 56), "Lock [F]", function()
		CameraController.ToggleLock()
	end)
	local qBtn = makeActionBtn(104, Color3.fromRGB(28, 72, 98), "Skill [Q]", function()
		AbilityController.TriggerSlot("Q")
	end)
	local rBtn = makeActionBtn(104, Color3.fromRGB(38, 66, 98), "Skill [R]", function()
		AbilityController.TriggerSlot("R")
	end)
	local vBtn = makeActionBtn(96, Color3.fromRGB(86, 46, 118), "Ult [V]", function()
		AbilityController.TriggerSlot("V")
	end)
	vBtn.Visible = false
	local hpPotBtn = makeActionBtn(54, Color3.fromRGB(40, 88, 62), "HP [1]", function()
		remotes.UseItem:FireServer("VitalityElixir")
	end)
	local mpPotBtn = makeActionBtn(54, Color3.fromRGB(36, 74, 108), "MP [2]", function()
		remotes.UseItem:FireServer("AetherDraught")
	end)

	local infoCard = Instance.new("Frame")
	infoCard.Size = UDim2.fromOffset(380, 175)
	infoCard.AnchorPoint = Vector2.new(0.5, 1)
	infoCard.Position = UDim2.new(0.5, 0, 1, -86)
	infoCard.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
	infoCard.BackgroundTransparency = 0.06
	infoCard.Visible = false
	infoCard.Parent = screen
	addCorner(infoCard, 10)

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

	makeActionBtn(32, Color3.fromRGB(34, 42, 56), "?", function()
		infoCard.Visible = not infoCard.Visible
	end)

	if UserInputService.TouchEnabled then
		local atkBtn = Instance.new("TextButton")
		atkBtn.Size = UDim2.fromOffset(82, 82)
		atkBtn.AnchorPoint = Vector2.new(1, 1)
		atkBtn.Position = UDim2.new(1, -20, 1, -92)
		atkBtn.BackgroundColor3 = Color3.fromRGB(48, 88, 128)
		atkBtn.Font = Enum.Font.GothamBold
		atkBtn.TextSize = 15
		atkBtn.TextColor3 = Color3.fromRGB(235, 248, 255)
		atkBtn.Text = "ATK"
		atkBtn.Parent = screen
		addCorner(atkBtn, 41)
		atkBtn.Activated:Connect(function()
			CombatController.TriggerLightAttack()
		end)

		local dashBtn = Instance.new("TextButton")
		dashBtn.Size = UDim2.fromOffset(78, 48)
		dashBtn.AnchorPoint = Vector2.new(1, 1)
		dashBtn.Position = UDim2.new(1, -22, 1, -22)
		dashBtn.BackgroundColor3 = Color3.fromRGB(24, 34, 48)
		dashBtn.Font = Enum.Font.GothamBold
		dashBtn.TextSize = 13
		dashBtn.TextColor3 = Color3.fromRGB(225, 242, 255)
		dashBtn.Text = "DODGE"
		dashBtn.Parent = screen
		addCorner(dashBtn, 12)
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

		local profile = ProfileClientState.GetProfile()
		if profile then
			local race = RaceDefs.ById[profile.RaceId]
			local cls = ClassDefs.ById[profile.ActiveClassId]
			identityLabel.Text = string.format(
				"%s %s · Lv.%d · %d Aurels",
				if race then race.Name else profile.RaceId,
				if cls then cls.Name else profile.ActiveClassId,
				profile.Level,
				profile.Aurels
			)

			local nextQuestText =
				"All Outpost Trials Complete — Challenge Archon or Forge Sovereign Blade!"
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

			hpPotBtn.Text = string.format("HP [1]\nx%d", profile.Inventory.VitalityElixir or 0)
			mpPotBtn.Text = string.format("MP [2]\nx%d", profile.Inventory.AetherDraught or 0)
		end

		local char = localPlayer.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if hum then
			hpFill.Size =
				UDim2.fromScale(math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1), 1)
			hpLabel.Text =
				string.format("HP %d / %d", math.ceil(hum.Health), math.floor(hum.MaxHealth))
		end
		if char then
			local mana = (char:GetAttribute("Mana") :: number?) or CombatTuning.Mana.MaxMana
			manaFill.Size = UDim2.fromScale(math.clamp(mana / CombatTuning.Mana.MaxMana, 0, 1), 1)
			manaLabel.Text =
				string.format("Mana %d / %d", math.floor(mana), CombatTuning.Mana.MaxMana)
		end

		local dashRem = MovementController.GetDashCooldownRemaining()
		dashFill.Size = UDim2.fromScale(math.clamp(1 - dashRem, 0, 1), 1)
		dashLabel.Text = if dashRem > 0
			then string.format("Dodge %.1fs", dashRem)
			else "Dodge Ready [Shift]"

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
				"[Q] %s (%d MP, %.1fs CD): %s\nLimit: %s\n\n[R] %s (%d MP, %.1fs CD): %s\nLimit: %s%s",
				qSpec.DisplayName,
				qSpec.ManaCost,
				qSpec.CooldownSeconds,
				qSpec.Purpose,
				qSpec.Limitation,
				rSpec.DisplayName,
				rSpec.ManaCost,
				rSpec.CooldownSeconds,
				rSpec.Purpose,
				rSpec.Limitation,
				if vSpec then ("\n\n[V] " .. vSpec.DisplayName .. ": " .. vSpec.Purpose) else ""
			)
		end

		local locked = CameraController.GetLockedTarget()
		lockBtn.BackgroundColor3 = if locked
			then Color3.fromRGB(45, 130, 168)
			else Color3.fromRGB(34, 42, 56)
		lockBtn.Text = if locked then "Locked\n[F]" else "Lock\n[F]"

		local playerPos = if root and root:IsA("BasePart") then root.Position else nil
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
					enemyLabel.Text = arch .. " · WINDUP (DODGE!)"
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
