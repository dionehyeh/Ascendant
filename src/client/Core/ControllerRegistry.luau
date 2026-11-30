--!strict
--[[
	ControllerRegistry
	Client-side singleton wrapper around shared LifecycleRegistry.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CommonTypes = require(Shared.Types.CommonTypes)
local LifecycleRegistry = require(Shared.Utils.LifecycleRegistry)

export type LifecycleModule = CommonTypes.LifecycleModule

local registry = LifecycleRegistry.new("ControllerRegistry")

local ControllerRegistry = {}

function ControllerRegistry.Register(controller: LifecycleModule)
	registry:Register(controller)
end

function ControllerRegistry.Get(controllerName: string): LifecycleModule
	return registry:Get(controllerName)
end

function ControllerRegistry.Bootstrap()
	registry:Bootstrap()
end

return ControllerRegistry
