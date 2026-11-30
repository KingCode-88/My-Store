# GDD & Rencana Pengembangan — "My Shops" Remake (Roblox)

> Dokumen ini adalah **sumber kebenaran** proyek. Claude Code wajib membaca bagian yang relevan sebelum menulis kode.
> Semua angka di sini adalah **nilai awal untuk balancing**, bukan angka final. Simpan semuanya di modul `Config`, jangan ditulis langsung di dalam logika.
>
> Versi dokumen: 1.0 · Bahasa kode: Luau (`--!strict`) · Bahasa UI game: Indonesia (bisa ditambah Inggris nanti)

---

## Daftar Isi
1. Ringkasan Game
2. Pilar Desain
3. Core Loop
4. Lingkungan Kerja (Claude Code + Roblox Studio)
5. Arsitektur Teknis
6. Struktur Proyek
7. Skema Data Pemain
8. Spesifikasi Sistem
   - 8.1 Jalan & Plot
   - 8.2 Toko
   - 8.3 Produk, Stok & Truk Pengiriman
   - 8.4 Penjualan Otomatis & Offline
   - 8.5 Pelanggan, Hati & Pohon Unlock
   - 8.6 Rating, Popularitas & Beauty
   - 8.7 Mode Layani Manual (+ Rush Hour)
   - 8.8 Pelanggan VIP
   - 8.9 Material & Sistem Drop
   - 8.10 Crafting
   - 8.11 Upgrade Toko
   - 8.12 Trading
   - 8.13 Papan Pasar
   - 8.14 Dekorasi
   - 8.15 Telepon: Misi & Berita Kota (Tren Harian)
   - 8.16 Level, XP & Ekonomi
   - 8.17 Tutorial (10 menit pertama)
9. Daftar Remote (Jaringan)
10. UI / Layar
11. Monetisasi & Kebijakan Roblox
12. Checklist Keamanan
13. Roadmap Step by Step (Milestone)
14. Cara Kerja dengan Claude Code
15. Testing & QA
16. Keputusan yang Masih Terbuka
17. Log Keputusan

---

## 1. Ringkasan Game

**Genre:** Tycoon / simulasi bisnis toko, multiplayer.
**Inspirasi:** *My Shops* (Pretty Simple, Facebook, 2010).
**Premis:** Pemain mengelola **satu jalan belanja** berisi beberapa toko. Toko berjualan otomatis saat pemain tidak ada. Saat pemain online, ia bisa **melayani pelanggan secara manual** untuk hasil lebih besar dan peluang mendapat **material langka**. Material dipakai untuk upgrade bangunan dan bisa **ditukar dengan pemain lain**.

**Yang dipertahankan dari game asli:**
- Satu jalan berisi banyak toko, dimulai dari Toko Roti.
- Pesan barang lewat truk dengan timer, dan truk harus "diterima" pemain.
- Stok habis seiring waktu berdasarkan popularitas.
- Pelanggan dengan balon pikiran, hati yang bisa diklik, level pelanggan, dan pohon unlock ("piramida").
- Pelanggan pemilih, pelanggan elit yang butuh Beauty tinggi, dan rating rata-rata kebahagiaan.
- Dekorasi eksterior yang menaikkan Beauty, telepon berisi misi, statistik harian.

**Yang baru (pembeda versi Roblox):**
- Mode layani manual + Rush Hour.
- Pelanggan VIP acak.
- Material dengan kelangkaan, crafting, dan upgrade berbasis material.
- Trading antar pemain + Papan Pasar.
- Tren harian dan sinergi antar toko.

---

## 2. Pilar Desain

1. **Online lebih seru daripada offline.** Mode otomatis menjaga progres, mode manual memberi hasil terbaik dan satu-satunya sumber drop.
2. **Selalu ada tujuan dekat.** UI selalu menampilkan 2–3 target berikutnya yang hampir tercapai.
3. **Keputusan, bukan sekadar klik.** Stok apa yang dipesan, pelanggan mana yang dibuka, toko apa yang dipasang di petak terbatas.
4. **Ekonomi pemain yang sehat.** Pemain *butuh* berdagang, item terus terbuang (sink), dan tidak ada item yang bisa dibeli dengan Robux.
5. **Ramah pemain anak dan mobile.** Kontrol sederhana (ProximityPrompt/tap), trading aman, tanpa teks bebas yang tidak difilter.

---

## 3. Core Loop

```
Pesan barang (truk) ─► Tunggu & terima kiriman ─► Toko berjualan
        ▲                                             │
        │                     ┌───────────────────────┤
        │                     ▼                       ▼
        │             Mode OTOMATIS             Mode MANUAL (online)
        │             koin + hati                koin x2 + tip + combo
        │                                        + DROP material (+VIP)
        │                     │                       │
        │                     ▼                       ▼
        │           Rekomendasi pelanggan     Inventori material
        │           → buka pelanggan baru     → crafting / TRADING
        │                     │                       │
        └──── XP, Level, Koin ◄──── Upgrade toko, dekorasi, toko baru
```

**Loop sesi (5–15 menit):** terima truk → pesan ulang → layani manual beberapa gelombang → ambil misi telepon → upgrade/dekor → cek Papan Pasar.
**Loop harian:** misi harian, tren baru, batas drop harian di-reset.
**Loop jangka panjang:** buka petak & toko baru → toko level 10 → kosmetik Legendary → (nanti) prestige ke kota baru.

---

## 4. Lingkungan Kerja (Claude Code + Roblox Studio)

### 4.1 Alat yang dipakai
| Alat | Fungsi |
|---|---|
| **Roblox Studio** | Membangun map/model, playtest, publish. |
| **Studio MCP Server (bawaan Studio)** | Menghubungkan Claude Code ke Studio: membaca struktur game, menjalankan Luau, mengontrol playtest. |
| **Rojo** | Sinkronisasi script dari folder lokal ke Studio. File lokal = sumber kebenaran untuk kode. |
| **Rokit** | Manajer versi alat (rojo, selene, stylua). |
| **Selene** | Linter Luau. |
| **StyLua** | Formatter Luau. |
| **Git** | Riwayat versi. Commit setiap selesai satu tugas. |
| **luau-lsp** (opsional, VS Code) | Autocomplete dan pengecekan tipe. |

### 4.2 Langkah setup (sekali saja)
1. Update Roblox Studio ke versi terbaru.
2. **Aktifkan MCP di Studio:** buka *Assistant Settings → MCP Servers*, nyalakan *Enable Studio as MCP server*, lalu gunakan **Quick connect** untuk **Claude Code**.
3. Install Rokit (lihat README di `github.com/rojo-rbx/rokit`), lalu di folder proyek jalankan:
   ```bash
   rokit init
   rokit add rojo-rbx/rojo
   rokit add Kampfkarren/selene
   rokit add JohnnyMorganz/StyLua
   rojo plugin install
   ```
4. Buat struktur folder sesuai Bagian 6, salin `CLAUDE.md` ke root proyek, dan salin dokumen ini ke `docs/GDD.md`.
5. `git init`, lalu commit awal.
6. Jalankan `rojo serve`, buka place di Studio, lalu klik *Connect* di plugin Rojo.
7. Di Studio: *Game Settings → Security*, nyalakan **Enable Studio Access to API Services** (untuk DataStore saat testing).
8. Buka terminal di folder proyek dan jalankan `claude`.

### 4.3 Pembagian kerja Rojo vs MCP
- **Kode (script/modul):** selalu ditulis sebagai file di `src/` dan disinkronkan lewat Rojo. **Jangan** mengedit script langsung di Studio, karena akan tertimpa oleh Rojo.
- **Map, model, part, UI visual:** dibangun di Studio (manual atau lewat MCP `execute_luau`). Simpan place file (`.rbxl`) secara rutin sebagai backup.
- **Playtest & debug:** lewat MCP (start/stop play, baca output) atau manual di Studio.
- UI sebaiknya dibuat lewat kode (modul UI di `src/client/UI`) supaya bisa dilacak Git. Template visual yang rumit boleh dibuat di Studio lalu disimpan di `ReplicatedStorage/Assets`.

---

## 5. Arsitektur Teknis

