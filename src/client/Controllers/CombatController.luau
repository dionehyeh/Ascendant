--!strict
--[[
	CombatController
	Handles local combat attack intents (LightAttack 3-hit combo & Arcane Bolt)
	with lock-on/camera aiming, client cooldown throttling, and haptic feedback.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatConstants = require(Shared.Constants.CombatConstants)
local CombatTypes = require(Shared.Types.CombatTypes)
local NetworkConstants = require(Shared.Constants.NetworkConstants)

local InputController = require(script.Parent.Parent.Core.InputController)
local CameraController = require(script.Parent.Parent.Core.CameraController)
local NetworkClient = require(script.Parent.Parent.Core.NetworkClient)
local HapticController = require(script.Parent.Parent.Core.HapticController)

type InputAction = CombatTypes.InputAction

local INTENT_CHANNEL = NetworkConstants.CHANNELS.COMBAT_INTENT.name

local CombatController = {
	Name = "CombatController",
	Dependencies = { "InputController", "CameraController", "NetworkClient", "HapticController" },
}

local localPlayer = Players.LocalPlayer
local nextSwingAt = 0
local nextBoltAt = 0

local function computeAimDirection(flattenToGround: boolean): Vector3
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	local lockedTarget = CameraController.GetLockedTarget()

	if lockedTarget and root and root:IsA("BasePart") then
		local targetRoot = lockedTarget.PrimaryPart or lockedTarget:FindFirstChild("HumanoidRootPart")
		if targetRoot and targetRoot:IsA("BasePart") then
			local delta = targetRoot.Position - root.Position
			if flattenToGround then
				delta = Vector3.new(delta.X, 0, delta.Z)
			end
			if delta.Magnitude > 0.05 then
				return delta.Unit
			end
		end
	end

	local camera = Workspace.CurrentCamera
	if camera then
		local look = camera.CFrame.LookVector
		if flattenToGround then
			local flat = Vector3.new(look.X, 0, look.Z)
			if flat.Magnitude > 0.05 then
				return flat.Unit
			end
		elseif look.Magnitude > 0.05 then
			return look.Unit
		end
	end

	if root and root:IsA("BasePart") then
		return root.CFrame.LookVector
	end
	return Vector3.new(0, 0, -1)
end

function CombatController:Init()
	InputController.ActionBegan:Connect(function(action: InputAction)
		local now = os.clock()
		if action == "LightAttack" then
			if now < nextSwingAt then
				return
			end
			nextSwingAt = now + CombatConstants.MELEE.SWING_COOLDOWN_SECONDS
			HapticController.Trigger("Swing")
			NetworkClient.FireServer(INTENT_CHANNEL, {
				action = "LightAttack",
				aimDirection = computeAimDirection(true),
			})
		elseif action == "CastPrimary" then
			if now < nextBoltAt then
				return
			end
			nextBoltAt = now + CombatConstants.ARCANE_BOLT.COOLDOWN_SECONDS
			HapticController.Trigger("Cast")
			NetworkClient.FireServer(INTENT_CHANNEL, {
				action = "CastPrimary",
				aimDirection = computeAimDirection(false),
			})
		end
	end)
end

return CombatController
