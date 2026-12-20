--!strict

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Net.Remotes)

local ProfileStoreService = require(script.Parent.Persistence.ProfileStoreService)
local PartyService = require(script.Parent.Services.PartyService)
local ProgressionService = require(script.Parent.Services.ProgressionService)
local WorldBuilderService = require(script.Parent.Services.WorldBuilderService)
local CombatService = require(script.Parent.Services.CombatService)
local EnemyService = require(script.Parent.Services.EnemyService)

local remotes = Remotes.InitServer()
ProfileStoreService.Init(remotes)
PartyService.Init(remotes)
ProgressionService.Init(remotes)

local outpost, enemies = WorldBuilderService.Build()
ProgressionService.BindWorldInteractables(outpost)
CombatService.Init(remotes)

for _, entry in enemies do
	EnemyService.StartEnemy(entry.Model, entry.Spec, remotes)
end
