--!strict
--[[
	InventoryService
	Server-authoritative item bags, stacking, equipment swapping, and consumable usage.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ItemsConfig = require(Shared.Config.ItemsConfig)
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local RPGTypes = require(Shared.Types.RPGTypes)
local Validation = require(Shared.Utils.Validation)

local NetworkRouter = require(script.Parent.Parent.Core.NetworkRouter)
local DataService = require(script.Parent.DataService)
local ResourceService = require(script.Parent.ResourceService)
local ProgressionService = require(script.Parent.ProgressionService)

type ItemDefinition = RPGTypes.ItemDefinition
type EquipSlotName = RPGTypes.EquipSlotName

local InventoryService = {
	Name = "InventoryService",
	Dependencies = { "NetworkRouter", "DataService", "ResourceService", "ProgressionService" },
}

local lastConsumeAt: { [Player]: number } = {}

local function removeOneItem(player: Player, itemId: string): boolean
	local profile = DataService.GetProfile(player)
	if not profile then
		return false
	end

	for index, stack in ipairs(profile.inventory) do
		if stack.itemId == itemId and stack.quantity > 0 then
			stack.quantity -= 1
			if stack.quantity <= 0 then
				table.remove(profile.inventory, index)
			end
			return true
		end
	end
	return false
end

function InventoryService.AddItem(player: Player, itemId: string, quantity: number): boolean
	local profile = DataService.GetProfile(player)
	local def = ItemsConfig:Get(itemId) :: ItemDefinition?
	if not profile or not def or quantity <= 0 then
		return false
	end

	local remaining = math.floor(quantity)
	if def.maxStack > 1 then
		for _, stack in ipairs(profile.inventory) do
			if stack.itemId == itemId and stack.quantity < def.maxStack then
				local space = def.maxStack - stack.quantity
				local toAdd = math.min(space, remaining)
				stack.quantity += toAdd
				remaining -= toAdd
				if remaining <= 0 then
					break
				end
			end
		end
	end

	while remaining > 0 do
		local stackAmount = math.min(def.maxStack, remaining)
		table.insert(profile.inventory, {
			itemId = itemId,
			quantity = stackAmount,
		})
		remaining -= stackAmount
	end

	DataService.SyncProfile(player)
	return true
end

function InventoryService.EquipItem(player: Player, itemId: string): boolean
	local profile = DataService.GetProfile(player)
	local def = ItemsConfig:Get(itemId) :: ItemDefinition?
	if not profile or not def or not def.equipSlot then
		return false
	end

	if not removeOneItem(player, itemId) then
		return false
	end

	local slot = def.equipSlot :: EquipSlotName
	local previousId = (profile.equipped :: { [string]: string? })[slot]
	if previousId then
		InventoryService.AddItem(player, previousId, 1)
	end

	(profile.equipped :: { [string]: string? })[slot] = itemId
	ProgressionService.RecalculateStats(player, false)
	DataService.SyncProfile(player)
	return true
end

function InventoryService.UnequipSlot(player: Player, slotName: string): boolean
	local profile = DataService.GetProfile(player)
	if not profile then
		return false
	end
	if slotName ~= "weapon" and slotName ~= "armor" then
		return false
	end

	local equippedMap = profile.equipped :: { [string]: string? }
	local currentId = equippedMap[slotName]
	if not currentId then
		return false
	end

	equippedMap[slotName] = nil
	InventoryService.AddItem(player, currentId, 1)
	ProgressionService.RecalculateStats(player, false)
	DataService.SyncProfile(player)
	return true
end

function InventoryService.UseItem(player: Player, itemId: string): boolean
	local def = ItemsConfig:Get(itemId) :: ItemDefinition?
	if not def or def.category ~= "Consumable" then
		return false
	end

	local now = os.clock()
	if (now - (lastConsumeAt[player] or 0)) < 1.5 then
		return false
	end

	if def.healAmount and def.healAmount > 0 then
		if not ResourceService.Heal(player, def.healAmount) then
			return false
		end
	end

	if not removeOneItem(player, itemId) then
		return false
	end

	lastConsumeAt[player] = now
	DataService.SyncProfile(player)
	return true
end

function InventoryService:Init()
	NetworkRouter.OnEvent(NetworkConstants.CHANNELS.INVENTORY_ACTION.name, function(player: Player, rawPayload: unknown)
		local payload = rawPayload :: { kind: string, target: string }
		if payload.kind == "Equip" then
			InventoryService.EquipItem(player, payload.target)
		elseif payload.kind == "Unequip" then
			InventoryService.UnequipSlot(player, payload.target)
		elseif payload.kind == "Use" then
			InventoryService.UseItem(player, payload.target)
		end
	end, function(rawPayload: unknown): boolean
		if not Validation.IsTable(rawPayload) then
			return false
		end
		local payload = rawPayload :: { kind: unknown, target: unknown }
		local validKind = payload.kind == "Equip" or payload.kind == "Unequip" or payload.kind == "Use"
		return validKind and Validation.IsNonEmptyString(payload.target, 48)
	end)
end

return InventoryService
