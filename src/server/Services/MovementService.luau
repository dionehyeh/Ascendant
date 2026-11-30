--!strict
--[[
	MovementService
	Server-authoritative movement ability state machine: Sprint, Dodge (i-frames), and Block/Parry.
	Mirrors read-only state attributes onto Character for animations/VFX without trusting client state.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTypes = require(Shared.Types.CombatTypes)
local MovementConstants = require(Shared.Constants.MovementConstants)
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local Validation = require(Shared.Utils.Validation)

local NetworkRouter = require(script.Parent.Parent.Core.NetworkRouter)
local ResourceService = require(script.Parent.ResourceService)

type MovementActionKind = CombatTypes.MovementActionKind
type CombatState = CombatTypes.CombatState

type MovementState = {
	isSprinting: boolean,
	isBlocking: boolean,
	blockStartedAt: number,
	dodgeEndsAt: number,
	dodgeIFrameUntil: number,
	nextDodgeAllowedAt: number,
}

local VALID_ACTIONS: { [string]: boolean } = {
	SprintStart = true,
	SprintEnd = true,
	Dodge = true,
	BlockStart = true,
	BlockEnd = true,
}

local ATTRS = MovementConstants.ATTRIBUTES
local SPEEDS = MovementConstants.SPEEDS

local MovementService = {
	Name = "MovementService",
	Dependencies = { "NetworkRouter", "ResourceService" },
}

local states: { [Player]: MovementState } = {}

local function getAliveHumanoid(player: Player): Humanoid?
	local character = player.Character
	if not character then
		return nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return nil
	end
	return humanoid
end

local function applyCharacterAttributes(player: Player, state: MovementState, now: number)
	local character = player.Character
	if not character then
		return
	end

	local isDodging = now < state.dodgeEndsAt
	local combatState: CombatState = "Idle"
	if isDodging then
		combatState = "Dodging"
	elseif state.isBlocking then
		combatState = "Blocking"
	elseif state.isSprinting then
		combatState = "Sprinting"
	end

	character:SetAttribute(ATTRS.IS_DODGING, isDodging)
	character:SetAttribute(ATTRS.IS_BLOCKING, state.isBlocking)
	character:SetAttribute(ATTRS.IS_SPRINTING, state.isSprinting)
	character:SetAttribute(ATTRS.COMBAT_STATE, combatState)
end

local function updateWalkSpeed(humanoid: Humanoid, state: MovementState)
	if state.isBlocking then
		humanoid.WalkSpeed = SPEEDS.BLOCK
	elseif state.isSprinting then
		humanoid.WalkSpeed = SPEEDS.SPRINT
	else
		humanoid.WalkSpeed = SPEEDS.WALK
	end
end

local function resetState(player: Player)
	local state: MovementState = {
		isSprinting = false,
		isBlocking = false,
		blockStartedAt = 0,
		dodgeEndsAt = 0,
		dodgeIFrameUntil = 0,
		nextDodgeAllowedAt = 0,
	}
	states[player] = state
	applyCharacterAttributes(player, state, os.clock())
end

local function handleMovementAction(player: Player, action: MovementActionKind)
	local state = states[player]
	local humanoid = getAliveHumanoid(player)
	if not state or not humanoid then
		return
	end

	local now = os.clock()
	local isDodging = now < state.dodgeEndsAt

	if action == "SprintStart" then
		if isDodging or state.isBlocking then
			return
		end
		if ResourceService.GetStamina(player) < MovementConstants.SPRINT.MIN_STAMINA_TO_START then
			return
		end
		state.isSprinting = true
	elseif action == "SprintEnd" then
		state.isSprinting = false
	elseif action == "Dodge" then
		if isDodging or now < state.nextDodgeAllowedAt then
			return
		end
		if not ResourceService.SpendStamina(player, MovementConstants.DODGE.STAMINA_COST) then
			return
		end
		state.isSprinting = false
		state.isBlocking = false
		state.dodgeEndsAt = now + MovementConstants.DODGE.DURATION_SECONDS
		state.dodgeIFrameUntil = now + MovementConstants.DODGE.IFRAME_SECONDS
		state.nextDodgeAllowedAt = now + MovementConstants.DODGE.COOLDOWN_SECONDS
	elseif action == "BlockStart" then
		if isDodging then
			return
		end
		if ResourceService.GetStamina(player) < MovementConstants.BLOCK.MIN_STAMINA_TO_START then
			return
		end
		state.isSprinting = false
		state.isBlocking = true
		state.blockStartedAt = now
	elseif action == "BlockEnd" then
		state.isBlocking = false
	end

	updateWalkSpeed(humanoid, state)
	applyCharacterAttributes(player, state, now)
end

function MovementService.IsInvulnerable(player: Player): boolean
	local state = states[player]
	if not state then
		return false
	end
	return os.clock() <= state.dodgeIFrameUntil
end

function MovementService.GetBlockState(player: Player): (boolean, boolean)
	local state = states[player]
	if not state or not state.isBlocking then
		return false, false
	end
	local withinParryWindow = (os.clock() - state.blockStartedAt) <= MovementConstants.BLOCK.PARRY_WINDOW_SECONDS
	return true, withinParryWindow
end

function MovementService:Init()
	local function setupPlayer(player: Player)
		resetState(player)
		player.CharacterAdded:Connect(function()
			resetState(player)
			local humanoid = getAliveHumanoid(player)
			if humanoid and states[player] then
				updateWalkSpeed(humanoid, states[player])
			end
		end)
	end

	Players.PlayerAdded:Connect(setupPlayer)
	Players.PlayerRemoving:Connect(function(player: Player)
		states[player] = nil
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		setupPlayer(player)
	end

	NetworkRouter.OnEvent(NetworkConstants.CHANNELS.MOVEMENT_INTENT.name, function(player: Player, rawAction: unknown)
		handleMovementAction(player, rawAction :: MovementActionKind)
	end, function(rawAction: unknown): boolean
		return Validation.IsNonEmptyString(rawAction, 24) and VALID_ACTIONS[rawAction :: string] == true
	end)
end

function MovementService:Start()
	RunService.Heartbeat:Connect(function(dt: number)
		local now = os.clock()
		for player, state in pairs(states) do
			local humanoid = getAliveHumanoid(player)
			if humanoid then
				if state.isSprinting then
					local isMoving = humanoid.MoveDirection.Magnitude > 0.05
					if isMoving then
						local cost = MovementConstants.SPRINT.STAMINA_COST_PER_SEC * dt
						if not ResourceService.SpendStamina(player, cost) then
							state.isSprinting = false
							updateWalkSpeed(humanoid, state)
						end
					end
				end

				local dodgeExpired = (player.Character and player.Character:GetAttribute(ATTRS.IS_DODGING) == true)
					and now >= state.dodgeEndsAt
				local sprintChanged = state.isSprinting
					~= (player.Character ~= nil and player.Character:GetAttribute(ATTRS.IS_SPRINTING) == true)
				if dodgeExpired or sprintChanged then
					applyCharacterAttributes(player, state, now)
				end
			end
		end
	end)
end

return MovementService
