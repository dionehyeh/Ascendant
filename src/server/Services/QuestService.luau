--!strict
--[[
	QuestService
	Server-authoritative quest state, objective progress tracking, and reward payouts.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local QuestsConfig = require(Shared.Config.QuestsConfig)
local RPGTypes = require(Shared.Types.RPGTypes)
local Validation = require(Shared.Utils.Validation)

local NetworkRouter = require(script.Parent.Parent.Core.NetworkRouter)
local DataService = require(script.Parent.DataService)
local ProgressionService = require(script.Parent.ProgressionService)
local InventoryService = require(script.Parent.InventoryService)

type QuestDefinition = RPGTypes.QuestDefinition
type QuestObjectiveKind = RPGTypes.QuestObjectiveKind

local QuestService = {
	Name = "QuestService",
	Dependencies = { "NetworkRouter", "DataService", "ProgressionService", "InventoryService" },
}

local function isQuestReadyToTurnIn(def: QuestDefinition, progressMap: { [string]: number }): boolean
	for _, objective in ipairs(def.objectives) do
		if (progressMap[objective.id] or 0) < objective.requiredCount then
			return false
		end
	end
	return true
end

function QuestService.GetQuestStatus(
	player: Player,
	questId: string
): "Available" | "InProgress" | "ReadyToTurnIn" | "Completed"
	local profile = DataService.GetProfile(player)
	local def = QuestsConfig:Get(questId) :: QuestDefinition?
	if not profile or not def then
		return "Available"
	end

	if profile.quests.completed[questId] then
		return "Completed"
	end

	local activeRecord = profile.quests.active[questId]
	if not activeRecord then
		return "Available"
	end

	if isQuestReadyToTurnIn(def, activeRecord.progress) then
		return "ReadyToTurnIn"
	end

	return "InProgress"
end

function QuestService.AcceptQuest(player: Player, questId: string): boolean
	local profile = DataService.GetProfile(player)
	local def = QuestsConfig:Get(questId) :: QuestDefinition?
	if not profile or not def then
		return false
	end

	if profile.quests.completed[questId] or profile.quests.active[questId] then
		return false
	end

	local initialProgress: { [string]: number } = {}
	for _, objective in ipairs(def.objectives) do
		initialProgress[objective.id] = 0
	end

	profile.quests.active[questId] = {
		questId = questId,
		progress = initialProgress,
	}

	NetworkRouter.FireClient(NetworkConstants.CHANNELS.SYSTEM_NOTICE.name, player, {
		title = "QUEST ACCEPTED",
		message = def.title,
	})
	DataService.SyncProfile(player)
	return true
end

function QuestService.TurnInQuest(player: Player, questId: string): boolean
	local profile = DataService.GetProfile(player)
	local def = QuestsConfig:Get(questId) :: QuestDefinition?
	if not profile or not def then
		return false
	end

	local activeRecord = profile.quests.active[questId]
	if not activeRecord or not isQuestReadyToTurnIn(def, activeRecord.progress) then
		return false
	end

	profile.quests.active[questId] = nil
	profile.quests.completed[questId] = true

	ProgressionService.AddExperience(player, def.rewards.xp)
	ProgressionService.AddCrowns(player, def.rewards.crowns)
	if def.rewards.items then
		for _, rewardItem in ipairs(def.rewards.items) do
			InventoryService.AddItem(player, rewardItem.itemId, rewardItem.quantity)
		end
	end

	NetworkRouter.FireClient(NetworkConstants.CHANNELS.SYSTEM_NOTICE.name, player, {
		title = "QUEST COMPLETE",
		message = `{def.title} (+{def.rewards.xp} XP, +{def.rewards.crowns} Crowns)`,
	})
	DataService.SyncProfile(player)
	return true
end

function QuestService.RecordProgress(player: Player, kind: QuestObjectiveKind, targetTagOrId: string, amount: number)
	local profile = DataService.GetProfile(player)
	if not profile or amount <= 0 then
		return
	end

	local changed = false
	for questId, record in pairs(profile.quests.active) do
		local def = QuestsConfig:Get(questId) :: QuestDefinition?
		if def then
			for _, objective in ipairs(def.objectives) do
				if objective.kind == kind and objective.targetTagOrId == targetTagOrId then
					local prev = record.progress[objective.id] or 0
					if prev < objective.requiredCount then
						local nextVal = math.min(objective.requiredCount, prev + amount)
						record.progress[objective.id] = nextVal
						changed = true
						if nextVal >= objective.requiredCount then
							NetworkRouter.FireClient(NetworkConstants.CHANNELS.SYSTEM_NOTICE.name, player, {
								title = "OBJECTIVE COMPLETE",
								message = `{def.title}: Return to NPC`,
							})
						end
					end
				end
			end
		end
	end

	if changed then
		DataService.SyncProfile(player)
	end
end

function QuestService:Init()
	NetworkRouter.OnEvent(NetworkConstants.CHANNELS.QUEST_ACTION.name, function(player: Player, rawPayload: unknown)
		local payload = rawPayload :: { kind: string, questId: string }
		if payload.kind == "Accept" then
			QuestService.AcceptQuest(player, payload.questId)
		elseif payload.kind == "TurnIn" then
			QuestService.TurnInQuest(player, payload.questId)
		end
	end, function(rawPayload: unknown): boolean
		if not Validation.IsTable(rawPayload) then
			return false
		end
		local payload = rawPayload :: { kind: unknown, questId: unknown }
		local validKind = payload.kind == "Accept" or payload.kind == "TurnIn"
		return validKind and Validation.IsNonEmptyString(payload.questId, 48)
	end)
end

return QuestService
