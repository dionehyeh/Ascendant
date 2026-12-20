--!strict

return {
	Movement = {
		BaseWalkSpeed = 18,
		DashSpeed = 58,
		DashDuration = 0.2,
		DashCooldown = 1.0,
	},
	Camera = {
		ShoulderOffset = Vector3.new(2.2, 2.1, 0),
		DefaultDistance = 11,
		MinDistance = 6,
		MaxDistance = 18,
		PitchMinDeg = -55,
		PitchMaxDeg = 70,
		MouseSensitivity = 0.28,
		TouchSensitivity = 0.35,
		PositionDamping = 18,
	},
	Security = {
		MinRequestInterval = 0.2,
		CooldownGraceSeconds = 0.08,
	},
}
