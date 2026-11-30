--!strict
-- Konstanta global: batas, timer, cooldown. Sumber angka: docs/GDD.md.

local Game = {}

Game.DATA = {
	VERSION = 2,
	STORE_NAME = "PlayerData",
	STUDIO_STORE_NAME = "PlayerData_Studio", -- GDD 5.3
	KEY_PREFIX = "Player_",
}

-- Pesan untuk pemain.
Game.MESSAGES = {
	DATA_LOAD_FAILED = "Data kamu gagal dimuat. Silakan masuk lagi.",
	DATA_SESSION_ENDED = "Data kamu dipakai di server lain. Silakan masuk lagi.",
	PLOT_EMPTY = "Plot kosong",
	PLOT_OWNER = "Jalan milik %s", -- %s = nama tampilan pemain
	HUD_COINS = "%s koin",
	HUD_LEVEL = "Level %d",
	HUD_LOADING = "...",
	STOCK_ORDERED = "Pesanan %s sedang dikirim.", -- %s = nama produk
	STOCK_CLAIMED = "+%d %s masuk gudang.",
	STOCK_UNLOCKED = "%s sekarang bisa dipesan.",
	OFFLINE_SUMMARY = "Selama kamu pergi: terjual %d barang, +%d koin",
	OFFLINE_TITLE = "Selamat datang kembali!",
	BUTTON_OK = "Oke",
	BUTTON_CLOSE = "X",
	BUTTON_CLAIM = "Terima",
	PROMPT_MANAGE = "Kelola Toko",
	TRUCK_NAME = "Truk Pengiriman",
	TRUCK_ARRIVED = "Truk tiba!",
	SHOP_TITLE = "%s · Level %d", -- nama toko, level
	SHOP_RATING = "%s %d · Beauty %d", -- bintang, rating, beauty
	SHOP_TRUCKS = "Truk dipakai: %d/%d",
	SHOP_DELIVERY_WAITING = "%d %s · tiba %s",
	SHOP_DELIVERY_READY = "%d %s sudah tiba!",
	SHOP_STOCK = "Stok %d/%d · harga jual %d koin",
	SHOP_PENDING = " · +%d di jalan",
	SHOP_ORDER = "Pesan %d (%d koin)",
	SHOP_UNLOCK = "Buka (%d koin)",
	SHOP_NEED_LEVEL = "Butuh toko level %d",
	SHOP_NO_DEMAND = "Belum ada pelanggan yang menginginkan ini.",
	HUD_STOCK = "Stok %d · habis ±%s", -- jumlah, perkiraan lama
	HUD_STOCK_IDLE = "Stok %d",
	HUD_STOCK_EMPTY = "Stok habis!",
	DURATION_UNDER_MINUTE = "<1 mnt",
	DURATION_MINUTES = "%d mnt",
	DURATION_HOURS = "%d jam %d mnt",
}

-- Pesan untuk permintaan yang ditolak. Alasan tanpa pesan (permintaan tidak wajar) diabaikan diam-diam.
Game.STOCK_ERRORS = {
	PRODUCT_LOCKED = "Produk ini belum dibuka.",
	ALREADY_UNLOCKED = "Produk ini sudah dibuka.",
	SHOP_LEVEL_TOO_LOW = "Level tokomu belum cukup.",
	NOT_ENOUGH_COINS = "Koin tidak cukup.",
	NO_TRUCK = "Semua truk sedang dipakai.",
	OVER_CAPACITY = "Gudang tidak cukup untuk pesanan sebanyak itu.",
	NO_DELIVERY = "Kiriman itu tidak ada.",
	NOT_ARRIVED = "Truk belum tiba.",
}

-- Jaringan (GDD Bagian 9).
Game.NET = {
	VIOLATION_LOG_EVERY = 10, -- catat setiap sekian pelanggaran per pemain per remote
}

