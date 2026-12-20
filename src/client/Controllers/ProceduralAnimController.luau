--!strict

local RunService = game:GetService("RunService")

local ProceduralAnimController = {}

type JointGoal = {
	Root: CFrame?,
	Waist: CFrame?,
	Neck: CFrame?,
	RightShoulder: CFrame?,
	RightElbow: CFrame?,
	LeftShoulder: CFrame?,
	LeftElbow: CFrame?,
}

type ActivePose = {
	StartAt: number,
	WindupTime: number,
	HoldTime: number,
	RecoverTime: number,
	From: JointGoal,
	Peak: JointGoal,
	SpinRoot: boolean?,
	Trail: boolean,
}

local activePoses: { [Model]: ActivePose } = {}
local guardHeld: { [Model]: boolean } = {}
local combatReadyUntil: { [Model]: number } = {}

local JOINT_PATHS: { [string]: { string } } = {
	Root = { "LowerTorso", "Root" },
	Waist = { "UpperTorso", "Waist" },
	Neck = { "Head", "Neck" },
	RightShoulder = { "RightUpperArm", "RightShoulder" },
	RightElbow = { "RightLowerArm", "RightElbow" },
	LeftShoulder = { "LeftUpperArm", "LeftShoulder" },
	LeftElbow = { "LeftLowerArm", "LeftElbow" },
}

local R6_FALLBACK: { [string]: { string } } = {
	RightShoulder = { "Torso", "Right Shoulder" },
	LeftShoulder = { "Torso", "Left Shoulder" },
	Neck = { "Torso", "Neck" },
}

local function findJoint(character: Model, key: string): Motor6D?
	local path = JOINT_PATHS[key]
	if path then
		local part = character:FindFirstChild(path[1])
		local motor = if part then part:FindFirstChild(path[2]) else nil
		if motor and motor:IsA("Motor6D") then
			return motor
		end
	end
	local r6 = R6_FALLBACK[key]
	if r6 then
		local part = character:FindFirstChild(r6[1])
		local motor = if part then part:FindFirstChild(r6[2]) else nil
		if motor and motor:IsA("Motor6D") then
			return motor
		end
	end
	return nil
end

local function setBladeTrail(character: Model, enabled: boolean)
	local sword = character:FindFirstChild("EquippedBlade_TEMP_GREYBOX")
	if not sword then
		return
	end
	local trail = sword:FindFirstChild("BladeTrail", true)
	if trail and trail:IsA("Trail") then
		trail.Enabled = enabled
	end
end

local function easeOutCubic(t: number): number
	local inv = 1 - math.clamp(t, 0, 1)
	return 1 - inv * inv * inv
end

local function applyPose(character: Model, goal: JointGoal, alpha: number, spinAngle: number?)
	for key, targetCf in goal do
		local motor = findJoint(character, key)
		if motor then
			local finalCf = targetCf
			if key == "Root" and spinAngle then
				finalCf = targetCf * CFrame.Angles(0, spinAngle, 0)
			end
			motor.Transform = motor.Transform:Lerp(finalCf, math.clamp(alpha, 0, 1))
		end
	end
end

local READY_STANCE: JointGoal = {
	Waist = CFrame.Angles(math.rad(-6), math.rad(-18), 0),
	Neck = CFrame.Angles(0, math.rad(16), 0),
	RightShoulder = CFrame.Angles(math.rad(18), math.rad(-18), math.rad(34)),
	RightElbow = CFrame.Angles(math.rad(38), 0, 0),
	LeftShoulder = CFrame.Angles(math.rad(28), math.rad(14), math.rad(-18)),
	LeftElbow = CFrame.Angles(math.rad(42), 0, 0),
}

local GUARD_POSE: JointGoal = {
	Waist = CFrame.Angles(math.rad(-8), math.rad(28), 0),
	Neck = CFrame.Angles(0, math.rad(-24), 0),
	RightShoulder = CFrame.Angles(math.rad(72), math.rad(-35), math.rad(48)),
	RightElbow = CFrame.Angles(math.rad(55), 0, 0),
	LeftShoulder = CFrame.Angles(math.rad(68), math.rad(40), math.rad(-32)),
	LeftElbow = CFrame.Angles(math.rad(62), 0, 0),
}

