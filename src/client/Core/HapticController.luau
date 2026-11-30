--!strict
--[[
	HapticController
	Gamepad vibration feedback wrapper using Roblox HapticService.
	Safely no-ops when no vibration-capable controller is active.
]]

local HapticService = game:GetService("HapticService")

export type HapticPreset = "Swing" | "Hit" | "Cast" | "Dodge" | "Block" | "Parry" | "Damaged"

type PresetSpec = {
	small: number,
	large: number,
	duration: number,
}

local PRESETS: { [HapticPreset]: PresetSpec } = {
	Swing = { small = 0.25, large = 0.0, duration = 0.06 },
	Hit = { small = 0.55, large = 0.35, duration = 0.10 },
	Cast = { small = 0.35, large = 0.20, duration = 0.12 },
	Dodge = { small = 0.30, large = 0.10, duration = 0.08 },
	Block = { small = 0.45, large = 0.30, duration = 0.10 },
	Parry = { small = 0.85, large = 0.70, duration = 0.16 },
	Damaged = { small = 0.40, large = 0.75, duration = 0.18 },
}

local GAMEPAD = Enum.UserInputType.Gamepad1

local HapticController = {
	Name = "HapticController",
	Dependencies = {},
}

local motorTokens: { [Enum.VibrationMotor]: number } = {
	[Enum.VibrationMotor.Small] = 0,
	[Enum.VibrationMotor.Large] = 0,
}

local function pulseMotor(motor: Enum.VibrationMotor, intensity: number, duration: number)
	if intensity <= 0 then
		return
	end
	if not HapticService:IsMotorSupported(GAMEPAD, motor) then
		return
	end

	local nextToken = (motorTokens[motor] or 0) + 1
	motorTokens[motor] = nextToken

	pcall(function()
		HapticService:SetMotor(GAMEPAD, motor, math.clamp(intensity, 0, 1))
	end)

	task.delay(duration, function()
		if motorTokens[motor] == nextToken then
			pcall(function()
				HapticService:SetMotor(GAMEPAD, motor, 0)
			end)
		end
	end)
end

function HapticController.Trigger(presetName: HapticPreset)
	local preset = PRESETS[presetName]
	if not preset then
		return
	end

	local ok, supported = pcall(function()
		return HapticService:IsVibrationSupported(GAMEPAD)
	end)
	if not ok or not supported then
		return
	end

	pulseMotor(Enum.VibrationMotor.Small, preset.small, preset.duration)
	pulseMotor(Enum.VibrationMotor.Large, preset.large, preset.duration)
end

function HapticController.StopAll()
	for motor in pairs(motorTokens) do
		motorTokens[motor] += 1
		pcall(function()
			HapticService:SetMotor(GAMEPAD, motor, 0)
		end)
	end
end

return HapticController