### 5.1 Prinsip
1. **Server-authoritative.** Semua koin, stok, material, XP, dan trading dihitung dan disimpan di server. Client hanya mengirim *niat* ("saya ingin memberi produk X ke pelanggan Y"), lalu server memvalidasi.
2. **Config-driven.** Semua angka (harga, timer, peluang drop, biaya upgrade) ada di `src/shared/Config/`. Logika tidak boleh menulis angka ajaib.
3. **Service (server) & Controller (client).** Setiap sistem punya satu modul dengan pola `Init()` lalu `Start()`.
4. **Logika murni dipisah.** Rumus (XP, drop roll, simulasi offline, kalkulasi upgrade) ditaruh di `src/shared/Logic/` sebagai fungsi murni, tanpa akses ke Instance, supaya mudah dites.
5. **State di server, visual di client.** Pelanggan NPC: server menyimpan state (antrean, keinginan, kesabaran), client yang merender model dan animasinya. Ini menghemat bandwidth dan menjaga game tetap lancar.
6. **`--!strict` di semua file**, dan tipe bersama ada di `src/shared/Types.luau`.

### 5.2 Bootstrap
- `src/server/Main.server.luau`: me-`require` semua modul di `Services/`, memanggil `Init()` pada semuanya, lalu `Start()` pada semuanya.
- `src/client/Main.client.luau`: hal yang sama untuk `Controllers/`.
- `Init()` hanya boleh menyiapkan state dan referensi. Koneksi event dan loop dimulai di `Start()`.

### 5.3 Penyimpanan data
- Gunakan **ProfileStore** (modul dari loleris, penerus ProfileService) untuk **session locking**. Ini penting supaya tidak ada duplikasi item saat trading atau saat pemain pindah server.
- Satu profil per pemain, kunci: `Player_<UserId>`.
- Nama penyimpanan dipisah: `PlayerData_Studio` saat `RunService:IsStudio()`, `PlayerData` di game yang sudah rilis, supaya data uji tidak tercampur dengan data asli.
- Kolom `version` + fungsi migrasi di `DataService` untuk setiap perubahan skema.
- Jangan pernah menyimpan Instance di data, hanya tabel/angka/string.

### 5.4 Jaringan
- Semua Remote dibuat oleh server dari daftar di `src/shared/Net/Remotes.luau` (lihat Bagian 9).
- Client → server: `RemoteEvent` untuk aksi, `RemoteFunction` untuk query. **Jangan** gunakan `InvokeClient`.
- Server → client: `RemoteEvent` untuk sinkronisasi state ("delta" data, misalnya `{coins = 1200}`).
- Setiap handler: validasi tipe argumen, cek rate limit per pemain per remote, cek kepemilikan dan jarak.

---

## 6. Struktur Proyek

```
myshops-roblox/
├── CLAUDE.md
├── default.project.json
├── rokit.toml
├── selene.toml
├── stylua.toml
├── docs/
│   ├── GDD.md                  ← dokumen ini
│   └── DECISIONS.md            ← log keputusan (lihat Bagian 17)
├── Packages/                   ← library pihak ketiga (ProfileStore, dll.)
├── tests/                      ← skrip uji, dijalankan lewat MCP execute_luau
├── tools/                      ← skrip pembangun map/model di Studio
└── src/
    ├── server/
    │   ├── Main.server.luau
    │   └── Services/
    │       ├── DataService.luau
    │       ├── NetService.luau          (membuat Remote + rate limit)
    │       ├── PlotService.luau
    │       ├── ShopService.luau
    │       ├── StockService.luau        (produk, pesanan, truk)
    │       ├── SalesService.luau        (penjualan otomatis + offline)
    │       ├── CustomerService.luau     (tipe pelanggan, hati, unlock, rating)
    │       ├── ServeService.luau        (mode manual, combo, rush hour)
    │       ├── VipService.luau
    │       ├── DropService.luau
    │       ├── InventoryService.luau
    │       ├── CraftService.luau
    │       ├── UpgradeService.luau
    │       ├── TradeService.luau
    │       ├── MarketBoardService.luau
    │       ├── DecorService.luau
    │       ├── MissionService.luau
    │       ├── TrendService.luau
    │       ├── ProgressionService.luau  (XP, level, koin)
    │       ├── TelemetryService.luau    (pembungkus AnalyticsService)
    │       └── DebugService.luau        (cheat admin, hanya aktif di Studio)
    ├── client/
    │   ├── Main.client.luau
    │   ├── Controllers/
    │   │   ├── DataController.luau      (cache data pemain di client)
    │   │   ├── CustomerVisualController.luau
    │   │   ├── ServeController.luau
    │   │   ├── PlacementController.luau
    │   │   └── ... (satu per sistem yang butuh input/visual)
    │   └── UI/
    │       ├── Theme.luau
    │       ├── Components/              (Button, Panel, ItemSlot, ProgressBar, ...)
    │       └── Screens/                 (Hud, ShopPanel, Inventory, Trade, Phone, ...)
    └── shared/
        ├── Types.luau
        ├── Config/
        │   ├── Game.luau        (konstanta global: cap offline, batas, cooldown)
        │   ├── Shops.luau
        │   ├── Products.luau
        │   ├── Customers.luau
        │   ├── Materials.luau
        │   ├── Drops.luau
        │   ├── Upgrades.luau
        │   ├── Decorations.luau
        │   ├── Missions.luau
        │   └── Progression.luau
        ├── Logic/               (fungsi murni, bisa dites)
        │   ├── DataPath.luau    (ubah data lewat jalur DataSync)
        │   ├── PlotLayout.luau  (posisi plot & petak)
        │   ├── StockRules.luau  (aturan pesan, terima, buka produk)
        │   ├── TruckPath.luau   (posisi truk di jalan)
        │   ├── XpCurve.luau
        │   ├── DropRoll.luau
        │   ├── OfflineSim.luau
        │   ├── UpgradeCost.luau
        │   └── Rating.luau
        ├── Net/
        │   └── Remotes.luau
        └── Util/
            ├── Signal.luau
            ├── RateLimiter.luau
            └── Format.luau      (format angka 1.2K, waktu 02:30)
```

**`default.project.json`:**
```json
{
  "name": "MyShopsRemake",
  "tree": {
    "$className": "DataModel",
    "ReplicatedStorage": {
      "Shared": { "$path": "src/shared" },
      "Packages": { "$path": "Packages" }
    },
    "ServerScriptService": {
      "Server": { "$path": "src/server" }
    },
    "StarterPlayer": {
      "StarterPlayerScripts": {
        "Client": { "$path": "src/client" }
      }
    }
  }
}
```
> Catatan: `ReplicatedStorage/Assets` (model NPC, model toko, dekorasi) dan `Workspace` (map) dibuat di Studio dan **tidak** dikelola Rojo. Pastikan Rojo tidak menghapusnya: jangan tambahkan `$path` untuk service/folder tersebut. Untuk lebih aman, tambahkan `"$ignoreUnknownInstances": true` pada node `ReplicatedStorage`.

**Konvensi:**
- File & modul: `PascalCase`. Fungsi & variabel: `camelCase`. Konstanta config: `UPPER_SNAKE_CASE`.
- ID konten (produk, toko, material): `snake_case` string, misalnya `"bread_white"`, `"bakery"`, `"wheat_r"`.
- Teks yang tampil ke pemain disimpan di config (`displayName`), bukan ditulis langsung di logika.

---

## 7. Skema Data Pemain

```lua
-- src/shared/Types.luau (ringkas)
export type Rarity = "C" | "R" | "E" | "L"

export type Delivery = {
	productId: string,
	quantity: number,
	arriveAt: number,      -- os.time()
}

export type ShopState = {
	shopType: string,      -- "bakery"
	level: number,         -- 1..10
	stock: { [string]: number },          -- productId -> unit
	unlockedProducts: { [string]: true },
	deliveries: { Delivery },             -- maks = jumlah truk
	trucks: number,                       -- jumlah truk (upgrade)
	lastSimTime: number,                  -- untuk simulasi offline
	salesCarry: number,                   -- sisa pecahan penjualan (0..1), sejak data versi 2
	decorations: { { decoId: string, x: number, z: number, rot: number } },
	customers: { [string]: { unlocked: boolean, level: number, recommendations: number } },
	recentHappiness: { number },          -- buffer bergulir untuk rating (maks 50)
	stats: { soldToday: number, revenueToday: number, statDate: string },
}

export type PlayerData = {
	version: number,
	coins: number,
	xp: number,
	level: number,
	playtimeSeconds: number,
	lastLogout: number,
	street: {
		unlockedSlots: number,                -- 1..6
		slots: { [number]: string? },         -- nomor petak -> shopType
	},
	shops: { [string]: ShopState },          -- shopType -> state (progres tetap tersimpan walau dicopot)
	inventory: { [string]: number },         -- materialId -> jumlah
	ownedDecorations: { [string]: number },  -- decoId -> jumlah belum dipasang
	drops: {
		pityEpic: number,
		pityLegendary: number,
		dailyCount: number,
		dailyDate: string,                    -- "2026-11-29" (UTC)
	},
	vip: { lastSpawnAt: number, servedTotal: number },
	missions: { daily: { { id: string, progress: number, claimed: boolean } }, dailyDate: string, chainIndex: number },
	tradeHistory: { { tradeId: string, at: number, partnerId: number } }, -- maks 50 terakhir
	tutorialStep: number,
	settings: { music: boolean, sfx: boolean },
}
```

