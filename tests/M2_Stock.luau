--!strict
-- Uji aturan stok (M2 tahap 3). Jalankan lewat MCP execute_luau pada DataModel Server SAAT PLAYTEST.
-- Alur sungguhan lewat Remote diuji terpisah dari sisi client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local shared_ = ReplicatedStorage:WaitForChild("Shared"):Clone() :: any
local services = (ServerScriptService :: any).Server.Services:Clone()
local load = require :: any

local passed = 0
local failures: { string } = {}

local function check(name: string, condition: boolean)
	if condition then
		passed += 1
	else
		table.insert(failures, name)
	end
end

local ok, err = pcall(function()
	local Game = load(shared_.Config.Game)
	local StockRules = load(shared_.Logic.StockRules)
	local DataService = load(services.DataService)

	local function newData()
		return DataService.createDefaultData()
	end

	local function orderReason(data, shopType: any, productId: any, batches: any): string
		local result, reason = StockRules.checkOrder(data, shopType, productId, batches)
		return if result then "OK" else reason
	end

	-- Pesanan sah
	local data = newData()
	local order = StockRules.checkOrder(data, "bakery", "bread_white", 1)
	check("pesan 1 batch", order.cost == 40 and order.quantity == 20 and order.deliverySeconds == 30)
	local two = StockRules.checkOrder(data, "bakery", "bread_white", 2)
	check("pesan 2 batch pas kapasitas", two.cost == 80 and two.quantity == 40)
	check("data tidak diubah", data.coins == 500 and #data.shops.bakery.deliveries == 0)

	-- Permintaan tidak wajar
	for _, batches in { 0, -1, 1.5, 0 / 0, math.huge, "2", {} } :: { any } do
		check(
			`batches {tostring(batches)} ditolak`,
			orderReason(data, "bakery", "bread_white", batches) == "BAD_REQUEST"
		)
	end
	check("batches nil ditolak", orderReason(data, "bakery", "bread_white", nil) == "BAD_REQUEST")
	check("batches raksasa ditolak", orderReason(data, "bakery", "bread_white", 1e18) == "OVER_CAPACITY")
	check("toko angka ditolak", orderReason(data, 5, "bread_white", 1) == "BAD_REQUEST")
	check("toko tak dimiliki", orderReason(data, "cafe", "bread_white", 1) == "SHOP_UNAVAILABLE")
	check("produk palsu", orderReason(data, "bakery", "emas", 1) == "BAD_REQUEST")
	check("produk tabel", orderReason(data, "bakery", {}, 1) == "BAD_REQUEST")

	-- Penolakan biasa
	check("produk terkunci", orderReason(data, "bakery", "croissant", 1) == "PRODUCT_LOCKED")
	check("lebihi kapasitas", orderReason(data, "bakery", "bread_white", 3) == "OVER_CAPACITY")
	local stocked = newData()
	stocked.shops.bakery.stock.bread_white = 21
	check("stok + pesanan melebihi", orderReason(stocked, "bakery", "bread_white", 1) == "OVER_CAPACITY")
	stocked.shops.bakery.stock.bread_white = 20
	check("stok + pesanan pas", orderReason(stocked, "bakery", "bread_white", 1) == "OK")
	local poor = newData()
	poor.coins = 39
	check("koin kurang", orderReason(poor, "bakery", "bread_white", 1) == "NOT_ENOUGH_COINS")
	poor.coins = 40
	check("koin pas", orderReason(poor, "bakery", "bread_white", 1) == "OK")
	local busy = newData()
	table.insert(busy.shops.bakery.deliveries, { productId = "bread_white", quantity = 20, arriveAt = 100 })
	check("truk penuh", orderReason(busy, "bakery", "bread_white", 1) == "NO_TRUCK")
	busy.shops.bakery.trucks = 2
	check("pesanan di jalan dihitung", orderReason(busy, "bakery", "bread_white", 2) == "OVER_CAPACITY")
	check("truk kedua", orderReason(busy, "bakery", "bread_white", 1) == "OK")
	local removed = newData()
	removed.street.slots[1] = nil
	check("toko tidak terpasang", orderReason(removed, "bakery", "bread_white", 1) == "SHOP_UNAVAILABLE")

	-- Menerima kiriman
	local function claimReason(shopType: any, index: any, now: number): string
		local delivery, reason = StockRules.checkClaim(busy, shopType, index, now)
		return if delivery then "OK" else reason
	end
	check("belum tiba", claimReason("bakery", 1, 99) == "NOT_ARRIVED")
	check("tepat tiba", claimReason("bakery", 1, 100) == "OK")
	check("nomor tidak ada", claimReason("bakery", 2, 100) == "NO_DELIVERY")
	check("nomor 0", claimReason("bakery", 0, 100) == "BAD_REQUEST")
	check("nomor pecahan", claimReason("bakery", 1.5, 100) == "BAD_REQUEST")
	check("toko lain", claimReason("cafe", 1, 100) == "SHOP_UNAVAILABLE")
	busy.street.slots[1] = nil
	check("toko dicopot tetap bisa terima", claimReason("bakery", 1, 100) == "OK")

	-- Membuka produk
	local function unlockReason(target, productId: any): string
		local cost, reason = StockRules.checkUnlock(target, "bakery", productId)
		return if cost then "OK" else reason
	end
	local fresh = newData()
	check("croissant 100", StockRules.checkUnlock(fresh, "bakery", "croissant") == 100)
	check("sudah terbuka", unlockReason(fresh, "bread_white") == "ALREADY_UNLOCKED")
	check("level kurang", unlockReason(fresh, "donut") == "SHOP_LEVEL_TOO_LOW")
	fresh.shops.bakery.level = 2
	check("level cukup", unlockReason(fresh, "donut") == "OK")
	fresh.coins = 99
	check("koin buka kurang", unlockReason(fresh, "croissant") == "NOT_ENOUGH_COINS")
	check("produk palsu dibuka", unlockReason(fresh, "emas") == "BAD_REQUEST")

	-- Setiap alasan wajar punya pesan
	for _, reason in
		{
			"PRODUCT_LOCKED",
			"ALREADY_UNLOCKED",
			"SHOP_LEVEL_TOO_LOW",
			"NOT_ENOUGH_COINS",
			"NO_TRUCK",
			"OVER_CAPACITY",
			"NO_DELIVERY",
			"NOT_ARRIVED",
		}
	do
		check(`pesan {reason} ada`, type(Game.STOCK_ERRORS[reason]) == "string")
	end
end)

shared_:Destroy()
services:Destroy()

if not ok then
	table.insert(failures, "error: " .. tostring(err))
end

local report = `LULUS: {passed}, GAGAL: {#failures}`
if #failures > 0 then
	report ..= "\n- " .. table.concat(failures, "\n- ")
end
return report
