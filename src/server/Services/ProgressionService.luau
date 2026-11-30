--!strict
--[[
	ProgressionService
	Server-authoritative XP, leveling, attribute allocation, Crowns currency,
	and derived stat calculation (MaxHealth, MaxStamina, MaxMana, Melee/Magic bonuses).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ItemsConfig = require(Shared.Config.ItemsConfig)
local MovementConstants = require(Shared.Constants.MovementConstants)
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local ProgressionConfig = require(Shared.Config.ProgressionConfig)
local RPGTypes = require(Shared.Types.RPGTypes)
local Validation = require(Shared.Utils.Validation)

local NetworkRouter = require(script.Parent.Parent.Core.NetworkRouter)
local DataService = require(script.Parent.DataService)
local ResourceService = require(script.Parent.ResourceService)

type ItemDefinition = RPGTypes.ItemDefinition

local VALID_ATTRIBUTES: { [string]: boolean } = {
	vitality = true,
	endurance = true,
	strength = true,
	agility = true,
	intelligence = true,
	spirit = true,
}

local ProgressionService = {
	Name = "ProgressionService",
	Dependencies = { "NetworkRouter", "DataService", "ResourceService" },
}

local function getEquippedBonusTotals(
	weaponId: string?,
	armorId: string?
): {
	meleeDamage: number,
	magicDamage: number,
	maxHealth: number,
	maxMana: number,
}
	local totals = {
		meleeDamage = 0,
		magicDamage = 0,
		maxHealth = 0,
		maxMana = 0,
	}

	for _, itemId in ipairs({ weaponId, armorId }) do
		if itemId then
			local item = ItemsConfig:Get(itemId) :: ItemDefinition?
			if item and item.bonuses then
				totals.meleeDamage += item.bonuses.meleeDamage or 0
				totals.magicDamage += item.bonuses.magicDamage or 0
				totals.maxHealth += item.bonuses.maxHealth or 0
				totals.maxMana += item.bonuses.maxMana or 0
			end
		end
	end

	return totals
end

function ProgressionService.RecalculateStats(player: Player, healToFull: boolean?)
	local profile = DataService.GetProfile(player)
	if not profile then
		return
	end

	local derived = ProgressionConfig.ComputeDerivedBonuses(profile.progression.attributes)
	local gear = getEquippedBonusTotals(profile.equipped.weapon, profile.equipped.armor)

	local base = MovementConstants.BASE_RESOURCES
	local maxHealth = base.MAX_HEALTH + derived.maxHealthBonus + gear.maxHealth
	local maxStamina = base.MAX_STAMINA + derived.maxStaminaBonus
	local maxMana = base.MAX_MANA + derived.maxManaBonus + gear.maxMana

	ResourceService.SetMaxPools(player, maxHealth, maxStamina, maxMana, healToFull)
end

function ProgressionService.GetDamageBonuses(player: Player): (number, number)
	local profile = DataService.GetProfile(player)
	if not profile then
		return 0, 0
	end

	local derived = ProgressionConfig.ComputeDerivedBonuses(profile.progression.attributes)
	local gear = getEquippedBonusTotals(profile.equipped.weapon, profile.equipped.armor)
	return derived.meleeDamageBonus + gear.meleeDamage, derived.magicDamageBonus + gear.magicDamage
end

function ProgressionService.AddExperience(player: Player, amount: number)
	local profile = DataService.GetProfile(player)
	if not profile or amount <= 0 then
		return
	end

	local prog = profile.progression
	prog.experience += math.floor(amount)

	local leveledUp = false
	while prog.level < ProgressionConfig.MAX_LEVEL do
		local required = ProgressionConfig.GetXPRequiredForLevel(prog.level)
		if prog.experience < required then
			break
		end
		prog.experience -= required
		prog.level += 1
		prog.unspentAttributePoints += ProgressionConfig.ATTRIBUTE_POINTS_PER_LEVEL
		leveledUp = true
	end

	if leveledUp then
		ProgressionService.RecalculateStats(player, true)
		NetworkRouter.FireClient(NetworkConstants.CHANNELS.SYSTEM_NOTICE.name, player, {
			title = "LEVEL UP!",
			message = `Reached Level {prog.level}! (+{ProgressionConfig.ATTRIBUTE_POINTS_PER_LEVEL} Attribute Points)`,
		})
	end

	DataService.SyncProfile(player)
end

function ProgressionService.AddCrowns(player: Player, amount: number)
	local profile = DataService.GetProfile(player)
	if not profile or amount <= 0 then
		return
	end
	profile.currencies.crowns += math.floor(amount)
	DataService.SyncProfile(player)
end

function ProgressionService.IncrementMastery(player: Player, masteryKey: string, amount: number)
	local profile = DataService.GetProfile(player)
	if not profile or #masteryKey == 0 or amount <= 0 then
		return
	end
	local masteries = profile.progression.combatMasteries
	masteries[masteryKey] = (masteries[masteryKey] or 0) + math.floor(amount)
	DataService.SyncProfile(player)
end

function ProgressionService.GetMasteryBonusMultiplier(player: Player, masteryKey: string): number
	local profile = DataService.GetProfile(player)
	if not profile then
		return 1
	end
	local rank = profile.progression.combatMasteries[masteryKey] or 0
	return 1 + math.min(0.60, rank * 0.015)
end

function ProgressionService:Init()
	DataService.ProfileLoaded:Connect(function(player: Player)
		ProgressionService.RecalculateStats(player, true)
	end)

	NetworkRouter.OnEvent(
		NetworkConstants.CHANNELS.ATTRIBUTE_ALLOCATE.name,
		function(player: Player, rawPayload: unknown)
			local profile = DataService.GetProfile(player)
			if not profile then
				return
			end
			if profile.progression.unspentAttributePoints <= 0 then
				return
			end

			local payload = rawPayload :: { attribute: string }
			local attrName = payload.attribute
			local attrs = profile.progression.attributes :: { [string]: number }
			if attrs[attrName] == nil then
				return
			end

			attrs[attrName] += 1
			profile.progression.unspentAttributePoints -= 1
			ProgressionService.RecalculateStats(player, false)
			DataService.SyncProfile(player)
		end,
		function(rawPayload: unknown): boolean
			if not Validation.IsTable(rawPayload) then
				return false
			end
			local payload = rawPayload :: { attribute: unknown }
			return Validation.IsNonEmptyString(payload.attribute, 24)
				and VALID_ATTRIBUTES[payload.attribute :: string] == true
		end
	)
end

return ProgressionService