**Nilai awal pemain baru:** `coins = 500`, `level = 1`, `street.unlockedSlots = 1`, `slots[1] = "bakery"`, Bakery level 1 dengan produk `bread_white` terbuka dan pelanggan pertama (`bakery_c1`) terbuka, `trucks = 1`.

---

## 8. Spesifikasi Sistem

### 8.1 Jalan & Plot
- Satu server menampung **maks 8 pemain**, dengan **8 plot** di map. Setiap plot adalah sebuah jalan dengan **6 petak** bangunan berjajar.
- Saat pemain bergabung: `PlotService` memberi plot kosong, lalu membangun toko sesuai `street.slots`. Saat pemain keluar: plot dibersihkan dan dilepas.
- Pemain lain bisa berjalan ke jalan pemain lain (fitur kunjungan alami).
- **Ukuran & susunan map** (nilai awal, disimpan di `Config/Game.luau`):
  - Satu petak 24×24 stud: bangunan 24×16 di belakang, area dekorasi 24×8 di depan.
  - Enam petak berjajar dengan jarak 4 stud, jadi lebar satu plot 164 stud.
  - Plot disusun 2 kolom × 4 baris. Baris 1–2 saling berhadapan, begitu juga baris 3–4.
  - Lebar jalan di antara plot yang berhadapan 40 stud, jarak antara baris 2 dan 3 juga 40 stud, jarak antarkolom 48 stud (tempat Papan Pasar). Total sekitar 376×216 stud.
  - Saat masuk atau muncul kembali, karakter ditempatkan di depan plot miliknya (titik muncul 8 stud dari tepi depan plot, lewat `RespawnLocation`).
- **Struktur map di Workspace** (dibangun dengan `tools/BuildPlaceholderMap.luau`): `Map/Plots/Plot1..8`, masing-masing berisi `Slot1..6` (`BuildingPad`, `DecorPad`), `SpawnPoint`, dan `Sign` (papan nama pemilik). Plot 1–4 di kolom kiri (atas ke bawah), 5–8 di kolom kanan. Petak 1 berada di kiri orang yang menghadap bangunan.
- **Petak terbuka:**

| Petak | Level pemain | Biaya koin | Level minimal toko di petak sebelumnya |
|---|---|---|---|
| 1 | 1 | – | – |
| 2 | 5 | 1.000 | 2 |
| 3 | 7 | 5.000 | 3 |
| 4 | 12 | 20.000 | 4 |
| 5 | 16 | 60.000 | 5 |
| 6 | 20 | 150.000 | 6 |

- **Petak dibuka berurutan.** Membuka petak N mensyaratkan level pemain, koin, **dan** toko yang terpasang di petak N−1 sudah mencapai level minimal di tabel. Server menolak permintaan yang melompati urutan. Dengan begitu tidak ada petak kosong di tengah jalan.
- Petak yang sudah terbuka **tetap terbuka**, walaupun toko di petak sebelumnya kemudian diganti dengan toko berlevel lebih rendah.
- **Ganti toko di petak:** progres toko lama **tetap tersimpan** (di `shops`), tapi toko yang tidak terpasang tidak berjualan dan tidak menjatuhkan material. Ganti toko kena **cooldown 24 jam per petak** dan biaya 10% dari biaya petak. Tujuannya supaya pemain memilih spesialisasi (lihat 8.9), bukan sering gonta-ganti.

### 8.2 Toko
Ada 9 jenis toko, lebih banyak dari 6 petak, jadi setiap jalan pemain berbeda.

| shopType | Nama | Level buka | Keluarga material | Mitra upgrade (A, B) |
|---|---|---|---|---|
| `bakery` | Toko Roti | 1 | Gandum | Gula, Biji Kopi |
| `cafe` | Kafe | 5 | Biji Kopi | Gandum, Kelopak |
| `flower` | Toko Bunga | 5 | Kelopak | Kain, Gula |
| `pet` | Pet Shop | 7 | Tulang | Kelopak, Baut |
| `cake` | Toko Kue | 9 | Gula | Gandum, Permata |
| `toy` | Toko Mainan | 11 | Baut | Kain, Chip |
| `boutique` | Butik | 14 | Kain | Permata, Kelopak |
| `electronics` | Toko Elektronik | 17 | Chip | Baut, Biji Kopi |
| `jewelry` | Toko Perhiasan | 20 | Permata | Chip, Tulang |

> Catatan: pemain akan mencapai level 5 sekitar 20–30 menit pertama, supaya toko kedua cepat terbuka. Ini sengaja lebih cepat dari game asli, sesuai pilar "10 menit pertama harus cepat".

**Membuka toko baru:** biaya bangun = `500 × (urutan toko)²` koin (Kafe 2.000, Toko Bunga 4.500, ... diatur di `Config/Shops.luau`).

**Kapasitas per level toko:**

| Level toko | Kapasitas stok per produk | Jumlah truk | Slot dekorasi |
|---|---|---|---|
| 1 | 40 | 1 | 4 |
| 2 | 60 | 1 | 6 |
| 3 | 80 | 2 | 8 |
| 4 | 100 | 2 | 10 |
| 5 | 130 | 2 | 12 |
| 6 | 160 | 3 | 14 |
| 7 | 200 | 3 | 16 |
| 8 | 250 | 3 | 18 |
| 9 | 300 | 4 | 20 |
| 10 | 400 | 4 | 24 |

### 8.3 Produk, Stok & Truk Pengiriman
- Setiap toko punya 5–6 produk. Produk punya: `unlockShopLevel`, `unlockCost` (koin untuk membuka sekali), `batchSize`, `batchCost`, `deliverySeconds`, `sellPrice` (per unit), `xpPerSale`, `luxury` (bool).
- **Contoh Bakery:**

| productId | Nama | Lv toko | Buka | Batch | Biaya batch | Kirim | Harga/unit | XP/jual |
|---|---|---|---|---|---|---|---|---|
| `bread_white` | Roti Tawar | 1 | – | 20 | 40 | 30 dtk | 4 | 1 |
| `croissant` | Croissant | 1 | 100 | 20 | 80 | 2 mnt | 7 | 1 |
| `donut` | Donat | 2 | 400 | 25 | 150 | 5 mnt | 10 | 2 |
| `baguette` | Baguette | 4 | 1.500 | 25 | 300 | 15 mnt | 18 | 3 |
| `cheese_bread` | Roti Keju | 6 | 5.000 | 30 | 700 | 45 mnt | 35 | 5 |
| `royal_brioche` | Brioche Kerajaan (mewah) | 8 | 15.000 | 20 | 1.500 | 2 jam | 110 | 12 |

- **Alur pesanan:**
  1. Pemain membuka panel toko, lalu memilih produk dan jumlah batch.
  2. Server cek: produk terbuka, koin cukup, ada truk kosong, stok + pesanan ≤ kapasitas.
  3. Koin dipotong. `Delivery` ditambahkan dengan `arriveAt = now + deliverySeconds`.
  4. Truk tampil berjalan di jalan (visual client) dengan timer di atasnya. Pada v1 hanya pemilik yang melihat truknya. Truk masuk dari ujung kanan plot lalu parkir di depan tokonya (`shared/Logic/TruckPath`, model `ReplicatedStorage/Assets/Vehicles/Truck`).
  5. Saat tiba, truk **menunggu diterima** (tombol "Terima" / ProximityPrompt). Ini mekanik asli yang mendorong pemain kembali.
  6. Setelah diterima, stok bertambah dan truk kosong lagi.