-- Batas per pemain per remote: maxCalls aksi setiap windowSeconds. Wajib untuk semua remote C->S.
Game.RATE_LIMITS = {
	GetSnapshot = { maxCalls = 1, windowSeconds = 5 },
	OrderStock = { maxCalls = 5, windowSeconds = 1 },
	ClaimDelivery = { maxCalls = 5, windowSeconds = 1 },
	UnlockProduct = { maxCalls = 2, windowSeconds = 1 },
	ClickHeart = { maxCalls = 5, windowSeconds = 1 },
	ServeStart = { maxCalls = 1, windowSeconds = 1 },
	ServeStop = { maxCalls = 1, windowSeconds = 1 },
	ServePick = { maxCalls = 5, windowSeconds = 1 },
	ServeGive = { maxCalls = 3, windowSeconds = 1 },
	Craft = { maxCalls = 2, windowSeconds = 1 },
	UpgradeShop = { maxCalls = 1, windowSeconds = 1 },
	BuildShop = { maxCalls = 1, windowSeconds = 1 },
	ReplaceShop = { maxCalls = 1, windowSeconds = 1 },
	UnlockSlot = { maxCalls = 1, windowSeconds = 1 },
	BuyDecoration = { maxCalls = 2, windowSeconds = 1 },
	PlaceDecoration = { maxCalls = 4, windowSeconds = 1 },
	RemoveDecoration = { maxCalls = 4, windowSeconds = 1 },
	TradeRequest = { maxCalls = 1, windowSeconds = 1 },
	TradeRespond = { maxCalls = 1, windowSeconds = 1 },
	TradeAction = { maxCalls = 5, windowSeconds = 1 },
	MarketPost = { maxCalls = 1, windowSeconds = 1 },
	MarketRemove = { maxCalls = 1, windowSeconds = 1 },
	ClaimMission = { maxCalls = 2, windowSeconds = 1 },
	TutorialAdvance = { maxCalls = 2, windowSeconds = 1 },
}

-- Nilai awal pemain baru (GDD Bagian 7).
Game.NEW_PLAYER = {
	COINS = 500,
	XP = 0,
	LEVEL = 1,
	UNLOCKED_SLOTS = 1,
	SHOP_TYPE = "bakery",
	SHOP_LEVEL = 1,
	PRODUCT_ID = "bread_white",
	CUSTOMER_ID = "bakery_c1",
	CUSTOMER_LEVEL = 1,
	TRUCKS = 1,
	TUTORIAL_STEP = 0,
	MUSIC = true,
	SFX = true,
}

-- Ukuran & susunan map dalam stud (GDD 8.1).
Game.MAP = {
	MAX_PLAYERS = 8,
	PLOT_COUNT = 8,
	PLOT_COLUMNS = 2,
	PLOT_ROWS = 4,
	SLOTS_PER_PLOT = 6,
	SLOT_SIZE = 24,
	SLOT_GAP = 4,
	BUILDING_DEPTH = 16,
	DECOR_DEPTH = 8,
	STREET_WIDTH = 40, -- jalan di antara plot yang berhadapan
	ROW_GAP = 40, -- jarak antara baris 2 dan 3
	COLUMN_GAP = 48, -- tempat Papan Pasar
	DECOR_GRID = 2, -- GDD 8.14
	SURFACE_Y = 0.2, -- tinggi permukaan petak dan jalan
	SPAWN_DISTANCE = 8, -- jarak titik muncul dari tepi depan plot
	SPAWN_LIFT = 4, -- tinggi saat memindahkan karakter yang sudah ada
}

-- Interaksi dengan bangunan toko (GDD 8.3).
Game.SHOP = {
	PROMPT_TAG = "ShopPrompt",
	PROMPT_DISTANCE = 12,
}

-- Truk pengiriman, hanya tampilan di client (GDD 8.3).
Game.TRUCK = {
	LANE_OFFSET = 6, -- jarak jalur truk dari tepi depan plot
	ENTRY_MARGIN = 6, -- truk muncul sejauh ini di luar ujung kanan plot
	PARK_SPACING = 10, -- jarak antartruk yang menuju toko yang sama
	PROMPT_DISTANCE = 12,
}

