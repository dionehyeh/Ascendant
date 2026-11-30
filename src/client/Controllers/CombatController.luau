--!strict
--[[
	CombatController
	Handles local combat attack intents (LightAttack 3-hit combo & Arcane Bolt),
	attaches the player's visual starter blade, turns character toward aim, and triggers haptics.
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

local function attachStarterBlade(character: Model)
	if character:FindFirstChild("AscendantBlade") then
		return
	end

	local hand = character:WaitForChild("RightHand", 3) or character:WaitForChild("Right Arm", 3)
	if not hand or not hand:IsA("BasePart") then
		return
	end

	local bladeModel = Instance.new("Model")
	bladeModel.Name = "AscendantBlade"

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.24, 0.24, 0.9)
	handle.Color = Color3.fromRGB(48, 52, 66)
	handle.Material = Enum.Material.SmoothPlastic
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = bladeModel

	local guard = Instance.new("Part")
	guard.Name = "Guard"
	guard.Size = Vector3.new(0.75, 0.18, 0.2)
	guard.Color = Color3.fromRGB(224, 184, 88)
	guard.Material = Enum.Material.Metal
	guard.CanCollide = false
	guard.Massless = true
	guard.Parent = bladeModel

	local blade = Instance.new("Part")
	blade.Name = "Blade"
	blade.Size = Vector3.new(0.14, 0.34, 3.2)
	blade.Color = Color3.fromRGB(145, 225, 255)
	blade.Material = Enum.Material.Neon
	blade.CanCollide = false
	blade.Massless = true
	blade.Parent = bladeModel

	handle.CFrame = hand.CFrame * CFrame.new(0, -0.15, -0.25)
	guard.CFrame = handle.CFrame * CFrame.new(0, 0, -0.5)
	blade.CFrame = handle.CFrame * CFrame.new(0, 0, -2.15)

	local function weldTo(part: BasePart, target: BasePart)
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = part
		weld.Part1 = target
		weld.Parent = part
	end

	weldTo(handle, hand)
	weldTo(guard, handle)
	weldTo(blade, handle)

	bladeModel.Parent = character
end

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

local function faceDirection(direction: Vector3)
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") then
		return
	end
	local flat = Vector3.new(direction.X, 0, direction.Z)
	if flat.Magnitude > 0.05 then
		root.CFrame = CFrame.lookAt(root.Position, root.Position + flat.Unit)
	end
end

function CombatController:Init()
	localPlayer.CharacterAdded:Connect(function(character: Model)
		task.spawn(attachStarterBlade, character)
	end)
	if localPlayer.Character then
		task.spawn(attachStarterBlade, localPlayer.Character)
	end

	InputController.ActionBegan:Connect(function(action: InputAction)
		local now = os.clock()
		if action == "LightAttack" then
			if now < nextSwingAt then
				return
			end
			nextSwingAt = now + CombatConstants.MELEE.SWING_COOLDOWN_SECONDS
			local aimDir = computeAimDirection(true)
			if CameraController.GetViewMode() == "TPS" then
				faceDirection(aimDir)
			end
			HapticController.Trigger("Swing")
			NetworkClient.FireServer(INTENT_CHANNEL, {
				action = "LightAttack",
				aimDirection = aimDir,
			})
		elseif action == "CastPrimary" then
			if now < nextBoltAt then
				return
			end
			nextBoltAt = now + CombatConstants.ARCANE_BOLT.COOLDOWN_SECONDS
			local aimDir = computeAimDirection(false)
			if CameraController.GetViewMode() == "TPS" then
				faceDirection(aimDir)
			end
			HapticController.Trigger("Cast")
			NetworkClient.FireServer(INTENT_CHANNEL, {
				action = "CastPrimary",
				aimDirection = aimDir,
			})
		end
	end)
end

return CombatController
