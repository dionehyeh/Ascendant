--!strict
--[[
	CameraController
	Action-RPG camera supporting smooth toggling between TPS (over-the-shoulder)
	and FPS (LockFirstPerson) via V / Gamepad DPadUp, sprint/dodge FOV kicks,
	first-person blade visibility, and LockableTarget lock-on highlights.
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTypes = require(Shared.Types.CombatTypes)
local MovementConstants = require(Shared.Constants.MovementConstants)
local Signal = require(Shared.Utils.Signal)

local InputController = require(script.Parent.InputController)

export type ViewMode = "TPS" | "FPS"
type InputAction = CombatTypes.InputAction

local CameraController = {
	Name = "CameraController",
	Dependencies = { "InputController" },
	ViewModeChanged = Signal.new() :: Signal.Signal<ViewMode>,
}

local localPlayer = Players.LocalPlayer
local viewMode: ViewMode = "TPS"
local lockedTarget: Model? = nil
local lockHighlight: Highlight? = nil
local currentFov = MovementConstants.CAMERA.DEFAULT_FOV
local currentOffset = Vector3.new(1.2, 0.5, 0)
local shakeIntensity = 0
local shakeEndsAt = 0

local function applyViewModeSettings(mode: ViewMode)
	viewMode = mode
	if mode == "FPS" then
		localPlayer.CameraMode = Enum.CameraMode.LockFirstPerson
		localPlayer.CameraMinZoomDistance = 0.5
		localPlayer.CameraMaxZoomDistance = 0.5
	else
		localPlayer.CameraMode = Enum.CameraMode.Classic
		localPlayer.CameraMinZoomDistance = 6
		localPlayer.CameraMaxZoomDistance = 20
	end
	CameraController.ViewModeChanged:Fire(mode)
end

local function setLockedTarget(newTarget: Model?)
	lockedTarget = newTarget
	if not lockHighlight then
		local hl = Instance.new("Highlight")
		hl.Name = "LockOnHighlight"
		hl.FillColor = Color3.fromRGB(92, 225, 255)
		hl.OutlineColor = Color3.fromRGB(168, 245, 255)
		hl.FillTransparency = 0.75
		hl.OutlineTransparency = 0
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		lockHighlight = hl
	end

	local hl = lockHighlight :: Highlight
	if newTarget then
		hl.Adornee = newTarget
		hl.Parent = newTarget
		hl.Enabled = true
	else
		hl.Enabled = false
		hl.Adornee = nil
		hl.Parent = nil
	end
end

local function getRootPart(model: Model?): BasePart?
	if not model then
		return nil
	end
	local root = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

local function isValidTarget(target: Model, origin: Vector3): boolean
	if target == localPlayer.Character then
		return false
	end
	if not target.Parent then
		return false
	end
	local humanoid = target:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health <= 0 then
		return false
	end
	local root = getRootPart(target)
	if not root then
		return false
	end
	return (root.Position - origin).Magnitude <= MovementConstants.CAMERA.LOCK_ON_MAX_DISTANCE
end

local function findBestLockTarget(): Model?
	local camera = Workspace.CurrentCamera
	local myRoot = getRootPart(localPlayer.Character)
	if not camera or not myRoot then
		return nil
	end

	local bestTarget: Model? = nil
	local bestScore = math.huge

	for _, tagged in ipairs(CollectionService:GetTagged(MovementConstants.TAGS.LOCKABLE_TARGET)) do
		if tagged:IsA("Model") and isValidTarget(tagged, myRoot.Position) then
			local targetRoot = getRootPart(tagged)
			if targetRoot then
				local toTarget = targetRoot.Position - camera.CFrame.Position
				local distance = toTarget.Magnitude
				local forwardDot = camera.CFrame.LookVector:Dot(toTarget.Unit)
				if forwardDot > 0.25 then
					local score = distance * (1.2 - forwardDot)
					if score < bestScore then
						bestScore = score
						bestTarget = tagged
					end
				end
			end
		end
	end

	return bestTarget
end

function CameraController.GetLockedTarget(): Model?
	return lockedTarget
end

function CameraController.GetViewMode(): ViewMode
	return viewMode
end

function CameraController.ToggleViewMode()
	if viewMode == "TPS" then
		applyViewModeSettings("FPS")
	else
		applyViewModeSettings("TPS")
	end
end

function CameraController.Shake(intensity: number, duration: number)
	shakeIntensity = math.max(shakeIntensity, math.clamp(intensity, 0, 1.5))
	shakeEndsAt = math.max(shakeEndsAt, os.clock() + math.max(0.05, duration))
end

function CameraController:Init()
	applyViewModeSettings("TPS")

	InputController.ActionBegan:Connect(function(action: InputAction)
		if action == "LockOn" then
			if lockedTarget then
				setLockedTarget(nil)
			else
				setLockedTarget(findBestLockTarget())
			end
		elseif action == "ToggleView" then
			CameraController.ToggleViewMode()
		end
	end)
end

function CameraController:Start()
	RunService:BindToRenderStep("AscendantCamera", Enum.RenderPriority.Camera.Value + 1, function(dt: number)
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end

		local character = localPlayer.Character
		local isSprinting = character ~= nil
			and character:GetAttribute(MovementConstants.ATTRIBUTES.IS_SPRINTING) == true
		local isDodging = character ~= nil and character:GetAttribute(MovementConstants.ATTRIBUTES.IS_DODGING) == true

		local baseFov = if viewMode == "FPS"
			then MovementConstants.CAMERA.DEFAULT_FOV + 4
			else MovementConstants.CAMERA.DEFAULT_FOV
		local sprintFov = if viewMode == "FPS"
			then MovementConstants.CAMERA.SPRINT_FOV + 4
			else MovementConstants.CAMERA.SPRINT_FOV
		local targetFov = if isSprinting then sprintFov else baseFov
		if isDodging then
			targetFov += 4
		end

		local alpha = math.clamp(dt * 10, 0, 1)
		currentFov += (targetFov - currentFov) * alpha
		camera.FieldOfView = currentFov

		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				local desiredOffset = if viewMode == "FPS" then Vector3.new(0, 0.1, -0.35) else Vector3.new(1.2, 0.5, 0)
				currentOffset = currentOffset:Lerp(desiredOffset, math.clamp(dt * 12, 0, 1))
				local shakeVec = Vector3.zero
				if os.clock() < shakeEndsAt and shakeIntensity > 0.01 then
					shakeVec =
						Vector3.new((math.random() - 0.5) * shakeIntensity, (math.random() - 0.5) * shakeIntensity, 0)
				else
					shakeIntensity = 0
				end
				humanoid.CameraOffset = currentOffset + shakeVec
			end

			if viewMode == "FPS" then
				local bladeModel = character:FindFirstChild("AscendantBlade")
				if bladeModel then
					for _, part in ipairs(bladeModel:GetDescendants()) do
						if part:IsA("BasePart") then
							part.LocalTransparencyModifier = 0
						end
					end
				end
			end
		end

		if lockedTarget then
			local myRoot = getRootPart(character)
			if not myRoot or not isValidTarget(lockedTarget, myRoot.Position) then
				setLockedTarget(nil)
				return
			end

			local targetRoot = getRootPart(lockedTarget)
			if targetRoot then
				local camPos = camera.CFrame.Position
				local aimPos = targetRoot.Position + Vector3.new(0, 1.5, 0)
				local desired = CFrame.lookAt(camPos, aimPos)
				camera.CFrame = camera.CFrame:Lerp(desired, math.clamp(dt * 12, 0, 1))
			end
		end
	end)
end

return CameraController
