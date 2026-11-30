--!strict
-- Uji modul shared (M1 tahap 1). Jalankan lewat MCP execute_luau pada DataModel Edit.
-- Folder Shared disalin dulu supaya yang diuji selalu isi terbaru (bukan cache require).

local shared_ = game:GetService("ReplicatedStorage"):WaitForChild("Shared"):Clone() :: any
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

load(shared_.Types)
local Game = load(shared_.Config.Game)
local Shops = load(shared_.Config.Shops)
local Products = load(shared_.Config.Products)
local Materials = load(shared_.Config.Materials)
local Drops = load(shared_.Config.Drops)
local Upgrades = load(shared_.Config.Upgrades)
local Progression = load(shared_.Config.Progression)
local Format = load(shared_.Util.Format)
local RateLimiter = load(shared_.Util.RateLimiter)
local Signal = load(shared_.Util.Signal)

-- Format.number
local numberCases = {
	{ 0, "0" },
	{ 950, "950" },
	{ 999, "999" },
	{ 1000, "1K" },
	{ 1200, "1.2K" },
	{ 1999, "1.9K" },
	{ 999999, "999.9K" },
	{ 1000000, "1M" },
	{ 2500000000, "2.5B" },
	{ -1500, "-1.5K" },
	{ -0.4, "0" },
}
for _, case in numberCases do
	local result = Format.number(case[1])
	check(`number({case[1]}) = {result}, harusnya {case[2]}`, result == case[2])
end

-- Format.time
local timeCases = {
	{ -5, "00:00" },
	{ 0, "00:00" },
	{ 0.5, "00:01" },
	{ 30, "00:30" },
	{ 150, "02:30" },
	{ 3599, "59:59" },
	{ 3600, "1:00:00" },
	{ 7325, "2:02:05" },
}
for _, case in timeCases do
	local result = Format.time(case[1])
	check(`time({case[1]}) = {result}, harusnya {case[2]}`, result == case[2])
end

-- RateLimiter dengan jam palsu
local fakeTime = 100
local limiter = RateLimiter.new(2, 1, function()
	return fakeTime
end)
check("limiter: aksi 1 diizinkan", limiter:check("a"))
check("limiter: aksi 2 diizinkan", limiter:check("a"))
check("limiter: aksi 3 ditolak", not limiter:check("a"))
check("limiter: kunci lain terpisah", limiter:check("b"))
fakeTime = 100.5
check("limiter: masih ditolak sebelum jendela lewat", not limiter:check("a"))
fakeTime = 101
check("limiter: diizinkan setelah jendela lewat", limiter:check("a"))
limiter:check("a")
limiter:reset("a")
check("limiter: reset mengosongkan riwayat", limiter:check("a"))
check("limiter: jam server bawaan bekerja", RateLimiter.new(1, 5):check("a"))

-- Signal
local signal = Signal.new()
local total, onceCount = 0, 0
local connection = signal:connect(function(amount)
	total += amount
end)
signal:once(function()
	onceCount += 1
end)
signal:fire(5)
signal:fire(5)
check("signal: connect menerima setiap fire", total == 10)
check("signal: once hanya sekali", onceCount == 1)
connection:disconnect()
connection:disconnect()
signal:fire(5)
check("signal: disconnect menghentikan callback", total == 10 and not connection.connected)

local order = 0
local second
signal:connect(function()
	second:disconnect()
end)
second = signal:connect(function()
	order += 1
end)
signal:fire()
check("signal: callback yang diputus saat fire tidak jalan", order == 0)
signal:disconnectAll()
signal:fire()
check("signal: disconnectAll", order == 0 and not second.connected)

