--!strict
-- Uji truk (M2 tahap 6). Jalankan lewat MCP execute_luau pada DataModel Server SAAT PLAYTEST.
-- Truk yang bergerak dan tombol "Terima" diuji terpisah di sisi client.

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

local ok, err = pcall(function()
	local TruckPath = load(shared_.Logic.TruckPath)
	local DataService = load(services.DataService)
	local TruckController = load(client.Controllers.TruckController)

	-- Plot 1 menghadap +Z, pusat (-106, -96)
	local start = TruckPath.getPose(1, 1, 30, 30, 1)
	check("mulai di ujung kanan", start.x == -106 + 88 and start.z == -96 + 18 and not start.arrived)
	local middle = TruckPath.getPose(1, 1, 15, 30, 1)
	check("setengah jalan", middle.x == (start.x + -176) / 2)
	local parked = TruckPath.getPose(1, 1, 0, 30, 1)
	check("parkir di depan petak 1", parked.x == -176 and parked.arrived and parked.headingX == -1)
	check("tetap parkir setelah lewat", TruckPath.getPose(1, 1, -500, 30, 1).x == -176)
	check("sisa waktu berlebih tetap di ujung", TruckPath.getPose(1, 1, 31, 30, 1).x == start.x)
	check("truk kedua tidak bertumpuk", TruckPath.getPose(1, 1, 0, 30, 2).x == -166)
	-- Plot 2 menghadap -Z: kanan dan kiri terbalik
	local mirrored = TruckPath.getPose(2, 1, 0, 30, 1)
	check("plot berhadapan", mirrored.x == -36 and mirrored.z == -32 - 18 and mirrored.headingX == 1)
	check("jalur di dalam jalan", TruckPath.getPose(2, 3, 5, 30, 1).z > -84 and parked.z < -44)

	-- Truk dari data
	local data = DataService.createDefaultData()
	check("tanpa kiriman tanpa truk", #TruckController.getTrucks(data) == 0)
	local delivery = { productId = "bread_white", quantity = 20, arriveAt = 1000 }
	table.insert(data.shops.bakery.deliveries, delivery)
	table.insert(data.shops.bakery.deliveries, table.clone(delivery))
	local trucks = TruckController.getTrucks(data)
	check("satu truk per kiriman", #trucks == 2)
	check("kunci unik", trucks[1].key ~= trucks[2].key)
	check("waktu kirim dari config", trucks[1].totalSeconds == 30 and trucks[1].slot == 1)
	check("nomor kiriman", trucks[1].index == 1 and trucks[2].index == 2)
	data.street.slots[1] = nil
	check("toko dicopot tetap punya truk", #TruckController.getTrucks(data) == 2)

	-- Model
	local template = (ReplicatedStorage :: any).Assets.Vehicles.Truck
	check("model: Root", template.PrimaryPart ~= nil and math.abs(template:GetPivot().Position.Y) < 0.001)
	local solid = 0
	for _, part in template:GetDescendants() do
		if part:IsA("BasePart") and (part.CanCollide or not part.Anchored) then
			solid += 1
		end
	end
	check("model: terkunci dan bisa ditembus", solid == 0)
	check("model: kabin di depan", template.Cab.Position.Z < template.Cargo.Position.Z)
end)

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