- Memesan dan membuka produk hanya untuk toko yang sedang terpasang di jalan. Kiriman yang sudah dibayar tetap bisa diterima walaupun tokonya kemudian dicopot. Aturannya ada di `shared/Logic/StockRules`.
- Kiriman yang tiba saat pemain offline tetap menunggu sampai pemain masuk dan menerimanya.
- Meteran stok di HUD menampilkan jumlah stok dan **perkiraan jam habis** berdasarkan laju penjualan saat ini (seperti game asli).
- Panel toko dibuka lewat ProximityPrompt **"Kelola Toko"** di bangunan, dan truk yang sudah tiba punya ProximityPrompt **"Terima"**. Hanya pemilik yang bisa memakai.
- Produk boleh dibuka walaupun belum ada pelanggan yang menginginkannya; panel menampilkan peringatan "Belum ada pelanggan yang menginginkan ini".

### 8.4 Penjualan Otomatis & Offline
- Berlaku saat toko **tidak** dalam mode manual.
- **Laju penjualan per jam** = `BASE_SALES_PER_HOUR (60) × popularitas × (1 + 0.1 × (levelToko − 1))`.
- Penjualan dibagi ke produk berdasarkan **bobot permintaan**: jumlah pelanggan terbuka yang menginginkan produk itu, dikali pengali tren harian.
- Produk yang diinginkan tapi stoknya 0: penjualan itu **gagal**, dicatat sebagai pelanggan tidak senang (kebahagiaan 20) di `recentHappiness`.
- **Tick online:** setiap 10 detik, `SalesService` menjalankan simulasi untuk interval tersebut.
- **Offline:** saat profil dimuat, jalankan `OfflineSim(shopState, lastSimTime, now)` dengan batas **`OFFLINE_CAP_HOURS = 8`** dan **pengali offline 0,6** (supaya bermain online tetap lebih menguntungkan). Tampilkan pop-up "Selama kamu pergi: terjual X barang, +Y koin".
- `OfflineSim` adalah fungsi murni di `shared/Logic`. Input: state, waktu mulai, waktu akhir, config. Output: stok baru, koin, XP, jumlah terjual per produk. **Tidak** menghasilkan drop material.
- Tick online memakai fungsi yang sama dengan pengali 1 dan tanpa batas waktu. Laju dihitung sekali dari rating di awal interval; tiap penjualan memilih produk secara acak sesuai bobot (angka acak diberikan dari luar supaya bisa diuji). Produk yang belum dibuka tidak dihitung.
- Pecahan penjualan yang belum genap disimpan di `salesCarry`.
- **Stok habis hanya menurunkan rating saat online.** Saat offline, penjualan yang gagal tidak dicatat di `recentHappiness`.
- XP dari penjualan sudah dikumpulkan sejak M2; naik level dikerjakan di M5.
- `SalesService` juga menyelesaikan penjualan sampai detik itu saat pemain keluar, dan **sebelum** stok atau produk berubah (menerima kiriman, membuka produk), supaya perubahan tidak berlaku surut. Toko yang tidak terpasang tidak berjualan, dan waktunya tetap dimajukan.
- Statistik harian memakai tanggal UTC. Penjualan offline dihitung pada hari saat data dimuat. Hasil offline dikirim lewat `Notify` (`kind = "offline"`) jika ada yang terjual.
- Pelanggan NPC dekoratif berjalan di jalan saat mode otomatis (visual client saja, maks 3 per toko). Sesekali (setiap 20–40 detik) satu NPC menampilkan **hati** yang bisa diklik pemilik untuk +1 rekomendasi (mekanik asli).

### 8.5 Pelanggan, Hati & Pohon Unlock
- Setiap toko punya **piramida pelanggan** 3 tingkat (total 6–8 tipe pelanggan).
- Field tipe pelanggan: `id`, `displayName`, `tier`, `wants` (daftar produk per level pelanggan), `unlockRequires` (`{customerId, level}`), `minBeauty`, `choosy` (bool), `spendMultiplier`.
- **Rekomendasi:** didapat dari klik hati (mode otomatis) atau otomatis +1 setiap layanan manual yang sukses.
- **Level pelanggan:** 1 → 2 butuh 5 rekomendasi, 2 → 3 butuh 15, 3 → 4 butuh 40 (maks 4). Naik level menambah produk yang ia inginkan dan pengali belanja.
- **Unlock:** pelanggan baru terbuka saat pelanggan prasyaratnya mencapai level tertentu. Pemain melihat **buku pelanggan** dengan siluet untuk yang belum terbuka, beserta syarat yang tinggal sedikit lagi.
- **Pelanggan pemilih (`choosy`):** hanya menginginkan satu produk spesifik. Jika produk itu belum terbuka atau stoknya habis, ia tetap datang dan menurunkan rating. Pemain diberi peringatan sebelum membuka pelanggan pemilih ("Pelanggan ini butuh Baguette, kamu belum punya").
- **Pelanggan elit:** `minBeauty > 0`, atau menginginkan produk mewah. Hanya datang jika Beauty toko memenuhi syarat.
- **Contoh piramida Bakery:**

| Tier | id | Nama | Ingin (Lv1 → Lv4) | Syarat |
|---|---|---|---|---|
| 1 | `bakery_c1` | Pelajar | Roti Tawar → + Croissant | – |
| 1 | `bakery_c2` | Pekerja Kantor | Croissant → + Donat | c1 lv2 |
| 2 | `bakery_c3` | Ibu Rumah Tangga | Roti Tawar, Donat → + Baguette | c1 lv3 |
| 2 | `bakery_c4` | Turis Prancis (pemilih) | Baguette saja | c2 lv3 |
| 2 | `bakery_c5` | Pecinta Keju | Roti Keju | c3 lv3 |
| 3 | `bakery_c6` | Chef Restoran (elit, Beauty 60) | Baguette, Roti Keju → + Brioche | c4 lv3, c5 lv2 |
| 3 | `bakery_c7` | Bangsawan (elit, Beauty 120) | Brioche Kerajaan | c6 lv3 |

### 8.6 Rating, Popularitas & Beauty
- **Rating toko** = rata-rata `recentHappiness` (50 kunjungan terakhir), skala 0–100. Ditampilkan sebagai 1–5 bintang. Toko yang belum punya kunjungan memakai rating **75**.
- Kebahagiaan per kunjungan: layanan manual cepat 100, layanan manual biasa 85, penjualan otomatis 75, produk habis 20, pelanggan kehilangan kesabaran 10.
- **Beauty toko** = jumlah nilai Beauty dekorasi yang terpasang di area toko itu.
- **Popularitas** = `0.5 + (rating / 100) + min(beauty / 400, 0.5)`, rentang 0,5–2,0. Mempengaruhi laju penjualan otomatis dan kecepatan munculnya pelanggan manual.
- **Rating jalan (keseluruhan)** = rata-rata rating semua toko terpasang. Dipakai untuk misi dan leaderboard.
- **Sinergi tetangga:** pasangan toko tertentu yang **bersebelahan** mendapat +10% popularitas dan +5% peluang drop. Pasangan: Roti–Kafe, Bunga–Butik, Pet–Mainan, Kue–Kafe, Elektronik–Mainan, Perhiasan–Butik. Diatur di `Config/Shops.luau`.

### 8.7 Mode Layani Manual (+ Rush Hour)
**Tujuan:** bagian "action" game, sumber hasil terbesar, dan satu-satunya sumber drop.

**Masuk/keluar:**
- Setiap toko punya meja kasir dengan ProximityPrompt **"Layani Manual"**. Pada v1 hanya pemilik yang bisa memakai.
- Saat aktif: penjualan otomatis toko itu **dijeda** (supaya tidak dihitung dua kali), dan kamera/UI masuk mode layanan.
- Keluar dengan menjauh lebih dari 25 stud, menekan tombol "Selesai", atau tidak ada aksi selama 60 detik (anti-AFK).

**Alur satu pelanggan:**
1. Server memunculkan pelanggan setiap `4–7 dtk ÷ popularitas`. Antrean maks 4.
2. Pelanggan memilih keinginan dari daftar `wants` tipe pelanggan yang sudah terbuka (pelanggan tier tinggi bisa ingin 2 produk). Balon pikiran menampilkan ikon produk dan bar kesabaran (20 detik).
3. Pemain mengetuk rak produk (ProximityPrompt di rak). Server mencatat `heldProduct` pemain dan client menampilkan barang di tangan.
4. Pemain mengetuk pelanggan ("Berikan"). Server memvalidasi:
   - pelanggan ini milik sesi pemain dan berstatus menunggu,
   - `heldProduct` cocok dengan keinginan,
   - stok produk ≥ 1,
   - jarak pemain ke pelanggan ≤ 12 stud,
   - rate limit: maks 3 aksi "berikan" per detik.
