--!strict
-- Tipe data bersama (skema data pemain, GDD Bagian 7).
-- Hanya berisi angka, teks, dan tabel. Jangan menyimpan Instance di data.

export type Rarity = "C" | "R" | "E" | "L"

export type Delivery = {
	productId: string,
	quantity: number,
	arriveAt: number, -- os.time()
}

export type CustomerState = {
	unlocked: boolean,
	level: number,
	recommendations: number,
}

export type PlacedDecoration = {
	decoId: string,
	x: number,
	z: number,
	rot: number,
}

export type ShopStats = {
	soldToday: number,
	revenueToday: number,
	statDate: string,
}

export type ShopState = {
	shopType: string,
	level: number, -- 1..10
	stock: { [string]: number }, -- productId -> unit
	unlockedProducts: { [string]: true },
	deliveries: { Delivery }, -- maksimal sebanyak jumlah truk
	trucks: number,
	lastSimTime: number, -- untuk simulasi offline
	salesCarry: number, -- sisa pecahan penjualan (0..1)
	decorations: { PlacedDecoration },
	customers: { [string]: CustomerState },
	recentHappiness: { number }, -- buffer bergulir untuk rating
	stats: ShopStats,
}

export type StreetState = {
	unlockedSlots: number, -- 1..6
	slots: { [number]: string? }, -- nomor petak -> shopType
}

export type DropState = {
	pityEpic: number,
	pityLegendary: number,
	dailyCount: number,
	dailyDate: string, -- "2026-11-29" (UTC)
}

export type VipState = {
	lastSpawnAt: number,
	servedTotal: number,
}

export type DailyMission = {
	id: string,
	progress: number,
	claimed: boolean,
}

export type MissionState = {
	daily: { DailyMission },
	dailyDate: string,
	chainIndex: number,
}

export type TradeSummary = {
	tradeId: string,
	at: number,
	partnerId: number,
}

export type Settings = {
	music: boolean,
	sfx: boolean,
}

export type PlayerData = {
	version: number,
	coins: number,
	xp: number,
	level: number,
	playtimeSeconds: number,
	lastLogout: number,
	street: StreetState,
	shops: { [string]: ShopState }, -- shopType -> state (progres tetap tersimpan walau dicopot)
	inventory: { [string]: number }, -- materialId -> jumlah
	ownedDecorations: { [string]: number }, -- decoId -> jumlah belum dipasang
	drops: DropState,
	vip: VipState,
	missions: MissionState,
	tradeHistory: { TradeSummary },
	tutorialStep: number,
	settings: Settings,
}

return nil
