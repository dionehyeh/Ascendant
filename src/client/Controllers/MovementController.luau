--!strict
--[[
	MovementController
	Translates cross-platform movement intents into server requests and applies
	responsive local dash physics and temporary defense visual cues.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTypes = require(Shared.Types.CombatTypes)
local MovementConstants = require(Shared.Constants.MovementConstants)
local NetworkConstants = require(Shared.Constants.NetworkConstants)

local InputController = require(script.Parent.Parent.Core.InputController)
local NetworkClient = require(script.Parent.Parent.Core.NetworkClient)
local HapticController = require(script.Parent.Parent.Core.HapticController)

type InputAction = CombatTypes.InputAction
type MovementActionKind = CombatTypes.MovementActionKind

local INTENT_CHANNEL = NetworkConstants.CHANNELS.MOVEMENT_INTENT.name
local ATTRS = MovementConstants.ATTRIBUTES

local MovementController = {
	Name = "MovementController",
	Dependencies = { "InputController", "NetworkClient", "HapticController" },
}

local localPlayer = Players.LocalPlayer
local lastDodgeAttemptAt = 0
local stateHighlight: Highlight? = nil

local function sendIntent(action: MovementActionKind)
	NetworkClient.FireServer(INTENT_CHANNEL, action)
end

local function performLocalDash()
	local character = localPlayer.Character
	if not character then
		return
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return
	end

	local direction = humanoid.MoveDirection
	if direction.Magnitude < 0.05 then
		local camera = Workspace.CurrentCamera
		if camera then
			local flatLook = Vector3.new(camera.CFrame.LookVector.X, 0, camera.CFrame.LookVector.Z)
			if flatLook.Magnitude > 0.05 then
				direction = flatLook.Unit
			else
				direction = root.CFrame.LookVector
			end
		else
			direction = root.CFrame.LookVector
		end
	else
		direction = Vector3.new(direction.X, 0, direction.Z).Unit
	end

	local attachment = root:FindFirstChild("DodgeAttachment")
	if not attachment or not attachment:IsA("Attachment") then
		local newAttachment = Instance.new("Attachment")
		newAttachment.Name = "DodgeAttachment"
		newAttachment.Parent = root
		attachment = newAttachment
	end

	local existingVel = root:FindFirstChild("DodgeVelocity")
	if existingVel then
		existingVel:Destroy()
	end

	local velocity = Instance.new("LinearVelocity")
	velocity.Name = "DodgeVelocity"
	velocity.Attachment0 = attachment :: Attachment
	velocity.RelativeTo = Enum.ActuatorRelativeTo.World
	velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	velocity.PrimaryTangentAxis = Vector3.new(1, 0, 0)
	velocity.SecondaryTangentAxis = Vector3.new(0, 0, 1)
	velocity.MaxForce = 60000
	velocity.PlaneVelocity = Vector2.new(direction.X, direction.Z) * MovementConstants.DODGE.IMPULSE_SPEED
	velocity.Parent = root

	task.delay(MovementConstants.DODGE.DURATION_SECONDS, function()
		if velocity.Parent then
			velocity:Destroy()
		end
	end)
end

local function updateStateHighlight(character: Model)
	if not stateHighlight or stateHighlight.Parent ~= character then
		if stateHighlight then
			stateHighlight:Destroy()
		end
		local highlight = Instance.new("Highlight")
		highlight.Name = "MovementStateCue"
		highlight.FillTransparency = 1
		highlight.OutlineTransparency = 1
		highlight.DepthMode = Enum.HighlightDepthMode.Occluded
		highlight.Parent = character
		stateHighlight = highlight
	end

	local highlight = stateHighlight :: Highlight
	local isDodging = character:GetAttribute(ATTRS.IS_DODGING) == true
	local isBlocking = character:GetAttribute(ATTRS.IS_BLOCKING) == true

	if isDodging then
		highlight.FillColor = Color3.fromRGB(115, 225, 255)
		highlight.OutlineColor = Color3.fromRGB(185, 245, 255)
		highlight.FillTransparency = 0.65
		highlight.OutlineTransparency = 0.1
	elseif isBlocking then
		highlight.FillColor = Color3.fromRGB(255, 200, 95)
		highlight.OutlineColor = Color3.fromRGB(255, 230, 145)
		highlight.FillTransparency = 0.72
		highlight.OutlineTransparency = 0.15
	else
		highlight.FillTransparency = 1
		highlight.OutlineTransparency = 1
	end
end

local function bindCharacter(character: Model)
	updateStateHighlight(character)
	character:GetAttributeChangedSignal(ATTRS.IS_DODGING):Connect(function()
		updateStateHighlight(character)
	end)
	character:GetAttributeChangedSignal(ATTRS.IS_BLOCKING):Connect(function()
		updateStateHighlight(character)
	end)
end

function MovementController:Init()
	InputController.ActionBegan:Connect(function(action: InputAction)
		if action == "Sprint" then
			sendIntent("SprintStart")
		elseif action == "Block" then
			sendIntent("BlockStart")
		elseif action == "Dodge" then
			local now = os.clock()
			if (now - lastDodgeAttemptAt) < MovementConstants.DODGE.COOLDOWN_SECONDS then
				return
			end
			lastDodgeAttemptAt = now
			sendIntent("Dodge")
			performLocalDash()
			HapticController.Trigger("Dodge")
		end
	end)

	InputController.ActionEnded:Connect(function(action: InputAction)
		if action == "Sprint" then
			sendIntent("SprintEnd")
		elseif action == "Block" then
			sendIntent("BlockEnd")
		end
	end)

	localPlayer.CharacterAdded:Connect(bindCharacter)
	if localPlayer.Character then
		bindCharacter(localPlayer.Character)
	end
end

return MovementController
