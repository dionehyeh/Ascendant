--!strict

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameTypes = require(Shared.Types.GameTypes)
local Remotes = require(Shared.Net.Remotes)

type PlayerProfile = GameTypes.PlayerProfile
type RemotesTable = Remotes.RemotesTable

local SCHEMA_VERSION = 1

local ProfileStoreService = {}

local cache: { [Player]: PlayerProfile } = {}
local remotesRef: RemotesTable
local dataStore: DataStore? = nil

local function createDefaultProfile(): PlayerProfile
	return {
		SchemaVersion = SCHEMA_VERSION,
		Level = 1,
		XP = 0,
		SmithingLevel = 1,
		SmithingXP = 0,
		AstralMasteryRank = 1,
		AstralMasteryXP = 0,
		EquippedWeapon = "StarterBlade",
		Inventory = {
			StarterBlade = 1,
		},
		Discoveries = {},
		QuestProgress = {},
		CompletedQuests = {},
	}
end

local function migrateProfile(raw: unknown): PlayerProfile
	local defaults = createDefaultProfile()
	if typeof(raw) ~= "table" then
		return defaults
	end
	local data = raw :: { [string]: any }
	local profile: PlayerProfile = {
		SchemaVersion = SCHEMA_VERSION,
		Level = math.max(1, math.floor(tonumber(data.Level) or defaults.Level)),
		XP = math.max(0, math.floor(tonumber(data.XP) or defaults.XP)),
		SmithingLevel = math.max(
			1,
			math.floor(tonumber(data.SmithingLevel) or defaults.SmithingLevel)
		),
		SmithingXP = math.max(0, math.floor(tonumber(data.SmithingXP) or defaults.SmithingXP)),
		AstralMasteryRank = math.max(
			1,
			math.floor(tonumber(data.AstralMasteryRank) or defaults.AstralMasteryRank)
		),
		AstralMasteryXP = math.max(
			0,
			math.floor(tonumber(data.AstralMasteryXP) or defaults.AstralMasteryXP)
		),
		EquippedWeapon = if typeof(data.EquippedWeapon) == "string"
			then data.EquippedWeapon
			else defaults.EquippedWeapon,
		Inventory = if typeof(data.Inventory) == "table"
			then table.clone(data.Inventory)
			else defaults.Inventory,
		Discoveries = if typeof(data.Discoveries) == "table"
			then table.clone(data.Discoveries)
			else {},
		QuestProgress = if typeof(data.QuestProgress) == "table"
			then table.clone(data.QuestProgress)
			else {},
		CompletedQuests = if typeof(data.CompletedQuests) == "table"
			then table.clone(data.CompletedQuests)
			else {},
	}
	if not profile.Inventory.StarterBlade or profile.Inventory.StarterBlade < 1 then
		profile.Inventory.StarterBlade = 1
	end
	return profile
end

function ProfileStoreService.Get(player: Player): PlayerProfile?
	return cache[player]
end

function ProfileStoreService.Sync(player: Player)
	local profile = cache[player]
	if profile and remotesRef then
		remotesRef.ProfileSync:FireClient(player, profile)
	end
end

function ProfileStoreService.Save(player: Player)
	local profile = cache[player]
	if not profile or not dataStore then
		return
	end
	local key = "player_" .. tostring(player.UserId)
	pcall(function()
		dataStore:SetAsync(key, profile)
	end)
end

function ProfileStoreService.Load(player: Player): PlayerProfile
	local loaded: unknown = nil
	if dataStore then
		local key = "player_" .. tostring(player.UserId)
		local ok, res = pcall(function()
			return dataStore:GetAsync(key)
		end)
		if ok then
			loaded = res
		end
	end
	local profile = migrateProfile(loaded)
	cache[player] = profile
	ProfileStoreService.Sync(player)
	return profile
end

function ProfileStoreService.Init(remotes: RemotesTable)
	remotesRef = remotes

	-- Unpublished local .rbxl places have PlaceId == 0; avoid DataStore 502 warnings offline
	if game.PlaceId > 0 then
		local ok, store = pcall(function()
			return DataStoreService:GetDataStore("AscendantProfiles_v1")
		end)
		if ok then
			dataStore = store
		end
	end

	Players.PlayerRemoving:Connect(function(player: Player)
		ProfileStoreService.Save(player)
		cache[player] = nil
	end)

	game:BindToClose(function()
		for player in cache do
			ProfileStoreService.Save(player)
		end
	end)
end

return ProfileStoreService
