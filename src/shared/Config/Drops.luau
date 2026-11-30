--!strict
-- Peluang drop material (GDD 8.9). Hanya untuk layanan manual dan VIP.

local Drops = {}

Drops.BASE_CHANCE = 0.25
Drops.RUSH_CHANCE_MULTIPLIER = 1.5

-- Bobot kelangkaan.
Drops.NORMAL_WEIGHTS = { C = 75, R = 20, E = 4.5, L = 0.5 }
Drops.VIP_WEIGHTS = { C = 0, R = 60, E = 32, L = 8 } -- drop VIP dijamin

-- Level toko minimal agar kelangkaan bisa jatuh.
Drops.MIN_SHOP_LEVEL = { C = 1, R = 1, E = 4, L = 7 }

-- Setelah sekian drop tanpa hasil, kelangkaan itu dipaksa keluar.
Drops.PITY_EPIC = 50
Drops.PITY_LEGENDARY = 300

-- Batas harian lembut (reset 00:00 UTC). Diurutkan dari batas terkecil.
Drops.DAILY_SOFT_CAPS = {
	{ afterCount = 80, chanceMultiplier = 0.5 },
	{ afterCount = 150, chanceMultiplier = 0.25 },
}

return Drops
