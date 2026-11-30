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
local EnvironmentService = require(Services.EnvironmentService)
local DataService = require(Services.DataService)
local ResourceService = require(Services.ResourceService)
local ProgressionService = require(Services.ProgressionService)
local InventoryService = require(Services.InventoryService)
local QuestService = require(Services.QuestService)
local MovementService = require(Services.MovementService)
local WorldBuilderService = require(Services.WorldBuilderService)
local TargetDummyService = require(Services.TargetDummyService)
local NPCService = require(Services.NPCService)
local CombatService = require(Services.CombatService)
local AIService = require(Services.AIService)

ServiceRegistry.Register(NetworkRouter)
ServiceRegistry.Register(SystemHealthService)
ServiceRegistry.Register(EnvironmentService)
ServiceRegistry.Register(DataService)
ServiceRegistry.Register(ResourceService)
ServiceRegistry.Register(ProgressionService)
ServiceRegistry.Register(InventoryService)
ServiceRegistry.Register(QuestService)
ServiceRegistry.Register(MovementService)
ServiceRegistry.Register(WorldBuilderService)
ServiceRegistry.Register(TargetDummyService)
ServiceRegistry.Register(NPCService)
ServiceRegistry.Register(CombatService)
ServiceRegistry.Register(AIService)

ServiceRegistry.Bootstrap()
