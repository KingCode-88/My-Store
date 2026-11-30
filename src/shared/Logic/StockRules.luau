--!strict
-- Aturan memesan, menerima, dan membuka produk (GDD 8.3). Fungsi murni: data tidak diubah.
-- Server memakainya untuk memutuskan; client boleh memakainya untuk menonaktifkan tombol.
-- Argumen dari client bertipe any karena belum bisa dipercaya.

local Config = script.Parent.Parent.Config
local Products = require(Config.Products)
local Shops = require(Config.Shops)
local Types = require(script.Parent.Parent.Types)

export type Reason =
	"BAD_REQUEST"
	| "SHOP_UNAVAILABLE"
	| "PRODUCT_LOCKED"
	| "ALREADY_UNLOCKED"
	| "SHOP_LEVEL_TOO_LOW"
	| "NOT_ENOUGH_COINS"
	| "NO_TRUCK"
	| "OVER_CAPACITY"
	| "NO_DELIVERY"
	| "NOT_ARRIVED"

export type Order = {
	cost: number,
	quantity: number,
	deliverySeconds: number,
}

local StockRules = {}

local function isPositiveInteger(value: any): boolean
	-- NaN dan tak hingga gagal pada pemeriksaan sisa bagi.
	return type(value) == "number" and value >= 1 and value % 1 == 0
end

-- Produk milik jenis toko itu, atau nil.
local function getProduct(shopType: string, productId: any): Products.ProductDefinition?
	if type(productId) ~= "string" then
		return nil
	end
	local product = Products.LIST[productId]
	return if product and product.shopType == shopType then product else nil
end

-- true jika toko terpasang di salah satu petak yang terbuka.
function StockRules.isInstalled(data: Types.PlayerData, shopType: string): boolean
	for slot = 1, data.street.unlockedSlots do
		if data.street.slots[slot] == shopType then
			return true
		end
	end
	return false
end

-- Kapasitas stok per produk.
function StockRules.getCapacity(shop: Types.ShopState): number
	return Shops.LEVELS[shop.level].stockCapacity
end

-- Jumlah unit suatu produk yang sedang dikirim.
function StockRules.getPending(shop: Types.ShopState, productId: string): number
	local pending = 0
	for _, delivery in shop.deliveries do
		if delivery.productId == productId then
			pending += delivery.quantity
		end
	end
	return pending
end

function StockRules.checkOrder(data: Types.PlayerData, shopType: any, productId: any, batches: any): (Order?, Reason?)
	if type(shopType) ~= "string" or not isPositiveInteger(batches) then
		return nil, "BAD_REQUEST"
	end
	local shop = data.shops[shopType]
	if shop == nil or not StockRules.isInstalled(data, shopType) then
		return nil, "SHOP_UNAVAILABLE"
	end
	local product = getProduct(shopType, productId)
	if product == nil then
		return nil, "BAD_REQUEST"
	end
	if not shop.unlockedProducts[productId] then
		return nil, "PRODUCT_LOCKED"
	end
	if #shop.deliveries >= shop.trucks then
		return nil, "NO_TRUCK"
	end

	local quantity = product.batchSize * batches
	local owned = shop.stock[productId] or 0
	if owned + StockRules.getPending(shop, productId) + quantity > StockRules.getCapacity(shop) then
		return nil, "OVER_CAPACITY"
	end

	local cost = product.batchCost * batches
	if data.coins < cost then
		return nil, "NOT_ENOUGH_COINS"
	end

	return { cost = cost, quantity = quantity, deliverySeconds = product.deliverySeconds }, nil
end

function StockRules.checkClaim(
	data: Types.PlayerData,
	shopType: any,
	index: any,
	now: number
): (Types.Delivery?, Reason?)
	if type(shopType) ~= "string" or not isPositiveInteger(index) then
		return nil, "BAD_REQUEST"
	end
	-- Toko yang tidak terpasang tetap boleh menerima kiriman yang sudah dibayar.
	local shop = data.shops[shopType]
	if shop == nil then
		return nil, "SHOP_UNAVAILABLE"
	end
	local delivery = shop.deliveries[index]
	if delivery == nil then
		return nil, "NO_DELIVERY"
	end
	if now < delivery.arriveAt then
		return nil, "NOT_ARRIVED"
	end
	return delivery, nil
end

-- Mengembalikan biaya membuka produk.
function StockRules.checkUnlock(data: Types.PlayerData, shopType: any, productId: any): (number?, Reason?)
	if type(shopType) ~= "string" then
		return nil, "BAD_REQUEST"
	end
	local shop = data.shops[shopType]
	if shop == nil or not StockRules.isInstalled(data, shopType) then
		return nil, "SHOP_UNAVAILABLE"
	end
	local product = getProduct(shopType, productId)
	if product == nil then
		return nil, "BAD_REQUEST"
	end
	if shop.unlockedProducts[productId] then
		return nil, "ALREADY_UNLOCKED"
	end
	if shop.level < product.unlockShopLevel then
		return nil, "SHOP_LEVEL_TOO_LOW"
	end
	if data.coins < product.unlockCost then
		return nil, "NOT_ENOUGH_COINS"
	end
	return product.unlockCost, nil
end

return StockRules
