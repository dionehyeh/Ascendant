--!strict
--[[
	SystemReadyController
	Phase 0 diagnostic controller confirming client bootstrap and server ping connectivity.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local NetworkConstants = require(Shared.Constants.NetworkConstants)
local NetworkTypes = require(Shared.Types.NetworkTypes)

local NetworkClient = require(script.Parent.Parent.Core.NetworkClient)

type ServerHealthPayload = NetworkTypes.ServerHealthPayload

local SystemReadyController = {
	Name = "SystemReadyController",
	Dependencies = { "NetworkClient" },
}

function SystemReadyController:Start()
	local ok, result = pcall(function()
		return NetworkClient.InvokeServer(NetworkConstants.CHANNELS.SYSTEM_PING.name)
	end)

	if ok and type(result) == "table" then
		local health = result :: ServerHealthPayload
		print(
			`[SystemReadyController] Connected to server {health.gameVersion} (schema v{health.schemaVersion}, races={health.registeredRaceCount}, regions={health.registeredRegionCount})`
		)
	else
		warn(`[SystemReadyController] Server ping failed: {tostring(result)}`)
	end
end

return SystemReadyController