5. **Hadiah:** `sellPrice × 2 (MANUAL_MULTIPLIER) × spendMultiplier pelanggan`, ditambah **tip** 0–50% berdasarkan sisa kesabaran, dikali **combo**.
6. **Combo:** naik +1 setiap layanan sukses berturut-turut. Pengali = `1 + 0.05 × min(combo, 10)` (maks ×1,5). Reset jika satu pelanggan pergi kecewa.
7. Pelanggan sukses memberi +1 rekomendasi, kebahagiaan 85–100, lalu **lempar drop** (Bagian 8.9).
8. Kesabaran habis: pelanggan pergi kecewa, kebahagiaan 10, combo reset.

**Rush Hour:**
- Setelah 3 menit layanan manual tanpa henti, ada peluang 30% per menit untuk memicu Rush Hour (cooldown 8 menit).
- Durasi 60 detik: pelanggan muncul setiap 1,5–2,5 detik, antrean maks 6, hadiah ×1,25, **peluang drop ×1,5**.
- Ada efek visual & musik khusus, serta pengumuman "RUSH HOUR!".

**Mobile:** semua interaksi memakai ProximityPrompt / tap. Tambahkan tombol cepat di UI berisi ikon produk di rak, supaya pemain mobile cukup menekan ikon lalu pelanggan.

### 8.8 Pelanggan VIP
- **Hanya muncul di mode manual.**
- Peluang setiap pelanggan baru menjadi VIP: `2% + 0,5% per 20 Beauty`, maks 5%. Maks 1 VIP aktif per pemain, cooldown 3 menit setelah VIP terakhir.
- Tampilan: aura berkilau, mahkota kecil, suara khas, dan notifikasi "Pelanggan VIP datang!".
- Permintaan: 2–3 produk dari daftar `wants` pelanggan yang sudah terbuka, kesabaran 35 detik.
- **Hadiah sukses:** koin ×5, XP ×3, dan **drop dijamin** dengan tabel VIP (Bagian 8.9).
- **Gagal:** tidak menurunkan rating dan tidak me-reset combo. VIP harus terasa sebagai bonus, bukan hukuman.
- `vip.servedTotal` dipakai untuk misi & achievement.

### 8.9 Material & Sistem Drop
**Material:** setiap toko punya satu **keluarga material** dengan 4 kelangkaan. ID: `<keluarga>_<rarity>`.

| Keluarga | Toko | C (Common) | R (Rare) | E (Epic) | L (Legendary) |
|---|---|---|---|---|---|
| `wheat` | Roti | Gandum | Gandum Pilihan | Gandum Emas | Gandum Bintang |
| `coffee` | Kafe | Biji Kopi | Kopi Pilihan | Kopi Emas | Kopi Bintang |
| `petal` | Bunga | Kelopak | Kelopak Pelangi | Kelopak Emas | Kelopak Bintang |
| `bone` | Pet | Tulang Mainan | Tulang Perak | Tulang Emas | Tulang Bintang |
| `sugar` | Kue | Gula | Gula Kristal | Gula Emas | Gula Bintang |
| `bolt` | Mainan | Baut | Baut Perak | Baut Emas | Baut Bintang |
| `fabric` | Butik | Kain | Sutra | Kain Emas | Kain Bintang |
| `chip` | Elektronik | Chip | Chip Cepat | Chip Emas | Chip Bintang |
| `gem` | Perhiasan | Batu Kaca | Permata | Permata Emas | Permata Bintang |

**Aturan drop (mengikuti 7 poin keputusan proyek):**
1. Drop **hanya** dari layanan manual yang sukses dan pelanggan VIP. Penjualan otomatis dan offline tidak pernah menghasilkan drop.
2. Keluarga material yang jatuh = keluarga toko tempat melayani.
3. **Peluang drop dasar** per layanan sukses: 25% (×1,5 saat Rush Hour, +5% jika ada sinergi tetangga).
4. **Bobot kelangkaan (pelanggan biasa):** C 75 · R 20 · E 4,5 · L 0,5.
   **Bobot kelangkaan (VIP, drop dijamin):** R 60 · E 32 · L 8.
5. **Batas berdasarkan level toko:** Epic hanya jika toko level ≥ 4, Legendary hanya jika toko level ≥ 7. Jika hasil lemparan melebihi batas, turun ke kelangkaan tertinggi yang diizinkan.
6. **Pity system:**
   - `pityEpic` bertambah setiap drop yang bukan E/L. Jika ≥ 50 dan toko memenuhi syarat Epic, drop berikutnya dipaksa Epic. Reset saat mendapat E/L.
   - `pityLegendary` bertambah setiap drop yang bukan L. Jika ≥ 300 dan toko memenuhi syarat Legendary, drop berikutnya dipaksa Legendary.
7. **Batas harian lembut** (`dailyCount`, reset 00:00 UTC = 07:00 WIB): setelah 80 drop, peluang drop ×0,5. Setelah 150 drop, ×0,25. VIP tetap dijamin drop.
8. Pengumuman ke seluruh server saat ada yang mendapat Legendary ("Budi mendapat Gandum Bintang!"). Ini membangun rasa kelangkaan.

`DropRoll` adalah fungsi murni: `(context: {shopLevel, isVip, isRush, synergy, pity, dailyCount}, rng) -> (materialRarity?, newPity)`. Gunakan `Random.new()` di server, bukan `math.random` global, supaya bisa diberi seed saat testing.

**Inventori:** stack tanpa batas per material, ditampilkan per keluarga & kelangkaan dengan ikon dan warna (C abu-abu, R biru, E ungu, L emas).

### 8.10 Crafting
- **3 Common → 1 Rare** (keluarga yang sama), selalu tersedia.
- **5 Rare → 1 Epic** (keluarga yang sama), **tambahan dari dokumen ini**: hanya bisa jika pemain memiliki toko keluarga itu di level ≥ 4. Ini menjaga batas level toko dari 8.9.
- Legendary **tidak bisa** di-craft, hanya dari drop atau trading.
- Crafting adalah **sink**: material yang dipakai hilang.

### 8.11 Upgrade Toko
Biaya upgrade dihitung untuk **level tujuan**. "Sendiri" = keluarga material toko itu, "Mitra A/B" = keluarga mitra dari tabel 8.2.

| Ke level | Koin | Material sendiri | Mitra A | Mitra B |
|---|---|---|---|---|
| 2 | 300 | – | – | – |
| 3 | 800 | – | – | – |
| 4 | 2.000 | 10 C | – | – |
| 5 | 4.000 | 20 C + 5 R | – | – |
| 6 | 8.000 | 15 R | 10 C | – |
| 7 | 15.000 | 10 R | 10 R | 10 C |
| 8 | 25.000 | 5 E | 10 R | 10 R |
| 9 | 40.000 | 8 E | 3 E | 3 E |
| 10 | 60.000 | 1 L + 5 E | 2 E | 2 E |

- Angka ini adalah dasar untuk Toko Roti. Toko lain memakai pengali koin dari `Config/Shops.luau` (misalnya Kafe ×1,5, Perhiasan ×6), sedangkan jumlah material sama.
- Level 1–3 hanya koin, supaya pemain baru bisa maju tanpa trading.
- Level 6 ke atas butuh material mitra. Di sinilah pemain mulai **butuh** berdagang (atau membangun toko mitra sendiri, tapi petaknya terbatas).
- **Proses upgrade:** semua material & koin dipotong di server. Upgrade butuh waktu (level 2–3: instan, 4–6: 5 menit, 7–8: 30 menit, 9–10: 2 jam). Selama upgrade, toko tetap berjualan.
- **Kosmetik Legendary (sink jangka panjang):** setelah level 10, bangunan bisa diberi skin khusus (papan nama neon, efek partikel, versi emas) seharga material L dari beberapa keluarga.

### 8.12 Trading
**Syarat:** level pemain ≥ 5 **dan** total waktu bermain ≥ 60 menit. Ini meredam akun alt untuk farming.
**Yang bisa ditukar (v1):** material saja. Koin dan dekorasi **tidak** bisa ditukar pada v1 (lihat Bagian 16).

