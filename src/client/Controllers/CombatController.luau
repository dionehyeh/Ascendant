--!strict
--[[
	CombatController
	Handles melee 3-hit combo, 4-slot Phase 3 SkillsConfig abilities (1/2/3/4, E/Y),
	equipped weapon visuals (Iron Blade / Runestaff / Assets.Weapons) with Trail ribbons,
	and tactile haptics.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AssetResolver = require(Shared.Utils.AssetResolver)
local CombatConstants = require(Shared.Constants.CombatConstants)
local CombatTypes = require(Shared.Types.CombatTypes)
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local PlayerTypes = require(Shared.Types.PlayerTypes)
local SkillsConfig = require(Shared.Config.SkillsConfig)

local InputController = require(script.Parent.Parent.Core.InputController)
local CameraController = require(script.Parent.Parent.Core.CameraController)
local NetworkClient = require(script.Parent.Parent.Core.NetworkClient)
local HapticController = require(script.Parent.Parent.Core.HapticController)

type InputAction = CombatTypes.InputAction
type PlayerProfile = PlayerTypes.PlayerProfile
type Phase3SkillDefinition = SkillsConfig.Phase3SkillDefinition

local INTENT_CHANNEL = NetworkConstants.CHANNELS.COMBAT_INTENT.name

local SLOT_KEY_TO_SKILL: { [Enum.KeyCode]: string } = {
	[Enum.KeyCode.One] = "arcane_bolt",
	[Enum.KeyCode.Two] = "ember_cleave",
	[Enum.KeyCode.Three] = "tempest_surge",
	[Enum.KeyCode.Four] = "sanctuary_mend",
	[Enum.KeyCode.ButtonR1] = "ember_cleave",
	[Enum.KeyCode.ButtonL2] = "tempest_surge",
	[Enum.KeyCode.DPadLeft] = "sanctuary_mend",
}

local CombatController = {
	Name = "CombatController",
	Dependencies = { "InputController", "CameraController", "NetworkClient", "HapticController" },
}

local localPlayer = Players.LocalPlayer
local equippedWeaponId: string? = "iron_broadsword"
local nextSwingAt = 0
local skillCooldownEnds: { [string]: number } = {}

local function addTrailToPart(targetPart: BasePart, color: Color3)
	local tip = Instance.new("Attachment")
	tip.Name = "TrailTip"
	tip.Position = Vector3.new(0, 0, -targetPart.Size.Z * 0.45)
	tip.Parent = targetPart

	local base = Instance.new("Attachment")
	base.Name = "TrailBase"
	base.Position = Vector3.new(0, 0, targetPart.Size.Z * 0.45)
	base.Parent = targetPart

	local trail = Instance.new("Trail")
	trail.Attachment0 = tip
	trail.Attachment1 = base
	trail.Lifetime = 0.22
	trail.MinLength = 0.1
	trail.Color = ColorSequence.new(color, Color3.new(1, 1, 1))
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.25),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.LightEmission = 0.8
	trail.Parent = targetPart
end

local function weldParts(part: BasePart, target: BasePart)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = part
	weld.Part1 = target
	weld.Parent = part
end

local function attachEquippedWeapon(character: Model)
	local existing = character:FindFirstChild("AscendantBlade")
	if existing then
		existing:Destroy()
	end

	local weaponId = equippedWeaponId
	if not weaponId then
		return
	end

	local hand = character:WaitForChild("RightHand", 3) or character:WaitForChild("Right Arm", 3)
	if not hand or not hand:IsA("BasePart") then
		return
	end

	local customWeapon = AssetResolver.TryCloneModel("Weapons", weaponId)
	if customWeapon then
		customWeapon.Name = "AscendantBlade"
		local primary = customWeapon.PrimaryPart or customWeapon:FindFirstChildWhichIsA("BasePart")
		if primary then
			customWeapon:PivotTo(hand.CFrame * CFrame.new(0, -0.15, -0.35))
			for _, desc in ipairs(customWeapon:GetDescendants()) do
				if desc:IsA("BasePart") then
					desc.Anchored = false
					desc.CanCollide = false
					desc.Massless = true
					if desc ~= primary then
						weldParts(desc, primary)
					end
				end
			end
			weldParts(primary, hand)
			addTrailToPart(primary, Color3.fromRGB(145, 225, 255))
			customWeapon.Parent = character
			return
		end
	end

	local weaponModel = Instance.new("Model")
	weaponModel.Name = "AscendantBlade"

	if weaponId == "apprentice_staff" then
		local shaft = Instance.new("Part")
		shaft.Name = "Shaft"
		shaft.Size = Vector3.new(0.22, 0.22, 4.4)
		shaft.Color = Color3.fromRGB(98, 72, 52)
		shaft.Material = Enum.Material.Wood
		shaft.CanCollide = false
		shaft.Massless = true
		shaft.CFrame = hand.CFrame * CFrame.new(0, -0.15, -1.2)
		shaft.Parent = weaponModel

		local crystal = Instance.new("Part")
		crystal.Name = "Crystal"
		crystal.Size = Vector3.new(0.55, 0.55, 0.55)
		crystal.Color = Color3.fromRGB(115, 210, 255)
		crystal.Material = Enum.Material.Neon
		crystal.CanCollide = false
		crystal.Massless = true
		crystal.CFrame = shaft.CFrame * CFrame.new(0, 0, -2.4) * CFrame.Angles(math.rad(45), math.rad(45), 0)
		crystal.Parent = weaponModel

		weldParts(shaft, hand)
		weldParts(crystal, shaft)
		addTrailToPart(crystal, Color3.fromRGB(115, 210, 255))
	else
		local handle = Instance.new("Part")
		handle.Name = "Handle"
		handle.Size = Vector3.new(0.24, 0.24, 0.9)
		handle.Color = Color3.fromRGB(48, 52, 66)
		handle.Material = Enum.Material.SmoothPlastic
		handle.CanCollide = false
		handle.Massless = true
		handle.CFrame = hand.CFrame * CFrame.new(0, -0.15, -0.25)
		handle.Parent = weaponModel

		local guard = Instance.new("Part")
		guard.Name = "Guard"
		guard.Size = Vector3.new(0.75, 0.18, 0.2)
		guard.Color = Color3.fromRGB(224, 184, 88)
		guard.Material = Enum.Material.Metal
		guard.CanCollide = false
		guard.Massless = true
		guard.CFrame = handle.CFrame * CFrame.new(0, 0, -0.5)
		guard.Parent = weaponModel

		local blade = Instance.new("Part")
		blade.Name = "Blade"
		blade.Size = Vector3.new(0.14, 0.34, 3.2)
		blade.Color = Color3.fromRGB(145, 225, 255)
		blade.Material = Enum.Material.Neon
		blade.CanCollide = false
		blade.Massless = true
		blade.CFrame = handle.CFrame * CFrame.new(0, 0, -2.15)
		blade.Parent = weaponModel

		weldParts(handle, hand)
		weldParts(guard, handle)
		weldParts(blade, handle)
		addTrailToPart(blade, Color3.fromRGB(145, 225, 255))
	end

	weaponModel.Parent = character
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
	if CameraController.GetViewMode() ~= "TPS" then
		return
	end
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

function CombatController.GetSkillCooldownRemaining(skillId: string): number
	local endsAt = skillCooldownEnds[skillId] or 0
	return math.max(0, endsAt - os.clock())
end

function CombatController.CastSkill(skillId: string)
	local skill = SkillsConfig:Get(skillId) :: Phase3SkillDefinition?
	if not skill then
		return
	end
	local now = os.clock()
	if now < (skillCooldownEnds[skill.id] or 0) then
		return
	end

	skillCooldownEnds[skill.id] = now + skill.cooldownSeconds
	local aimDir = computeAimDirection(skill.kind == "Cone")
	faceDirection(aimDir)
	HapticController.Trigger("Cast")
	NetworkClient.FireServer(INTENT_CHANNEL, {
		action = "CastSkill",
		skillId = skill.id,
		aimDirection = aimDir,
	})
end

function CombatController:Init()
	localPlayer.CharacterAdded:Connect(function(character: Model)
		task.spawn(attachEquippedWeapon, character)
	end)
	if localPlayer.Character then
		task.spawn(attachEquippedWeapon, localPlayer.Character)
	end

	local profileEvent = NetworkClient.GetEvent(NetworkConstants.CHANNELS.PROFILE_SYNC.name)
	profileEvent.OnClientEvent:Connect(function(rawProfile: unknown)
		if type(rawProfile) ~= "table" then
			return
		end
		local profile = rawProfile :: PlayerProfile
		local nextWeapon = profile.equipped.weapon
		if nextWeapon ~= equippedWeaponId then
			equippedWeaponId = nextWeapon
			if localPlayer.Character then
				task.spawn(attachEquippedWeapon, localPlayer.Character)
			end
		end
	end)

	InputController.ActionBegan:Connect(function(action: InputAction)
		local now = os.clock()
		if action == "LightAttack" then
			if now < nextSwingAt then
				return
			end
			nextSwingAt = now + CombatConstants.MELEE.SWING_COOLDOWN_SECONDS
			local aimDir = computeAimDirection(true)
			faceDirection(aimDir)
			HapticController.Trigger("Swing")
			NetworkClient.FireServer(INTENT_CHANNEL, {
				action = "LightAttack",
				aimDirection = aimDir,
			})
		elseif action == "CastPrimary" then
			CombatController.CastSkill("arcane_bolt")
		end
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		local skillId = SLOT_KEY_TO_SKILL[input.KeyCode]
		if skillId then
			CombatController.CastSkill(skillId)
		end
	end)
end

return CombatController
