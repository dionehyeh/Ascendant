--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Net.Remotes)

local GraphicsController = require(script.Parent.Controllers.GraphicsController)
local AtmosphereController = require(script.Parent.Controllers.AtmosphereController)
local CameraController = require(script.Parent.Controllers.CameraController)
local MovementController = require(script.Parent.Controllers.MovementController)
local ProceduralAnimController = require(script.Parent.Controllers.ProceduralAnimController)
local CombatController = require(script.Parent.Controllers.CombatController)
local AbilityController = require(script.Parent.Controllers.AbilityController)
local ProfileClientState = require(script.Parent.Controllers.ProfileClientState)
local WorldAnimator = require(script.Parent.Controllers.WorldAnimator)
local PrototypeHUD = require(script.Parent.UI.PrototypeHUD)

local remotes = Remotes.WaitForClient()
ProfileClientState.Init(remotes)
GraphicsController.Init()
AtmosphereController.Init()
ProceduralAnimController.Init()
CameraController.Init()
MovementController.Init(remotes)
CombatController.Init(remotes)
AbilityController.Init(remotes)
WorldAnimator.Init()
PrototypeHUD.Init(remotes)
