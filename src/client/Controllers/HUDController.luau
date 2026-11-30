--!strict
--[[
	HUDController
	Minimal Phase 1 status HUD rendering server-synced Health, Stamina, Mana bars,
	current movement/combat state, and control hints.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTypes = require(Shared.Types.CombatTypes)
local MovementConstants = require(Shared.Constants.MovementConstants)
local NetworkConstants = require(Shared.Constants.NetworkConstants)

local NetworkClient = require(script.Parent.Parent.Core.NetworkClient)
local CameraController = require(script.Parent.Parent.Core.CameraController)

type ResourceSnapshot = CombatTypes.ResourceSnapshot

local HUDController = {
	Name = "HUDController",
	Dependencies = { "NetworkClient", "CameraController" },
}

type BarRefs = {
	fill: Frame,
	valueLabel: TextLabel,
}

local localPlayer = Players.LocalPlayer
local healthBar: BarRefs? = nil
local staminaBar: BarRefs? = nil
local manaBar: BarRefs? = nil
local stateLabel: TextLabel? = nil
local crosshairFrame: Frame? = nil

local function createResourceBar(
	parent: Frame,
	name: string,
	labelText: string,
	fillColor: Color3,
	order: number
): BarRefs
	local row = Instance.new("Frame")
	row.Name = name
	row.Size = UDim2.new(1, 0, 0, 22)
	row.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
	row.BackgroundTransparency = 0.15
	row.BorderSizePixel = 0
	row.LayoutOrder = order
	row.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 5)
	corner.Parent = row

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(60, 68, 86)
	stroke.Thickness = 1
	stroke.Parent = row

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.new(1, 0, 1, 0)
	fill.BackgroundColor3 = fillColor
	fill.BorderSizePixel = 0
	fill.Parent = row

	local fillCorner = Instance.new("UICorner")
	fillCorner.CornerRadius = UDim.new(0, 5)
	fillCorner.Parent = fill

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(0.4, 0, 1, 0)
	title.Position = UDim2.fromOffset(8, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.Text = labelText
	title.TextColor3 = Color3.fromRGB(240, 244, 250)
	title.TextSize = 11
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 2
	title.Parent = row

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Name = "Value"
	valueLabel.Size = UDim2.new(0.55, -8, 1, 0)
	valueLabel.Position = UDim2.new(0.45, 0, 0, 0)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Font = Enum.Font.GothamMedium
	valueLabel.Text = "100 / 100"
	valueLabel.TextColor3 = Color3.fromRGB(240, 244, 250)
	valueLabel.TextSize = 11
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right
	valueLabel.ZIndex = 2
	valueLabel.Parent = row

	return {
		fill = fill,
		valueLabel = valueLabel,
	}
end

local function updateBar(bar: BarRefs?, current: number, maxValue: number)
	if not bar then
		return
	end
	local safeMax = math.max(1, maxValue)
	local ratio = math.clamp(current / safeMax, 0, 1)
	TweenService:Create(
		bar.fill,
		TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = UDim2.new(ratio, 0, 1, 0) }
	):Play()
	bar.valueLabel.Text = `{math.floor(current + 0.5)} / {math.floor(safeMax + 0.5)}`
end

local function buildGui()
	local playerGui = localPlayer:WaitForChild("PlayerGui")

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "AscendantHUD"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = false
	screenGui.Parent = playerGui

	local container = Instance.new("Frame")
	container.Name = "StatusPanel"
	container.Size = UDim2.fromOffset(310, 118)
	container.Position = UDim2.new(0, 18, 1, -136)
	container.BackgroundColor3 = Color3.fromRGB(12, 14, 20)
	container.BackgroundTransparency = 0.25
	container.BorderSizePixel = 0
	container.Parent = screenGui

	local containerCorner = Instance.new("UICorner")
	containerCorner.CornerRadius = UDim.new(0, 8)
	containerCorner.Parent = container

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 8)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = container

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 5)
	layout.Parent = container

	local header = Instance.new("TextLabel")
	header.Name = "StateLabel"
	header.Size = UDim2.new(1, 0, 0, 16)
	header.BackgroundTransparency = 1
	header.Font = Enum.Font.GothamBold
	header.Text = "STATE: IDLE  |  LMB/X Hit · E/Y Bolt · Q Dodge · F Block"
	header.TextColor3 = Color3.fromRGB(205, 214, 232)
	header.TextSize = 10
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.LayoutOrder = 0
	header.Parent = container
	stateLabel = header

	healthBar = createResourceBar(container, "HealthBar", "HP", Color3.fromRGB(206, 62, 74), 1)
	staminaBar = createResourceBar(container, "StaminaBar", "STAMINA", Color3.fromRGB(224, 168, 52), 2)
	manaBar = createResourceBar(container, "ManaBar", "MANA", Color3.fromRGB(64, 156, 236), 3)

	-- Center crosshair visible in FPS mode
	local crosshair = Instance.new("Frame")
	crosshair.Name = "FPSCrosshair"
	crosshair.Size = UDim2.fromOffset(14, 14)
	crosshair.Position = UDim2.new(0.5, -7, 0.5, -7)
	crosshair.BackgroundTransparency = 1
	crosshair.Visible = CameraController.GetViewMode() == "FPS"
	crosshair.Parent = screenGui

	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(4, 4)
	dot.Position = UDim2.new(0.5, -2, 0.5, -2)
	dot.BackgroundColor3 = Color3.fromRGB(220, 244, 255)
	dot.BorderSizePixel = 0
	dot.Parent = crosshair
	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(1, 0)
	dotCorner.Parent = dot

	local ring = Instance.new("UIStroke")
	ring.Color = Color3.fromRGB(115, 225, 255)
	ring.Thickness = 1.2
	ring.Transparency = 0.25
	ring.Parent = crosshair
	local ringCorner = Instance.new("UICorner")
	ringCorner.CornerRadius = UDim.new(1, 0)
	ringCorner.Parent = crosshair

	crosshairFrame = crosshair
