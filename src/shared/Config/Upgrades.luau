--!strict
-- Biaya upgrade toko, dihitung untuk level tujuan (GDD 8.11).
-- Koin adalah dasar Toko Roti; toko lain memakai Shops.LIST[..].upgradeCoinMultiplier.

export type MaterialCost = { C: number?, R: number?, E: number?, L: number? }

export type UpgradeDefinition = {
	coins: number,
	own: MaterialCost, -- keluarga material toko itu
	partnerA: MaterialCost,
	partnerB: MaterialCost,
	durationSeconds: number, -- 0 = instan
}

local Upgrades = {}

-- Indeks = level tujuan (2..10).
Upgrades.BY_TARGET_LEVEL = {
	[2] = { coins = 300, own = {}, partnerA = {}, partnerB = {}, durationSeconds = 0 },
	[3] = { coins = 800, own = {}, partnerA = {}, partnerB = {}, durationSeconds = 0 },
	[4] = { coins = 2000, own = { C = 10 }, partnerA = {}, partnerB = {}, durationSeconds = 300 },
	[5] = { coins = 4000, own = { C = 20, R = 5 }, partnerA = {}, partnerB = {}, durationSeconds = 300 },
	[6] = { coins = 8000, own = { R = 15 }, partnerA = { C = 10 }, partnerB = {}, durationSeconds = 300 },
	[7] = { coins = 15000, own = { R = 10 }, partnerA = { R = 10 }, partnerB = { C = 10 }, durationSeconds = 1800 },
	[8] = { coins = 25000, own = { E = 5 }, partnerA = { R = 10 }, partnerB = { R = 10 }, durationSeconds = 1800 },
	[9] = { coins = 40000, own = { E = 8 }, partnerA = { E = 3 }, partnerB = { E = 3 }, durationSeconds = 7200 },
	[10] = { coins = 60000, own = { L = 1, E = 5 }, partnerA = { E = 2 }, partnerB = { E = 2 }, durationSeconds = 7200 },
} :: { [number]: UpgradeDefinition }

return Upgrades
