--!strict
-- Pesanan stok, penerimaan truk, dan pembukaan produk (GDD 8.3).
-- Aturannya ada di shared/Logic/StockRules. Tidak boleh ada yield di antara memeriksa dan mengubah data.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Shared.Config.Game)
local Products = require(ReplicatedStorage.Shared.Config.Products)
local StockRules = require(ReplicatedStorage.Shared.Logic.StockRules)
local DataService = require(script.Parent.DataService)
local NetService = require(script.Parent.NetService)
local SalesService = require(script.Parent.SalesService)

local StockService = {}

local function notify(player: Player, kind: string, text: string)
	NetService.fireClient(player, "Notify", { kind = kind, text = text })
end

local function reject(player: Player, reason: StockRules.Reason?)
	local text = if reason then (Game.STOCK_ERRORS :: any)[reason] else nil
	if text then
		notify(player, "error", text)
	end
end

local function order(player: Player, payload: { [any]: any })
	local data = DataService.get(player)
	if data == nil then
		return
	end
	local shopType, productId = payload.shopType, payload.productId
	local result, reason = StockRules.checkOrder(data, shopType, productId, payload.batches)
	if result == nil then
		reject(player, reason)
		return
	end

	local deliveries = table.clone(data.shops[shopType].deliveries)
	table.insert(deliveries, {
		productId = productId,
		quantity = result.quantity,
		arriveAt = os.time() + result.deliverySeconds,
	})
	DataService.setValue(player, { "coins" }, data.coins - result.cost)
	DataService.setValue(player, { "shops", shopType, "deliveries" }, deliveries)
	notify(player, "success", string.format(Game.MESSAGES.STOCK_ORDERED, Products.LIST[productId].displayName))
end

local function claim(player: Player, payload: { [any]: any })
	local data = DataService.get(player)
	if data == nil then
		return
	end
	local shopType = payload.shopType
	local delivery, reason = StockRules.checkClaim(data, shopType, payload.index, os.time())
	if delivery == nil then
		reject(player, reason)
		return
	end

	-- Selesaikan penjualan dulu: stok baru tidak boleh terjual untuk waktu yang sudah lewat.
	SalesService.flush(player)

	local shop = data.shops[shopType]
	local productId = delivery.productId
	local deliveries = table.clone(shop.deliveries)
	table.remove(deliveries, payload.index)
	DataService.setValue(player, { "shops", shopType, "deliveries" }, deliveries)
	DataService.setValue(
		player,
		{ "shops", shopType, "stock", productId },
		(shop.stock[productId] or 0) + delivery.quantity
	)
	local name = Products.LIST[productId].displayName
	notify(player, "success", string.format(Game.MESSAGES.STOCK_CLAIMED, delivery.quantity, name))
end

local function unlock(player: Player, payload: { [any]: any })
	local data = DataService.get(player)
	if data == nil then
		return
	end
	local shopType, productId = payload.shopType, payload.productId
	local cost, reason = StockRules.checkUnlock(data, shopType, productId)
	if cost == nil then
		reject(player, reason)
		return
	end

	-- Permintaan lama tidak boleh dibagi ke produk yang baru dibuka.
	SalesService.flush(player)

	DataService.setValue(player, { "coins" }, data.coins - cost)
	DataService.setValue(player, { "shops", shopType, "unlockedProducts", productId }, true)
	notify(player, "success", string.format(Game.MESSAGES.STOCK_UNLOCKED, Products.LIST[productId].displayName))
end

-- NetService sudah memastikan payload berupa tabel atau nil.
local function withPayload(handler: (Player, { [any]: any }) -> ())
	return function(player: Player, payload: { [any]: any }?)
		if payload then
			handler(player, payload)
		end
		return nil
	end
end

function StockService.Start()
	NetService.onEvent("OrderStock", withPayload(order))
	NetService.onEvent("ClaimDelivery", withPayload(claim))
	NetService.onEvent("UnlockProduct", withPayload(unlock))
end

return StockService
