--!strict
-- Level, XP, dan pembukaan petak (GDD 8.1 dan 8.16).

export type SlotRequirement = {
	playerLevel: number,
	coinCost: number,
	previousShopLevel: number, -- level minimal toko di petak sebelumnya
}

local Progression = {}

Progression.MAX_LEVEL = 30

-- xpToNext(L) = floor(XP_CURVE_BASE x L ^ XP_CURVE_EXPONENT)
Progression.XP_CURVE_BASE = 50
Progression.XP_CURVE_EXPONENT = 1.6

Progression.MANUAL_XP_MULTIPLIER = 2
Progression.NEW_CUSTOMER_XP_PER_TIER = 50

-- Indeks = nomor petak. Petak dibuka berurutan.
Progression.SLOTS = {
	{ playerLevel = 1, coinCost = 0, previousShopLevel = 0 },
	{ playerLevel = 5, coinCost = 1000, previousShopLevel = 2 },
	{ playerLevel = 7, coinCost = 5000, previousShopLevel = 3 },
	{ playerLevel = 12, coinCost = 20000, previousShopLevel = 4 },
	{ playerLevel = 16, coinCost = 60000, previousShopLevel = 5 },
	{ playerLevel = 20, coinCost = 150000, previousShopLevel = 6 },
} :: { SlotRequirement }

-- Ganti toko di petak (GDD 8.1).
Progression.REPLACE_COOLDOWN_SECONDS = 86400
Progression.REPLACE_COST_FRACTION = 0.1 -- dari biaya petak

return Progression
