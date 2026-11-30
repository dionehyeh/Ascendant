--!strict
--[[
	VFXController
	Client-only, object-pooled visual feedback for melee slashes, Arcane Bolts,
	hit impacts, floating combat text, and Sparring Totem telegraphs.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTypes = require(Shared.Types.CombatTypes)
local NetworkConstants = require(Shared.Constants.NetworkConstants)

local NetworkClient = require(script.Parent.Parent.Core.NetworkClient)
local HapticController = require(script.Parent.Parent.Core.HapticController)
local CameraController = require(script.Parent.Parent.Core.CameraController)

type CombatFeedbackPayload = CombatTypes.CombatFeedbackPayload

local PARK_CFRAME = CFrame.new(0, -500, 0)
local INITIAL_PART_POOL_SIZE = 24
local INITIAL_TEXT_POOL_SIZE = 16

local VFXController = {
	Name = "VFXController",
	Dependencies = { "NetworkClient", "HapticController", "CameraController" },
}

local localPlayer = Players.LocalPlayer
local vfxFolder: Folder? = nil
local partPool: { Part } = {}
local textPool: { Part } = {}

local function createPooledPart(): Part
	local part = Instance.new("Part")
	part.Name = "PooledVFX"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.CFrame = PARK_CFRAME
	part.Transparency = 1
	part.Parent = vfxFolder
	return part
end

local function createPooledTextAnchor(): Part
	local anchor = Instance.new("Part")
	anchor.Name = "PooledFloatingText"
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.CFrame = PARK_CFRAME

	local gui = Instance.new("BillboardGui")
	gui.Name = "TextGui"
	gui.Size = UDim2.fromOffset(140, 36)
	gui.AlwaysOnTop = true
	gui.Enabled = false
	gui.Parent = anchor

	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextStrokeTransparency = 0.25
	label.TextStrokeColor3 = Color3.fromRGB(10, 12, 18)
	label.TextSize = 20
	label.Parent = gui

	anchor.Parent = vfxFolder
	return anchor
end

local function borrowPart(): Part
	local part = table.remove(partPool)
	if not part then
		part = createPooledPart()
	end
	return part :: Part
end

local function returnPart(part: Part)
	part.Shape = Enum.PartType.Block
	part.Transparency = 1
	part.CFrame = PARK_CFRAME
	table.insert(partPool, part)
end

local function spawnFloatingText(position: Vector3, text: string, color: Color3, textSize: number?)
	local anchor = table.remove(textPool)
	if not anchor then
		anchor = createPooledTextAnchor()
	end
	local node = anchor :: Part
	local gui = node:FindFirstChild("TextGui") :: BillboardGui
	local label = gui:FindFirstChild("Label") :: TextLabel

	node.CFrame = CFrame.new(position)
	label.Text = text
	label.TextColor3 = color
	label.TextSize = textSize or 20
	label.TextTransparency = 0
	label.TextStrokeTransparency = 0.25
	gui.Enabled = true

	TweenService:Create(
		node,
		TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ CFrame = CFrame.new(position + Vector3.new(0, 2.6, 0)) }
	):Play()

	TweenService:Create(
		label,
		TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ TextTransparency = 1, TextStrokeTransparency = 1 }
	):Play()

	task.delay(0.68, function()
		gui.Enabled = false
		node.CFrame = PARK_CFRAME
		table.insert(textPool, node)
	end)
end

local function playMeleeSlash(payload: CombatFeedbackPayload)
	if not payload.origin or not payload.direction then
		return
	end
	local part = borrowPart()
	local step = payload.comboStep or 1
	local slashColors = {
		Color3.fromRGB(145, 225, 255),
		Color3.fromRGB(115, 245, 215),
		Color3.fromRGB(255, 208, 92),
	}
	local tiltAngle = if step == 2 then math.rad(-28) elseif step == 3 then math.rad(0) else math.rad(28)

	part.Shape = Enum.PartType.Block
	part.Color = slashColors[step] or slashColors[1]
	part.Size = Vector3.new(5.2, 0.35, 1.8)
	part.Transparency = 0.05
	part.CFrame = CFrame.lookAt(payload.origin, payload.origin + payload.direction) * CFrame.Angles(0, 0, tiltAngle)

	local light = Instance.new("PointLight")
	light.Color = part.Color
	light.Range = 12
	light.Brightness = 2
	light.Parent = part

	TweenService:Create(part, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(8.2, 0.12, 2.8),
		Transparency = 1,
	}):Play()

	task.delay(0.22, function()
		light:Destroy()
		returnPart(part)
	end)
