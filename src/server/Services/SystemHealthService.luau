--!strict
--[[
	SystemHealthService
	Phase 0 diagnostic service verifying that shared constants, data registries,
	and the NetworkRouter function end-to-end without gameplay dependencies.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConstants = require(Shared.Constants.GameConstants)
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local RacesConfig = require(Shared.Config.RacesConfig)
local RegionsConfig = require(Shared.Config.RegionsConfig)
local NetworkTypes = require(Shared.Types.NetworkTypes)

local NetworkRouter = require(script.Parent.Parent.Core.NetworkRouter)

export type ServerHealthPayload = NetworkTypes.ServerHealthPayload

local SystemHealthService = {
	Name = "SystemHealthService",
	Dependencies = { "NetworkRouter" },
}

function SystemHealthService:Init()
	-- Verify baseline starter entries exist in data-driven config registries.
	RacesConfig:Require(GameConstants.DEFAULT_RACE_ID)
	RegionsConfig:Require(GameConstants.DEFAULT_REGION_ID)

	NetworkRouter.OnInvoke(NetworkConstants.CHANNELS.SYSTEM_PING.name, function(_player: Player): ServerHealthPayload
		return {
			gameVersion = GameConstants.GAME_VERSION,
			schemaVersion = GameConstants.PROFILE_SCHEMA_VERSION,
			serverTime = os.time(),
			registeredRaceCount = RacesConfig:Count(),
			registeredRegionCount = RegionsConfig:Count(),
		}
	end)
end

function SystemHealthService:Start()
	print(
		`[SystemHealthService] {GameConstants.GAME_TITLE} ({GameConstants.GAME_VERSION}) server ready. Races={RacesConfig:Count()}, Regions={RegionsConfig:Count()}`
	)
end

return SystemHealthService
