--!strict
-- Rating dan popularitas toko (GDD 8.6). Fungsi murni.

local Game = require(script.Parent.Parent.Config.Game)

local RATING = Game.RATING

local Rating = {}

-- Rata-rata kebahagiaan kunjungan terakhir, 0..100.
function Rating.getRating(recentHappiness: { number }): number
	if #recentHappiness == 0 then
		return RATING.EMPTY_RATING
	end

	local total = 0
	for _, happiness in recentHappiness do
		total += happiness
	end
	return total / #recentHappiness
end

-- Rating sebagai 1..5 bintang (dibulatkan ke bintang terdekat).
function Rating.getStars(rating: number): number
	local perStar = RATING.MAX_RATING / RATING.STAR_COUNT
	return math.clamp(math.round(rating / perStar), 1, RATING.STAR_COUNT)
end

function Rating.getPopularity(rating: number, beauty: number): number
	local popularity = RATING.POPULARITY_BASE
		+ rating / RATING.POPULARITY_RATING_DIVISOR
		+ math.min(beauty / RATING.POPULARITY_BEAUTY_DIVISOR, RATING.POPULARITY_BEAUTY_CAP)
	return math.clamp(popularity, RATING.POPULARITY_MIN, RATING.POPULARITY_MAX)
end

-- Daftar baru berisi kunjungan lama + yang baru, hanya sebanyak RECENT_VISITS terakhir.
function Rating.addVisits(history: { number }, visits: { number }): { number }
	local combined = table.clone(history)
	for _, happiness in visits do
		table.insert(combined, happiness)
	end

	local excess = #combined - RATING.RECENT_VISITS
	if excess <= 0 then
		return combined
	end
	return table.move(combined, excess + 1, #combined, 1, {})
end

return Rating
