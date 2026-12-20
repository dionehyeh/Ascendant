--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AbilityDefs = require(Shared.Definitions.AbilityDefs)

local AbilityController = require(script.Parent.Parent.Controllers.AbilityController)
local CameraController = require(script.Parent.Parent.Controllers.CameraController)
local CombatController = require(script.Parent.Parent.Controllers.CombatController)
local GraphicsController = require(script.Parent.Parent.Controllers.GraphicsController)
local MovementController = require(script.Parent.Parent.Controllers.MovementController)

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

function PrototypeHUD.Init()
	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer:WaitForChild("PlayerGui") :: PlayerGui
	local screen = Instance.new("ScreenGui")
	screen.Name = "AscendantPrototypeHUD"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.Parent = playerGui

	-- Top-left phase badge + controls legend
	local badge = Instance.new("Frame")
	badge.Size = UDim2.fromOffset(410, 56)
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
		"PHASE 2 COMBAT · Verdant Outpost [TEMP_GREYBOX]\nLMB Combo · Shift Dodge (i-frames) · Q Astral Wave · Tab/MMB Lock"
	badgeText.Parent = badge

	-- Top-center Warden target bar + state banner
	local enemyBg, enemyFill, enemyLabel = createBar(
		screen,
		UDim2.new(0.5, -150, 0, 18),
		UDim2.fromOffset(300, 26),
		Color3.fromRGB(210, 72, 68)
	)
	enemyBg.Visible = false

	-- Bottom-left Player HP + Dash bars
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
	abilityFrame.Size = UDim2.fromOffset(244, 56)
	abilityFrame.AnchorPoint = Vector2.new(0.5, 1)
	abilityFrame.Position = UDim2.new(0.5, 0, 1, -20)
	abilityFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	abilityFrame.BackgroundTransparency = 0.15
	abilityFrame.Parent = screen
	addCorner(abilityFrame, 10)

	local lockButton = Instance.new("TextButton")
	lockButton.Size = UDim2.fromOffset(58, 48)
	lockButton.Position = UDim2.fromOffset(4, 4)
	lockButton.BackgroundColor3 = Color3.fromRGB(34, 42, 56)
	lockButton.Font = Enum.Font.GothamBold
	lockButton.TextSize = 12
	lockButton.TextColor3 = Color3.fromRGB(205, 225, 245)
	lockButton.Text = "Lock"
	lockButton.Parent = abilityFrame
	addCorner(lockButton, 8)

	lockButton.Activated:Connect(function()
		CameraController.ToggleLock()
	end)

	local castButton = Instance.new("TextButton")
	castButton.Size = UDim2.new(1, -110, 1, -8)
	castButton.Position = UDim2.fromOffset(66, 4)
	castButton.BackgroundColor3 = Color3.fromRGB(28, 72, 98)
	castButton.Font = Enum.Font.GothamBold
	castButton.TextSize = 13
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

	-- Toggleable Ability Info Card (Blueprint Sec 12)
	local spec = AbilityDefs.AstralWave
	local infoCard = Instance.new("Frame")
	infoCard.Size = UDim2.fromOffset(330, 145)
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
		"%s (CD: %.1fs | Range: %d | Dmg: %d | Counter: 1.5x)\n%s\nTip: Dodge Warden red slam to open a 1.4s cyan EXPOSED window.\nLimitation: %s",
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

	-- Touch controls for mobile testing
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

		local char = localPlayer.Character
		local hum = if char then char:FindFirstChildOfClass("Humanoid") else nil
		if hum then
			local hpRatio = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
			hpFill.Size = UDim2.fromScale(hpRatio, 1)
			hpLabel.Text =
				string.format("HP %d / %d", math.ceil(hum.Health), math.floor(hum.MaxHealth))
		end

		local dashRem = MovementController.GetDashCooldownRemaining()
		local dashRatio = math.clamp(1 - dashRem, 0, 1)
		dashFill.Size = UDim2.fromScale(dashRatio, 1)
		dashLabel.Text = if dashRem > 0
			then string.format("Dodge %.1fs", dashRem)
			else "Dodge Ready [Shift]"

		local rem = AbilityController.GetCooldownRemaining()
		if rem > 0 then
			castButton.Text = string.format("Astral Wave (%.1fs)", rem)
			castButton.BackgroundColor3 = Color3.fromRGB(36, 42, 52)
		else
			castButton.Text = "Astral Wave [Q]"
			castButton.BackgroundColor3 = Color3.fromRGB(28, 72, 98)
		end

		local locked = CameraController.GetLockedTarget()
		lockButton.BackgroundColor3 = if locked
			then Color3.fromRGB(45, 130, 168)
			else Color3.fromRGB(34, 42, 56)
		lockButton.Text = if locked then "Locked" else "Lock"

		local outpost = Workspace:FindFirstChild("VerdantOutpost")
		local warden = if outpost
			then outpost:FindFirstChild("WardenConstruct_TEMP_GREYBOX")
			else nil
		if warden and warden:IsA("Model") then
			local wHum = warden:FindFirstChildOfClass("Humanoid")
			if wHum then
				enemyBg.Visible = true
				local wRatio = math.clamp(wHum.Health / math.max(1, wHum.MaxHealth), 0, 1)
				enemyFill.Size = UDim2.fromScale(wRatio, 1)
				local state = (warden:GetAttribute("EnemyState") :: string?) or "Idle"
				if state == "Windup" then
					enemyFill.BackgroundColor3 = Color3.fromRGB(255, 62, 46)
					enemyLabel.Text = "Warden · WINDUP (DODGE!)"
				elseif state == "Exposed" then
					enemyFill.BackgroundColor3 = Color3.fromRGB(72, 232, 255)
					enemyLabel.Text = "Warden · EXPOSED (COUNTER 1.5x!)"
				else
					enemyFill.BackgroundColor3 = Color3.fromRGB(210, 72, 68)
					enemyLabel.Text = string.format(
						"Warden %d / %d",
						math.ceil(wHum.Health),
						math.floor(wHum.MaxHealth)
					)
				end
			end
		end
	end)
end

return PrototypeHUD
