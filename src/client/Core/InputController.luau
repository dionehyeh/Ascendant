--!strict
--[[
	InputController
	Cross-platform input abstraction (Keyboard/Mouse, Gamepad, Mobile Touch).
	Emits abstract InputAction signals without coupling to gameplay logic.
]]

local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTypes = require(Shared.Types.CombatTypes)
local Signal = require(Shared.Utils.Signal)

export type InputAction = CombatTypes.InputAction

type ActionBinding = {
	action: InputAction,
	touchTitle: string,
	touchPosition: UDim2?,
	inputs: { Enum.KeyCode | Enum.UserInputType },
}

local BINDINGS: { ActionBinding } = {
	{
		action = "Sprint",
		touchTitle = "Sprint",
		touchPosition = UDim2.new(1, -155, 1, -170),
		inputs = { Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3 },
	},
	{
		action = "Dodge",
		touchTitle = "Dodge",
		touchPosition = UDim2.new(1, -90, 1, -170),
		inputs = { Enum.KeyCode.Q, Enum.KeyCode.ButtonB },
	},
	{
		action = "Block",
		touchTitle = "Block",
		touchPosition = UDim2.new(1, -155, 1, -105),
		inputs = { Enum.KeyCode.F, Enum.KeyCode.ButtonL1 },
	},
	{
		action = "LockOn",
		touchTitle = "Lock",
		touchPosition = UDim2.new(1, -90, 1, -105),
		inputs = { Enum.KeyCode.Tab, Enum.KeyCode.ButtonR3 },
	},
	{
		action = "LightAttack",
		touchTitle = "Attack",
		touchPosition = UDim2.new(1, -220, 1, -105),
		inputs = { Enum.UserInputType.MouseButton1, Enum.KeyCode.X, Enum.KeyCode.ButtonX },
	},
	{
		action = "CastPrimary",
		touchTitle = "Bolt",
		touchPosition = UDim2.new(1, -220, 1, -170),
		inputs = { Enum.KeyCode.E, Enum.KeyCode.Y, Enum.KeyCode.ButtonY },
	},
	{
		action = "ToggleView",
		touchTitle = "View",
		touchPosition = UDim2.new(1, -90, 1, -235),
		inputs = { Enum.KeyCode.V, Enum.KeyCode.DPadUp },
	},
}

local InputController = {
	Name = "InputController",
	Dependencies = {},
	ActionBegan = Signal.new() :: Signal.Signal<InputAction>,
	ActionEnded = Signal.new() :: Signal.Signal<InputAction>,
}

local heldActions: { [InputAction]: boolean } = {}

function InputController.IsActionHeld(action: InputAction): boolean
	return heldActions[action] == true
end

function InputController:Init()
	for _, binding in ipairs(BINDINGS) do
		local actionName = `Ascendant_{binding.action}`

		ContextActionService:BindAction(
			actionName,
			function(_name: string, inputState: Enum.UserInputState): Enum.ContextActionResult
				if inputState == Enum.UserInputState.Begin then
					if not heldActions[binding.action] then
						heldActions[binding.action] = true
						InputController.ActionBegan:Fire(binding.action)
					end
				elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
					if heldActions[binding.action] then
						heldActions[binding.action] = false
						InputController.ActionEnded:Fire(binding.action)
					end
				end

				return Enum.ContextActionResult.Pass
			end,
			true,
			table.unpack(binding.inputs)
		)

		ContextActionService:SetTitle(actionName, binding.touchTitle)
		if binding.touchPosition then
			ContextActionService:SetPosition(actionName, binding.touchPosition)
		end
	end
end

return InputController
