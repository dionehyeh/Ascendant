--!strict

local TweenService = game:GetService("TweenService")

local ProceduralAnimController = {}

local baseC0Map: { [Motor6D]: CFrame } = {}
local swingSeq: { [Model]: number } = {}

local function getShoulderMotor(character: Model): Motor6D?
	local r15Arm = character:FindFirstChild("RightUpperArm")
	if r15Arm then
		local motor = r15Arm:FindFirstChild("RightShoulder")
		if motor and motor:IsA("Motor6D") then
			return motor
		end
	end
	local torso = character:FindFirstChild("Torso")
	if torso then
		local motor = torso:FindFirstChild("Right Shoulder")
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

function ProceduralAnimController.PlaySlash(character: Model, stepIndex: number)
	local motor = getShoulderMotor(character)
	if not motor then
		return
	end
	if not baseC0Map[motor] then
		baseC0Map[motor] = motor.C0
	end
	local baseC0 = baseC0Map[motor]

	swingSeq[character] = (swingSeq[character] or 0) + 1
	local seq = swingSeq[character]

	local windupRot: CFrame
	local followRot: CFrame
	if stepIndex == 1 then
		windupRot = CFrame.Angles(math.rad(65), math.rad(-45), math.rad(35))
		followRot = CFrame.Angles(math.rad(35), math.rad(70), math.rad(-25))
	elseif stepIndex == 2 then
		windupRot = CFrame.Angles(math.rad(45), math.rad(65), math.rad(-35))
		followRot = CFrame.Angles(math.rad(55), math.rad(-65), math.rad(25))
	else
		windupRot = CFrame.Angles(math.rad(145), 0, 0)
		followRot = CFrame.Angles(math.rad(-20), 0, 0)
	end

	setBladeTrail(character, true)
	motor.C0 = baseC0 * windupRot
	TweenService
		:Create(motor, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			C0 = baseC0 * followRot,
		})
		:Play()

	task.delay(0.24, function()
		if swingSeq[character] == seq and motor.Parent then
			setBladeTrail(character, false)
			TweenService
				:Create(
					motor,
					TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{
						C0 = baseC0,
					}
				)
				:Play()
		end
	end)
end

function ProceduralAnimController.PlayCast(character: Model, duration: number)
	local motor = getShoulderMotor(character)
	if not motor then
		return
	end
	if not baseC0Map[motor] then
		baseC0Map[motor] = motor.C0
	end
	local baseC0 = baseC0Map[motor]

	swingSeq[character] = (swingSeq[character] or 0) + 1
	local seq = swingSeq[character]

	setBladeTrail(character, true)
	TweenService:Create(
		motor,
		TweenInfo.new(math.max(0.08, duration), Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{
			C0 = baseC0 * CFrame.Angles(math.rad(115), 0, math.rad(-15)),
		}
	):Play()

	task.delay(duration + 0.22, function()
		if swingSeq[character] == seq and motor.Parent then
			setBladeTrail(character, false)
			TweenService
				:Create(
					motor,
					TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{
						C0 = baseC0,
					}
				)
				:Play()
		end
	end)
end

return ProceduralAnimController
