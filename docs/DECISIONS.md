# Log Keputusan

Catat setiap keputusan desain atau teknis baru di sini (baris terbaru di bawah).
Entri awal disalin dari GDD Bagian 17.

| Tanggal | Keputusan |
|---|---|
| 2026-11-29 | Fitur inti versi Roblox: mode layani manual, pelanggan VIP acak, drop material dari layanan manual, trading antar pemain. |
| 2026-11-29 | 7 poin sistem trading disetujui: (1) pemain butuh berdagang lewat material per toko + mitra upgrade; (2) kelangkaan C/R/E/L, VIP sumber utama item langka; (3) anti-AFK: drop hanya manual, batas harian lembut, pity; (4) sink: item habis saat dipakai, crafting 3C→1R, event; (5) keamanan trade: jendela dua sisi, kunci & konfirmasi ganda, validasi server, log, syarat level; (6) item hanya dari gameplay, Robux untuk kosmetik/slot/percepat truk; (7) papan pasar. |
| 2026-11-29 | Karena satu pemain bisa punya banyak toko: Epic/Legendary hanya dari toko level tinggi, dan jumlah petak (6) lebih sedikit dari jenis toko (9). |
| 2026-11-29 | Alur kerja: Rojo untuk kode, MCP Studio untuk map & playtest, ProfileStore untuk data. |
| 2026-11-29 | M0: file GDD dipindah dari `Docs/GDD_MyShops_Roblox.md` ke `docs/GDD.md` agar sesuai CLAUDE.md dan GDD Bagian 6. |
| 2026-11-29 | M0: service dan controller memakai fungsi `Init()` dan `Start()` (dipanggil dengan titik, keduanya opsional), dimuat berurutan menurut nama. |
| 2026-11-29 | M0: akhir baris file teks diseragamkan menjadi LF (`.gitattributes` dan `stylua.toml`). |
| 2026-11-29 | M0: ProfileStore diambil dari `MadStudioRoblox/ProfileStore` commit `45c9847` (lisensi Apache-2.0), disimpan di `Packages/` tanpa diubah. |
| 2026-11-30 | Petak dibuka berurutan: petak N mensyaratkan toko di petak N−1 minimal level 2/3/4/5/6 (untuk petak 2–6), selain level pemain dan koin. Petak yang sudah terbuka tetap terbuka. Angka bersifat sementara, ditinjau saat M5. `street.slots` tetap memakai kunci angka (GDD Bagian 7). |
| 2026-11-30 | M1: Config hanya diisi dengan angka yang sudah ada di GDD. Angka yang belum ada (pengali belanja pelanggan, level buka dekorasi, hadiah misi, data toko lain) ditentukan saat milestone yang membutuhkannya. |
| 2026-11-30 | Ukuran map: petak 24×24 stud berjarak 4, plot disusun 2 kolom × 4 baris berhadapan berpasangan, karakter muncul di depan plotnya (rincian di GDD 8.1). |
| 2026-11-30 | Data uji dipisah: Studio memakai penyimpanan `PlayerData_Studio`, game rilis memakai `PlayerData` (GDD 5.3). |
| 2026-11-30 | M1 tahap 1: `Format.number` memotong (tidak membulatkan) angka singkat, misalnya 1999 → "1.9K". `Format.time` membulatkan detik ke atas. `Signal` buatan sendiri memakai metode camelCase (`connect`, `once`, `fire`, `disconnectAll`). |
| 2026-11-30 | M1 tahap 2: batas kecepatan remote disimpan di `Config/Game.RATE_LIMITS` (berlaku per remote). Remote C→S menerima paling banyak satu payload berupa tabel. Pelanggaran dicatat ke output setiap 10 kali per pemain per remote, tanpa kick (telemetry di M12). |
| 2026-11-30 | M1 tahap 3: `DataSync` dengan `path` kosong berarti snapshot penuh. Jalur memakai kunci teks; tabel berkunci angka dikirim utuh (`shared/Logic/DataPath`). Migrasi bekerja pada salinan data. Cheat Studio dipanggil lewat `ServerStorage.DebugCommand` (BindableFunction, bukan Remote). `missions.chainIndex` data baru bernilai 1. |
| 2026-11-30 | M1 tahap 4: map sementara dibangun dengan `tools/BuildPlaceholderMap.luau` dan disimpan di place (tidak dikelola Rojo). Posisi dihitung `shared/Logic/PlotLayout`. Pemain muncul lewat `RespawnLocation`; pemain tanpa plot (lebih dari 8) memakai SpawnLocation tengah. |
| 2026-11-30 | M1 tahap 5: HUD (koin dan level) berada di baris atas Roblox saat layar mendatar, supaya tidak tertutup chat; saat layar tegak turun ke bawah baris atas dan rata kanan. Ukuran piksel tetap, tinggi 44. |
| 2026-11-30 | M2: rating toko tanpa kunjungan = 75. Stok habis hanya menurunkan rating saat online. Pecahan penjualan disimpan di `salesCarry` (data versi 2). Produk boleh dibuka walau belum ada peminat (diberi peringatan). XP dikumpulkan sekarang, naik level di M5. Panel toko dan penerimaan truk lewat ProximityPrompt (GDD 8.3, 8.4, 8.6). |
| 2026-11-30 | M2 terbuka: pemain bisa macet jika koin kurang dari harga batch termurah dan stok habis. Dibahas paling lambat M5. |
| 2026-11-30 | M2 tahap 2: model toko sementara dibuat dengan `tools/BuildShopModels.luau` di `ReplicatedStorage/Assets/Shops/<shopType>`. Aturan model: `PrimaryPart` bernama `Root` di tengah lantai, depan menghadap `LookVector`, muat di area 24×16, meja kasir bernama `Counter`. `ShopService` menaruhnya di atas `BuildingPad` petak. |
| 2026-11-30 | M2 tahap 3: memesan dan membuka produk hanya untuk toko yang terpasang; kiriman yang sudah dibayar tetap bisa diterima. Penolakan wajar dikirim lewat `Notify`; permintaan tidak wajar diabaikan tanpa pesan. |
| 2026-11-30 | M2 tahap 4: penjualan diselesaikan saat keluar dan sebelum stok/produk berubah. Statistik memakai tanggal UTC; penjualan offline masuk hari saat data dimuat. Cheat Studio `away <menit>` menjalankan penjualan offline buatan (GDD 8.4). |
| 2026-11-30 | Rojo diturunkan dari 7.7.1 ke 7.6.1 (beserta plugin Studio) karena `rojo serve` 7.7.1 mati saat file berubah (rojo-rbx/rojo issue #1338). Uji buatan: 7.7.1 crash saat folder modul diganti file modul, 7.6.1 bertahan. Naik lagi setelah perbaikan resmi dirilis. |
| 2026-11-30 | M2 tahap 5: teks dan status tombol layar toko dihitung `client/UI/ShopViewModel` (fungsi murni). Meteran stok berada di bawah baris atas dan menampilkan toko terpasang pertama (toko terdekat menyusul di M5). Bintang rating = rating ÷ 20, dibulatkan, 1–5. Prompt "Kelola Toko" dibuat server (tag `ShopPrompt`) dan disembunyikan client dari bukan pemilik; jarak 12 stud. Hasil offline tampil sebagai pop-up, pesan lain sebagai toast 3 detik. |
| 2026-11-30 | M2 tahap 6: truk dibuat client dan hanya terlihat oleh pemiliknya; masuk dari ujung kanan plot, parkir di depan toko, lalu punya prompt "Terima" (server tetap memvalidasi, tanpa syarat jarak karena panel juga bisa menerima). Model sementara dari `tools/BuildTruckModel.luau`. |
