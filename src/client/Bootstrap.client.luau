--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Net.Remotes)

local GraphicsController = require(script.Parent.Controllers.GraphicsController)
local CameraController = require(script.Parent.Controllers.CameraController)
local MovementController = require(script.Parent.Controllers.MovementController)
local CombatController = require(script.Parent.Controllers.CombatController)
local AbilityController = require(script.Parent.Controllers.AbilityController)
local ProfileClientState = require(script.Parent.Controllers.ProfileClientState)
local PrototypeHUD = require(script.Parent.UI.PrototypeHUD)

local remotes = Remotes.WaitForClient()
ProfileClientState.Init(remotes)
GraphicsController.Init()
CameraController.Init()
MovementController.Init(remotes)
CombatController.Init(remotes)
AbilityController.Init(remotes)
PrototypeHUD.Init(remotes)
