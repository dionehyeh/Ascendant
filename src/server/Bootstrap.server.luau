--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Net.Remotes)

local WorldBuilderService = require(script.Parent.Services.WorldBuilderService)
local CombatService = require(script.Parent.Services.CombatService)

local remotes = Remotes.InitServer()
WorldBuilderService.Build()
CombatService.Init(remotes)