-- Konsistensi Config
local map = Game.MAP
check("map: 8 plot = kolom x baris", map.PLOT_COLUMNS * map.PLOT_ROWS == map.PLOT_COUNT)
check("map: lebar plot 164", map.SLOTS_PER_PLOT * map.SLOT_SIZE + (map.SLOTS_PER_PLOT - 1) * map.SLOT_GAP == 164)
check("map: kedalaman petak", map.BUILDING_DEPTH + map.DECOR_DEPTH == map.SLOT_SIZE)
check("map: total lebar 376", 2 * 164 + map.COLUMN_GAP == 376)
check("map: total panjang 216", 4 * map.SLOT_SIZE + 2 * map.STREET_WIDTH + map.ROW_GAP == 216)

local shopCount = 0
local orders: { [number]: boolean } = {}
for shopType, shop in Shops.LIST do
	shopCount += 1
	orders[shop.order] = true
	check(`{shopType}: keluarga material ada`, Materials.FAMILY_NAMES[shop.materialFamily] ~= nil)
	check(`{shopType}: punya 2 mitra`, #shop.partnerFamilies == 2)
	for _, family in shop.partnerFamilies do
		check(
			`{shopType}: mitra {family} valid`,
			Materials.FAMILY_NAMES[family] ~= nil and family ~= shop.materialFamily
		)
	end
end
check("toko: ada 9", shopCount == 9)
for index = 1, 9 do
	check(`toko: urutan {index} ada`, orders[index] == true)
end
check("toko: biaya bangun Kafe 2000", Shops.BUILD_COST_BASE * Shops.LIST.cafe.order ^ 2 == 2000)
check("toko: 10 level", #Shops.LEVELS == Shops.MAX_LEVEL)
for _, pair in Shops.SYNERGY_PAIRS do
	check(`sinergi {pair[1]}-{pair[2]} valid`, Shops.LIST[pair[1]] ~= nil and Shops.LIST[pair[2]] ~= nil)
end

local productCount = 0
for _ in Products.LIST do
	productCount += 1
end
check("produk: 6 produk roti", productCount == 6 and #Products.BY_SHOP.bakery == 6)
for _, productId in Products.BY_SHOP.bakery do
	local product = Products.LIST[productId]
	check(`produk {productId} terdaftar`, product ~= nil and product.shopType == "bakery")
	check(`produk {productId} untung`, product ~= nil and product.sellPrice * product.batchSize > product.batchCost)
end

local materialCount = 0
for _ in Materials.LIST do
	materialCount += 1
end
check("material: 36 jenis", materialCount == 36)
check("material: wheat_r", Materials.LIST.wheat_r.displayName == "Gandum Pilihan")

local normalTotal, vipTotal = 0, 0
for _, rarity in Materials.RARITIES do
	normalTotal += Drops.NORMAL_WEIGHTS[rarity]
	vipTotal += Drops.VIP_WEIGHTS[rarity]
end
check("drop: total bobot normal 100", normalTotal == 100)
check("drop: total bobot VIP 100", vipTotal == 100)

for level = 2, Shops.MAX_LEVEL do
	check(`upgrade level {level} ada`, Upgrades.BY_TARGET_LEVEL[level] ~= nil)
end

check("petak: 6 syarat", #Progression.SLOTS == map.SLOTS_PER_PLOT)
for index = 2, #Progression.SLOTS do
	local slot, previous = Progression.SLOTS[index], Progression.SLOTS[index - 1]
	check(
		`petak {index}: syarat naik`,
		slot.playerLevel > previous.playerLevel
			and slot.coinCost > previous.coinCost
			and slot.previousShopLevel > previous.previousShopLevel
	)
end

local start = Game.NEW_PLAYER
check("awal: toko ada", Shops.LIST[start.SHOP_TYPE] ~= nil)
check("awal: produk ada dan gratis", Products.LIST[start.PRODUCT_ID].unlockCost == 0)

shared_:Destroy()

local report = `LULUS: {passed}, GAGAL: {#failures}`
if #failures > 0 then
	report ..= "\n- " .. table.concat(failures, "\n- ")
end
return report
