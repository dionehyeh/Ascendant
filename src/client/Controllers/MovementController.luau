--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTuning = require(Shared.Config.CombatTuning)

local MovementController = {}

local lastDashAt = 0

local function bindCharacter(character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	humanoid.WalkSpeed = CombatTuning.Movement.BaseWalkSpeed
end

function MovementController.TriggerDash(): boolean
	local now = os.clock()
	local cfg = CombatTuning.Movement
	if (now - lastDashAt) < cfg.DashCooldown then
		return false
	end

	local character = Players.LocalPlayer.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return false
	end

	lastDashAt = now
	local moveDir = humanoid.MoveDirection
	local flatDir = if moveDir.Magnitude > 0.05
		then Vector3.new(moveDir.X, 0, moveDir.Z).Unit
		else Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit

	local attachment = Instance.new("Attachment")
	attachment.Parent = root

	local velocity = Instance.new("LinearVelocity")
	velocity.Attachment0 = attachment
	velocity.MaxForce = 45000
	velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	velocity.PrimaryTangentAxis = Vector3.new(1, 0, 0)
	velocity.SecondaryTangentAxis = Vector3.new(0, 0, 1)
	velocity.PlaneVelocity = Vector2.new(flatDir.X, flatDir.Z) * cfg.DashSpeed
	velocity.Parent = root

	task.delay(cfg.DashDuration, function()
		velocity:Destroy()
		attachment:Destroy()
	end)

	return true
end

function MovementController.Init()
	local player = Players.LocalPlayer
	if player.Character then
		bindCharacter(player.Character)
	end
	player.CharacterAdded:Connect(bindCharacter)

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.ButtonB then
			MovementController.TriggerDash()
		end
	end)
end

return MovementController