end

local function refreshStateText(character: Model?)
	if not stateLabel then
		return
	end
	local rawState = if character then character:GetAttribute(MovementConstants.ATTRIBUTES.COMBAT_STATE) else nil
	local stateText = if type(rawState) == "string" then string.upper(rawState) else "IDLE"
	local viewText = CameraController.GetViewMode()
	stateLabel.Text = `STATE: {stateText} [{viewText}]  |  V View · LMB/X Hit · E/Y Bolt · Q Dodge`
end

function HUDController:Init()
	buildGui()

	CameraController.ViewModeChanged:Connect(function(mode: CameraController.ViewMode)
		if crosshairFrame then
			crosshairFrame.Visible = mode == "FPS"
		end
		refreshStateText(localPlayer.Character)
	end)

	local syncEvent = NetworkClient.GetEvent(NetworkConstants.CHANNELS.RESOURCE_SYNC.name)
	syncEvent.OnClientEvent:Connect(function(payload: unknown)
		if type(payload) ~= "table" then
			return
		end
		local snapshot = payload :: ResourceSnapshot
		updateBar(healthBar, snapshot.health, snapshot.maxHealth)
		updateBar(staminaBar, snapshot.stamina, snapshot.maxStamina)
		updateBar(manaBar, snapshot.mana, snapshot.maxMana)
	end)

	local function bindCharacter(character: Model)
		refreshStateText(character)
		character:GetAttributeChangedSignal(MovementConstants.ATTRIBUTES.COMBAT_STATE):Connect(function()
			refreshStateText(character)
		end)
	end

	localPlayer.CharacterAdded:Connect(bindCharacter)
	if localPlayer.Character then
		bindCharacter(localPlayer.Character)
	end
end

function HUDController:Start()
	NetworkClient.FireServer(NetworkConstants.CHANNELS.RESOURCE_SYNC.name)
end

return HUDController
