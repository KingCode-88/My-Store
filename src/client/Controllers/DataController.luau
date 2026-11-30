--!strict
-- Salinan data pemain di client (hanya untuk ditampilkan; yang sah ada di server).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataPath = require(ReplicatedStorage.Shared.Logic.DataPath)
local Remotes = require(ReplicatedStorage.Shared.Net.Remotes)
local Signal = require(ReplicatedStorage.Shared.Util.Signal)
local Types = require(ReplicatedStorage.Shared.Types)

local DataController = {}

-- (path) setiap data berubah. path kosong = seluruh data baru diterima.
DataController.changed = Signal.new()

local data: Types.PlayerData? = nil

-- Data saat ini, atau nil jika belum diterima.
function DataController.get(): Types.PlayerData?
	return data
end

-- Memanggil callback saat data diterima pertama kali dan setiap berubah.
function DataController.observe(callback: (data: Types.PlayerData) -> ()): Signal.Connection
	local connection = DataController.changed:connect(function()
		if data ~= nil then
			callback(data)
		end
	end)
	if data ~= nil then
		task.spawn(callback, data)
	end
	return connection
end

-- Menerapkan kiriman DataSync: { path, value }. path kosong = snapshot penuh.
function DataController.applySync(payload: any)
	if type(payload) ~= "table" or type(payload.path) ~= "table" then
		return
	end

	if #payload.path == 0 then
		if type(payload.value) ~= "table" then
			return
		end
		data = payload.value
	elseif data == nil or not DataPath.set(data, payload.path, payload.value) then
		-- Perubahan sebelum snapshot diabaikan; snapshot sudah memuatnya.
		return
	end

	DataController.changed:fire(payload.path)
end

function DataController.Start()
	task.spawn(function()
		Remotes.waitForEvent("DataSync").OnClientEvent:Connect(DataController.applySync)

		-- Cadangan jika snapshot kiriman server belum diterima.
		local snapshot = Remotes.waitForFunction("GetSnapshot"):InvokeServer()
		if data == nil then
			DataController.applySync({ path = {}, value = snapshot })
		end
	end)
end

return DataController
