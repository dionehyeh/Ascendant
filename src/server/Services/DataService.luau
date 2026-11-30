--!strict
--[[
	DataService
	Session-locked DataStore profile persistence with schema migration and safe
	in-memory fallback when running in unpublished local Studio tests.
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConstants = require(Shared.Constants.GameConstants)
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local PlayerTypes = require(Shared.Types.PlayerTypes)
local ProgressionConfig = require(Shared.Config.ProgressionConfig)
local Signal = require(Shared.Utils.Signal)

local NetworkRouter = require(script.Parent.Parent.Core.NetworkRouter)

export type PlayerProfile = PlayerTypes.PlayerProfile

type StoredEnvelope = {
	lockOwner: string?,
	lockedAt: number?,
	profile: PlayerProfile?,
}

local PROFILE_STORE_NAME = "AscendantProfiles_v1"
local LOCK_TTL_SECONDS = 120
local SYNC_CHANNEL = NetworkConstants.CHANNELS.PROFILE_SYNC.name

local DataService = {
	Name = "DataService",
	Dependencies = { "NetworkRouter" },
	ProfileLoaded = Signal.new() :: Signal.Signal<Player, PlayerProfile>,
}

local profiles: { [Player]: PlayerProfile } = {}
local profileStore: DataStore? = nil
local storeAvailable = false

local function createDefaultProfile(userId: number): PlayerProfile
	local now = os.time()
	return {
		schemaVersion = GameConstants.PROFILE_SCHEMA_VERSION,
		userId = userId,
		raceId = GameConstants.DEFAULT_RACE_ID,
		activeAscensionId = nil,
		activeRegionId = GameConstants.DEFAULT_REGION_ID,
		progression = {
			level = 1,
			experience = 0,
			unspentAttributePoints = 2,
			attributes = table.clone(ProgressionConfig.BASE_ATTRIBUTES),
			combatMasteries = {},
			professionMasteries = {},
			organizationRanks = {},
			reputation = {},
			titles = { "Frontier Initiate" },
			unlockedAscensions = {},
		},
		inventory = {
			{ itemId = "minor_healing_draught", quantity = 3 },
		},
		equipped = {
			weapon = "iron_broadsword",
			armor = nil,
		},
		quests = {
			active = {},
			completed = {},
		},
		currencies = {
			crowns = 25,
		},
		createdAt = now,
		lastLoginAt = now,
	}
end

local function migrateProfile(profile: PlayerProfile): PlayerProfile
	if not profile.inventory then
		profile.inventory = {}
	end
	if not profile.equipped then
		profile.equipped = { weapon = "iron_broadsword", armor = nil }
	end
	if not profile.quests then
		profile.quests = { active = {}, completed = {} }
	end
	profile.schemaVersion = GameConstants.PROFILE_SCHEMA_VERSION
	return profile
end

local function getProfileKey(userId: number): string
	return `player_{userId}`
end

local function loadProfile(player: Player): PlayerProfile
	if not storeAvailable or not profileStore then
		return createDefaultProfile(player.UserId)
	end

	local key = getProfileKey(player.UserId)
	local jobId = if #game.JobId > 0 then game.JobId else `studio_{os.clock()}`
	local loadedProfile: PlayerProfile? = nil

	local ok, err = pcall(function()
		(profileStore :: DataStore):UpdateAsync(key, function(existing: unknown): StoredEnvelope?
			local now = os.time()
			local envelope: StoredEnvelope = if type(existing) == "table" then existing :: StoredEnvelope else {}

			if
				envelope.lockOwner ~= nil
				and envelope.lockOwner ~= jobId
				and envelope.lockedAt ~= nil
				and (now - envelope.lockedAt) < LOCK_TTL_SECONDS
			then
				error("Profile session locked by another server")
			end

			local profile = if envelope.profile
				then migrateProfile(envelope.profile)
				else createDefaultProfile(player.UserId)

			profile.lastLoginAt = now
			loadedProfile = profile

			return {
				lockOwner = jobId,
				lockedAt = now,
				profile = profile,
			}
		end)
	end)

	if not ok or not loadedProfile then
		warn(`[DataService] DataStore load fallback for {player.Name}: {tostring(err)}`)
		return createDefaultProfile(player.UserId)
	end

	return loadedProfile :: PlayerProfile
end

function DataService.GetProfile(player: Player): PlayerProfile?
	return profiles[player]
end

function DataService.SyncProfile(player: Player)
	local profile = profiles[player]
	if not profile then
		return
	end
	NetworkRouter.FireClient(SYNC_CHANNEL, player, profile)
end

function DataService.SaveProfile(player: Player, releaseLock: boolean?)
	local profile = profiles[player]
	if not profile or not storeAvailable or not profileStore then
		return
	end

	local key = getProfileKey(player.UserId)
	local shouldRelease = releaseLock == true
	local jobId = if #game.JobId > 0 then game.JobId else "studio"

	local ok, err = pcall(function()
		(profileStore :: DataStore):UpdateAsync(key, function(existing: unknown): StoredEnvelope
			local existingEnv = if type(existing) == "table" then existing :: StoredEnvelope else {}
			return {
				lockOwner = if shouldRelease then nil else (existingEnv.lockOwner or jobId),
				lockedAt = if shouldRelease then nil else os.time(),
				profile = profile,
			}
		end)
	end)

	if not ok then
		warn(`[DataService] Failed saving profile for {player.Name}: {tostring(err)}`)
	end
end

local function onPlayerAdded(player: Player)
	if profiles[player] then
		return
	end
	local profile = loadProfile(player)
	if not player.Parent then
		return
	end
	profiles[player] = profile
	DataService.ProfileLoaded:Fire(player, profile)
	DataService.SyncProfile(player)
end

local function onPlayerRemoving(player: Player)
	DataService.SaveProfile(player, true)
	profiles[player] = nil
end

function DataService:Init()
	local ok, storeOrErr = pcall(function()
		return DataStoreService:GetDataStore(PROFILE_STORE_NAME)
	end)

	if ok and storeOrErr then
		profileStore = storeOrErr
		storeAvailable = true
	else
		storeAvailable = false
		print(`[DataService] Using local in-memory profiles (DataStore unavailable: {tostring(storeOrErr)})`)
	end

	NetworkRouter.OnEvent(SYNC_CHANNEL, function(player: Player)
		DataService.SyncProfile(player)
	end)

	game:BindToClose(function()
		for player in pairs(profiles) do
			DataService.SaveProfile(player, true)
		end
	end)
end

function DataService:Start()
	Players.PlayerAdded:Connect(function(player: Player)
		task.spawn(onPlayerAdded, player)
	end)
	Players.PlayerRemoving:Connect(onPlayerRemoving)

	for _, player in ipairs(Players:GetPlayers()) do
		task.spawn(onPlayerAdded, player)
	end
end

return DataService