function ProceduralAnimController.MarkCombatActive(character: Model, seconds: number?)
	combatReadyUntil[character] = os.clock() + (seconds or 3.5)
end

function ProceduralAnimController.PlaySlash(character: Model, stepIndex: number)
	ProceduralAnimController.MarkCombatActive(character, 4.0)
	if stepIndex == 1 then
		activePoses[character] = {
			StartAt = os.clock(),
			WindupTime = 0.08,
			HoldTime = 0.14,
			RecoverTime = 0.18,
			Trail = true,
			From = {
				Waist = CFrame.Angles(math.rad(10), math.rad(-42), 0),
				RightShoulder = CFrame.Angles(math.rad(35), math.rad(-45), math.rad(55)),
				RightElbow = CFrame.Angles(math.rad(40), 0, 0),
				LeftShoulder = CFrame.Angles(math.rad(25), 0, math.rad(-35)),
			},
			Peak = {
				Waist = CFrame.Angles(math.rad(-14), math.rad(48), math.rad(-8)),
				Neck = CFrame.Angles(0, math.rad(-36), 0),
				RightShoulder = CFrame.Angles(math.rad(128), math.rad(45), math.rad(-32)),
				RightElbow = CFrame.Angles(math.rad(12), 0, 0),
				LeftShoulder = CFrame.Angles(math.rad(-35), 0, math.rad(-42)),
			},
		}
	elseif stepIndex == 2 then
		activePoses[character] = {
			StartAt = os.clock(),
			WindupTime = 0.22,
			HoldTime = 0.08,
			RecoverTime = 0.16,
			SpinRoot = true,
			Trail = true,
			From = {
				Root = CFrame.new(0, 0.3, 0),
				Waist = CFrame.Angles(math.rad(-12), 0, 0),
				RightShoulder = CFrame.Angles(math.rad(88), 0, math.rad(82)),
				RightElbow = CFrame.Angles(math.rad(10), 0, 0),
				LeftShoulder = CFrame.Angles(math.rad(62), 0, math.rad(-55)),
			},
			Peak = {
				Root = CFrame.new(0, 0.15, 0),
				Waist = CFrame.Angles(math.rad(-10), math.rad(-24), 0),
				RightShoulder = CFrame.Angles(math.rad(92), 0, math.rad(86)),
				RightElbow = CFrame.Angles(math.rad(8), 0, 0),
				LeftShoulder = CFrame.Angles(math.rad(-25), 0, math.rad(-45)),
			},
		}
	elseif stepIndex == 4 then
		activePoses[character] = {
			StartAt = os.clock(),
			WindupTime = 0.14,
			HoldTime = 0.18,
			RecoverTime = 0.22,
			Trail = true,
			From = {
				Root = CFrame.new(0, 1.4, 0),
				Waist = CFrame.Angles(math.rad(24), 0, 0),
				RightShoulder = CFrame.Angles(math.rad(168), 0, math.rad(-12)),
				LeftShoulder = CFrame.Angles(math.rad(155), 0, math.rad(18)),
			},
			Peak = {
				Root = CFrame.new(0, -0.35, 0),
				Waist = CFrame.Angles(math.rad(-34), math.rad(18), 0),
				RightShoulder = CFrame.Angles(math.rad(12), math.rad(16), math.rad(-20)),
				RightElbow = CFrame.Angles(math.rad(15), 0, 0),
				LeftShoulder = CFrame.Angles(math.rad(-28), 0, math.rad(-42)),
			},
		}
	else
		activePoses[character] = {
			StartAt = os.clock(),
			WindupTime = 0.12,
			HoldTime = 0.16,
			RecoverTime = 0.2,
			Trail = true,
			From = {
				Root = CFrame.new(0, 2.2, 0),
				Waist = CFrame.Angles(math.rad(18), math.rad(-18), 0),
				RightShoulder = CFrame.Angles(math.rad(156), 0, math.rad(15)),
				LeftShoulder = CFrame.Angles(math.rad(120), 0, math.rad(-28)),
			},
			Peak = {
				Root = CFrame.new(0, -0.25, 0),
				Waist = CFrame.Angles(math.rad(-28), math.rad(26), 0),
				RightShoulder = CFrame.Angles(math.rad(18), math.rad(20), math.rad(-22)),
				LeftShoulder = CFrame.Angles(math.rad(-32), 0, math.rad(-48)),
			},
		}
	end
