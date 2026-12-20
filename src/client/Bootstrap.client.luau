--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Net.Remotes)

local GraphicsController = require(script.Parent.Controllers.GraphicsController)
local CameraController = require(script.Parent.Controllers.CameraController)
local MovementController = require(script.Parent.Controllers.MovementController)
local AbilityController = require(script.Parent.Controllers.AbilityController)
local PrototypeHUD = require(script.Parent.UI.PrototypeHUD)

local remotes = Remotes.WaitForClient()
GraphicsController.Init()
CameraController.Init()
MovementController.Init()
AbilityController.Init(remotes)
PrototypeHUD.Init()
