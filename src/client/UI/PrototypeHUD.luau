--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AbilityDefs = require(Shared.Definitions.AbilityDefs)

local AbilityController = require(script.Parent.Parent.Controllers.AbilityController)
local GraphicsController = require(script.Parent.Parent.Controllers.GraphicsController)
local MovementController = require(script.Parent.Parent.Controllers.MovementController)

local PrototypeHUD = {}

local function addCorner(parent: GuiObject, radiusPx: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radiusPx)
	corner.Parent = parent
end

function PrototypeHUD.Init()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui") :: PlayerGui
	local screen = Instance.new("ScreenGui")
	screen.Name = "AscendantPrototypeHUD"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.Parent = playerGui

	-- Top-left phase badge + controls hint
	local badge = Instance.new("Frame")
	badge.Size = UDim2.fromOffset(330, 56)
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
	badgeText.TextSize = 13
	badgeText.TextColor3 = Color3.fromRGB(228, 236, 246)
	badgeText.TextWrapped = true
	badgeText.Text =
		"PHASE 1 SLICE · Verdant Outpost [TEMP_GREYBOX]\nWASD Move · Shift Dash · Q Astral Wave · RMB Orbit"
	badgeText.Parent = badge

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

	-- Bottom-center Ability slot + '?' Ability Info card
	local abilityFrame = Instance.new("Frame")
	abilityFrame.Size = UDim2.fromOffset(176, 56)
	abilityFrame.AnchorPoint = Vector2.new(0.5, 1)
	abilityFrame.Position = UDim2.new(0.5, 0, 1, -20)
	abilityFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
	abilityFrame.BackgroundTransparency = 0.15
	abilityFrame.Parent = screen
	addCorner(abilityFrame, 10)

	local castButton = Instance.new("TextButton")
	castButton.Size = UDim2.new(1, -46, 1, -8)
	castButton.Position = UDim2.fromOffset(4, 4)
	castButton.BackgroundColor3 = Color3.fromRGB(28, 72, 98)
	castButton.Font = Enum.Font.GothamBold
	castButton.TextSize = 14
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
	infoCard.Size = UDim2.fromOffset(310, 130)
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
		"%s (Cooldown: %.1fs | Range: %d | Width: %d)\n%s\nLimitation: %s",
		spec.DisplayName,
		spec.CooldownSeconds,
		spec.RangeStuds,
		spec.WidthStuds,
		spec.Purpose,
		spec.Limitation
	)
	infoText.Parent = infoCard

	infoButton.Activated:Connect(function()
		infoCard.Visible = not infoCard.Visible
	end)

	-- Touch-friendly Dash button when on mobile/touch device
	if UserInputService.TouchEnabled then
		local dashBtn = Instance.new("TextButton")
		dashBtn.Size = UDim2.fromOffset(88, 56)
		dashBtn.AnchorPoint = Vector2.new(1, 1)
		dashBtn.Position = UDim2.new(1, -24, 1, -24)
		dashBtn.BackgroundColor3 = Color3.fromRGB(24, 34, 48)
		dashBtn.Font = Enum.Font.GothamBold
		dashBtn.TextSize = 15
		dashBtn.TextColor3 = Color3.fromRGB(225, 242, 255)
		dashBtn.Text = "DASH"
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

		local rem = AbilityController.GetCooldownRemaining()
		if rem > 0 then
			castButton.Text = string.format("Astral Wave (%.1fs)", rem)
			castButton.BackgroundColor3 = Color3.fromRGB(36, 42, 52)
		else
			castButton.Text = "Astral Wave [Q]"
			castButton.BackgroundColor3 = Color3.fromRGB(28, 72, 98)
		end
	end)
end

return PrototypeHUD
