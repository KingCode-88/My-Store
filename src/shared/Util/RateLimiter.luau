--!strict
-- Membatasi jumlah aksi per kunci (misalnya per pemain) dalam jendela waktu bergulir.

export type Clock = () -> number

export type RateLimiter = {
	check: (self: RateLimiter, key: any) -> boolean,
	reset: (self: RateLimiter, key: any) -> (),
}

local RateLimiter = {}

local function serverClock(): number
	return workspace:GetServerTimeNow()
end

-- maxCalls aksi diizinkan setiap windowSeconds. Parameter clock hanya untuk pengujian.
function RateLimiter.new(maxCalls: number, windowSeconds: number, clock: Clock?): RateLimiter
	assert(maxCalls >= 1, "maxCalls harus minimal 1")
	assert(windowSeconds > 0, "windowSeconds harus lebih dari 0")

	local now: Clock = clock or serverClock
	local history: { [any]: { number } } = {}

	-- true = diizinkan (dan dihitung), false = ditolak.
	local function check(_self: RateLimiter, key: any): boolean
		local time = now()
		local calls = history[key]
		if calls == nil then
			calls = {}
			history[key] = calls
		end

		while #calls > 0 and time - calls[1] >= windowSeconds do
			table.remove(calls, 1)
		end

		if #calls >= maxCalls then
			return false
		end

		table.insert(calls, time)
		return true
	end

	-- Panggil saat pemain keluar supaya memorinya dibersihkan.
	local function reset(_self: RateLimiter, key: any)
		history[key] = nil
	end

	return {
		check = check,
		reset = reset,
	}
end

return RateLimiter
