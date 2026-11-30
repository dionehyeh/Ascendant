--!strict
--[[
	RateLimiter
	Token-bucket rate limiter keyed by player UserId or arbitrary string/number key.
]]

type Bucket = {
	tokens: number,
	lastRefillAt: number,
}

export type RateLimiter = {
	Consume: (self: RateLimiter, key: string | number, cost: number?) -> boolean,
	Reset: (self: RateLimiter, key: string | number) -> (),
	Clear: (self: RateLimiter) -> (),
}

local RateLimiter = {}
RateLimiter.__index = RateLimiter

function RateLimiter.new(capacity: number, refillPerSecond: number): RateLimiter
	assert(capacity > 0, "RateLimiter capacity must be > 0")
	assert(refillPerSecond >= 0, "RateLimiter refillPerSecond must be >= 0")

	local self = setmetatable({
		_capacity = capacity,
		_refillPerSecond = refillPerSecond,
		_buckets = {} :: { [string | number]: Bucket },
	}, RateLimiter)

	return (self :: any) :: RateLimiter
end

function RateLimiter:Consume(key: string | number, cost: number?): boolean
	local amount = if cost ~= nil then cost else 1
	if amount <= 0 then
		return true
	end

	local now = os.clock()
	local bucket = self._buckets[key]

	if not bucket then
		bucket = {
			tokens = self._capacity,
			lastRefillAt = now,
		}
		self._buckets[key] = bucket
	else
		local elapsed = math.max(0, now - bucket.lastRefillAt)
		bucket.tokens = math.min(self._capacity, bucket.tokens + elapsed * self._refillPerSecond)
		bucket.lastRefillAt = now
	end

	if bucket.tokens >= amount then
		bucket.tokens -= amount
		return true
	end

	return false
end

function RateLimiter:Reset(key: string | number)
	self._buckets[key] = nil
end

function RateLimiter:Clear()
	table.clear(self._buckets)
end

return RateLimiter