**Alur (state machine di `TradeService`):**
```
Idle ─(kirim permintaan)─► Requested ─(diterima)─► Negotiating
Negotiating: kedua pihak menambah/menghapus item (maks 8 jenis per sisi)
   • Setiap perubahan → ready kedua pihak = false, tombol Ready terkunci 3 detik
   • Kedua pihak Ready ─► Confirming (menampilkan ringkasan final)
Confirming: kedua pihak menekan Konfirmasi ─► Executing
   • Ada perubahan/batal/keluar game ─► Cancelled
Executing (server, tanpa yield):
   1. Cek ulang kedua inventori mencukupi
   2. Kurangi & tambahkan item untuk kedua pemain dalam satu langkah
   3. Catat log, lalu minta ProfileStore menyimpan kedua profil ─► Completed
```
**Aturan keamanan:**
- Semua validasi di server. Client hanya mengirim niat (`AddItem`, `RemoveItem`, `SetReady`, `Confirm`, `Cancel`).
- Satu pemain hanya boleh punya satu sesi trade aktif.
- Cooldown permintaan trade: 10 detik per target. Pemain bisa menonaktifkan permintaan trade di pengaturan.
- Langkah Executing tidak boleh ada `yield` (tanpa `task.wait`, tanpa panggilan DataStore) supaya atomik di dalam server. Data disimpan lewat mekanisme ProfileStore biasa.
- Kedua profil memakai session lock ProfileStore, jadi item tidak bisa digandakan lewat pindah server.
- **Log:** simpan `{tradeId, waktu, userIdA, userIdB, itemA, itemB}` ke DataStore `TradeLog` (kunci = tradeId), dan masukkan ringkasan ke `tradeHistory` kedua pemain (maks 50).
- Jendela trade menampilkan peringatan: "Pastikan isi trade sudah benar. Trade yang sudah selesai tidak bisa dibatalkan." Tampilkan juga aturan bahwa jual-beli item dengan Robux atau uang di luar game dilarang.

### 8.13 Papan Pasar
- Satu papan di tengah map (dan bisa dibuka dari telepon), berlaku **per server** pada v1.
- **Listing terstruktur, tanpa teks bebas:** `Cari: [material] x[jumlah]` dan `Tawarkan: [material] x[jumlah]`. Pemain memilih dari daftar, tidak mengetik. Dengan begitu tidak perlu filter teks.
- Maks 3 listing per pemain. Listing hilang saat pemain keluar server.
- Tombol **"Ajak Trade"** pada listing membuka permintaan trade ke pemiliknya dengan isi yang sudah terisi otomatis. Trade tetap melewati alur penuh di 8.12.
- Server hanya menerima listing jika pembuat benar-benar memiliki item yang ditawarkan saat itu.
- **Nanti (opsional):** papan lintas server memakai MemoryStoreService.

### 8.14 Dekorasi
- Dekorasi dibeli dengan koin di Toko Dekorasi (UI), lalu disimpan di `ownedDecorations`.
- **Penempatan:** grid 2×2 stud di zona eksterior setiap toko (sesuai game asli, interior belum bisa didekor pada v1). `PlacementController` menampilkan preview hijau/merah, lalu server memvalidasi: posisi di dalam zona toko milik pemain, tidak bertumpuk, dan slot dekorasi toko belum penuh.
- Setiap dekorasi punya `beauty`, `cost`, dan `unlockLevel`. Contoh: Pot Bunga (5 Beauty, 100 koin), Bangku (8, 250), Lampu Jalan (12, 500), Pohon (20, 1.200), Sepeda (15, 900), Air Mancur (60, 8.000).
- Dekorasi event/musiman (Ramadan, Natal, Halloween) masuk melalui sistem event di masa depan.
- Pemain bisa memindahkan atau menyimpan kembali dekorasi tanpa biaya.

### 8.15 Telepon: Misi & Berita Kota
**Telepon** adalah menu utama di HUD (mengikuti game asli), berisi: Misi, Berita Kota, Buku Pelanggan, Statistik, Papan Pasar, Pengaturan.

**Misi:**
- **Misi harian:** 3 misi acak dari kumpulan misi, reset 00:00 UTC. Contoh: "Layani 20 pelanggan secara manual", "Terima 5 kiriman truk", "Pasang 2 dekorasi", "Layani 1 pelanggan VIP", "Craft 1 material Rare".
- **Rantai misi (cerita/tutorial lanjutan):** urutan tetap yang memandu pemain membuka fitur (toko kedua, crafting, trading pertama, dll.).
- Hadiah: koin, XP, dan sesekali dekorasi. **Misi tidak memberi material langka** supaya drop tetap berharga.
- Jangan membuat misi harian yang *memaksa* trading. Cukup misi "Pasang 1 listing di Papan Pasar".

**Berita Kota (tren harian):**
- Setiap hari, satu produk per jenis toko menjadi tren: **permintaan +50% dan harga +20%**.
- Ditentukan dari seed tanggal (`TrendService`), jadi sama di semua server tanpa perlu penyimpanan.
- Ditampilkan sebagai berita lucu: "Hari ini warga kota tergila-gila Donat!"

**Statistik:** penjualan & pendapatan hari ini per toko, rating, dan produk terlaris (mengikuti fitur statistik game asli).

### 8.16 Level, XP & Ekonomi
- **XP** didapat dari penjualan (`xpPerSale`), layanan manual (×2), membuka pelanggan baru (+50 × tier), misi, upgrade toko, dan VIP.
- **Kurva XP:** `xpToNext(L) = floor(50 × L^1.6)`. Contoh: L1→2 = 50, L4→5 = 459, L10→11 = 1.990, L20→21 = 6.034. Perkiraan total untuk mencapai L5 ≈ 950 XP.
- **Level maks v1:** 30.
- **Sumber koin:** penjualan, tip, misi, VIP.
- **Sink koin:** pesanan stok, membuka produk, membangun toko, membuka petak, upgrade, dekorasi, mengganti toko.
- **Target tempo:**

| Waktu main | Target |
|---|---|
| 10 menit | Level 3, 3 produk Bakery terbuka, sudah mencoba layani manual |
| 30 menit | Level 5, toko kedua terbuka |
| 3 jam | Level 10, satu toko level 5, mulai upgrade yang butuh material mitra |
| 2 minggu (main harian) | Level 20, satu toko level 10 |

- Pantau tempo ini dengan telemetry (Bagian 13, M12), lalu sesuaikan config.

### 8.17 Tutorial (10 menit pertama)
Panah dan dialog singkat dari karakter pemandu ("Pak RT" atau "Bu Lurah"):
1. Selamat datang, ini Toko Rotimu. Pesan Roti Tawar (timer 30 detik).
2. Terima truk. Toko otomatis buka.
3. Klik hati di atas pelanggan.
4. Coba **Layani Manual**: layani 5 pelanggan (dijamin dapat 1 drop Common di sini).
5. Buka produk Croissant.
6. Pasang dekorasi pertama (gratis 1 Pot Bunga).
7. Buka telepon dan klaim misi pertama.
8. Upgrade Toko Roti ke level 2.
Setiap langkah memberi XP sehingga pemain mencapai level 3 di akhir tutorial. Tutorial bisa dilewati.

---

## 9. Daftar Remote (Jaringan)

Semua didefinisikan di `src/shared/Net/Remotes.luau`. C→S = client ke server, S→C = server ke client.

| Nama | Tipe | Arah | Payload | Rate limit |
|---|---|---|---|---|
| `DataSync` | Event | S→C | `{ path: {string}, value: any }`; `path` kosong = snapshot penuh (dikirim saat join). Tabel berkunci angka dikirim utuh | – |
| `Notify` | Event | S→C | `{ kind, text, icon? }` | – |
| `GetSnapshot` | Function | C→S | – → PlayerData (untuk client) | 1/5 dtk |
| `OrderStock` | Event | C→S | `{ shopType, productId, batches }` | 5/dtk |
| `ClaimDelivery` | Event | C→S | `{ shopType, index }` | 5/dtk |
| `UnlockProduct` | Event | C→S | `{ shopType, productId }` | 2/dtk |
| `ClickHeart` | Event | C→S | `{ shopType, heartId }` | 5/dtk |
| `ServeStart` / `ServeStop` | Event | C→S | `{ shopType }` | 1/dtk |
| `ServePick` | Event | C→S | `{ productId }` | 5/dtk |
| `ServeGive` | Event | C→S | `{ customerId }` | 3/dtk |
| `ServeState` | Event | S→C | antrean, keinginan, kesabaran, combo, rush, VIP | – |
| `Craft` | Event | C→S | `{ family, fromRarity, times }` | 2/dtk |
| `UpgradeShop` | Event | C→S | `{ shopType }` | 1/dtk |
| `BuildShop` / `ReplaceShop` | Event | C→S | `{ slot, shopType }` | 1/dtk |
| `UnlockSlot` | Event | C→S | `{ slot }` | 1/dtk |
| `BuyDecoration` | Event | C→S | `{ decoId, amount }` | 2/dtk |
| `PlaceDecoration` / `RemoveDecoration` | Event | C→S | `{ shopType, decoId, x, z, rot }` / `{ shopType, index }` | 4/dtk |
| `TradeRequest` / `TradeRespond` | Event | C→S | `{ targetUserId }` / `{ fromUserId, accept }` | 1/dtk |
| `TradeAction` | Event | C→S | `{ action: "add"/"remove"/"ready"/"confirm"/"cancel", materialId?, amount? }` | 5/dtk |
| `TradeState` | Event | S→C | isi sesi trade | – |
| `MarketPost` / `MarketRemove` | Event | C→S | `{ want, offer }` / `{ listingId }` | 1/dtk |
| `MarketState` | Event | S→C | daftar listing server | – |
| `ClaimMission` | Event | C→S | `{ missionId }` | 2/dtk |
| `TutorialAdvance` | Event | C→S | `{ step }` | 2/dtk |

