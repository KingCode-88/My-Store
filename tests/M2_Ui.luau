--!strict
-- Uji layar toko (M2 tahap 5). Jalankan lewat MCP execute_luau pada DataModel Server SAAT PLAYTEST.
-- Ketukan tombol sungguhan diuji terpisah di sisi client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local shared_ = ReplicatedStorage:WaitForChild("Shared") :: any
local services = (ServerScriptService :: any).Server.Services:Clone()
local client = (StarterPlayer :: any).StarterPlayerScripts.Client:Clone()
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

local sandbox = Instance.new("Folder")

local ok, err = pcall(function()
	local Rating = load(shared_.Logic.Rating)
	local DataService = load(services.DataService)
	local ShopViewModel = load(client.UI.ShopViewModel)
	local ShopPanel = load(client.UI.Screens.ShopPanel)
	local Notices = load(client.UI.Screens.Notices)

	local function newData()
		return DataService.createDefaultData()
	end

	check(
		"bintang",
		Rating.getStars(75) == 4 and Rating.getStars(0) == 1 and Rating.getStars(100) == 5 and Rating.getStars(20) == 1
	)

	-- Tampilan toko baru
	local data = newData()
	local view = ShopViewModel.build(data, "bakery", 1000, {})
	check("judul", view.title == "Toko Roti · Level 1")
	check("rating", view.rating == "★★★★☆ 75 · Beauty 0")
	check("truk", view.trucks == "Truk dipakai: 0/1" and #view.deliveries == 0)
	check("6 produk berurutan", #view.products == 6 and view.products[1].productId == "bread_white")
	local bread, croissant, donut = view.products[1], view.products[2], view.products[3]
	check("roti: tombol pesan", bread.buttonText == "Pesan 20 (40 koin)" and bread.enabled and bread.note == "")
	check("roti: batas batch", bread.batches == 1 and bread.maxBatches == 2)
	check("croissant: bisa dibuka", croissant.buttonText == "Buka (100 koin)" and croissant.enabled)
	check("croissant: belum ada peminat", string.find(croissant.note, "Belum ada pelanggan") ~= nil)
	check("donat: butuh level", donut.buttonText == "Butuh toko level 2" and not donut.enabled)
	local two = ShopViewModel.build(data, "bakery", 1000, { bread_white = 2 }).products[1]
	check("pilih 2 batch", two.buttonText == "Pesan 40 (80 koin)" and two.batches == 2)
	check("batch dibatasi", ShopViewModel.build(data, "bakery", 1000, { bread_white = 99 }).products[1].batches == 2)
	check("batch minimal 1", ShopViewModel.build(data, "bakery", 1000, { bread_white = 0 }).products[1].batches == 1)

	local poor = newData()
	poor.coins = 10
	local poorBread = ShopViewModel.build(poor, "bakery", 1000, {}).products[1]
	check("koin kurang: tombol mati", not poorBread.enabled and poorBread.note == "Koin tidak cukup.")

	-- Kiriman
	local busy = newData()
	table.insert(busy.shops.bakery.deliveries, { productId = "bread_white", quantity = 20, arriveAt = 1030 })
	local waiting = ShopViewModel.build(busy, "bakery", 1000, {})
	check(
		"menunggu truk",
		waiting.deliveries[1].text == "20 Roti Tawar · tiba 00:30" and not waiting.deliveries[1].ready
	)
	check("stok di jalan tampil", string.find(waiting.products[1].info, "+20 di jalan", 1, true) ~= nil)
	check("truk penuh: tombol mati", not waiting.products[1].enabled)
	local arrived = ShopViewModel.build(busy, "bakery", 1030, {})
	check("truk tiba", arrived.deliveries[1].text == "20 Roti Tawar sudah tiba!" and arrived.deliveries[1].ready)

	-- Meteran stok
	local function meter(stock: number): string
		local target = newData()
		target.shops.bakery.stock.bread_white = stock
		return ShopViewModel.getStockMeter(target, "bakery")
	end
	check("meteran 40", meter(40) == "Stok 40 · habis ±32 mnt")
	check("meteran habis", meter(0) == "Stok habis!")
	check("meteran jam", meter(400) == "Stok 400 · habis ±5 jam 20 mnt")
	check("meteran sebentar", meter(1) == "Stok 1 · habis ±<1 mnt")
	local idle = newData()
	idle.shops.bakery.customers.bakery_c1.unlocked = false
	idle.shops.bakery.stock.bread_white = 5
	check("meteran tanpa pelanggan", ShopViewModel.getStockMeter(idle, "bakery") == "Stok 0")
	check("toko meteran", ShopViewModel.getMeterShop(data) == "bakery")
	local removed = newData()
	removed.street.slots[1] = nil
	check("tanpa toko terpasang", ShopViewModel.getMeterShop(removed) == nil)

	-- Layar Panel Toko
	local function ignore() end
	local panel = ShopPanel.new(sandbox, {
		order = ignore,
		unlock = ignore,
		claim = ignore,
		setBatches = ignore,
		close = ignore,
	})
	check("panel tersembunyi di awal", panel.gui.Enabled == false)
	panel.render(waiting)
	panel.setVisible(true)
	check("panel tampil", panel.gui.Enabled == true)
	local content = (panel.gui :: any).Window.Content
	check("judul panel", (panel.gui :: any).Window.Title.Text == "Toko Roti · Level 1")
	check("baris kiriman", content.Deliveries.Delivery1.Visible and content.Deliveries.Delivery1.Claim.Visible)
	local breadRow = content.Products.bread_white
	check("tombol pesan terisi", breadRow.Controls.Action.Text == "Pesan 20 (40 koin)")
	check("tombol bertambah tersedia", breadRow.Controls.Plus.Visible and breadRow.Controls.Minus.Visible)
	check("terkunci: tanpa tombol jumlah", not content.Products.croissant.Controls.Plus.Visible)
	local small = 0
	for _, instance in panel.gui:GetDescendants() do
		if instance:IsA("TextButton") and instance.Size.Y.Offset < 44 then
			small += 1
		end
	end
	check("semua tombol tinggi >= 44", small == 0)
	local countBefore = #content.Products:GetChildren()
	panel.render(view)
	check("render ulang tidak menggandakan", #content.Products:GetChildren() == countBefore)
	check("kiriman hilang disembunyikan", content.Deliveries.Delivery1.Visible == false)

	-- Pesan & pop-up
	local notices = Notices.new(sandbox)
	notices.toast("error", "Koin tidak cukup.")
	local toast = (sandbox :: any).Toast.Message
	check("toast tampil", toast.Visible and toast.Text == "Koin tidak cukup.")
	notices.popup("Judul", "Isi")
	local popup = (sandbox :: any).Popup
	check("pop-up tampil", popup.Enabled and popup.Window.Content.Body.Text == "Isi")
end)

sandbox:Destroy()
services:Destroy()
client:Destroy()

if not ok then
	table.insert(failures, "error: " .. tostring(err))
end

local report = `LULUS: {passed}, GAGAL: {#failures}`
if #failures > 0 then
	report ..= "\n- " .. table.concat(failures, "\n- ")
end
return report
