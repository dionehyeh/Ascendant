--!strict
--[[
	Validation
	Pure runtime validation guards for untrusted network payloads and config tables.
]]

local Validation = {}

function Validation.IsFiniteNumber(value: unknown): boolean
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end

function Validation.IsNumberInRange(value: unknown, minVal: number, maxVal: number): boolean
	if not Validation.IsFiniteNumber(value) then
		return false
	end
	local n = value :: number
	return n >= minVal and n <= maxVal
end

function Validation.IsPositiveInteger(value: unknown): boolean
	if not Validation.IsFiniteNumber(value) then
		return false
	end
	local n = value :: number
	return n >= 1 and math.floor(n) == n
end

function Validation.IsNonEmptyString(value: unknown, maxLength: number?): boolean
	if type(value) ~= "string" then
		return false
	end
	local s = value :: string
	if #s == 0 then
		return false
	end
	if maxLength ~= nil and #s > maxLength then
		return false
	end
	return true
end

function Validation.IsTable(value: unknown): boolean
	return type(value) == "table"
end

return table.freeze(Validation)
