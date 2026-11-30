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
local InputController = require(Core.InputController)
local CameraController = require(Core.CameraController)
local HapticController = require(Core.HapticController)
local SystemReadyController = require(Controllers.SystemReadyController)
local MovementController = require(Controllers.MovementController)
local CombatController = require(Controllers.CombatController)
local VFXController = require(Controllers.VFXController)
local HUDController = require(Controllers.HUDController)
local RPGUIController = require(Controllers.RPGUIController)

ControllerRegistry.Register(NetworkClient)
ControllerRegistry.Register(InputController)
ControllerRegistry.Register(CameraController)
ControllerRegistry.Register(HapticController)
ControllerRegistry.Register(SystemReadyController)
ControllerRegistry.Register(MovementController)
ControllerRegistry.Register(CombatController)
ControllerRegistry.Register(VFXController)
ControllerRegistry.Register(HUDController)
ControllerRegistry.Register(RPGUIController)

ControllerRegistry.Bootstrap()
