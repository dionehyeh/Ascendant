--!strict
--[[
	ClientBootstrap
	Single client entry point inside StarterPlayerScripts. Registers core controllers
	and initiates the deterministic Init -> Start lifecycle.
]]

local ClientRoot = script.Parent
local Core = ClientRoot:WaitForChild("Core")
local Controllers = ClientRoot:WaitForChild("Controllers")

local ControllerRegistry = require(Core.ControllerRegistry)
local NetworkClient = require(Core.NetworkClient)
local SystemReadyController = require(Controllers.SystemReadyController)

ControllerRegistry.Register(NetworkClient)
ControllerRegistry.Register(SystemReadyController)

ControllerRegistry.Bootstrap()
