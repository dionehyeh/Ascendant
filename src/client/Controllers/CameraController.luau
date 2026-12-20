--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTuning = require(Shared.Config.CombatTuning)

local CameraController = {}

local yawDeg = 0
local pitchDeg = -16
local distance = CombatTuning.Camera.DefaultDistance
local smoothedAnchor = Vector3.zero
local hasAnchor = false
local dragging = false
local lockedTarget: Model? = nil
local punchOffset = Vector3.zero
local fovBoost = 0
local lockBillboard: BillboardGui? = nil

local function updateLockReticle()
	if lockBillboard then
		lockBillboard:Destroy()
		lockBillboard = nil
	end
	if not lockedTarget or not lockedTarget.PrimaryPart then
		return
	end

	local gui = Instance.new("BillboardGui")
	gui.Name = "TargetLockReticle"
	gui.Size = UDim2.fromOffset(72, 72)
	gui.AlwaysOnTop = true
	gui.Adornee = lockedTarget.PrimaryPart
	gui.Parent = lockedTarget.PrimaryPart

	local ring = Instance.new("Frame")
	ring.Size = UDim2.fromOffset(44, 44)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Rotation = 45
	ring.BackgroundTransparency = 1
	ring.Parent = gui

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = Color3.fromRGB(72, 232, 255)
	stroke.Parent = ring

	local tag = Instance.new("TextLabel")
	tag.Size = UDim2.fromOffset(72, 16)
	tag.Position = UDim2.new(0.5, 0, 1, -14)
	tag.AnchorPoint = Vector2.new(0.5, 0)
	tag.BackgroundTransparency = 1
	tag.Text = "LOCKED [F]"
	tag.Font = Enum.Font.GothamBold
	tag.TextSize = 11
	tag.TextColor3 = Color3.fromRGB(120, 240, 255)
	tag.TextStrokeTransparency = 0.2
	tag.Parent = gui

	lockBillboard = gui
end

local function findNearestTarget(fromPos: Vector3): Model?
	local outpost = Workspace:FindFirstChild("VerdantOutpost")
	if not outpost then
		return nil
	end

	local best: Model? = nil
	local bestDist = CombatTuning.Camera.LockDistance
	for _, child in outpost:GetChildren() do
		if child:IsA("Model") and child:GetAttribute("CombatTarget") == true then
			local hum = child:FindFirstChildOfClass("Humanoid")
			local primary = child.PrimaryPart
			if
				hum
				and hum.Health > 0
				and primary
				and math.abs(primary.Position.Y - fromPos.Y) < 25
			then
				local d = (primary.Position - fromPos).Magnitude
				if d <= bestDist then
					bestDist = d
					best = child
				end
			end
		end
	end
	return best
end

function CameraController.ToggleLock(): Model?
	if lockedTarget then
		lockedTarget = nil
		updateLockReticle()
		return nil
	end
	local char = Players.LocalPlayer.Character
	local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
	if not root or not root:IsA("BasePart") then
		return nil
	end
	lockedTarget = findNearestTarget(root.Position)
	updateLockReticle()
	return lockedTarget
end

function CameraController.GetLockedTarget(): Model?
	if lockedTarget then
		local hum = lockedTarget:FindFirstChildOfClass("Humanoid")
		if not lockedTarget.Parent or not hum or hum.Health <= 0 then
			lockedTarget = nil
			updateLockReticle()
		end
	end
	return lockedTarget
end

function CameraController.AddMicroPunch(intensity: number)
	punchOffset =
		Vector3.new((math.random() - 0.5) * intensity, (math.random() - 0.5) * intensity * 0.6, 0)
end

function CameraController.AddFovPulse(delta: number)
	fovBoost = math.clamp(fovBoost + delta, -6, 12)
end

function CameraController.GetFlatAimDirection(fromPos: Vector3?): Vector3
	local target = CameraController.GetLockedTarget()
	if target and target.PrimaryPart and fromPos then
		local delta = target.PrimaryPart.Position - fromPos
		local flat = Vector3.new(delta.X, 0, delta.Z)
		if flat.Magnitude > 0.05 then
			return flat.Unit
		end
	end

	local camera = Workspace.CurrentCamera
	if not camera then
		return Vector3.new(0, 0, -1)
	end
	local look = camera.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.001 then
		return Vector3.new(0, 0, -1)
	end
	return flat.Unit
