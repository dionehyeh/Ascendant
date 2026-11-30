--!strict
--[[
	ServerBootstrap
	Single authoritative server entry point. Registers core systems and services
	and initiates the deterministic Init -> Start lifecycle.
]]

local ServerRoot = script.Parent
local Core = ServerRoot:WaitForChild("Core")
local Services = ServerRoot:WaitForChild("Services")

local ServiceRegistry = require(Core.ServiceRegistry)
local NetworkRouter = require(Core.NetworkRouter)
local SystemHealthService = require(Services.SystemHealthService)
local ResourceService = require(Services.ResourceService)
local MovementService = require(Services.MovementService)
local TargetDummyService = require(Services.TargetDummyService)
local CombatService = require(Services.CombatService)

ServiceRegistry.Register(NetworkRouter)
ServiceRegistry.Register(SystemHealthService)
ServiceRegistry.Register(ResourceService)
ServiceRegistry.Register(MovementService)
ServiceRegistry.Register(TargetDummyService)
ServiceRegistry.Register(CombatService)

ServiceRegistry.Bootstrap()