end

function ProceduralAnimController.PlayCast(character: Model, duration: number)
	ProceduralAnimController.MarkCombatActive(character, 4.0)
	activePoses[character] = {
		StartAt = os.clock(),
		WindupTime = math.max(0.08, duration),
		HoldTime = 0.18,
		RecoverTime = 0.18,
		Trail = true,
		From = {
			Waist = CFrame.Angles(math.rad(12), math.rad(-22), 0),
			RightShoulder = CFrame.Angles(math.rad(120), 0, math.rad(20)),
			LeftShoulder = CFrame.Angles(math.rad(95), 0, math.rad(-25)),
		},
		Peak = {
			Waist = CFrame.Angles(math.rad(-18), math.rad(28), 0),
			RightShoulder = CFrame.Angles(math.rad(92), math.rad(10), 0),
			LeftShoulder = CFrame.Angles(math.rad(72), math.rad(-18), math.rad(-15)),
		},
	}
end

function ProceduralAnimController.PlayDash(character: Model, duration: number)
	ProceduralAnimController.MarkCombatActive(character, 3.0)
	activePoses[character] = {
		StartAt = os.clock(),
		WindupTime = 0.04,
		HoldTime = duration,
		RecoverTime = 0.12,
		Trail = true,
		From = {
			Waist = CFrame.Angles(math.rad(-24), 0, 0),
			RightShoulder = CFrame.Angles(math.rad(-38), 0, math.rad(24)),
			LeftShoulder = CFrame.Angles(math.rad(-32), 0, math.rad(-24)),
		},
		Peak = {
			Waist = CFrame.Angles(math.rad(-28), math.rad(12), 0),
			RightShoulder = CFrame.Angles(math.rad(-48), 0, math.rad(28)),
			LeftShoulder = CFrame.Angles(math.rad(-36), 0, math.rad(-28)),
		},
	}
end

function ProceduralAnimController.PlayGuard(character: Model, active: boolean)
	guardHeld[character] = if active then true else nil
	if active then
		ProceduralAnimController.MarkCombatActive(character, 3.5)
	end
end

function ProceduralAnimController.Init()
	RunService.RenderStepped:Connect(function()
		local now = os.clock()

		for char, untilTime in combatReadyUntil do
			if not char.Parent or now > untilTime then
				combatReadyUntil[char] = nil
			elseif not activePoses[char] and not guardHeld[char] then
				applyPose(char, READY_STANCE, 0.45, nil)
			end
		end

		for char in guardHeld do
			if not char.Parent then
				guardHeld[char] = nil
			elseif not activePoses[char] then
				applyPose(char, GUARD_POSE, 0.85, nil)
			end
		end

		for char, pose in activePoses do
			if not char.Parent then
				activePoses[char] = nil
				continue
			end

			local elapsed = now - pose.StartAt
			local total = pose.WindupTime + pose.HoldTime + pose.RecoverTime
			if elapsed >= total then
				setBladeTrail(char, false)
				activePoses[char] = nil
				continue
			end

			if pose.Trail then
				setBladeTrail(char, elapsed < (pose.WindupTime + pose.HoldTime))
			end

			if elapsed <= pose.WindupTime then
				local t = easeOutCubic(elapsed / pose.WindupTime)
				local spin = if pose.SpinRoot then (t * math.pi * 2) else nil
				local blended: JointGoal = {}
				for key, peakCf in pose.Peak do
					local fromCf = pose.From[key] or CFrame.new()
					blended[key] = fromCf:Lerp(peakCf, t)
				end
				applyPose(char, blended, 1.0, spin)
			elseif elapsed <= pose.WindupTime + pose.HoldTime then
				applyPose(char, pose.Peak, 1.0, nil)
			else
				local recT = 1 - ((elapsed - pose.WindupTime - pose.HoldTime) / pose.RecoverTime)
				applyPose(char, pose.Peak, math.clamp(recT, 0, 1), nil)
			end
		end
	end)
end

return ProceduralAnimController
