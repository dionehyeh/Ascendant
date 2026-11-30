--!strict
--[[
	NetworkTypes
	Contracts for centralized RemoteEvent / RemoteFunction / UnreliableRemoteEvent routing.
]]

export type RemoteKind = "Event" | "Function" | "UnreliableEvent"

export type RateLimitConfig = {
	capacity: number,
	refillPerSecond: number,
}

export type ChannelDefinition = {
	name: string,
	kind: RemoteKind,
	rateLimit: RateLimitConfig,
	description: string?,
}

export type ServerHealthPayload = {
	gameVersion: string,
	schemaVersion: number,
	serverTime: number,
	registeredRaceCount: number,
	registeredRegionCount: number,
}

return {}
