--!strict
-- Uji perhitungan SalesService (M2 tahap 4). Jalankan lewat MCP execute_luau pada DataModel Server SAAT PLAYTEST.
-- Tick, offline saat dimuat, dan cheat "away" diuji terpisah pada pemain sungguhan.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local shared_ = ReplicatedStorage:WaitForChild("Shared") :: any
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
	local DataPath = load(shared_.Logic.DataPath)
	local DataService = load(services.DataService)
	local SalesService = load(services.SalesService)

	local generator = Random.new(7)
	local function random()
		return generator:NextNumber()
	end

	local start = 1796000000
	local function newData(stock: number)
		local data = DataService.createDefaultData()
		data.shops.bakery.stock.bread_white = stock
		data.shops.bakery.lastSimTime = start
		return data
	end

	local function applyAll(data, changes): boolean
		local success = true
		for _, entry in changes do
			success = DataPath.set(data, entry.path, entry.value) and success
		end
		return success
	end

	local function find(changes, last: string)
		for _, entry in changes do
			if entry.path[#entry.path] == last then
				return entry
			end
		end
		return nil
	end

	-- Offline 10 menit
	local data = newData(40)
	local changes, summary = SalesService.simulate(data, start + 600, true, random)
	check("ringkasan 7 / 28 / 7", summary.sold == 7 and summary.coins == 28 and summary.xp == 7)
	check("data tidak diubah", data.coins == 500 and data.shops.bakery.stock.bread_white == 40)
	check("semua jalur bisa diterapkan", applyAll(data, changes))
	local bakery = data.shops.bakery
	check("koin 528, xp 7", data.coins == 528 and data.xp == 7)
	check("stok 33", bakery.stock.bread_white == 33)
	check("waktu simulasi maju", bakery.lastSimTime == start + 600)
	check("statistik terisi", bakery.stats.soldToday == 7 and bakery.stats.revenueToday == 28)
	check("tanggal statistik", bakery.stats.statDate == os.date("!%Y-%m-%d", start + 600))
	check("kebahagiaan dicatat", #bakery.recentHappiness == 7)

	-- Statistik menumpuk di hari yang sama, mulai ulang di hari lain
	applyAll(data, (SalesService.simulate(data, start + 1200, true, random)))
	local afterTwo = data.shops.bakery.stats
	check("statistik menumpuk", afterTwo.soldToday == 15 and afterTwo.revenueToday == 60)
	data.shops.bakery.stats.statDate = "2000-01-01"
	applyAll(data, (SalesService.simulate(data, start + 1800, true, random)))
	check("hari baru mulai ulang", data.shops.bakery.stats.soldToday == 7)

	-- Selang pendek tanpa penjualan
	local quiet = SalesService.simulate(newData(40), start + 1, false, random)
	check("tanpa penjualan: hanya waktu & sisa", #quiet == 2 and find(quiet, "coins") == nil)

	-- Stok habis
	local offlineEmpty = SalesService.simulate(newData(0), start + 3600, true, random)
	check("offline habis: rating tidak disentuh", find(offlineEmpty, "recentHappiness") == nil)
	local onlineEmpty = SalesService.simulate(newData(0), start + 3600, false, random)
	local happiness = find(onlineEmpty, "recentHappiness")
	check("online habis: dicatat tidak senang", happiness ~= nil and happiness.value[1] == 20)
	check("online habis: tanpa koin", find(onlineEmpty, "coins") == nil)

	-- Toko dicopot
	local removed = newData(40)
	removed.street.slots[1] = nil
	local removedChanges, removedSummary = SalesService.simulate(removed, start + 3600, false, random)
	check("dicopot: tidak berjualan", removedSummary.sold == 0 and #removedChanges == 1)
	applyAll(removed, removedChanges)
	check("dicopot: waktu tetap maju", removed.shops.bakery.lastSimTime == start + 3600)
	check("dicopot: stok utuh", removed.shops.bakery.stock.bread_white == 40)

	-- 360 tick x 10 detik
	local ticking = newData(400)
	for tick = 1, 360 do
		applyAll(ticking, (SalesService.simulate(ticking, start + tick * 10, false, random)))
	end
	check(
		`1 jam online: 75 terjual (koin {ticking.coins})`,
		ticking.coins == 800 and ticking.shops.bakery.stock.bread_white == 325
	)
end)

services:Destroy()

if not ok then
	table.insert(failures, "error: " .. tostring(err))
end

local report = `LULUS: {passed}, GAGAL: {#failures}`
if #failures > 0 then
	report ..= "\n- " .. table.concat(failures, "\n- ")
end
return report