end

function CameraController.Init()
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	end)

	local localPlayer = Players.LocalPlayer
	local cfg = CombatTuning.Camera

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			dragging = true
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
		elseif
			input.KeyCode == Enum.KeyCode.F
			or input.KeyCode == Enum.KeyCode.Tab
			or input.UserInputType == Enum.UserInputType.MouseButton3
			or input.KeyCode == Enum.KeyCode.ButtonR3
		then
			CameraController.ToggleLock()
		end
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			dragging = false
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
	end)

	UserInputService.InputChanged:Connect(function(input: InputObject, gameProcessed: boolean)
		if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
			yawDeg -= input.Delta.X * cfg.MouseSensitivity
			pitchDeg = math.clamp(
				pitchDeg - input.Delta.Y * cfg.MouseSensitivity,
				cfg.PitchMinDeg,
				cfg.PitchMaxDeg
			)
		elseif input.UserInputType == Enum.UserInputType.Touch and not gameProcessed then
			local cam = Workspace.CurrentCamera
			local screenW = if cam then cam.ViewportSize.X else 1000
			if input.Position.X > screenW * 0.45 then
				yawDeg -= input.Delta.X * cfg.TouchSensitivity
				pitchDeg = math.clamp(
					pitchDeg - input.Delta.Y * cfg.TouchSensitivity,
					cfg.PitchMinDeg,
					cfg.PitchMaxDeg
				)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseWheel and not gameProcessed then
			distance =
				math.clamp(distance - input.Position.Z * 1.4, cfg.MinDistance, cfg.MaxDistance)
		end
	end)

	RunService:BindToRenderStep(
		"AscendantCamera",
		Enum.RenderPriority.Camera.Value + 1,
		function(dt: number)
			local camera = Workspace.CurrentCamera
			local character = localPlayer.Character
			local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
			if not camera or not root or not root:IsA("BasePart") then
				return
			end

			camera.CameraType = Enum.CameraType.Scriptable

			local target = CameraController.GetLockedTarget()
			if target and target.PrimaryPart and not dragging then
				local toTarget = target.PrimaryPart.Position - root.Position
				if toTarget.Magnitude > cfg.LockDistance * 1.25 or math.abs(toTarget.Y) > 30 then
					lockedTarget = nil
					updateLockReticle()
				else
					local desiredYaw = math.deg(math.atan2(-toTarget.X, -toTarget.Z))
					local diff = ((desiredYaw - yawDeg + 180) % 360) - 180
					yawDeg += diff * math.min(1, dt * 8)
				end
			end

			local targetAnchor = root.Position + Vector3.new(0, cfg.ShoulderOffset.Y, 0)
			if not hasAnchor then
				smoothedAnchor = targetAnchor
				hasAnchor = true
			else
				local alpha = 1 - math.exp(-cfg.PositionDamping * dt)
				smoothedAnchor = smoothedAnchor:Lerp(targetAnchor, alpha)
			end

			punchOffset = punchOffset:Lerp(Vector3.zero, math.min(1, dt * 20))
			fovBoost = fovBoost * math.max(0, 1 - dt * 6)
			camera.FieldOfView = 70 + fovBoost

			local rot = CFrame.Angles(0, math.rad(yawDeg), 0)
				* CFrame.Angles(math.rad(pitchDeg), 0, 0)
			local shoulderRight = rot.RightVector * cfg.ShoulderOffset.X
			local focusPoint = smoothedAnchor + shoulderRight + punchOffset
			local desiredCamPos = focusPoint - (rot.LookVector * distance)

			local rayParams = RaycastParams.new()
			rayParams.FilterType = Enum.RaycastFilterType.Exclude
			rayParams.FilterDescendantsInstances = { character :: Instance }

			local rayDir = desiredCamPos - focusPoint
			local hit = Workspace:Raycast(focusPoint, rayDir, rayParams)
			local finalPos = if hit then hit.Position - rayDir.Unit * 0.6 else desiredCamPos

			camera.CFrame = CFrame.lookAt(finalPos, focusPoint)
		end
	)
end

return CameraController