end

local function playArcaneBolt(payload: CombatFeedbackPayload)
	if not payload.origin or not payload.direction then
		return
	end
	local travelTime = math.max(0.08, payload.duration or 0.45)
	local distance = payload.radius or 50

	local part = borrowPart()
	part.Shape = Enum.PartType.Ball
	part.Color = Color3.fromRGB(92, 198, 255)
	part.Size = Vector3.new(2.2, 2.2, 2.2)
	part.Transparency = 0
	part.CFrame = CFrame.new(payload.origin)

	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(92, 198, 255)
	light.Range = 16
	light.Brightness = 2.5
	light.Parent = part

	local endPos = payload.origin + payload.direction * distance
	TweenService:Create(part, TweenInfo.new(travelTime, Enum.EasingStyle.Linear), { CFrame = CFrame.new(endPos) })
		:Play()

	task.delay(travelTime + 0.03, function()
		light:Destroy()
		returnPart(part)
	end)
end

local function playImpactBurst(position: Vector3, color: Color3, startSize: number, endSize: number, duration: number)
	local part = borrowPart()
	part.Shape = Enum.PartType.Ball
	part.Color = color
	part.Size = Vector3.new(startSize, startSize, startSize)
	part.Transparency = 0.2
	part.CFrame = CFrame.new(position)

	TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(endSize, endSize, endSize),
		Transparency = 1,
	}):Play()

	task.delay(duration + 0.02, function()
		returnPart(part)
	end)
end

local function playGroundRing(position: Vector3, radius: number, color: Color3, duration: number, startScale: number)
	local part = borrowPart()
	part.Shape = Enum.PartType.Cylinder
	part.Color = color
	part.Transparency = 0.55

	local diameter = radius * 2
	part.Size = Vector3.new(0.18, diameter * startScale, diameter * startScale)
	part.CFrame = CFrame.new(position + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, 0, math.rad(90))

	TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.18, diameter, diameter),
		Transparency = 0.85,
	}):Play()

	task.delay(duration + 0.02, function()
		returnPart(part)
	end)
end

local function playSkillWave(payload: CombatFeedbackPayload)
	if not payload.origin or not payload.direction then
		return
	end
	local color = payload.color or Color3.fromRGB(255, 118, 56)
	local range = payload.radius or 12

	local part = borrowPart()
	part.Shape = Enum.PartType.Block
	part.Color = color
	part.Size = Vector3.new(6.5, 0.45, 2.2)
	part.Transparency = 0.08
	part.CFrame = CFrame.lookAt(payload.origin, payload.origin + payload.direction)

	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 16
	light.Brightness = 2.4
	light.Parent = part

	local endCF =
		CFrame.lookAt(payload.origin + payload.direction * (range * 0.65), payload.origin + payload.direction * range)
	TweenService:Create(part, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = endCF,
		Size = Vector3.new(13.5, 0.16, 4.2),
		Transparency = 1,
	}):Play()

	task.delay(0.30, function()
		light:Destroy()
		returnPart(part)
	end)
end

