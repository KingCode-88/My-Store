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
