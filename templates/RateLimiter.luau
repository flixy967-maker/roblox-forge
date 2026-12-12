--!strict
-- Per-player token bucket. ReplicatedStorage/Shared/RateLimiter (server use).
-- local limiter = RateLimiter.new(5, 10)  -- 5 calls/second sustained, bursts of up to 10
-- if not limiter.allow(player) then return end

local Players = game:GetService("Players")

export type Limiter = {
	allow: (player: Player) -> boolean,
	forget: (player: Player) -> (),
}

local RateLimiter = {}
local all: { Limiter } = {} -- limiters are created once at module load, so this list stays small

function RateLimiter.new(ratePerSecond: number, burst: number?): Limiter
	local capacity = burst or math.max(1, ratePerSecond)
	local buckets: { [Player]: { tokens: number, last: number } } = {}

	local limiter: Limiter = {
		allow = function(player: Player): boolean
			local now = os.clock()
			local bucket = buckets[player]
			if not bucket then
				bucket = { tokens = capacity, last = now }
				buckets[player] = bucket
			end
			bucket.tokens = math.min(capacity, bucket.tokens + (now - bucket.last) * ratePerSecond)
			bucket.last = now
			if bucket.tokens >= 1 then
				bucket.tokens -= 1
				return true
			end
			return false
		end,
		forget = function(player: Player)
			buckets[player] = nil
		end,
	}
	table.insert(all, limiter)
	return limiter
end

-- Free memory for players who leave
if game:GetService("RunService"):IsServer() then
	Players.PlayerRemoving:Connect(function(player)
		for _, limiter in all do
			limiter.forget(player)
		end
	end)
end

return RateLimiter