local function handleFeedback(payload: CombatFeedbackPayload)
	if payload.kind == "MeleeSwing" then
		playMeleeSlash(payload)
	elseif payload.kind == "BoltCast" then
		playArcaneBolt(payload)
	elseif payload.kind == "SkillWave" then
		playSkillWave(payload)
		if payload.attackerUserId == localPlayer.UserId then
			CameraController.Shake(0.25, 0.12)
		end
	elseif payload.kind == "HealPulse" then
		if payload.position then
			local healColor = payload.color or Color3.fromRGB(255, 224, 118)
			playGroundRing(payload.position - Vector3.new(0, 2.2, 0), payload.radius or 7, healColor, 0.45, 0.2)
			playImpactBurst(payload.position, healColor, 1.4, 4.5, 0.35)
			spawnFloatingText(
				payload.position + Vector3.new(0, 2, 0),
				`+{math.floor(payload.damage or 0)} HP`,
				healColor,
				22
			)
		end
	elseif payload.kind == "BurnTick" then
		if payload.position then
			local burnColor = Color3.fromRGB(255, 128, 48)
			playImpactBurst(payload.position, burnColor, 0.5, 2.0, 0.18)
			spawnFloatingText(payload.position, `-{math.floor(payload.damage or 0)} BURN`, burnColor, 17)
		end
	elseif payload.kind == "Hit" then
		if payload.position then
			local isSelfHit = payload.targetUserId == localPlayer.UserId
			local color = if isSelfHit then Color3.fromRGB(255, 86, 94) else Color3.fromRGB(255, 224, 118)
			playImpactBurst(payload.position, color, 0.8, 3.2, 0.22)
			spawnFloatingText(payload.position, `-{math.floor(payload.damage or 0)}`, color, 22)
		end
		if payload.attackerUserId == localPlayer.UserId then
			HapticController.Trigger("Hit")
			CameraController.Shake(0.20, 0.09)
		elseif payload.targetUserId == localPlayer.UserId then
			HapticController.Trigger("Damaged")
			CameraController.Shake(0.45, 0.16)
		end
	elseif payload.kind == "Blocked" then
		if payload.position then
			playImpactBurst(payload.position, Color3.fromRGB(255, 200, 95), 1.2, 4.0, 0.24)
			spawnFloatingText(
				payload.position,
				`BLOCKED -{math.floor(payload.damage or 0)}`,
				Color3.fromRGB(255, 205, 105),
				18
			)
		end
		if payload.targetUserId == localPlayer.UserId then
			HapticController.Trigger("Block")
			CameraController.Shake(0.22, 0.10)
		end
	elseif payload.kind == "Parried" then
		if payload.position then
			playImpactBurst(payload.position, Color3.fromRGB(115, 240, 255), 1.6, 5.5, 0.30)
			spawnFloatingText(payload.position, "PARRY! +15 MP", Color3.fromRGB(115, 240, 255), 22)
		end
		if payload.targetUserId == localPlayer.UserId then
			HapticController.Trigger("Parry")
			CameraController.Shake(0.32, 0.14)
		end
	elseif payload.kind == "Dodged" then
		if payload.position then
			spawnFloatingText(payload.position, "DODGE!", Color3.fromRGB(165, 232, 255), 19)
		end
	elseif payload.kind == "TotemTelegraph" then
		if payload.position then
			playGroundRing(
				payload.position,
				payload.radius or 16,
				Color3.fromRGB(235, 72, 72),
				payload.duration or 1.2,
				0.15
			)
		end
	elseif payload.kind == "TotemPulse" then
		if payload.position then
			playGroundRing(
				payload.position,
				(payload.radius or 16) * 1.05,
				payload.color or Color3.fromRGB(255, 165, 92),
				0.28,
				0.4
			)
		end
	end
end

function VFXController:Init()
	local folder = Instance.new("Folder")
	folder.Name = "ClientVFXPool"
	folder.Parent = Workspace
	vfxFolder = folder

	for _ = 1, INITIAL_PART_POOL_SIZE do
		table.insert(partPool, createPooledPart())
	end
	for _ = 1, INITIAL_TEXT_POOL_SIZE do
		table.insert(textPool, createPooledTextAnchor())
	end

	local feedbackEvent = NetworkClient.GetEvent(NetworkConstants.CHANNELS.COMBAT_FEEDBACK.name)
	feedbackEvent.OnClientEvent:Connect(function(rawPayload: unknown)
		if type(rawPayload) ~= "table" then
			return
		end
		handleFeedback(rawPayload :: CombatFeedbackPayload)
	end)
end

return VFXController
