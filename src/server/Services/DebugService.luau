--!strict
-- Cheat untuk pengujian. HANYA aktif di Studio.
-- Dipakai dari Command Bar (sisi server) saat playtest:
--   game.ServerStorage.DebugCommand:Invoke("coins", 1000)
--   print(game.ServerStorage.DebugCommand:Invoke("info"))

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local DataService = require(script.Parent.DataService)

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

local function run(command: any, argument: any): string
	if command == "coins" then
		return addCoins(argument)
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
