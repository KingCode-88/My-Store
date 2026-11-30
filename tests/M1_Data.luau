--!strict
-- Uji data pemain (M1 tahap 3). Jalankan lewat MCP execute_luau pada DataModel Edit.
-- Tidak menyentuh DataStore. Simpan-muat sungguhan diuji lewat playtest.

local HttpService = game:GetService("HttpService")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local services = (ServerScriptService :: any).Server.Services:Clone()
local controllers = (StarterPlayer :: any).StarterPlayerScripts.Client.Controllers:Clone()
local logic = (ReplicatedStorage :: any).Shared.Logic:Clone()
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
	local DataService = load(services.DataService)
	local DataController = load(controllers.DataController)
	local DataPath = load(logic.DataPath)

	-- Data pemain baru (GDD Bagian 7)
	local data = DataService.createDefaultData()
	local Game = load((ReplicatedStorage :: any).Shared.Config.Game)
	check("baru: versi terbaru", data.version == Game.DATA.VERSION)
	check("baru: koin 500", data.coins == 500)
	check("baru: level 1, xp 0", data.level == 1 and data.xp == 0)
	check("baru: 1 petak terbuka", data.street.unlockedSlots == 1)
	check("baru: toko roti di petak 1", data.street.slots[1] == "bakery")
	local bakery = data.shops.bakery
	check("baru: roti level 1, 1 truk", bakery.level == 1 and bakery.trucks == 1)
	check("baru: roti tawar terbuka", bakery.unlockedProducts.bread_white == true)
	check("baru: stok kosong", next(bakery.stock) == nil)
	check("baru: pelanggan pertama", bakery.customers.bakery_c1.unlocked and bakery.customers.bakery_c1.level == 1)
	data.coins = 1
	check("baru: tiap panggilan tabel terpisah", DataService.createDefaultData().coins == 500)
	check("baru: bisa disimpan sebagai JSON", pcall(HttpService.JSONEncode, HttpService, data))

	-- Migrasi
	local same = DataService.migrate(data)
	check("migrasi: versi sama tetap utuh", same ~= nil and same.coins == 1 and same ~= data)

	local old = { version = 1, coins = 10 }
	local upgraded = DataService.migrate(old, 3, {
		[1] = function(value)
			value.coins += 1
		end,
		[2] = function(value)
			value.gems = value.coins
		end,
	})
	check("migrasi: berurutan", upgraded ~= nil and upgraded.version == 3 and upgraded.gems == 11)
	check("migrasi: data asli tidak berubah", old.version == 1 and old.coins == 10)
	check("migrasi: langkah hilang ditolak", DataService.migrate(old, 2, {}) == nil)
	check("migrasi: versi lebih baru ditolak", DataService.migrate({ version = 99 }) == nil)
	check("migrasi: tanpa versi ditolak", DataService.migrate({ coins = 5 }) == nil)
	local broken = DataService.migrate(old, 2, {
		[1] = function(value)
			value.coins = 0
			error("sengaja gagal")
		end,
	})
	check("migrasi: error ditolak, data aman", broken == nil and old.coins == 10)

	-- DataPath
	local tree: any = { coins = 1, shops = { bakery = { level = 1 } } }
	check("path: tingkat atas", DataPath.set(tree, { "coins" }, 5) and tree.coins == 5)
	check("path: bersarang", DataPath.set(tree, { "shops", "bakery", "level" }, 2) and tree.shops.bakery.level == 2)
	check("path: nil menghapus", DataPath.set(tree, { "coins" }, nil) and tree.coins == nil)
	check("path: perantara hilang ditolak", not DataPath.set(tree, { "tidak", "ada" }, 1) and tree.tidak == nil)
	check("path: kosong ditolak", not DataPath.set(tree, {}, 1))

	-- DataController
	local changes = 0
	local seenCoins = -1
	DataController.changed:connect(function()
		changes += 1
	end)
	DataController.observe(function(current)
		seenCoins = current.coins
	end)
	DataController.applySync({ path = { "coins" }, value = 9 })
	check("client: perubahan sebelum snapshot diabaikan", DataController.get() == nil and changes == 0)
	DataController.applySync("curang")
	DataController.applySync({ path = {}, value = 5 })
	check("client: kiriman rusak diabaikan", DataController.get() == nil)
	DataController.applySync({ path = {}, value = DataService.createDefaultData() })
	check("client: snapshot diterima", changes == 1 and seenCoins == 500)
	DataController.applySync({ path = { "coins" }, value = 750 })
	check("client: perubahan diterapkan", changes == 2 and seenCoins == 750 and DataController.get().coins == 750)
end)

services:Destroy()
controllers:Destroy()
logic:Destroy()

if not ok then
	table.insert(failures, "error: " .. tostring(err))
end

local report = `LULUS: {passed}, GAGAL: {#failures}`
if #failures > 0 then
	report ..= "\n- " .. table.concat(failures, "\n- ")
end
return report
