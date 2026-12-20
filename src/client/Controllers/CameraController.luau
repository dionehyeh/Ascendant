--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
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

function CameraController.GetFlatAimDirection(): Vector3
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
	local localPlayer = Players.LocalPlayer
	local cfg = CombatTuning.Camera

	UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if gameProcessed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			dragging = true
			UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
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
			-- Right-half screen drag rotates camera on mobile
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

			local targetAnchor = root.Position + Vector3.new(0, cfg.ShoulderOffset.Y, 0)
			if not hasAnchor then
				smoothedAnchor = targetAnchor
				hasAnchor = true
			else
				local alpha = 1 - math.exp(-cfg.PositionDamping * dt)
				smoothedAnchor = smoothedAnchor:Lerp(targetAnchor, alpha)
			end

			local rot = CFrame.Angles(0, math.rad(yawDeg), 0)
				* CFrame.Angles(math.rad(pitchDeg), 0, 0)
			local shoulderRight = rot.RightVector * cfg.ShoulderOffset.X
			local focusPoint = smoothedAnchor + shoulderRight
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
