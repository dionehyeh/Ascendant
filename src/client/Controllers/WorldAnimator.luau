--!strict

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CameraController = require(script.Parent.CameraController)
local ProfileClientState = require(script.Parent.ProfileClientState)

local WorldAnimator = {}

local wispPart: Part? = nil
local lastBoltAt = 0

local function ensureWisp()
	if wispPart and wispPart.Parent then
		return wispPart
	end
	local p = Instance.new("Part")
	p.Name = "CompanionAstralWisp"
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(1.3, 1.3, 1.3)
	p.Material = Enum.Material.Neon
	p.Color = Color3.fromRGB(115, 232, 255)
	p.Anchored = true
	p.CanCollide = false
	p.Parent = Workspace
	wispPart = p
	return p
end

function WorldAnimator.Init()
	local angle = 0
	RunService.RenderStepped:Connect(function(dt: number)
		angle += dt

		-- Animate floating landmarks & companion wisp smoothly
		local outpost = Workspace:FindFirstChild("VerdantOutpost")
		if outpost then
			for _, desc in outpost:GetDescendants() do
				if desc:IsA("BasePart") and desc:GetAttribute("AnimatedSpin") == true then
					desc.CFrame = desc.CFrame * CFrame.Angles(0, dt * 0.9, 0)
				end
			end
		end

		local profile = ProfileClientState.GetProfile()
		local char = Players.LocalPlayer.Character
		local root = if char then char:FindFirstChild("HumanoidRootPart") else nil
		if profile and profile.CompanionActive and root and root:IsA("BasePart") then
			local wisp = ensureWisp()
			local hover =
				Vector3.new(math.cos(angle * 2) * 0.4, 2.8 + math.sin(angle * 3.2) * 0.45, 0)
			local goalPos = root.Position + root.CFrame.RightVector * -2.6 + hover
			wisp.Position = wisp.Position:Lerp(goalPos, math.min(1, dt * 10))
			wisp.Transparency = 0.15

			-- Visual companion bolt toward locked enemy every 2.2s
			local locked = CameraController.GetLockedTarget()
			if locked and locked.PrimaryPart and (os.clock() - lastBoltAt) > 2.2 then
				lastBoltAt = os.clock()
				local beam = Instance.new("Part")
				beam.Name = "WispSupportBolt"
				beam.Anchored = true
				beam.CanCollide = false
				beam.Material = Enum.Material.Neon
				beam.Color = Color3.fromRGB(130, 240, 255)
				local dist = (locked.PrimaryPart.Position - wisp.Position).Magnitude
				beam.Size = Vector3.new(0.25, 0.25, dist)
				beam.CFrame = CFrame.lookAt(wisp.Position, locked.PrimaryPart.Position)
					* CFrame.new(0, 0, -dist * 0.5)
				beam.Parent = Workspace
				task.delay(0.14, function()
					beam:Destroy()
				end)
			end
		elseif wispPart then
			wispPart.Transparency = 1
		end
	end)
end

return WorldAnimator
