--!strict
-- Format teks untuk UI.

local Format = {}

local SUFFIXES = {
	{ value = 1e9, suffix = "B" },
	{ value = 1e6, suffix = "M" },
	{ value = 1e3, suffix = "K" },
}

-- 950 -> "950", 1200 -> "1.2K", 3000000 -> "3M".
-- Dipotong, bukan dibulatkan, supaya jumlah koin tidak tampak lebih besar dari aslinya.
function Format.number(value: number): string
	local sign = if value < 0 then "-" else ""
	local absolute = math.floor(math.abs(value))

	for _, entry in SUFFIXES do
		if absolute >= entry.value then
			local tenths = math.floor(absolute * 10 / entry.value)
			local whole = tenths // 10
			local decimal = tenths % 10
			local text = if decimal == 0 then `{whole}` else `{whole}.{decimal}`
			return sign .. text .. entry.suffix
		end
	end

	return if absolute == 0 then "0" else sign .. tostring(absolute)
end

-- 150 -> "02:30", 7200 -> "2:00:00". Dibulatkan ke atas untuk hitung mundur.
function Format.time(seconds: number): string
	local total = math.ceil(math.max(seconds, 0))
	local hours = total // 3600
	local minutes = (total % 3600) // 60
	local remaining = total % 60

	if hours > 0 then
		return string.format("%d:%02d:%02d", hours, minutes, remaining)
	end
	return string.format("%02d:%02d", minutes, remaining)
end

return Format
