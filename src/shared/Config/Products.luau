--!strict
-- Produk tiap toko (GDD 8.3). Toko lain diisi saat milestonenya.

export type ProductDefinition = {
	shopType: string,
	displayName: string,
	unlockShopLevel: number,
	unlockCost: number, -- 0 = sudah terbuka sejak awal
	batchSize: number,
	batchCost: number,
	deliverySeconds: number,
	sellPrice: number, -- per unit
	xpPerSale: number,
	luxury: boolean,
}

local Products = {}

Products.LIST = {
	bread_white = {
		shopType = "bakery",
		displayName = "Roti Tawar",
		unlockShopLevel = 1,
		unlockCost = 0,
		batchSize = 20,
		batchCost = 40,
		deliverySeconds = 30,
		sellPrice = 4,
		xpPerSale = 1,
		luxury = false,
	},
	croissant = {
		shopType = "bakery",
		displayName = "Croissant",
		unlockShopLevel = 1,
		unlockCost = 100,
		batchSize = 20,
		batchCost = 80,
		deliverySeconds = 120,
		sellPrice = 7,
		xpPerSale = 1,
		luxury = false,
	},
	donut = {
		shopType = "bakery",
		displayName = "Donat",
		unlockShopLevel = 2,
		unlockCost = 400,
		batchSize = 25,
		batchCost = 150,
		deliverySeconds = 300,
		sellPrice = 10,
		xpPerSale = 2,
		luxury = false,
	},
	baguette = {
		shopType = "bakery",
		displayName = "Baguette",
		unlockShopLevel = 4,
		unlockCost = 1500,
		batchSize = 25,
		batchCost = 300,
		deliverySeconds = 900,
		sellPrice = 18,
		xpPerSale = 3,
		luxury = false,
	},
	cheese_bread = {
		shopType = "bakery",
		displayName = "Roti Keju",
		unlockShopLevel = 6,
		unlockCost = 5000,
		batchSize = 30,
		batchCost = 700,
		deliverySeconds = 2700,
		sellPrice = 35,
		xpPerSale = 5,
		luxury = false,
	},
	royal_brioche = {
		shopType = "bakery",
		displayName = "Brioche Kerajaan",
		unlockShopLevel = 8,
		unlockCost = 15000,
		batchSize = 20,
		batchCost = 1500,
		deliverySeconds = 7200,
		sellPrice = 110,
		xpPerSale = 12,
		luxury = true,
	},
} :: { [string]: ProductDefinition }

-- Urutan tampil produk per toko.
Products.BY_SHOP = {
	bakery = { "bread_white", "croissant", "donut", "baguette", "cheese_bread", "royal_brioche" },
} :: { [string]: { string } }

return Products
