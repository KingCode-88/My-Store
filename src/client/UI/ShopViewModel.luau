--!strict
-- Mengubah data pemain menjadi teks dan status tombol untuk layar. Fungsi murni, tanpa Instance.
-- Hanya untuk tampilan: server tetap memeriksa ulang setiap permintaan.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Customers = require(Shared.Config.Customers)
local Game = require(Shared.Config.Game)
local Products = require(Shared.Config.Products)
local Shops = require(Shared.Config.Shops)
local OfflineSim = require(Shared.Logic.OfflineSim)
local Rating = require(Shared.Logic.Rating)
local StockRules = require(Shared.Logic.StockRules)
local Types = require(Shared.Types)
local Format = require(Shared.Util.Format)

local MESSAGES = Game.MESSAGES

export type ProductRow = {
	productId: string,
	name: string,
	info: string,
	unlocked: boolean,
	buttonText: string,
	enabled: boolean,
	note: string,
	batches: number,
	maxBatches: number,
}

export type DeliveryRow = { index: number, text: string, ready: boolean }

export type View = {
	title: string,
	rating: string,
	trucks: string,
	deliveries: { DeliveryRow },
	products: { ProductRow },
}

local ShopViewModel = {}

local function isWanted(shop: Types.ShopState, productId: string): boolean
	for customerId, customer in shop.customers do
		if customer.unlocked and table.find(Customers.getWants(customerId, customer.level), productId) then
			return true
		end
	end
	return false
end

local function errorText(reason: StockRules.Reason?): string
	return if reason then (Game.STOCK_ERRORS :: any)[reason] or "" else ""
end

local function joinNotes(first: string, second: string): string
	if first == "" then
		return second
	end
	return if second == "" then first else `{first}\n{second}`
end

local function buildProduct(data: Types.PlayerData, shopType: string, productId: string, selected: number?): ProductRow
	local shop = data.shops[shopType]
	local product = Products.LIST[productId]
	local demandNote = if isWanted(shop, productId) then "" else MESSAGES.SHOP_NO_DEMAND
	local owned = shop.stock[productId] or 0
	local pending = StockRules.getPending(shop, productId)
	local capacity = StockRules.getCapacity(shop)

	local info = string.format(MESSAGES.SHOP_STOCK, owned, capacity, product.sellPrice)
	if pending > 0 then
		info ..= string.format(MESSAGES.SHOP_PENDING, pending)
	end

	if not shop.unlockedProducts[productId] then
		local cost, reason = StockRules.checkUnlock(data, shopType, productId)
		local levelTooLow = reason == "SHOP_LEVEL_TOO_LOW"
		return {
			productId = productId,
			name = product.displayName,
			info = info,
			unlocked = false,
			buttonText = if levelTooLow
				then string.format(MESSAGES.SHOP_NEED_LEVEL, product.unlockShopLevel)
				else string.format(MESSAGES.SHOP_UNLOCK, product.unlockCost),
			enabled = cost ~= nil,
			note = joinNotes(if levelTooLow then "" else errorText(reason), demandNote),
			batches = 1,
			maxBatches = 1,
		}
	end

	local maxBatches = math.max((capacity - owned - pending) // product.batchSize, 1)
	local batches = math.clamp(selected or 1, 1, maxBatches)
	local order, reason = StockRules.checkOrder(data, shopType, productId, batches)

	return {
		productId = productId,
		name = product.displayName,
		info = info,
		unlocked = true,
		buttonText = string.format(MESSAGES.SHOP_ORDER, product.batchSize * batches, product.batchCost * batches),
		enabled = order ~= nil,
		note = joinNotes(errorText(reason), demandNote),
		batches = batches,
		maxBatches = maxBatches,
	}
end

-- selected: jumlah batch pilihan pemain per produk. now: waktu server.
function ShopViewModel.build(
	data: Types.PlayerData,
	shopType: string,
	now: number,
	selected: { [string]: number }
): View
	local shop = data.shops[shopType]
	local rating = Rating.getRating(shop.recentHappiness)
	local stars = Rating.getStars(rating)
	local starText = string.rep("★", stars) .. string.rep("☆", Game.RATING.STAR_COUNT - stars)

	local deliveries: { DeliveryRow } = {}
	for index, delivery in shop.deliveries do
		local name = Products.LIST[delivery.productId].displayName
		local ready = now >= delivery.arriveAt
		table.insert(deliveries, {
			index = index,
			ready = ready,
			text = if ready
				then string.format(MESSAGES.SHOP_DELIVERY_READY, delivery.quantity, name)
				else string.format(
					MESSAGES.SHOP_DELIVERY_WAITING,
					delivery.quantity,
					name,
					Format.time(delivery.arriveAt - now)
				),
		})
	end

	local products: { ProductRow } = {}
	for _, productId in Products.BY_SHOP[shopType] or {} do
		table.insert(products, buildProduct(data, shopType, productId, selected[productId]))
	end

	return {
		title = string.format(MESSAGES.SHOP_TITLE, Shops.LIST[shopType].displayName, shop.level),
		-- Beauty dihitung mulai M10.
		rating = string.format(MESSAGES.SHOP_RATING, starText, math.round(rating), 0),
		trucks = string.format(MESSAGES.SHOP_TRUCKS, #shop.deliveries, shop.trucks),
		deliveries = deliveries,
		products = products,
	}
end

local function duration(seconds: number): string
	local minutes = math.floor(seconds / 60)
	if minutes < 1 then
		return MESSAGES.DURATION_UNDER_MINUTE
	elseif minutes < 60 then
		return string.format(MESSAGES.DURATION_MINUTES, minutes)
	end
	return string.format(MESSAGES.DURATION_HOURS, minutes // 60, minutes % 60)
end

-- Toko yang ditampilkan meteran stok: toko terpasang pertama.
-- TODO M5: pilih toko terdekat setelah pemain bisa punya lebih dari satu.
function ShopViewModel.getMeterShop(data: Types.PlayerData): string?
	for slot = 1, data.street.unlockedSlots do
		local shopType = data.street.slots[slot]
		if shopType and data.shops[shopType] then
			return shopType
		end
	end
	return nil
end

-- Jumlah stok yang diminati dan perkiraan lama sampai habis pada laju sekarang.
function ShopViewModel.getStockMeter(data: Types.PlayerData, shopType: string): string
	local shop = data.shops[shopType]
	local demand = OfflineSim.getDemand(shop)
	local total = 0
	for _, entry in demand do
		total += shop.stock[entry.productId] or 0
	end

	if #demand == 0 then
		return string.format(MESSAGES.HUD_STOCK_IDLE, total)
	elseif total == 0 then
		return MESSAGES.HUD_STOCK_EMPTY
	end
	local seconds = total / OfflineSim.getSalesPerHour(shop) * 3600
	return string.format(MESSAGES.HUD_STOCK, total, duration(seconds))
end

return ShopViewModel
