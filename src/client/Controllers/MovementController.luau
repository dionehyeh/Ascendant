--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTuning = require(Shared.Config.CombatTuning)
local Remotes = require(Shared.Net.Remotes)

local ProceduralAnimController = require(script.Parent.ProceduralAnimController)
local VfxDirector = require(script.Parent.VfxDirector)

type RemotesTable = Remotes.RemotesTable

local MovementController = {}

local remotesRef: RemotesTable
local lastDashAt = 0
local dashListeners: { () -> () } = {}

local function getEffectiveDashCooldown(): number
	local scale = (Players.LocalPlayer:GetAttribute("DashCooldownScale") :: number?) or 1.0
	return CombatTuning.Movement.DashCooldown * scale
end

local function bindCharacter(character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	humanoid.WalkSpeed = CombatTuning.Movement.BaseWalkSpeed
end

function MovementController.ApplyPlaneImpulse(dir: Vector3, speed: number, duration: number)
	local character = Players.LocalPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") then
		return
	end

	local attachment = Instance.new("Attachment")
	attachment.Parent = root

	local velocity = Instance.new("LinearVelocity")
	velocity.Attachment0 = attachment
	velocity.MaxForce = 45000
	velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	velocity.PrimaryTangentAxis = Vector3.new(1, 0, 0)
	velocity.SecondaryTangentAxis = Vector3.new(0, 0, 1)
	velocity.PlaneVelocity = Vector2.new(dir.X, dir.Z) * speed
	velocity.Parent = root

	task.delay(duration, function()
		velocity:Destroy()
		attachment:Destroy()
	end)
end

function MovementController.TriggerDash(): boolean
	local now = os.clock()
	local cfg = CombatTuning.Movement
	if (now - lastDashAt) < getEffectiveDashCooldown() then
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

	remotesRef.DodgeIntent:FireServer()
	MovementController.ApplyPlaneImpulse(flatDir, cfg.DashSpeed, cfg.DashDuration)
	ProceduralAnimController.PlayDash(character, cfg.DashDuration)
	VfxDirector.SpawnAfterimages(character, Color3.fromRGB(90, 225, 255), 3, 0.055)
	VfxDirector.SpawnShockwaveRing(
		root.Position - Vector3.new(0, 2.3, 0),
		Color3.fromRGB(165, 240, 255),
		9,
		0.22
	)

	for _, cb in dashListeners do
		cb()
	end
	return true
end

function MovementController.GetDashCooldownRemaining(): number
	return math.max(0, (lastDashAt + getEffectiveDashCooldown()) - os.clock())
end

function MovementController.OnDash(callback: () -> ())
	table.insert(dashListeners, callback)
end

function MovementController.Init(remotes: RemotesTable)
	remotesRef = remotes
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
