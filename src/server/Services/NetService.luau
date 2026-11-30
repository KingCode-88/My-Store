--!strict
-- Membuat Remote dan menjadi satu-satunya pintu masuk permintaan client (GDD 5.4 dan 9).
-- Di sini diperiksa: batas kecepatan dan bentuk payload.
-- Isi payload, kepemilikan, dan jarak diperiksa oleh handler masing-masing service.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Shared.Config.Game)
local Remotes = require(ReplicatedStorage.Shared.Net.Remotes)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)

-- payload berasal dari client: jangan percaya isinya sebelum divalidasi.
export type Handler = (player: Player, payload: { [any]: any }?) -> any

local NetService = {}

local instances: { [string]: Instance } = {}
local handlers: { [string]: Handler } = {}
local limiters: { [string]: RateLimiter.RateLimiter } = {}
local violations: { [Player]: { [string]: number } } = {}

local function register(name: string, kind: Remotes.RemoteKind, handler: Handler)
	local definition = Remotes.LIST[name]
	assert(
		definition ~= nil and definition.kind == kind and definition.direction == "ClientToServer",
		`Remote {kind} dari client tidak dikenal: {name}`
	)
	assert(handlers[name] == nil, `Remote {name} sudah punya handler`)
	handlers[name] = handler
end

-- Pelanggaran tidak membuat pemain di-kick, karena bisa jadi hanya lag.
-- TODO M12: kirim ke TelemetryService.
local function recordViolation(player: Player, name: string)
	local counts = violations[player]
	if counts == nil then
		counts = {}
		violations[player] = counts
	end

	local count = (counts[name] or 0) + 1
	counts[name] = count
	if count % Game.NET.VIOLATION_LOG_EVERY == 0 then
		warn(`[NetService] {player.Name} melewati batas {name} ({count} pelanggaran)`)
	end
end

-- Mendaftarkan handler untuk RemoteEvent dari client.
function NetService.onEvent(name: string, handler: Handler)
	register(name, "Event", handler)
end

-- Mendaftarkan handler untuk RemoteFunction dari client. Nilai kembaliannya dikirim ke client.
function NetService.onFunction(name: string, handler: Handler)
	register(name, "Function", handler)
end

-- Memproses satu permintaan client. Mengembalikan (diterima, hasil handler).
-- Dipakai oleh koneksi remote dan oleh skrip uji.
function NetService.dispatch(name: string, player: Player, payload: any): (boolean, any)
	local limiter = limiters[name]
	if limiter == nil then
		return false, nil
	end

	if not limiter:check(player) then
		recordViolation(player, name)
		return false, nil
	end

	if payload ~= nil and type(payload) ~= "table" then
		return false, nil
	end

	local handler = handlers[name]
	if handler == nil then
		return false, nil
	end

	return true, handler(player, payload)
end

local function getEvent(name: string): RemoteEvent
	local definition = Remotes.LIST[name]
	assert(
		definition ~= nil and definition.kind == "Event" and definition.direction == "ServerToClient",
		`Remote ke client tidak dikenal: {name}`
	)
	return instances[name] :: RemoteEvent
end

function NetService.fireClient(player: Player, name: string, payload: any)
	getEvent(name):FireClient(player, payload)
end

function NetService.fireAllClients(name: string, payload: any)
	getEvent(name):FireAllClients(payload)
end

function NetService.Init()
	local folder = Instance.new("Folder")
	folder.Name = Remotes.FOLDER_NAME

	for name, definition in Remotes.LIST do
		local remote = Instance.new(if definition.kind == "Event" then "RemoteEvent" else "RemoteFunction")
		remote.Name = name
		remote.Parent = folder
		instances[name] = remote

		if definition.direction == "ClientToServer" then
			local limit = (Game.RATE_LIMITS :: any)[name]
			assert(limit ~= nil, `Remote {name} belum punya batas di Config/Game.RATE_LIMITS`)
			limiters[name] = RateLimiter.new(limit.maxCalls, limit.windowSeconds)
		end
	end

	folder.Parent = ReplicatedStorage
end

function NetService.Start()
	for name, definition in Remotes.LIST do
		if definition.direction ~= "ClientToServer" then
			continue
		end

		if definition.kind == "Event" then
			(instances[name] :: RemoteEvent).OnServerEvent:Connect(function(player: Player, payload: any)
				NetService.dispatch(name, player, payload)
			end)
		else
			(instances[name] :: RemoteFunction).OnServerInvoke = function(player: Player, payload: any): any
				local _, result = NetService.dispatch(name, player, payload)
				return result
			end
		end
	end

	Players.PlayerRemoving:Connect(function(player)
		for _, limiter in limiters do
			limiter:reset(player)
		end
		violations[player] = nil
	end)
end

return NetService
