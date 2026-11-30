--!strict
-- Memuat, menyimpan, dan menyinkronkan data pemain (GDD 5.3 dan Bagian 7).
-- Penyimpanan berkala dan saat server tutup (BindToClose) ditangani oleh ProfileStore.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = require(ReplicatedStorage.Shared.Config.Game)
local DataPath = require(ReplicatedStorage.Shared.Logic.DataPath)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)
local Types = require(ReplicatedStorage.Shared.Types)
local NetService = require(script.Parent.NetService)

-- Mengubah data dari versi N ke N + 1. Indeks = versi asal.
export type Migrations = { [number]: (data: any) -> () }

local DataService = {}

-- (player, data) setelah data siap dipakai.
DataService.profileLoaded = Signal.new()
-- (player) saat pemain keluar, selagi datanya masih bisa dibaca dan diubah.
DataService.profileReleasing = Signal.new()

local MIGRATIONS: Migrations = {
	-- 1 -> 2: setiap toko menyimpan sisa pecahan penjualan.
	[1] = function(data: any)
		for _, shop in data.shops do
			shop.salesCarry = shop.salesCarry or 0
		end
	end,
}

local store: any = nil
local profiles: { [Player]: any } = {}

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, child in value do
		copy[key] = deepCopy(child)
	end
	return copy
end

-- Data pemain baru (GDD Bagian 7).
function DataService.createDefaultData(): Types.PlayerData
	local start = Game.NEW_PLAYER
	return {
		version = Game.DATA.VERSION,
		coins = start.COINS,
		xp = start.XP,
		level = start.LEVEL,
		playtimeSeconds = 0,
		lastLogout = 0,
		street = {
			unlockedSlots = start.UNLOCKED_SLOTS,
			slots = { [1] = start.SHOP_TYPE },
		},
		shops = {
			[start.SHOP_TYPE] = {
				shopType = start.SHOP_TYPE,
				level = start.SHOP_LEVEL,
				stock = {},
				unlockedProducts = { [start.PRODUCT_ID] = true :: true },
				deliveries = {},
				trucks = start.TRUCKS,
				lastSimTime = 0, -- diisi waktu server saat pertama dimuat
				salesCarry = 0,
				decorations = {},
				customers = {
					[start.CUSTOMER_ID] = { unlocked = true, level = start.CUSTOMER_LEVEL, recommendations = 0 },
				},
				recentHappiness = {},
				stats = { soldToday = 0, revenueToday = 0, statDate = "" },
			},
		},
		inventory = {},
		ownedDecorations = {},
		drops = { pityEpic = 0, pityLegendary = 0, dailyCount = 0, dailyDate = "" },
		vip = { lastSpawnAt = 0, servedTotal = 0 },
		missions = { daily = {}, dailyDate = "", chainIndex = 1 },
		tradeHistory = {},
		tutorialStep = start.TUTORIAL_STEP,
		settings = { music = start.MUSIC, sfx = start.SFX },
	}
end

-- Mengembalikan salinan data yang sudah sesuai versi terbaru, atau nil jika tidak bisa.
-- Data asli tidak diubah, jadi kegagalan migrasi tidak merusak simpanan.
-- Parameter targetVersion dan migrations hanya untuk pengujian.
function DataService.migrate(data: any, targetVersion: number?, migrations: Migrations?): any
	local target: number = targetVersion or Game.DATA.VERSION
	local steps: Migrations = migrations or MIGRATIONS

	if type(data) ~= "table" or type(data.version) ~= "number" or data.version > target then
		return nil
	end

	local result = deepCopy(data)
	while result.version < target do
		local version: number = result.version
		local step = steps[version]
		if step == nil then
			return nil
		end

		local ok, err = pcall(step, result)
		if not ok then
			warn(`[DataService] Migrasi dari versi {version} gagal: {err}`)
			return nil
		end
		result.version = version + 1
	end

	return result
end

-- Data pemain yang aktif, atau nil jika belum dimuat. Jangan yield di antara membaca dan mengubahnya.
function DataService.get(player: Player): Types.PlayerData?
	local profile = profiles[player]
	if profile == nil or not profile:IsActive() then
		return nil
	end
	return profile.Data
end

-- Mengubah satu nilai lalu mengirim perubahannya ke pemilik data.
-- Pemanggil bertanggung jawab memvalidasi nilainya.
function DataService.setValue(player: Player, path: { string }, value: any): boolean
	local data = DataService.get(player)
	if data == nil or not DataPath.set(data, path, value) then
		return false
	end
	NetService.fireClient(player, "DataSync", { path = path, value = value })
	return true
end

local function onPlayerAdded(player: Player)
	local key = Game.DATA.KEY_PREFIX .. player.UserId

	local ok, profile = pcall(function()
		return store:StartSessionAsync(key, {
			Cancel = function()
				return player.Parent ~= Players
			end,
		})
	end)

	if not ok or profile == nil then
		if not ok then
			warn(`[DataService] Gagal memuat {key}: {profile}`)
		end
		player:Kick(Game.MESSAGES.DATA_LOAD_FAILED)
		return
	end

	profile:AddUserId(player.UserId)

	local migrated = DataService.migrate(profile.Data)
	if migrated == nil then
		warn(`[DataService] Data {key} tidak bisa dimigrasi`)
		profile:EndSession()
		player:Kick(Game.MESSAGES.DATA_LOAD_FAILED)
		return
	end
	profile.Data = migrated
	profile:Reconcile()

	local data: Types.PlayerData = profile.Data
	local now = os.time()
	for _, shop in data.shops do
		if shop.lastSimTime == 0 then
			shop.lastSimTime = now
		end
	end

	-- Waktu bermain ditambahkan setiap kali akan disimpan.
	local countedUntil = now
	profile.OnSave:Connect(function()
		local current = os.time()
		profile.Data.playtimeSeconds += current - countedUntil
		countedUntil = current
	end)
	profile.OnLastSave:Connect(function()
		profile.Data.lastLogout = os.time()
	end)
	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick(Game.MESSAGES.DATA_SESSION_ENDED)
	end)

	if player.Parent ~= Players then
		profile:EndSession()
		return
	end

	profiles[player] = profile
	print(
		`[DataService] {player.Name}: data dimuat (koin {data.coins}, level {data.level}, sesi ke-{profile.SessionLoadCount})`
	)

	NetService.fireClient(player, "DataSync", { path = {}, value = data })
	DataService.profileLoaded:fire(player, data)
end

local function onPlayerRemoving(player: Player)
	local profile = profiles[player]
	if profile == nil then
		return
	end
	DataService.profileReleasing:fire(player)
	profile:EndSession()
end

-- Permintaan client: menunggu sampai datanya siap.
local function onGetSnapshot(player: Player): Types.PlayerData?
	while player.Parent == Players do
		local data = DataService.get(player)
		if data ~= nil then
			return data
		end
		task.wait()
	end
	return nil
end

function DataService.Init()
	-- Dimuat di sini supaya skrip uji bisa require modul ini tanpa menyentuh DataStore.
	local ProfileStore = (require :: any)(ReplicatedStorage.Packages.ProfileStore)
	local storeName = if RunService:IsStudio() then Game.DATA.STUDIO_STORE_NAME else Game.DATA.STORE_NAME
	store = ProfileStore.New(storeName, DataService.createDefaultData())
end

function DataService.Start()
	NetService.onFunction("GetSnapshot", onGetSnapshot)

	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return DataService
