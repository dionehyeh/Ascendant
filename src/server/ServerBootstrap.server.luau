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

ServiceRegistry.Register(NetworkRouter)
ServiceRegistry.Register(SystemHealthService)

ServiceRegistry.Bootstrap()