-- Penjualan otomatis & offline (GDD 8.4).
Game.SALES = {
	BASE_SALES_PER_HOUR = 60,
	LEVEL_BONUS = 0.1,
	ONLINE_TICK_SECONDS = 10,
	OFFLINE_CAP_HOURS = 8,
	OFFLINE_MULTIPLIER = 0.6,
	MAX_DECOR_NPCS_PER_SHOP = 3,
	HEART_MIN_SECONDS = 20,
	HEART_MAX_SECONDS = 40,
}

-- Rekomendasi & level pelanggan (GDD 8.5).
Game.CUSTOMERS = {
	MAX_LEVEL = 4,
	-- Indeks = level sekarang, nilai = rekomendasi untuk naik satu level.
	RECOMMENDATIONS_TO_NEXT = { 5, 15, 40 },
}

-- Rating & popularitas (GDD 8.6).
Game.RATING = {
	RECENT_VISITS = 50,
	EMPTY_RATING = 75, -- toko yang belum punya kunjungan
	MAX_RATING = 100,
	STAR_COUNT = 5,
	HAPPINESS = {
		FAST_SERVE = 100,
		NORMAL_SERVE = 85,
		AUTO_SALE = 75,
		OUT_OF_STOCK = 20,
		LOST_PATIENCE = 10,
	},
	POPULARITY_BASE = 0.5,
	POPULARITY_RATING_DIVISOR = 100,
	POPULARITY_BEAUTY_DIVISOR = 400,
	POPULARITY_BEAUTY_CAP = 0.5,
	POPULARITY_MIN = 0.5,
	POPULARITY_MAX = 2,
}

-- Mode layani manual (GDD 8.7).
Game.SERVE = {
	MANUAL_MULTIPLIER = 2,
	SPAWN_MIN_SECONDS = 4, -- dibagi popularitas
	SPAWN_MAX_SECONDS = 7,
	QUEUE_MAX = 4,
	PATIENCE_SECONDS = 20,
	TIP_MAX_FRACTION = 0.5,
	COMBO_STEP = 0.05,
	COMBO_MAX = 10,
	AFK_TIMEOUT_SECONDS = 60,
	EXIT_DISTANCE = 25,
	GIVE_DISTANCE = 12,
}

Game.RUSH = {
	MIN_SERVE_SECONDS = 180,
	CHANCE_PER_MINUTE = 0.3,
	COOLDOWN_SECONDS = 480,
	DURATION_SECONDS = 60,
	SPAWN_MIN_SECONDS = 1.5,
	SPAWN_MAX_SECONDS = 2.5,
	QUEUE_MAX = 6,
	REWARD_MULTIPLIER = 1.25,
}

-- Pelanggan VIP (GDD 8.8).
Game.VIP = {
	BASE_CHANCE = 0.02,
	CHANCE_PER_BEAUTY_STEP = 0.005,
	BEAUTY_STEP = 20,
	MAX_CHANCE = 0.05,
	MAX_ACTIVE = 1,
	COOLDOWN_SECONDS = 180,
	MIN_ITEMS = 2,
	MAX_ITEMS = 3,
	PATIENCE_SECONDS = 35,
	COIN_MULTIPLIER = 5,
	XP_MULTIPLIER = 3,
}

-- Trading (GDD 8.12).
Game.TRADE = {
	MIN_LEVEL = 5,
	MIN_PLAYTIME_SECONDS = 3600,
	MAX_ITEM_TYPES = 8,
	READY_LOCK_SECONDS = 3,
	REQUEST_COOLDOWN_SECONDS = 10,
	HISTORY_MAX = 50,
}

-- Papan Pasar (GDD 8.13).
Game.MARKET = {
	MAX_LISTINGS_PER_PLAYER = 3,
}

-- Misi (GDD 8.15).
Game.MISSIONS = {
	DAILY_COUNT = 3,
}

return Game
