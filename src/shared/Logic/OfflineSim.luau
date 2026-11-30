--!strict
-- Simulasi penjualan otomatis, untuk tick online maupun waktu offline (GDD 8.4).
-- Fungsi murni: state toko tidak diubah, hasilnya dikembalikan. Tidak menghasilkan drop material.
-- Mode layanan manual, tren harian (M11), dan Beauty (M10) ditambahkan kemudian.

local Config = script.Parent.Parent.Config
local Customers = require(Config.Customers)
local Game = require(Config.Game)
local Products = require(Config.Products)
local Rating = require(script.Parent.Rating)
local Types = require(script.Parent.Parent.Types)

local SALES = Game.SALES
local SECONDS_PER_HOUR = 3600
-- Menutup galat pembulatan saat banyak pecahan kecil dijumlahkan.
local EPSILON = 1e-9

-- Mengembalikan angka acak 0 <= x < 1.
export type Random01 = () -> number

export type Demand = { productId: string, weight: number }

export type Options = {
	multiplier: number,
	capSeconds: number?, -- nil = tanpa batas
	recordStockout: boolean, -- true: stok habis menurunkan rating
}

export type Result = {
	stock: { [string]: number },
	sold: { [string]: number }, -- terjual per produk
	totalSold: number,
	missed: number, -- gagal karena stok habis
	coins: number,
	xp: number,
	salesCarry: number,
	recentHappiness: { number },
	lastSimTime: number,
}

local OfflineSim = {}

-- Penjualan per jam saat online.
function OfflineSim.getSalesPerHour(shop: Types.ShopState, beauty: number?): number
	local popularity = Rating.getPopularity(Rating.getRating(shop.recentHappiness), beauty or 0)
	return SALES.BASE_SALES_PER_HOUR * popularity * (1 + SALES.LEVEL_BONUS * (shop.level - 1))
end

-- Bobot permintaan: jumlah pelanggan terbuka yang menginginkan tiap produk yang sudah dibuka.
-- Urutannya mengikuti urutan produk di Config.
function OfflineSim.getDemand(shop: Types.ShopState): { Demand }
	local weights: { [string]: number } = {}
	for customerId, customer in shop.customers do
		if customer.unlocked then
			for _, productId in Customers.getWants(customerId, customer.level) do
				weights[productId] = (weights[productId] or 0) + 1
			end
		end
	end

	local demand: { Demand } = {}
	for _, productId in Products.BY_SHOP[shop.shopType] or {} do
		local weight = weights[productId]
		if weight and shop.unlockedProducts[productId] then
			table.insert(demand, { productId = productId, weight = weight })
		end
	end
	return demand
end

local function pickProduct(demand: { Demand }, totalWeight: number, random: Random01): string
	local roll = random() * totalWeight
	for _, entry in demand do
		roll -= entry.weight
		if roll < 0 then
			return entry.productId
		end
	end
	return demand[#demand].productId
end

function OfflineSim.run(
	shop: Types.ShopState,
	fromTime: number,
	toTime: number,
	options: Options,
	random: Random01
): Result
	local seconds = math.max(toTime - fromTime, 0)
	if options.capSeconds then
		seconds = math.min(seconds, options.capSeconds)
	end

	local result: Result = {
		stock = table.clone(shop.stock),
		sold = {},
		totalSold = 0,
		missed = 0,
		coins = 0,
		xp = 0,
		salesCarry = 0,
		recentHappiness = shop.recentHappiness,
		lastSimTime = math.max(toTime, fromTime),
	}

	local demand = OfflineSim.getDemand(shop)
	local totalWeight = 0
	for _, entry in demand do
		totalWeight += entry.weight
	end
	if totalWeight == 0 then
		return result
	end

	local expected = shop.salesCarry
		+ OfflineSim.getSalesPerHour(shop) * options.multiplier * seconds / SECONDS_PER_HOUR
	local attempts = math.floor(expected + EPSILON)
	result.salesCarry = math.max(expected - attempts, 0)

	local visits: { number } = {}
	for _ = 1, attempts do
		local productId = pickProduct(demand, totalWeight, random)
		local available = result.stock[productId] or 0
		if available >= 1 then
			local product = Products.LIST[productId]
			result.stock[productId] = available - 1
			result.sold[productId] = (result.sold[productId] or 0) + 1
			result.totalSold += 1
			result.coins += product.sellPrice
			result.xp += product.xpPerSale
			table.insert(visits, Game.RATING.HAPPINESS.AUTO_SALE)
		else
			result.missed += 1
			if options.recordStockout then
				table.insert(visits, Game.RATING.HAPPINESS.OUT_OF_STOCK)
			end
		end
	end
	result.recentHappiness = Rating.addVisits(shop.recentHappiness, visits)

	return result
end

-- Selama pemain pergi: lebih lambat, dibatasi 8 jam, stok habis tidak menurunkan rating.
function OfflineSim.offline(shop: Types.ShopState, fromTime: number, toTime: number, random: Random01): Result
	return OfflineSim.run(shop, fromTime, toTime, {
		multiplier = SALES.OFFLINE_MULTIPLIER,
		capSeconds = SALES.OFFLINE_CAP_HOURS * SECONDS_PER_HOUR,
		recordStockout = false,
	}, random)
end

-- Tick saat pemain online.
function OfflineSim.online(shop: Types.ShopState, fromTime: number, toTime: number, random: Random01): Result
	return OfflineSim.run(shop, fromTime, toTime, { multiplier = 1, recordStockout = true }, random)
end

return OfflineSim
