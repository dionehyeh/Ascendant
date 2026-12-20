--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AbilityDefs = require(Shared.Definitions.AbilityDefs)
local CombatTuning = require(Shared.Config.CombatTuning)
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
	label.TextSize = 12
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
			local d = (child.PrimaryPart.Position - playerPos).Magnitude
			if d < bestDist then
				bestDist = d
				best = child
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

	-- Top-left phase badge + controls legend
	local badge = Instance.new("Frame")
	badge.Size = UDim2.fromOffset(420, 56)
	badge.Position = UDim2.fromOffset(16, 16)
	badge.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	badge.BackgroundTransparency = 0.2
	badge.Parent = screen
	addCorner(badge, 8)

	local badgeText = Instance.new("TextLabel")
	badgeText.Size = UDim2.new(1, -16, 1, -8)
	badgeText.Position = UDim2.fromOffset(8, 4)
	badgeText.BackgroundTransparency = 1
	badgeText.TextXAlignment = Enum.TextXAlignment.Left
	badgeText.Font = Enum.Font.GothamMedium
	badgeText.TextSize = 12
	badgeText.TextColor3 = Color3.fromRGB(228, 236, 246)
	badgeText.TextWrapped = true
	badgeText.Text =
		"VERDANT OUTPOST · Phase 3-4 Slice\nLMB Combo · Shift Dodge · Q Astral Wave · F Lock · E Interact"
	badgeText.Parent = badge

	-- Top-center target bar
	local enemyBg, enemyFill, enemyLabel = createBar(
		screen,
		UDim2.new(0.5, -155, 0, 16),
		UDim2.fromOffset(310, 26),
		Color3.fromRGB(210, 72, 68)
	)
	enemyBg.Visible = false

	-- Bottom-left Level/XP + Player HP + Dash bars
	local _, xpFill, xpLabel = createBar(
		screen,
		UDim2.new(0, 16, 1, -92),
		UDim2.fromOffset(220, 20),
		Color3.fromRGB(130, 118, 245)
	)
	local _, hpFill, hpLabel = createBar(
		screen,
		UDim2.new(0, 16, 1, -64),
		UDim2.fromOffset(220, 22),
		Color3.fromRGB(72, 198, 120)
	)
	local _, dashFill, dashLabel = createBar(
		screen,
		UDim2.new(0, 16, 1, -36),
		UDim2.fromOffset(160, 18),
		Color3.fromRGB(80, 210, 255)
	)

	-- Top-right Graphics Profile switcher + live FPS
	local qualityButton = Instance.new("TextButton")
	qualityButton.Size = UDim2.fromOffset(180, 38)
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

	GraphicsController.OnChanged(function()
		refreshQualityText()
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if not gameProcessed and input.KeyCode == Enum.KeyCode.F2 then
			GraphicsController.Cycle()
			refreshQualityText()
		end
	end)

	-- Bottom-center Ability & Lock bar
	local abilityFrame = Instance.new("Frame")
	abilityFrame.Size = UDim2.fromOffset(258, 56)
	abilityFrame.AnchorPoint = Vector2.new(0.5, 1)
	abilityFrame.Position = UDim2.new(0.5, 0, 1, -20)
	abilityFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	abilityFrame.BackgroundTransparency = 0.15
	abilityFrame.Parent = screen
	addCorner(abilityFrame, 10)

	local lockButton = Instance.new("TextButton")
	lockButton.Size = UDim2.fromOffset(66, 48)
	lockButton.Position = UDim2.fromOffset(4, 4)
	lockButton.BackgroundColor3 = Color3.fromRGB(34, 42, 56)
	lockButton.Font = Enum.Font.GothamBold
	lockButton.TextSize = 12
	lockButton.TextColor3 = Color3.fromRGB(205, 225, 245)
	lockButton.Text = "Lock [F]"
	lockButton.Parent = abilityFrame
	addCorner(lockButton, 8)

	lockButton.Activated:Connect(function()
		CameraController.ToggleLock()
	end)

	local castButton = Instance.new("TextButton")
	castButton.Size = UDim2.new(1, -118, 1, -8)
	castButton.Position = UDim2.fromOffset(74, 4)
	castButton.BackgroundColor3 = Color3.fromRGB(28, 72, 98)
	castButton.Font = Enum.Font.GothamBold
	castButton.TextSize = 12
	castButton.TextColor3 = Color3.fromRGB(235, 248, 255)
	castButton.Text = "Astral Wave [Q]"
	castButton.Parent = abilityFrame
	addCorner(castButton, 8)

	castButton.Activated:Connect(function()
		AbilityController.TriggerAstralWave()
	end)

	local infoButton = Instance.new("TextButton")
	infoButton.Size = UDim2.fromOffset(36, 48)
	infoButton.Position = UDim2.new(1, -40, 0, 4)
	infoButton.BackgroundColor3 = Color3.fromRGB(34, 42, 56)
	infoButton.Font = Enum.Font.GothamBold
	infoButton.TextSize = 16
	infoButton.TextColor3 = Color3.fromRGB(180, 225, 255)
	infoButton.Text = "?"
	infoButton.Parent = abilityFrame
	addCorner(infoButton, 8)

	local spec = AbilityDefs.AstralWave
	local infoCard = Instance.new("Frame")
	infoCard.Size = UDim2.fromOffset(340, 150)
	infoCard.AnchorPoint = Vector2.new(0.5, 1)
	infoCard.Position = UDim2.new(0.5, 0, 1, -86)
	infoCard.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
	infoCard.BackgroundTransparency = 0.08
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
	infoText.TextSize = 12
	infoText.TextColor3 = Color3.fromRGB(220, 232, 245)
	infoText.Text = string.format(
		"%s (CD: %.1fs | Range: %d | Base: %d | Counter: 1.5x)\n%s\nMastery: Landing hits levels Astral Mastery (+4 dmg/rank).\nLimitation: %s",
		spec.DisplayName,
		spec.CooldownSeconds,
		spec.RangeStuds,
		spec.BaseDamage,
		spec.Purpose,
		spec.Limitation
	)
	infoText.Parent = infoCard

	infoButton.Activated:Connect(function()
		infoCard.Visible = not infoCard.Visible
	end)

	if UserInputService.TouchEnabled then
		local atkBtn = Instance.new("TextButton")
		atkBtn.Size = UDim2.fromOffset(88, 88)
		atkBtn.AnchorPoint = Vector2.new(1, 1)
		atkBtn.Position = UDim2.new(1, -24, 1, -92)
		atkBtn.BackgroundColor3 = Color3.fromRGB(48, 88, 128)
		atkBtn.Font = Enum.Font.GothamBold
		atkBtn.TextSize = 16
		atkBtn.TextColor3 = Color3.fromRGB(235, 248, 255)
		atkBtn.Text = "ATK"
		atkBtn.Parent = screen
		addCorner(atkBtn, 44)
		atkBtn.Activated:Connect(function()
			CombatController.TriggerLightAttack()
		end)

		local dashBtn = Instance.new("TextButton")
		dashBtn.Size = UDim2.fromOffset(84, 52)
		dashBtn.AnchorPoint = Vector2.new(1, 1)
		dashBtn.Position = UDim2.new(1, -26, 1, -24)
		dashBtn.BackgroundColor3 = Color3.fromRGB(24, 34, 48)
		dashBtn.Font = Enum.Font.GothamBold
		dashBtn.TextSize = 14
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
			local reqXp = CombatTuning.Progression.XpForNextLevel(profile.Level)
			xpFill.Size = UDim2.fromScale(math.clamp(profile.XP / reqXp, 0, 1), 1)
			xpLabel.Text = string.format("Lv.%d · XP %d/%d", profile.Level, profile.XP, reqXp)
		end

		local char = localPlayer.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if hum then
			local hpRatio = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
			hpFill.Size = UDim2.fromScale(hpRatio, 1)
			hpLabel.Text =
				string.format("HP %d / %d", math.ceil(hum.Health), math.floor(hum.MaxHealth))
		end

		local dashRem = MovementController.GetDashCooldownRemaining()
		dashFill.Size = UDim2.fromScale(math.clamp(1 - dashRem, 0, 1), 1)
		dashLabel.Text = if dashRem > 0
			then string.format("Dodge %.1fs", dashRem)
			else "Dodge Ready [Shift]"

		local rankLabel = if profile then (" R" .. tostring(profile.AstralMasteryRank)) else ""
		local rem = AbilityController.GetCooldownRemaining()
		if rem > 0 then
			castButton.Text = string.format("Astral%s (%.1fs)", rankLabel, rem)
			castButton.BackgroundColor3 = Color3.fromRGB(36, 42, 52)
		else
			castButton.Text = string.format("Astral Wave%s [Q]", rankLabel)
			castButton.BackgroundColor3 = Color3.fromRGB(28, 72, 98)
		end

		local locked = CameraController.GetLockedTarget()
		lockButton.BackgroundColor3 = if locked
			then Color3.fromRGB(45, 130, 168)
			else Color3.fromRGB(34, 42, 56)
		lockButton.Text = if locked then "Locked [F]" else "Lock [F]"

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
					enemyLabel.Text = arch .. " · EXPOSED (COUNTER 1.5x!)"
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