Pelanggaran rate limit berulang: abaikan permintaan dan catat ke telemetry. Jangan langsung kick, karena bisa jadi itu lag.

---

## 10. UI / Layar

| Layar | Isi utama |
|---|---|
| **HUD** | Koin, level + bar XP, meteran stok toko terdekat, tombol Telepon, Inventori, Toko Dekorasi. Target terdekat ("2 hati lagi → Pekerja Kantor"). |
| **Panel Toko** | Produk (terbuka/terkunci), stok, pesan batch, status truk, rating & Beauty, tombol Upgrade. |
| **Mode Layanan** | Ikon produk di rak (tombol cepat), combo, timer Rush Hour, indikator VIP. |
| **Buku Pelanggan** | Piramida per toko, siluet, syarat unlock, level pelanggan. |
| **Inventori & Crafting** | Grid material per keluarga/kelangkaan, tombol craft. |
| **Upgrade** | Biaya level berikutnya, centang hijau/merah per bahan, tombol "Cari di Papan Pasar" untuk bahan yang kurang. |
| **Trade** | Dua kolom (kamu / partner), status Ready/Konfirmasi, kunci 3 detik terlihat jelas, peringatan. |
| **Papan Pasar** | Daftar listing, filter keluarga material, buat listing, "Ajak Trade". |
| **Telepon** | Misi, Berita Kota, Statistik, Pengaturan. |
| **Pop-up** | Hasil offline, naik level, pelanggan baru terbuka, drop material (animasi sesuai kelangkaan). |

Meteran stok HUD berada di bawah baris atas Roblox (mendatar: tengah; tegak: kanan, di bawah koin).

**Panduan:** semua tombol minimal 44×44 px untuk mobile, gunakan `UIScale` + `UIAspectRatioConstraint`, dan uji di emulator ponsel Studio. Warna kelangkaan konsisten di seluruh UI.

---

## 11. Monetisasi & Kebijakan Roblox

**Prinsip (keputusan proyek):** material dan item trading **hanya** didapat dari gameplay.

**Boleh:**
- **Game Pass:** "Pass Pengusaha" (truk +1 di semua toko), "Truk Ekspres" (waktu kirim −25%), pakaian/seragam kosmetik, papan nama toko khusus.
- **Developer Product:** selesaikan kiriman truk sekarang, selesaikan upgrade sekarang, paket dekorasi kosmetik.

**Tidak boleh (pada desain ini):**
- Menjual material, atau paket berisi material.
- Menjual booster peluang drop / peluang VIP. Ini pada dasarnya menjadi item acak berbayar.
- Item acak berbayar dalam bentuk apa pun. Jika suatu saat ingin menambahkannya, Roblox punya aturan khusus (termasuk pengungkapan peluang), jadi cek kebijakan terbaru terlebih dahulu.

**Kebijakan lain yang perlu diperhatikan:**
- Teks yang diketik pemain (misalnya nama toko custom) **wajib** difilter dengan `TextService:FilterStringAsync` sebelum ditampilkan ke pemain lain.
- Isi kuesioner **Experience Guidelines / maturity** di Creator Dashboard sebelum rilis.
- Proses pembelian Developer Product dengan `MarketplaceService.ProcessReceipt` secara idempoten: simpan `PurchaseId` yang sudah diproses di profil.

---

## 12. Checklist Keamanan

- [ ] Tidak ada nilai ekonomi (koin, stok, material, XP) yang dipercaya dari client.
- [ ] Setiap RemoteEvent memvalidasi tipe argumen (`typeof`), rentang angka (bulat, > 0, ≤ batas), dan ID yang ada di config.
- [ ] Setiap aksi mengecek kepemilikan (toko/plot milik pemain ini) dan jarak jika relevan.
- [ ] Rate limit per pemain per remote (`Util/RateLimiter`).
- [ ] Waktu memakai `os.time()` / `workspace:GetServerTimeNow()` di server, bukan waktu dari client.
- [ ] Trade: alur di 8.12, eksekusi tanpa yield, cek ulang inventori, log.
- [ ] ProfileStore dengan session lock. Data disimpan saat pemain keluar dan saat `game:BindToClose`.
- [ ] `ProcessReceipt` idempoten.
- [ ] Anti-AFK untuk mode manual (60 detik tanpa aksi = keluar mode).
- [ ] Tidak ada `loadstring`, tidak ada `HttpService` ke URL yang tidak dikenal.
- [ ] Teks pemain difilter.

---

## 13. Roadmap Step by Step (Milestone)

Kerjakan **berurutan**. Setiap milestone harus lolos kriteria selesai sebelum lanjut, lalu commit Git dengan tag (`m1-done`, dst.). Perkiraan waktu adalah untuk satu developer dengan bantuan Claude Code.

### M0 — Setup lingkungan (½ hari)
- Ikuti Bagian 4.2. Buat struktur folder, `default.project.json`, `selene.toml`, `stylua.toml`, dan `docs/DECISIONS.md`.
- Tambahkan ProfileStore ke `Packages/`.
- **Selesai jika:** `rojo serve` tersambung, script "Hello" dari `src/server` muncul di output Studio, dan Claude Code bisa menjalankan `execute_luau` lewat MCP.
- **Prompt contoh:** *"Baca CLAUDE.md dan docs/GDD.md bagian 4–6. Buat kerangka proyek sesuai struktur di Bagian 6: semua folder, Main.server.luau dan Main.client.luau dengan loader Init/Start, serta modul service/controller kosong. Jangan isi logika dulu."*

### M1 — Fondasi (1–2 hari)
- `Types.luau`, `Config/*` (isi dari tabel dokumen ini), `Util/Signal`, `Util/RateLimiter`, `Util/Format`.
- `NetService` + `Remotes.luau`.
- `DataService` (ProfileStore, template data Bagian 7, migrasi versi, `DataSync`) + `DataController`.
- `PlotService`: map placeholder dengan 8 plot × 6 petak (blok sederhana), pemberian plot saat join.
- HUD sederhana: koin & level.
- **Selesai jika:** pemain join, mendapat plot, data tersimpan & termuat ulang, dan HUD menampilkan koin. Dua pemain di Studio (*Test → Clients and Servers*, 2 pemain) mendapat plot berbeda.

### M2 — Toko Roti, Stok & Truk (2–3 hari)
- `ShopService` (membangun model toko di petak), `StockService` (pesan, truk, terima), `SalesService` (tick online), `Logic/OfflineSim`.
- Panel Toko + meteran stok + visual truk.
- **Selesai jika:** pesan Roti Tawar → truk 30 detik → terima → stok berkurang seiring waktu → koin bertambah. Keluar 10 menit, masuk lagi → pop-up hasil offline benar (cek dengan perhitungan manual).

### M3 — Pelanggan, Hati, Rating (2–3 hari)
- `CustomerService` (piramida, rekomendasi, level, unlock, choosy, elit), `Logic/Rating`.
- `CustomerVisualController`: NPC dekoratif + hati yang bisa diklik.
- Buku Pelanggan.
- **Selesai jika:** klik hati menaikkan level pelanggan, pelanggan baru terbuka sesuai tabel, stok kosong menurunkan rating, dan rating mempengaruhi laju penjualan.

### M4 — Mode Layani Manual + Rush Hour (3–4 hari)
- `ServeService` (sesi, antrean, pilih, berikan, combo, tip, anti-AFK, Rush Hour), `ServeController`, UI Mode Layanan.
- **Selesai jika:** layanan manual memberi ±2× koin dibanding otomatis, combo & tip berfungsi, Rush Hour muncul, semua validasi server bekerja (uji dengan memanggil remote palsu dari client: harus ditolak), dan bisa dimainkan di emulator mobile.

