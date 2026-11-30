--!strict
--[[
	ConfigRegistry
	Read-only wrapper for data-driven configuration dictionaries keyed by `id`.
]]

export type Registry<T> = {
	Get: (self: Registry<T>, id: string) -> T?,
	Require: (self: Registry<T>, id: string) -> T,
	GetAll: (self: Registry<T>) -> { [string]: T },
	Count: (self: Registry<T>) -> number,
}

local ConfigRegistry = {}
ConfigRegistry.__index = ConfigRegistry

function ConfigRegistry.new<T>(entries: { [string]: T }, registryName: string): Registry<T>
	local frozenCopy: { [string]: T } = {}
	local count = 0

	for id, entry in pairs(entries) do
		assert(type(id) == "string" and #id > 0, `[{registryName}] Invalid config id`)
		assert(type(entry) == "table", `[{registryName}] Entry '{id}' must be a table`)
		local entryId = (entry :: any).id
		assert(entryId == id, `[{registryName}] Entry key '{id}' must match entry.id '{tostring(entryId)}'`)
		frozenCopy[id] = table.freeze(table.clone(entry :: any)) :: T
		count += 1
	end

	local self = setmetatable({
		_name = registryName,
		_entries = table.freeze(frozenCopy),
		_count = count,
	}, ConfigRegistry)

	return (self :: any) :: Registry<T>
end

function ConfigRegistry:Get(id: string): any
	return self._entries[id]
end

function ConfigRegistry:Require(id: string): any
	local entry = self._entries[id]
	assert(entry ~= nil, `[{self._name}] Missing required config entry '{id}'`)
	return entry
end

function ConfigRegistry:GetAll(): { [string]: any }
	return self._entries
end

function ConfigRegistry:Count(): number
	return self._count
end

return ConfigRegistry
