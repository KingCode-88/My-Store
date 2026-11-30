--!strict
-- Jenis toko, kapasitas per level, dan sinergi (GDD 8.2 dan 8.6).

export type ShopDefinition = {
	displayName: string,
	order: number, -- dipakai untuk biaya bangun
	unlockLevel: number, -- level pemain
	materialFamily: string,
	partnerFamilies: { string }, -- Mitra A, Mitra B
	upgradeCoinMultiplier: number?, -- nil = belum ditentukan di GDD
}

export type ShopLevel = {
	stockCapacity: number, -- per produk
	trucks: number,
	decorSlots: number,
}

local Shops = {}

Shops.LIST = {
	bakery = {
		displayName = "Toko Roti",
		order = 1,
		unlockLevel = 1,
		materialFamily = "wheat",
		partnerFamilies = { "sugar", "coffee" },
		upgradeCoinMultiplier = 1,
	},
	cafe = {
		displayName = "Kafe",
		order = 2,
		unlockLevel = 5,
		materialFamily = "coffee",
		partnerFamilies = { "wheat", "petal" },
		upgradeCoinMultiplier = 1.5,
	},
	flower = {
		displayName = "Toko Bunga",
		order = 3,
		unlockLevel = 5,
		materialFamily = "petal",
		partnerFamilies = { "fabric", "sugar" },
	},
	pet = {
		displayName = "Pet Shop",
		order = 4,
		unlockLevel = 7,
		materialFamily = "bone",
		partnerFamilies = { "petal", "bolt" },
	},
	cake = {
		displayName = "Toko Kue",
		order = 5,
		unlockLevel = 9,
		materialFamily = "sugar",
		partnerFamilies = { "wheat", "gem" },
	},
	toy = {
		displayName = "Toko Mainan",
		order = 6,
		unlockLevel = 11,
		materialFamily = "bolt",
		partnerFamilies = { "fabric", "chip" },
	},
	boutique = {
		displayName = "Butik",
		order = 7,
		unlockLevel = 14,
		materialFamily = "fabric",
		partnerFamilies = { "gem", "petal" },
	},
	electronics = {
		displayName = "Toko Elektronik",
		order = 8,
		unlockLevel = 17,
		materialFamily = "chip",
		partnerFamilies = { "bolt", "coffee" },
	},
	jewelry = {
		displayName = "Toko Perhiasan",
		order = 9,
		unlockLevel = 20,
		materialFamily = "gem",
		partnerFamilies = { "chip", "bone" },
		upgradeCoinMultiplier = 6,
	},
} :: { [string]: ShopDefinition }

-- Biaya bangun = BUILD_COST_BASE x (order ^ 2)
Shops.BUILD_COST_BASE = 500

Shops.MAX_LEVEL = 10

-- Indeks = level toko.
Shops.LEVELS = {
	{ stockCapacity = 40, trucks = 1, decorSlots = 4 },
	{ stockCapacity = 60, trucks = 1, decorSlots = 6 },
	{ stockCapacity = 80, trucks = 2, decorSlots = 8 },
	{ stockCapacity = 100, trucks = 2, decorSlots = 10 },
	{ stockCapacity = 130, trucks = 2, decorSlots = 12 },
	{ stockCapacity = 160, trucks = 3, decorSlots = 14 },
	{ stockCapacity = 200, trucks = 3, decorSlots = 16 },
	{ stockCapacity = 250, trucks = 3, decorSlots = 18 },
	{ stockCapacity = 300, trucks = 4, decorSlots = 20 },
	{ stockCapacity = 400, trucks = 4, decorSlots = 24 },
} :: { ShopLevel }

-- Pasangan toko yang mendapat bonus jika bersebelahan.
Shops.SYNERGY_PAIRS = {
	{ "bakery", "cafe" },
	{ "flower", "boutique" },
	{ "pet", "toy" },
	{ "cake", "cafe" },
	{ "electronics", "toy" },
	{ "jewelry", "boutique" },
}
Shops.SYNERGY_POPULARITY_BONUS = 0.1
Shops.SYNERGY_DROP_BONUS = 0.05

return Shops
