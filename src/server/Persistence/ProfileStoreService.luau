--!strict

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClassDefs = require(Shared.Definitions.ClassDefs)
local GameTypes = require(Shared.Types.GameTypes)
local RaceDefs = require(Shared.Definitions.RaceDefs)
local Remotes = require(Shared.Net.Remotes)

type PlayerProfile = GameTypes.PlayerProfile
type RemotesTable = Remotes.RemotesTable

local SCHEMA_VERSION = 2

local ProfileStoreService = {}

local cache: { [Player]: PlayerProfile } = {}
local remotesRef: RemotesTable
local dataStore: DataStore? = nil

local function createDefaultProfile(): PlayerProfile
	return {
		SchemaVersion = SCHEMA_VERSION,
		RaceId = "Sylvan",
		RaceChosen = false,
		ActiveClassId = "Bladeweaver",
		UnlockedClasses = {
			Bladeweaver = true,
		},
		Level = 1,
		XP = 0,
		Aurels = 40,
		SmithingLevel = 1,
		SmithingXP = 0,
		AlchemyLevel = 1,
		AlchemyXP = 0,
		SkillMasteryRank = 1,
		SkillMasteryXP = 0,
		EquippedWeapon = "StarterBlade",
		Inventory = {
			StarterBlade = 1,
			VitalityElixir = 2,
			AetherDraught = 1,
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

	local raceId = if typeof(data.RaceId) == "string" and RaceDefs.ById[data.RaceId]
		then data.RaceId
		else defaults.RaceId
	local classId = if typeof(data.ActiveClassId) == "string"
			and ClassDefs.ById[data.ActiveClassId]
		then data.ActiveClassId
		else defaults.ActiveClassId

	local unlocked = if typeof(data.UnlockedClasses) == "table"
		then table.clone(data.UnlockedClasses)
		else table.clone(defaults.UnlockedClasses)
	unlocked.Bladeweaver = true

	local masteryRank = tonumber(data.SkillMasteryRank)
		or tonumber(data.AstralMasteryRank)
		or defaults.SkillMasteryRank
	local masteryXP = tonumber(data.SkillMasteryXP)
		or tonumber(data.AstralMasteryXP)
		or defaults.SkillMasteryXP

	local profile: PlayerProfile = {
		SchemaVersion = SCHEMA_VERSION,
		RaceId = raceId,
		RaceChosen = data.RaceChosen == true,
		ActiveClassId = classId,
		UnlockedClasses = unlocked,
		Level = math.max(1, math.floor(tonumber(data.Level) or defaults.Level)),
		XP = math.max(0, math.floor(tonumber(data.XP) or defaults.XP)),
		Aurels = math.max(0, math.floor(tonumber(data.Aurels) or defaults.Aurels)),
		SmithingLevel = math.max(
			1,
			math.floor(tonumber(data.SmithingLevel) or defaults.SmithingLevel)
		),
		SmithingXP = math.max(0, math.floor(tonumber(data.SmithingXP) or defaults.SmithingXP)),
		AlchemyLevel = math.max(
			1,
			math.floor(tonumber(data.AlchemyLevel) or defaults.AlchemyLevel)
		),
		AlchemyXP = math.max(0, math.floor(tonumber(data.AlchemyXP) or defaults.AlchemyXP)),
		SkillMasteryRank = math.max(1, math.floor(masteryRank)),
		SkillMasteryXP = math.max(0, math.floor(masteryXP)),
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

	if game.PlaceId > 0 then
		local ok, store = pcall(function()
			return DataStoreService:GetDataStore("AscendantProfiles_v2")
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
