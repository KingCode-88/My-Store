--!strict
-- Uji rumus penjualan, rating, dan migrasi data (M2 tahap 1).
-- Jalankan lewat MCP execute_luau pada DataModel Server SAAT PLAYTEST, supaya Config yang dibaca segar.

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
	local Rating = load(shared_.Logic.Rating)
	local OfflineSim = load(shared_.Logic.OfflineSim)
	local Customers = load(shared_.Config.Customers)
	local Products = load(shared_.Config.Products)
	local DataService = load(services.DataService)

	local generator = Random.new(1)
	local function random()
		return generator:NextNumber()
	end

	local function newShop(stock: number)
		local shop = DataService.createDefaultData().shops.bakery
		shop.stock.bread_white = stock
		return shop
	end

	-- Data versi 2
	local data = DataService.createDefaultData()
	check("data baru versi 2", data.version == 2)
	check("data baru punya salesCarry", data.shops.bakery.salesCarry == 0)
	local old = DataService.createDefaultData()
	old.version = 1
	old.coins = 750
	old.shops.bakery.salesCarry = nil
	old.shops.cafe = { shopType = "cafe", level = 1 }
	local migrated = DataService.migrate(old)
	check("migrasi 1->2 berhasil", migrated ~= nil and migrated.version == 2)
	check("migrasi mengisi semua toko", migrated.shops.bakery.salesCarry == 0 and migrated.shops.cafe.salesCarry == 0)
	check("migrasi menjaga koin", migrated.coins == 750)

	-- Pelanggan
	check("pelajar mau roti tawar", Customers.getWants("bakery_c1", 1)[1] == "bread_white")
	check("level di atas daftar", Customers.getWants("bakery_c1", 4)[1] == "bread_white")
	check("pelanggan tak dikenal", #Customers.getWants("hantu", 1) == 0)
	for customerId, customer in Customers.LIST do
		for _, wants in customer.wantsByLevel do
			for _, productId in wants do
				check(`{customerId}: produk {productId} ada`, Products.LIST[productId] ~= nil)
			end
		end
	end

	-- Rating
	check("rating kosong 75", Rating.getRating({}) == 75)
	check("rating rata-rata", Rating.getRating({ 100, 20 }) == 60)
	check("popularitas awal 1.25", Rating.getPopularity(75, 0) == 1.25)
	check("popularitas terendah", Rating.getPopularity(0, 0) == 0.5)
	check("popularitas tertinggi", Rating.getPopularity(100, 1000) == 2)
	local history = table.create(50, 75)
	local updated = Rating.addVisits(history, { 20, 10 })
	check("riwayat maksimal 50", #updated == 50)
	check("riwayat menyimpan yang terbaru", updated[49] == 20 and updated[50] == 10 and updated[1] == 75)
	check("riwayat asli tidak berubah", #history == 50 and history[50] == 75)

	-- Laju dan permintaan
	check("laju level 1 = 75", OfflineSim.getSalesPerHour(newShop(0)) == 75)
	local levelThree = newShop(0)
	levelThree.level = 3
	check("laju level 3 = 90", math.abs(OfflineSim.getSalesPerHour(levelThree) - 90) < 1e-6)
	local demand = OfflineSim.getDemand(newShop(0))
	check("permintaan hanya roti tawar", #demand == 1 and demand[1].productId == "bread_white")
	local withCroissant = newShop(0)
	withCroissant.unlockedProducts.croissant = true
	check("croissant tanpa peminat", #OfflineSim.getDemand(withCroissant) == 1)
	local noCustomer = newShop(40)
	noCustomer.customers.bakery_c1.unlocked = false
	local idle = OfflineSim.offline(noCustomer, 0, 3600, random)
	check("tanpa pelanggan tidak ada penjualan", idle.totalSold == 0 and idle.stock.bread_white == 40)

	-- Offline (contoh yang dijelaskan ke pemain)
	local cases = {
		{ minutes = 10, sold = 7 },
		{ minutes = 30, sold = 22 },
		{ minutes = 54, sold = 40 },
		{ minutes = 480, sold = 40 },
	}
	for _, case in cases do
		local result = OfflineSim.offline(newShop(40), 1000, 1000 + case.minutes * 60, random)
		check(
			`offline {case.minutes} menit: terjual {result.totalSold}`,
			result.totalSold == case.sold
				and result.coins == case.sold * 4
				and result.xp == case.sold
				and result.stock.bread_white == 40 - case.sold
		)
	end
	local ten = OfflineSim.offline(newShop(40), 0, 600, random)
	check("sisa pecahan 0.5", math.abs(ten.salesCarry - 0.5) < 1e-6)
	check("waktu simulasi maju", ten.lastSimTime == 600)
	check("terjual per produk", ten.sold.bread_white == 7)

	local capped = OfflineSim.offline(newShop(400), 0, 24 * 3600, random)
	check(`batas 8 jam = 360 (hasil {capped.totalSold})`, capped.totalSold == 360)

	local original = newShop(40)
	OfflineSim.offline(original, 0, 3600, random)
	check(
		"state asli tidak berubah",
		original.stock.bread_white == 40 and #original.recentHappiness == 0 and original.salesCarry == 0
	)

	local emptyOffline = OfflineSim.offline(newShop(0), 0, 8 * 3600, random)
	check("offline stok habis: rating tetap", #emptyOffline.recentHappiness == 0 and emptyOffline.missed == 360)
	local emptyOnline = OfflineSim.online(newShop(0), 0, 3600, random)
	check(
		"online stok habis: rating turun",
		emptyOnline.missed == 75 and Rating.getRating(emptyOnline.recentHappiness) == 20
	)

	-- Tick 10 detik berulang selama 1 jam sama dengan sekali hitung
	local ticking = newShop(400)
	local sold = 0
	for tick = 1, 360 do
		local result = OfflineSim.online(ticking, (tick - 1) * 10, tick * 10, random)
		sold += result.totalSold
		ticking.stock = result.stock
		ticking.salesCarry = result.salesCarry
		ticking.recentHappiness = result.recentHappiness
	end
	check(`360 tick = 75 terjual (hasil {sold})`, sold == 75 and ticking.stock.bread_white == 325)

	local backwards = OfflineSim.online(newShop(40), 100, 50, random)
	check("waktu mundur diabaikan", backwards.totalSold == 0 and backwards.lastSimTime == 100)

	-- Dua produk diminati: keduanya terjual
	local two = newShop(200)
	two.stock.croissant = 200
	two.unlockedProducts.croissant = true
	two.customers.uji = { unlocked = true, level = 1, recommendations = 0 }
	Customers.LIST.uji = { shopType = "bakery", displayName = "Uji", tier = 1, wantsByLevel = { { "croissant" } } }
	local mixed = OfflineSim.online(two, 0, 3600, random)
	local bread, croissant = mixed.sold.bread_white or 0, mixed.sold.croissant or 0
	check(`dua produk terjual ({bread} + {croissant})`, bread > 20 and croissant > 20 and bread + croissant == 75)
	check("koin dua produk", mixed.coins == bread * 4 + croissant * 7)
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
