--!strict
-- Penjualan otomatis: simulasi saat data dimuat (offline), tick berkala, dan saat pemain keluar (GDD 8.4).
-- Rumusnya ada di shared/Logic/OfflineSim. Tidak ada drop material di sini.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Shared.Config.Game)
local Products = require(ReplicatedStorage.Shared.Config.Products)
local OfflineSim = require(ReplicatedStorage.Shared.Logic.OfflineSim)
local StockRules = require(ReplicatedStorage.Shared.Logic.StockRules)
local Types = require(ReplicatedStorage.Shared.Types)
local DataService = require(script.Parent.DataService)
local NetService = require(script.Parent.NetService)

export type Change = { path: { string }, value: any }
export type Summary = { sold: number, coins: number, xp: number }

local SalesService = {}

local generator = Random.new()

local function serverRandom(): number
	return generator:NextNumber()
end

-- Statistik harian (tanggal UTC). Mulai dari nol jika harinya sudah berganti.
local function addStats(stats: Types.ShopStats, sold: number, revenue: number, now: number): Types.ShopStats
	local today = os.date("!%Y-%m-%d", now) :: string
	local sameDay = stats.statDate == today
	return {
		soldToday = (if sameDay then stats.soldToday else 0) + sold,
		revenueToday = (if sameDay then stats.revenueToday else 0) + revenue,
		statDate = today,
	}
end

-- Menghitung penjualan semua toko sampai waktu "now". Data tidak diubah:
-- hasilnya berupa daftar perubahan yang harus diterapkan.
function SalesService.simulate(
	data: Types.PlayerData,
	now: number,
	offline: boolean,
	random: OfflineSim.Random01
): ({ Change }, Summary)
	local changes: { Change } = {}
	local summary: Summary = { sold = 0, coins = 0, xp = 0 }

	local function change(path: { string }, value: any)
		table.insert(changes, { path = path, value = value })
	end

	for shopType, shop in data.shops do
		if not StockRules.isInstalled(data, shopType) then
			-- Toko yang dicopot tidak berjualan, juga tidak untuk waktu yang sudah lewat.
			if shop.lastSimTime < now then
				change({ "shops", shopType, "lastSimTime" }, now)
			end
			continue
		end

		local simulate = if offline then OfflineSim.offline else OfflineSim.online
		local result = simulate(shop, shop.lastSimTime, now, random)

		change({ "shops", shopType, "lastSimTime" }, result.lastSimTime)
		change({ "shops", shopType, "salesCarry" }, result.salesCarry)

		local revenue = 0
		for productId, count in result.sold do
			revenue += Products.LIST[productId].sellPrice * count
			change({ "shops", shopType, "stock", productId }, result.stock[productId])
		end
		if result.totalSold > 0 then
			change({ "shops", shopType, "stats" }, addStats(shop.stats, result.totalSold, revenue, now))
		end
		if result.totalSold > 0 or (not offline and result.missed > 0) then
			change({ "shops", shopType, "recentHappiness" }, result.recentHappiness)
		end

		summary.sold += result.totalSold
		summary.coins += result.coins
		summary.xp += result.xp
	end

	if summary.sold > 0 then
		change({ "coins" }, data.coins + summary.coins)
		change({ "xp" }, data.xp + summary.xp)
	end

	return changes, summary
end

local function apply(player: Player, offline: boolean): Summary?
	local data = DataService.get(player)
	if data == nil then
		return nil
	end
	-- Tidak boleh ada yield di antara menghitung dan menerapkan.
	local changes, summary = SalesService.simulate(data, os.time(), offline, serverRandom)
	for _, entry in changes do
		DataService.setValue(player, entry.path, entry.value)
	end
	return summary
end

-- Menyelesaikan penjualan sampai detik ini. Panggil SEBELUM mengubah stok atau produk,
-- supaya perubahan itu tidak berlaku surut.
function SalesService.flush(player: Player): Summary?
	return apply(player, false)
end

local function processOffline(player: Player): Summary?
	local summary = apply(player, true)
	if summary and summary.sold > 0 then
		NetService.fireClient(player, "Notify", {
			kind = "offline",
			text = string.format(Game.MESSAGES.OFFLINE_SUMMARY, summary.sold, summary.coins),
		})
	end
	return summary
end

-- Cheat uji (dipanggil DebugService): anggap pemain pergi selama sekian detik.
function SalesService.debugAway(player: Player, seconds: number): Summary?
	SalesService.flush(player)
	local data = DataService.get(player)
	if data == nil then
		return nil
	end
	local since = os.time() - seconds
	for shopType in data.shops do
		DataService.setValue(player, { "shops", shopType, "lastSimTime" }, since)
	end
	return processOffline(player)
end

function SalesService.Start()
	DataService.profileLoaded:connect(processOffline)
	DataService.profileReleasing:connect(SalesService.flush)
	-- Data yang sudah terlanjur dimuat sebelum service ini mulai.
	for _, player in Players:GetPlayers() do
		processOffline(player)
	end

	task.spawn(function()
		while true do
			task.wait(Game.SALES.ONLINE_TICK_SECONDS)
			for _, player in Players:GetPlayers() do
				-- Thread terpisah: kegagalan satu pemain tidak menghentikan yang lain.
				task.spawn(SalesService.flush, player)
			end
		end
	end)
end

return SalesService
