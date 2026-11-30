--!strict
-- Uji tata letak plot, map di Workspace, dan pembagian plot (M1 tahap 4).
-- Jalankan lewat MCP execute_luau pada DataModel Edit, setelah map dibangun.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local shared_ = ReplicatedStorage:WaitForChild("Shared"):Clone() :: any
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
	local PlotService = load(services.PlotService)
	local map = Game.MAP

	-- Tata letak
	local width, depth = PlotLayout.getMapSize()
	check("ukuran map 376x216", width == 376 and depth == 216)
	check("lebar plot 164", PlotLayout.getPlotWidth() == 164)

	local expectedZ = { -96, -32, 32, 96 }
	for index = 1, map.PLOT_COUNT do
		local plot = PlotLayout.getPlot(index)
		local row = (index - 1) % 4 + 1
		check(`plot {index}: baris`, plot.centerZ == expectedZ[row])
		check(`plot {index}: kolom`, plot.centerX == if index <= 4 then -106 else 106)
		check(`plot {index}: berhadapan`, plot.facing == if row % 2 == 1 then 1 else -1)

		local spawnData = PlotLayout.getSpawn(index)
		local distance = (spawnData.z - plot.centerZ) * plot.facing
		check(`plot {index}: titik muncul di jalan sendiri`, distance > 12 and distance < 12 + map.STREET_WIDTH / 2)

		local first, last = PlotLayout.getSlot(index, 1), PlotLayout.getSlot(index, 6)
		check(`plot {index}: petak 1 di kiri pemandang`, (first.x - last.x) * plot.facing == -140)
		check(`plot {index}: bangunan di belakang`, (first.decorZ - first.buildingZ) * plot.facing == 12)
	end

	local slots = {}
	for plotIndex = 1, map.PLOT_COUNT do
		for slotIndex = 1, map.SLOTS_PER_PLOT do
			table.insert(slots, PlotLayout.getSlot(plotIndex, slotIndex))
		end
	end
	local overlaps, outside = 0, 0
	for i, a in slots do
		if math.abs(a.x) + map.SLOT_SIZE / 2 > width / 2 or math.abs(a.z) + map.SLOT_SIZE / 2 > depth / 2 then
			outside += 1
		end
		for j = i + 1, #slots do
			local b = slots[j]
			if math.abs(a.x - b.x) < map.SLOT_SIZE and math.abs(a.z - b.z) < map.SLOT_SIZE then
				overlaps += 1
			end
		end
	end
	check("48 petak tidak bertumpuk", #slots == 48 and overlaps == 0)
	check("semua petak di dalam map", outside == 0)
	check("4 jalan", #PlotLayout.getStreets() == 4)
	check("nomor plot 0 ditolak", not pcall(PlotLayout.getPlot, 0))
	check("nomor plot 9 ditolak", not pcall(PlotLayout.getPlot, 9))
	check("nomor petak 7 ditolak", not pcall(PlotLayout.getSlot, 1, 7))

	-- Map di Workspace
	local plots = (workspace :: any).Map.Plots
	check("workspace: 8 plot", #plots:GetChildren() == 8)
	for index = 1, map.PLOT_COUNT do
		local model = plots:FindFirstChild(`Plot{index}`)
		local count = 0
		for slotIndex = 1, map.SLOTS_PER_PLOT do
			local slotModel = model and model:FindFirstChild(`Slot{slotIndex}`)
			local expected = PlotLayout.getSlot(index, slotIndex)
			if
				slotModel
				and (slotModel.BuildingPad.Position - Vector3.new(expected.x, 0.1, expected.buildingZ)).Magnitude < 0.01
				and (slotModel.DecorPad.Position - Vector3.new(expected.x, 0.1, expected.decorZ)).Magnitude < 0.01
			then
				count += 1
			end
		end
		check(`workspace plot {index}: 6 petak pada posisinya`, count == 6)

		local spawnPoint = model and model:FindFirstChild("SpawnPoint")
		local facing = PlotLayout.getPlot(index).facing
		check(
			`workspace plot {index}: titik muncul menghadap bangunan`,
			spawnPoint ~= nil
				and spawnPoint.Neutral
				and spawnPoint.Duration == 0
				and spawnPoint.CFrame.LookVector.Z * facing < -0.99
		)
		check(`workspace plot {index}: papan nama`, model ~= nil and model:FindFirstChild("OwnerLabel", true) ~= nil)
	end

	-- Pembagian plot
	local players = {}
	local used: { [number]: boolean } = {}
	for number = 1, 8 do
		players[number] = { Name = `Uji{number}` } :: any
		local index = PlotService.claim(players[number])
		check(`pemain {number}: plot unik`, index ~= nil and not used[index])
		if index then
			used[index] = true
		end
	end
	check("klaim ulang tetap plot yang sama", PlotService.claim(players[2]) == 2)
	local extra = { Name = "Uji9" } :: any
	check("pemain ke-9 tidak dapat plot", PlotService.claim(extra) == nil)
	check("lepas plot", PlotService.release(players[3]) == 3 and PlotService.getOwner(3) == nil)
	check("lepas dua kali diabaikan", PlotService.release(players[3]) == nil)
	check("plot yang dilepas dipakai lagi", PlotService.claim(extra) == 3 and PlotService.getPlotIndex(extra) == 3)
end)

shared_:Destroy()
services:Destroy()

if not ok then
	table.insert(failures, "error: " .. tostring(err))
end

local report = `LULUS: {passed}, GAGAL: {#failures}`
if #failures > 0 then
	report ..= "\n- " .. table.concat(failures, "\n- ")
end
return report
