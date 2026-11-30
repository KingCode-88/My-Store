--!strict
-- Uji model toko dan ShopService (M2 tahap 2).
-- Jalankan lewat MCP execute_luau pada DataModel Server SAAT PLAYTEST.
-- Membangun toko uji di plot 8, lalu menghapusnya lagi.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local shared_ = ReplicatedStorage:WaitForChild("Shared") :: any
local services = (ServerScriptService :: any).Server.Services:Clone()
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

local ok, err = pcall(function()
	local Game = load(shared_.Config.Game)
	local PlotLayout = load(shared_.Logic.PlotLayout)
	local DataService = load(services.DataService)
	local PlotService = load(services.PlotService)
	local ShopService = load(services.ShopService)

	-- Model
	local template = (ReplicatedStorage :: any).Assets.Shops.bakery
	check("model: punya Root", template.PrimaryPart ~= nil and template.PrimaryPart.Name == "Root")
	check("model: pivot di lantai", math.abs(template:GetPivot().Position.Y) < 0.001)
	check("model: punya meja kasir", template:FindFirstChild("Counter") ~= nil)
	check("model: papan nama", template.SignBoard:FindFirstChildOfClass("SurfaceGui").ShopName.Text == "Toko Roti")
	local boxCFrame, size = template:GetBoundingBox()
	local offset = boxCFrame.Position - template:GetPivot().Position
	check("model: lebar muat", math.abs(offset.X) + size.X / 2 <= Game.MAP.SLOT_SIZE / 2)
	check("model: dalam muat", math.abs(offset.Z) + size.Z / 2 <= Game.MAP.BUILDING_DEPTH / 2)
	local anchored = true
	for _, part in template:GetDescendants() do
		if part:IsA("BasePart") and not part.Anchored then
			anchored = false
		end
	end
	check("model: semua part terkunci", anchored)

	-- Daftar toko yang harus berdiri
	local data = DataService.createDefaultData()
	local placements = ShopService.getPlacements(data)
	check(
		"baru: satu toko roti di petak 1",
		#placements == 1 and placements[1].slot == 1 and placements[1].shopType == "bakery"
	)
	data.street.slots[2] = "cafe"
	check("petak tertutup diabaikan", #ShopService.getPlacements(data) == 1)
	data.street.unlockedSlots = 3
	data.street.slots[3] = "tidak_ada"
	check("jenis tak dikenal diabaikan", #ShopService.getPlacements(data) == 2)

	-- Membangun di map (plot 8, untuk pemain tiruan)
	PlotService.Init()
	local fillers = {}
	for index = 1, 7 do
		fillers[index] = { Name = `Isi{index}` } :: any
		PlotService.claim(fillers[index])
	end
	local fake = { Name = "Uji", UserId = -500 } :: any
	check("pemain uji di plot 8", PlotService.claim(fake) == 8)

	local plot = (workspace :: any).Map.Plots.Plot8
	check("plot 8 kosong sebelum uji", plot.Slot1:FindFirstChild("Shop") == nil)
	ShopService.build(fake, DataService.createDefaultData())
	local model = ShopService.getModel(fake, "bakery")
	check("toko berdiri di petak 1", model ~= nil and model.Parent == plot.Slot1)
	if model then
		local slot = PlotLayout.getSlot(8, 1)
		local pivot = model:GetPivot()
		check(
			"posisi di tengah petak, di atas lantai",
			(pivot.Position - Vector3.new(slot.x, 0.2, slot.buildingZ)).Magnitude < 0.01
		)
		check("menghadap jalan", pivot.LookVector.Z * slot.facing > 0.99)
		check("meja kasir di sisi jalan", ((model :: any).Counter.Position.Z - pivot.Position.Z) * slot.facing > 0)
		check(
			"atribut pemilik",
			model:GetAttribute("OwnerUserId") == -500 and model:GetAttribute("ShopType") == "bakery"
		)
	end

	ShopService.build(fake, DataService.createDefaultData())
	local count = 0
	for _, child in plot.Slot1:GetChildren() do
		if child.Name == "Shop" then
			count += 1
		end
	end
	check("bangun ulang tidak menggandakan", count == 1)

	ShopService.clear(fake)
	ShopService.clear(fake)
	check("dihapus saat dibersihkan", plot.Slot1:FindFirstChild("Shop") == nil)
	check("tidak tercatat lagi", ShopService.getModel(fake, "bakery") == nil)
end)

services:Destroy()

if not ok then
	table.insert(failures, "error: " .. tostring(err))
end

local report = `LULUS: {passed}, GAGAL: {#failures}`
if #failures > 0 then
	report ..= "\n- " .. table.concat(failures, "\n- ")
end
return report
