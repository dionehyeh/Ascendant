--!strict
--[[
	CommonTypes
	Foundational shared types used across server, client, and configuration modules.
]]

export type EntityId = string
export type ConfigId = string
export type Timestamp = number

export type NumberRangeSpec = {
	min: number,
	max: number,
}

export type ValidationResult = {
	ok: boolean,
	reason: string?,
}

export type Result<T> = {
	ok: true,
	value: T,
} | {
	ok: false,
	error: string,
}

export type LifecycleModule = {
	Name: string,
	Dependencies: { string }?,
	Init: ((self: any) -> ())?,
	Start: ((self: any) -> ())?,
}

return {}
