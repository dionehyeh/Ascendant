--!strict
--[[
	ServiceRegistry
	Server-side singleton wrapper around shared LifecycleRegistry.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CommonTypes = require(Shared.Types.CommonTypes)
local LifecycleRegistry = require(Shared.Utils.LifecycleRegistry)

export type LifecycleModule = CommonTypes.LifecycleModule

local registry = LifecycleRegistry.new("ServiceRegistry")

local ServiceRegistry = {}

function ServiceRegistry.Register(service: LifecycleModule)
	registry:Register(service)
end

function ServiceRegistry.Get(serviceName: string): LifecycleModule
	return registry:Get(serviceName)
end

function ServiceRegistry.Bootstrap()
	registry:Bootstrap()
end

return ServiceRegistry
