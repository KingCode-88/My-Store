# CLAUDE.md — My Shops Remake (Roblox)

Game tycoon/simulasi toko multiplayer di Roblox, terinspirasi *My Shops* (Facebook, 2010).
**Sumber kebenaran desain: `docs/GDD.md`.** Baca bagian yang relevan sebelum menulis kode. Kalau ada yang bertentangan dengan GDD, tanyakan dulu, jangan menebak.

## Stack & alur kerja
- Bahasa: **Luau**, setiap file diawali `--!strict`.
- **Rojo** menyinkronkan `src/` ke Studio. File lokal adalah sumber kebenaran kode. **Jangan** mengedit script langsung di Studio lewat MCP, karena akan tertimpa Rojo.
- **Studio MCP** dipakai untuk: membaca struktur place, membangun map/model di Workspace & `ReplicatedStorage/Assets`, menjalankan uji (`execute_luau`), dan playtest.
- Data pemain memakai **ProfileStore** (di `Packages/`) dengan session lock.
- Lint & format: `selene src` dan `stylua src`. Jalankan keduanya sebelum menyatakan tugas selesai.

## Struktur
- `src/server/Services/*` → service server (pola `Init()` lalu `Start()`), dimuat oleh `Main.server.luau`.
- `src/client/Controllers/*` → controller client, dimuat oleh `Main.client.luau`.
- `src/client/UI/` → `Components/` (komponen dasar) dan `Screens/` (layar).
- `src/shared/Config/*` → **semua angka & konten** (harga, timer, peluang, biaya).
- `src/shared/Logic/*` → fungsi **murni** (tanpa Instance, tanpa yield) untuk rumus: XP, drop, simulasi offline, biaya upgrade, rating.
- `src/shared/Net/Remotes.luau` → satu-satunya tempat mendefinisikan Remote (lihat GDD Bagian 9).
- `src/shared/Types.luau` → tipe bersama (skema data di GDD Bagian 7).
- `tests/` → skrip uji yang dijalankan lewat MCP `execute_luau`.

## Aturan wajib
1. **Server-authoritative.** Client hanya mengirim niat. Koin, stok, material, XP, dan trade dihitung & divalidasi di server.
2. **Validasi setiap Remote:** tipe argumen, angka bulat & dalam batas, ID ada di Config, kepemilikan, jarak (jika relevan), dan rate limit (`Util/RateLimiter`).
3. **Tanpa angka ajaib.** Semua nilai dari `Config`. Kalau butuh nilai baru, tambahkan ke Config dan ke GDD.
4. **Drop material hanya dari layanan manual & VIP**, tidak pernah dari penjualan otomatis/offline (GDD 8.9).
5. **Trade** mengikuti state machine GDD 8.12 persis. Langkah eksekusi tanpa yield, cek ulang inventori, dan simpan log.
6. **Tidak ada item gameplay yang dijual dengan Robux**, dan tidak ada booster peluang drop (GDD Bagian 11).
7. Teks yang diketik pemain dan dilihat pemain lain **wajib** difilter dengan `TextService`.
8. Waktu memakai `os.time()` / `workspace:GetServerTimeNow()` di server, bukan dari client.
9. Fitur debug/cheat hanya di `DebugService` dan hanya aktif saat `RunService:IsStudio()`.
10. Pemain mobile: interaksi lewat ProximityPrompt/tap, tombol UI minimal 44×44 px.

## Konvensi
- Modul/file `PascalCase`, fungsi/variabel `camelCase`, konstanta Config `UPPER_SNAKE_CASE`.
- ID konten `snake_case` (`"bakery"`, `"bread_white"`, `"wheat_r"`).
- Teks UI berbahasa Indonesia dan disimpan di Config (`displayName`), bukan ditulis langsung di logika.
- Jangan membuat Remote, DataStore, atau service baru tanpa menambahkannya ke GDD.

## Cara mengerjakan tugas
1. Baca GDD bagian terkait dan milestone yang sedang dikerjakan (GDD Bagian 13).
2. Tulis rencana singkat: file yang diubah, fungsi baru, dan cara mengujinya. Tunggu persetujuan untuk tugas besar.
3. Implementasi dalam langkah kecil. Hanya ubah file yang perlu.
4. Uji: jalankan skrip di `tests/` atau playtest lewat MCP, lalu baca output/error.
5. Laporkan: apa yang berubah, hasil uji, dan hal yang belum selesai.
6. Jika ada keputusan desain baru, catat di `docs/DECISIONS.md`.

## Milestone saat ini
<!-- Perbarui baris ini setiap pindah milestone -->
M2 — Toko Roti, Stok & Truk (lihat GDD Bagian 13).
