--!strict
-- Uji Remotes dan NetService (M1 tahap 2). Jalankan lewat MCP execute_luau pada DataModel Edit.
-- Membuat folder ReplicatedStorage.Remotes sementara, lalu menghapusnya lagi.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

assert(ReplicatedStorage:FindFirstChild("Remotes") == nil, "Folder Remotes sudah ada, uji dibatalkan")

local shared_ = ReplicatedStorage:WaitForChild("Shared") :: any
local serviceClone = (ServerScriptService :: any).Server.Services.NetService:Clone()
local load = require :: any

local Game = load(shared_.Config.Game)
local Remotes = load(shared_.Net.Remotes)
local NetService = load(serviceClone)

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
	local total, fromClient = 0, 0
	for name, definition in Remotes.LIST do
		total += 1
		if definition.direction == "ClientToServer" then
			fromClient += 1
			check(`{name} punya batas`, Game.RATE_LIMITS[name] ~= nil)
		end
	end
	check("ada 29 remote", total == 29)
	check("ada 24 remote dari client", fromClient == 24)
	for name in Game.RATE_LIMITS do
		check(`batas {name} punya remote`, Remotes.LIST[name] ~= nil)
	end

	NetService.Init()
	local folder = ReplicatedStorage:FindFirstChild("Remotes") :: Instance
	check("folder dibuat", folder ~= nil and #folder:GetChildren() == 29)
	check("OrderStock adalah RemoteEvent", folder:FindFirstChild("OrderStock"):IsA("RemoteEvent"))
	check("GetSnapshot adalah RemoteFunction", folder:FindFirstChild("GetSnapshot"):IsA("RemoteFunction"))

	local playerA = { Name = "UjiA", UserId = -101 } :: any
	local playerB = { Name = "UjiB", UserId = -102 } :: any

	local calls = 0
	NetService.onEvent("OrderStock", function()
		calls += 1
		return nil
	end)

	for _ = 1, 20 do
		NetService.dispatch("OrderStock", playerA, {})
	end
	check(`spam 20x hanya diproses 5x (hasil {calls})`, calls == 5)
	check("pemain lain tidak ikut dibatasi", NetService.dispatch("OrderStock", playerB, {}) == true)

	local badCalls = 0
	NetService.onEvent("Craft", function()
		badCalls += 1
		return nil
	end)
	check("payload teks ditolak", NetService.dispatch("Craft", playerA, "curang") == false)
	check("payload angka ditolak", NetService.dispatch("Craft", playerB, 5) == false)
	check("handler tidak terpanggil untuk payload salah", badCalls == 0)

	check("remote tanpa handler diabaikan", NetService.dispatch("UpgradeShop", playerA, {}) == false)
	check("remote ke client tidak bisa dipanggil client", NetService.dispatch("DataSync", playerA, {}) == false)
	check("remote tak dikenal diabaikan", NetService.dispatch("Hack", playerA, {}) == false)

	NetService.onFunction("GetSnapshot", function()
		return "data"
	end)
	local accepted, result = NetService.dispatch("GetSnapshot", playerA, nil)
	check("function mengembalikan hasil", accepted and result == "data")
	local acceptedAgain, resultAgain = NetService.dispatch("GetSnapshot", playerA, nil)
	check("function kedua dibatasi", not acceptedAgain and resultAgain == nil)

	local noop = function()
		return nil
	end
	check("handler ganda ditolak", not pcall(NetService.onEvent, "OrderStock", noop))
	check("jenis salah ditolak", not pcall(NetService.onEvent, "GetSnapshot", noop))
	check("arah salah ditolak", not pcall(NetService.onEvent, "Notify", noop))
	check("kirim ke remote client ditolak", not pcall(NetService.fireAllClients, "OrderStock", {}))
end)

local leftover = ReplicatedStorage:FindFirstChild("Remotes")
if leftover then
	leftover:Destroy()
end
serviceClone:Destroy()

if not ok then
	table.insert(failures, "error: " .. tostring(err))
end

local report = `LULUS: {passed}, GAGAL: {#failures}`
if #failures > 0 then
	report ..= "\n- " .. table.concat(failures, "\n- ")
end
return report
