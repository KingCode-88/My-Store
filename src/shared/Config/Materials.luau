--!strict
-- Keluarga material, kelangkaan, dan resep crafting (GDD 8.9 dan 8.10).

export type Rarity = "C" | "R" | "E" | "L"

export type MaterialDefinition = {
	family: string,
	rarity: Rarity,
	displayName: string,
}

export type CraftRecipe = {
	from: Rarity,
	to: Rarity,
	amount: number, -- jumlah bahan untuk 1 hasil
	minShopLevel: number?, -- level toko keluarga itu yang harus dimiliki
}

local Materials = {}

Materials.RARITIES = { "C", "R", "E", "L" } :: { Rarity }

-- Nama per keluarga, berurutan sesuai RARITIES.
Materials.FAMILY_NAMES = {
	wheat = { "Gandum", "Gandum Pilihan", "Gandum Emas", "Gandum Bintang" },
	coffee = { "Biji Kopi", "Kopi Pilihan", "Kopi Emas", "Kopi Bintang" },
	petal = { "Kelopak", "Kelopak Pelangi", "Kelopak Emas", "Kelopak Bintang" },
	bone = { "Tulang Mainan", "Tulang Perak", "Tulang Emas", "Tulang Bintang" },
	sugar = { "Gula", "Gula Kristal", "Gula Emas", "Gula Bintang" },
	bolt = { "Baut", "Baut Perak", "Baut Emas", "Baut Bintang" },
	fabric = { "Kain", "Sutra", "Kain Emas", "Kain Bintang" },
	chip = { "Chip", "Chip Cepat", "Chip Emas", "Chip Bintang" },
	gem = { "Batu Kaca", "Permata", "Permata Emas", "Permata Bintang" },
} :: { [string]: { string } }

-- ID material = <keluarga>_<kelangkaan huruf kecil>, misalnya "wheat_r".
function Materials.getId(family: string, rarity: Rarity): string
	return `{family}_{string.lower(rarity)}`
end

local list: { [string]: MaterialDefinition } = {}
for family, names in Materials.FAMILY_NAMES do
	for index, rarity in Materials.RARITIES do
		list[Materials.getId(family, rarity)] = {
			family = family,
			rarity = rarity,
			displayName = names[index],
		}
	end
end
Materials.LIST = list

-- Legendary tidak bisa di-craft.
Materials.CRAFT_RECIPES = {
	{ from = "C", to = "R", amount = 3 },
	{ from = "R", to = "E", amount = 5, minShopLevel = 4 },
} :: { CraftRecipe }

return Materials
