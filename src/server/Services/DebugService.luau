--!strict
-- Cheat untuk pengujian. HANYA aktif di Studio.
-- Dipakai dari Command Bar (sisi server) saat playtest:
--   game.ServerStorage.DebugCommand:Invoke("coins", 1000)
--   print(game.ServerStorage.DebugCommand:Invoke("info"))
--   print(game.ServerStorage.DebugCommand:Invoke("away", 10)) -- seolah pergi 10 menit

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local DataService = require(script.Parent.DataService)
local SalesService = require(script.Parent.SalesService)

local DebugService = {}

local function describe(): string
	local lines: { string } = {}
	for _, player in Players:GetPlayers() do
		local data = DataService.get(player)
		if data then
			table.insert(lines, `{player.Name}: koin {data.coins}, level {data.level}, xp {data.xp}`)
		else
			table.insert(lines, `{player.Name}: data belum dimuat`)
		end
	end
	return table.concat(lines, "\n")
end

-- Menambah (atau mengurangi) koin semua pemain di playtest. Koin tidak bisa di bawah nol.
local function addCoins(amount: any): string
	if type(amount) ~= "number" or amount % 1 ~= 0 then
		return "Jumlah koin harus bilangan bulat"
	end

	for _, player in Players:GetPlayers() do
		local data = DataService.get(player)
		if data then
			DataService.setValue(player, { "coins" }, math.max(data.coins + amount, 0))
		end
	end
	return describe()
end

-- Menjalankan penjualan offline seolah semua pemain pergi selama sekian menit.
local function away(minutes: any): string
	if type(minutes) ~= "number" or not (minutes > 0) or minutes == math.huge then
		return "Jumlah menit harus angka lebih dari 0"
	end

	local lines: { string } = {}
	for _, player in Players:GetPlayers() do
		local summary = SalesService.debugAway(player, math.floor(minutes * 60))
		if summary then
			table.insert(lines, `{player.Name}: terjual {summary.sold}, +{summary.coins} koin`)
		end
	end
	return table.concat(lines, "\n")
end

local function run(command: any, argument: any): string
	if command == "coins" then
		return addCoins(argument)
	elseif command == "away" then
		return away(argument)
	elseif command == "info" then
		return describe()
	end
	return `Perintah tidak dikenal: {command}`
end

function DebugService.Start()
	if not RunService:IsStudio() then
		return
	end

	local bindable = Instance.new("BindableFunction")
	bindable.Name = "DebugCommand"
	bindable.OnInvoke = run
	bindable.Parent = ServerStorage
end

return DebugService