### M5 — Progresi & Toko Kedua (2 hari)
- `ProgressionService` (kurva XP, naik level, pop-up), buka petak, bangun & ganti toko (dengan cooldown), sinergi tetangga.
- Isi config Kafe & Toko Bunga (produk + pelanggan).
- Tutorial (8.17).
- **Selesai jika:** pemain baru mencapai level 5 dalam ±30 menit (uji main sendiri), dan bisa membuka petak 2 serta membangun Kafe.

### M6 — Material, Drop, VIP, Crafting (2–3 hari)
- `Config/Materials`, `Config/Drops`, `Logic/DropRoll`, `DropService`, `VipService`, `InventoryService`, `CraftService`, UI Inventori & animasi drop.
- **Selesai jika:** drop hanya muncul dari layanan manual, simulasi 10.000 lemparan `DropRoll` (via `execute_luau`) menghasilkan distribusi mendekati bobot, pity & batas level toko berfungsi, dan VIP muncul serta selalu memberi drop.

### M7 — Upgrade Toko dengan Material (1–2 hari)
- `Config/Upgrades`, `Logic/UpgradeCost`, `UpgradeService` (dengan waktu tunggu), UI Upgrade.
- Efek level: kapasitas, truk, slot dekorasi.
- **Selesai jika:** upgrade 1→10 bisa dilakukan (dengan cheat admin koin/material untuk testing) dan setiap level memberi efek sesuai tabel 8.2.

### M8 — Trading (3 hari)
- `TradeService` sesuai state machine 8.12, UI Trade.
- **Selesai jika:** tes 2 pemain lulus: trade normal, ubah item setelah Ready (Ready harus reset + kunci 3 detik), satu pemain keluar saat Confirming (batal, tidak ada item hilang), mencoba menawarkan item yang tidak dimiliki (ditolak), dan spam remote (dibatasi). Log trade tersimpan.

### M9 — Papan Pasar (1–2 hari)
- `MarketBoardService`, model papan di map, UI.
- **Selesai jika:** listing terstruktur tampil untuk semua pemain di server, "Ajak Trade" membuka trade yang sudah terisi, dan listing hilang saat pemilik keluar.

### M10 — Dekorasi & Beauty (2–3 hari)
- `DecorService`, `PlacementController`, Toko Dekorasi, efek Beauty ke popularitas & pelanggan elit.
- **Selesai jika:** dekorasi bisa dibeli, dipasang (validasi zona & tumpukan), dipindah, tersimpan, Beauty naik, dan pelanggan elit muncul setelah Beauty cukup.

### M11 — Telepon: Misi, Berita Kota, Statistik (2 hari)
- `MissionService`, `TrendService`, UI Telepon.
- **Selesai jika:** 3 misi harian berganti setiap hari (uji dengan mengubah tanggal lewat cheat admin), tren sama di dua server, dan statistik harian tampil.

### M12 — Konten, Polish & Rilis Uji (1–2 minggu)
- Isi config toko 4–9 (produk, pelanggan, dekorasi).
- Suara, musik, efek partikel, animasi UI.
- `TelemetryService`: funnel tutorial, event ekonomi (sumber/sink koin), waktu mencapai level 5 & 10.
- Game Pass & Developer Product (Bagian 11) dengan `ProcessReceipt` idempoten.
- Optimasi (jumlah NPC, streaming, uji di perangkat mobile kelas bawah).
- Rilis privat ke teman → perbaiki → rilis publik.

### Setelah rilis (backlog)
- Prestige "pindah kota" dengan tema baru dan bonus permanen.
- Event musiman (Ramadan, Natal, Halloween).
- Co-op: teman membantu melayani di Rush Hour.
- "Like" toko pemain lain (+popularitas kecil, 1× per hari per toko).
- Papan pasar lintas server (MemoryStore).
- Leaderboard jalan tercantik / terlaris mingguan.
- Dekorasi interior.

---

## 14. Cara Kerja dengan Claude Code

1. **Satu sesi = satu tugas kecil.** Misalnya "M2: StockService bagian pesan & truk", bukan "kerjakan M2–M4".
2. **Minta rencana dulu.** Awali dengan: *"Baca CLAUDE.md dan GDD bagian X. Buat rencana implementasi dulu, jangan menulis kode sebelum aku setujui."* (atau gunakan Plan Mode).
3. **Rujuk bagian GDD secara spesifik**, misalnya "ikuti 8.12 persis".
4. **Uji lewat MCP setelah setiap perubahan:** minta Claude Code menjalankan playtest dan membaca output/error.
5. **Commit setelah setiap tugas berhasil.** Jika hasilnya kacau, `git checkout` dan ulangi dengan prompt yang lebih spesifik.
6. **Catat keputusan baru** di `docs/DECISIONS.md` (minta Claude Code yang menuliskannya).
7. **Jika GDD berubah,** perbarui dokumen ini dulu, baru kodenya. Dokumen harus selalu sesuai dengan game.
8. **Cheat admin untuk testing:** buat `DebugService` yang hanya aktif di Studio (`RunService:IsStudio()`), berisi perintah tambah koin, material, level, dan percepat waktu. Jangan pernah aktif di server live.

**Template prompt:**
```
Konteks: baca CLAUDE.md dan docs/GDD.md bagian [8.x].
Tugas: [deskripsi kecil dan spesifik].
Batasan: server-authoritative, semua angka dari Config, --!strict, jangan ubah file di luar [daftar file].
Selesai jika: [kriteria dari milestone].
Setelah selesai: jalankan playtest lewat MCP, laporkan error, dan tulis ringkasan perubahan.
```

---

## 15. Testing & QA

- **Logika murni** (`shared/Logic`): jalankan skrip uji lewat MCP `execute_luau`, misalnya 10.000 lemparan `DropRoll`, kurva XP L1–30, `OfflineSim` dengan berbagai durasi. Simpan skrip uji di `tests/` dan jalankan ulang setelah ada perubahan.
- **Multiplayer:** gunakan *Test → Clients and Servers* dengan 2–3 pemain untuk trading, papan pasar, dan plot.
- **Persistensi:** keluar-masuk, tutup Studio paksa, lalu cek data tidak hilang dan tidak ganda.
- **Exploit:** dari Command Bar client, panggil remote dengan argumen palsu (angka negatif, ID tidak ada, toko milik orang lain). Semua harus ditolak.
- **Mobile:** Device Emulator Studio (ponsel kecil & tablet), uji tap ProximityPrompt dan ukuran tombol.
- **Balancing:** main dari awal tanpa cheat, catat waktu mencapai target di 8.16, lalu sesuaikan config.

---

## 16. Keputusan yang Masih Terbuka

| # | Pertanyaan | Default sementara |
|---|---|---|
| 1 | Nama game | "My Shops Remake" (sementara). Hindari memakai nama & aset asli *My Shops*. |
| 2 | Apakah koin bisa ditukar dalam trading? | Tidak (v1). |
| 3 | Apakah pemain lain boleh membantu melayani (co-op)? | Tidak (v1), masuk backlog. |
| 4 | Ukuran server | 8 pemain. |
| 5 | Aturan ganti toko | Progres disimpan, cooldown 24 jam per petak. |
| 6 | Crafting 5 Rare → 1 Epic | Ya, dengan syarat toko level 4 (tambahan di luar 7 poin awal). |

---

## 17. Log Keputusan

| Tanggal | Keputusan |
|---|---|
| 2026-11-29 | Fitur inti versi Roblox: mode layani manual, pelanggan VIP acak, drop material dari layanan manual, trading antar pemain. |
| 2026-11-29 | 7 poin sistem trading disetujui: (1) pemain butuh berdagang lewat material per toko + mitra upgrade; (2) kelangkaan C/R/E/L, VIP sumber utama item langka; (3) anti-AFK: drop hanya manual, batas harian lembut, pity; (4) sink: item habis saat dipakai, crafting 3C→1R, event; (5) keamanan trade: jendela dua sisi, kunci & konfirmasi ganda, validasi server, log, syarat level; (6) item hanya dari gameplay, Robux untuk kosmetik/slot/percepat truk; (7) papan pasar. |
| 2026-11-29 | Karena satu pemain bisa punya banyak toko: Epic/Legendary hanya dari toko level tinggi, dan jumlah petak (6) lebih sedikit dari jenis toko (9). |
| 2026-11-29 | Alur kerja: Rojo untuk kode, MCP Studio untuk map & playtest, ProfileStore untuk data. |
