--!strict
--[[
	ResourceService
	Server-authoritative owner of player Health (synced from Humanoid), Stamina, and Mana.
	Handles spend validation, delayed regeneration, and delta-throttled client sync.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CombatTypes = require(Shared.Types.CombatTypes)
local MovementConstants = require(Shared.Constants.MovementConstants)
local NetworkConstants = require(Shared.Constants.NetworkConstants)

local NetworkRouter = require(script.Parent.Parent.Core.NetworkRouter)

export type ResourceSnapshot = CombatTypes.ResourceSnapshot

type PlayerResourceState = {
	maxHealth: number,
	stamina: number,
	maxStamina: number,
	mana: number,
	maxMana: number,
	lastStaminaSpendAt: number,
	lastManaSpendAt: number,
	lastSyncedHealth: number,
	lastSyncedStamina: number,
	lastSyncedMana: number,
	dirty: boolean,
	healthConn: RBXScriptConnection?,
}

local SYNC_CHANNEL = NetworkConstants.CHANNELS.RESOURCE_SYNC.name
local BASE = MovementConstants.BASE_RESOURCES
local SYNC_EPSILON = 0.25

local ResourceService = {
	Name = "ResourceService",
	Dependencies = { "NetworkRouter" },
}

local playerStates: { [Player]: PlayerResourceState } = {}

local function getHumanoid(player: Player): Humanoid?
	local character = player.Character
	if not character then
		return nil
	end
	return character:FindFirstChildOfClass("Humanoid")
end

local function buildSnapshot(player: Player, state: PlayerResourceState): ResourceSnapshot
	local humanoid = getHumanoid(player)
	local health = if humanoid then humanoid.Health else 0
	local maxHealth = if humanoid then humanoid.MaxHealth else state.maxHealth

	return {
		health = health,
		maxHealth = maxHealth,
		stamina = state.stamina,
		maxStamina = state.maxStamina,
		mana = state.mana,
		maxMana = state.maxMana,
	}
end

local function syncToClient(player: Player, state: PlayerResourceState, force: boolean)
	local snapshot = buildSnapshot(player, state)
	local shouldSend = force
		or state.dirty
		or math.abs(snapshot.health - state.lastSyncedHealth) >= SYNC_EPSILON
		or math.abs(snapshot.stamina - state.lastSyncedStamina) >= SYNC_EPSILON
		or math.abs(snapshot.mana - state.lastSyncedMana) >= SYNC_EPSILON

	if not shouldSend then
		return
	end

	state.lastSyncedHealth = snapshot.health
	state.lastSyncedStamina = snapshot.stamina
	state.lastSyncedMana = snapshot.mana
	state.dirty = false

	NetworkRouter.FireClient(SYNC_CHANNEL, player, snapshot)
end

local function bindCharacter(player: Player, character: Model)
	local state = playerStates[player]
	if not state then
		return
	end

	if state.healthConn then
		state.healthConn:Disconnect()
		state.healthConn = nil
	end

	state.stamina = state.maxStamina
	state.mana = state.maxMana
	state.dirty = true

	local humanoid = character:WaitForChild("Humanoid", 5)
	if humanoid and humanoid:IsA("Humanoid") then
		humanoid.MaxHealth = state.maxHealth
		humanoid.Health = state.maxHealth
		state.healthConn = humanoid.HealthChanged:Connect(function()
			state.dirty = true
		end)
	end

	syncToClient(player, state, true)
end

local function onPlayerAdded(player: Player)
	local state: PlayerResourceState = {
		maxHealth = BASE.MAX_HEALTH,
		stamina = BASE.MAX_STAMINA,
		maxStamina = BASE.MAX_STAMINA,
		mana = BASE.MAX_MANA,
		maxMana = BASE.MAX_MANA,
		lastStaminaSpendAt = 0,
		lastManaSpendAt = 0,
		lastSyncedHealth = -1,
		lastSyncedStamina = -1,
		lastSyncedMana = -1,
		dirty = true,
		healthConn = nil,
	}
	playerStates[player] = state

	player.CharacterAdded:Connect(function(character: Model)
		bindCharacter(player, character)
	end)

	if player.Character then
		bindCharacter(player, player.Character)
	end
end

local function onPlayerRemoving(player: Player)
	local state = playerStates[player]
	if state and state.healthConn then
		state.healthConn:Disconnect()
	end
	playerStates[player] = nil
end

function ResourceService.GetSnapshot(player: Player): ResourceSnapshot?
	local state = playerStates[player]
	if not state then
		return nil
	end
	return buildSnapshot(player, state)
end

function ResourceService.GetStamina(player: Player): number
	local state = playerStates[player]
	return if state then state.stamina else 0
end

function ResourceService.SpendStamina(player: Player, amount: number): boolean
	local state = playerStates[player]
	if not state or amount < 0 then
		return false
	end
	if state.stamina < amount then
		return false
	end

	state.stamina = math.max(0, state.stamina - amount)
	state.lastStaminaSpendAt = os.clock()
	state.dirty = true
	return true
end

function ResourceService.SpendMana(player: Player, amount: number): boolean
	local state = playerStates[player]
	if not state or amount < 0 then
		return false
	end
	if state.mana < amount then
		return false
	end

	state.mana = math.max(0, state.mana - amount)
	state.lastManaSpendAt = os.clock()
	state.dirty = true
	return true
end

function ResourceService.RestoreMana(player: Player, amount: number)
	local state = playerStates[player]
	if not state or amount <= 0 then
		return
	end
	state.mana = math.min(state.maxMana, state.mana + amount)
	state.dirty = true
end

function ResourceService.Heal(player: Player, amount: number): boolean
	local humanoid = getHumanoid(player)
	if not humanoid or humanoid.Health <= 0 or amount <= 0 then
		return false
	end
	if humanoid.Health >= humanoid.MaxHealth then
		return false
	end
	humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + amount)
	local state = playerStates[player]
	if state then
		state.dirty = true
	end
	return true
end

function ResourceService.SetMaxPools(
	player: Player,
	maxHealth: number,
	maxStamina: number,
	maxMana: number,
	healToFull: boolean?
)
	local state = playerStates[player]
	if not state then
		return
	end

	local prevMaxHealth = state.maxHealth
	state.maxHealth = math.max(10, maxHealth)
	state.maxStamina = math.max(10, maxStamina)
	state.maxMana = math.max(10, maxMana)
	state.stamina = math.min(state.maxStamina, state.stamina)
	state.mana = math.min(state.maxMana, state.mana)

	local humanoid = getHumanoid(player)
	if humanoid and humanoid.Health > 0 then
		humanoid.MaxHealth = state.maxHealth
		if healToFull then
			humanoid.Health = state.maxHealth
			state.stamina = state.maxStamina
			state.mana = state.maxMana
		elseif state.maxHealth > prevMaxHealth then
			humanoid.Health = math.min(state.maxHealth, humanoid.Health + (state.maxHealth - prevMaxHealth))
		else
			humanoid.Health = math.min(state.maxHealth, humanoid.Health)
		end
	end

	state.dirty = true
end

function ResourceService:Init()
	NetworkRouter.OnEvent(SYNC_CHANNEL, function(player: Player)
		local state = playerStates[player]
		if state then
			syncToClient(player, state, true)
		end
	end)

	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)

	for _, player in ipairs(Players:GetPlayers()) do
		onPlayerAdded(player)
	end
end

function ResourceService:Start()
	RunService.Heartbeat:Connect(function(dt: number)
		local now = os.clock()
		for player, state in pairs(playerStates) do
			local humanoid = getHumanoid(player)
			local alive = humanoid ~= nil and (humanoid :: Humanoid).Health > 0

			if alive then
				if
					state.stamina < state.maxStamina
					and (now - state.lastStaminaSpendAt) >= BASE.STAMINA_REGEN_DELAY
				then
					state.stamina = math.min(state.maxStamina, state.stamina + BASE.STAMINA_REGEN_PER_SEC * dt)
				end

				if state.mana < state.maxMana and (now - state.lastManaSpendAt) >= BASE.MANA_REGEN_DELAY then
					state.mana = math.min(state.maxMana, state.mana + BASE.MANA_REGEN_PER_SEC * dt)
				end
			end

			syncToClient(player, state, false)
		end
	end)
end

return ResourceService
