--!strict
--[[
	LifecycleRegistry
	Shared deterministic two-phase (Init -> Start) lifecycle runner with
	topological dependency resolution and cycle detection.
]]

local CommonTypes = require(script.Parent.Parent.Types.CommonTypes)

export type LifecycleModule = CommonTypes.LifecycleModule

export type RegistryInstance = {
	Register: (self: RegistryInstance, mod: LifecycleModule) -> (),
	Get: (self: RegistryInstance, moduleName: string) -> LifecycleModule,
	Bootstrap: (self: RegistryInstance) -> (),
}

local LifecycleRegistry = {}
LifecycleRegistry.__index = LifecycleRegistry

local function sortTopologically(registryName: string, modulesMap: { [string]: LifecycleModule }): { LifecycleModule }
	local state: { [string]: "unvisited" | "visiting" | "visited" } = {}
	local result: { LifecycleModule } = {}

	local function visit(name: string)
		local currentState = state[name]
		if currentState == "visited" then
			return
		end
		if currentState == "visiting" then
			error(`[{registryName}] Circular dependency detected involving '{name}'`)
		end

		local mod = modulesMap[name]
		if not mod then
			error(`[{registryName}] Missing required dependency '{name}'`)
		end

		state[name] = "visiting"

		if mod.Dependencies then
			for _, depName in ipairs(mod.Dependencies) do
				if not modulesMap[depName] then
					error(`[{registryName}] Module '{name}' depends on unregistered module '{depName}'`)
				end
				visit(depName)
			end
		end

		state[name] = "visited"
		table.insert(result, mod)
	end

	local names: { string } = {}
	for name in pairs(modulesMap) do
		table.insert(names, name)
	end
	table.sort(names)

	for _, name in ipairs(names) do
		visit(name)
	end

	return result
end

function LifecycleRegistry.new(registryName: string): RegistryInstance
	local self = setmetatable({
		_name = registryName,
		_modules = {} :: { [string]: LifecycleModule },
		_started = false,
	}, LifecycleRegistry)

	return (self :: any) :: RegistryInstance
end

function LifecycleRegistry:Register(mod: LifecycleModule)
	assert(not self._started, `[{self._name}] Cannot register modules after Bootstrap()`)
	assert(type(mod.Name) == "string" and #mod.Name > 0, `[{self._name}] Module must define a valid Name`)
	assert(self._modules[mod.Name] == nil, `[{self._name}] Duplicate module '{mod.Name}'`)

	self._modules[mod.Name] = mod
end

function LifecycleRegistry:Get(moduleName: string): LifecycleModule
	local mod = self._modules[moduleName]
	assert(mod ~= nil, `[{self._name}] Unknown module '{moduleName}'`)
	return mod
end

function LifecycleRegistry:Bootstrap()
	assert(not self._started, `[{self._name}] Bootstrap() already called`)
	self._started = true

	local ordered = sortTopologically(self._name, self._modules)

	for _, mod in ipairs(ordered) do
		if mod.Init then
			mod:Init()
		end
	end

	for _, mod in ipairs(ordered) do
		if mod.Start then
			task.spawn(function()
				mod:Start()
			end)
		end
	end
end

return LifecycleRegistry
