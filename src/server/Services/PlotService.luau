--!strict
-- Memberi setiap pemain satu plot dan melepasnya saat keluar (GDD 8.1).
-- Map dibuat di Studio (tools/BuildPlaceholderMap.luau). Toko dibangun mulai M2.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Shared.Config.Game)

local PlotService = {}

local owners: { [number]: Player } = {}
local assigned: { [Player]: number } = {}
local plotModels: { [number]: Instance } = {}

-- Memesan plot kosong bernomor terkecil. nil jika semua plot terisi.
function PlotService.claim(player: Player): number?
	local existing = assigned[player]
	if existing ~= nil then
		return existing
	end

	for index = 1, Game.MAP.PLOT_COUNT do
		if owners[index] == nil then
			owners[index] = player
			assigned[player] = index
			return index
		end
	end
	return nil
end

-- Mengosongkan plot milik pemain. Mengembalikan nomor plot yang dilepas.
function PlotService.release(player: Player): number?
	local index = assigned[player]
	if index == nil then
		return nil
	end
	assigned[player] = nil
	owners[index] = nil
	return index
end

function PlotService.getPlotIndex(player: Player): number?
	return assigned[player]
end

function PlotService.getOwner(index: number): Player?
	return owners[index]
end

function PlotService.getPlotModel(index: number): Instance?
	return plotModels[index]
end

local function setSign(index: number, text: string)
	local model = plotModels[index]
	local label = if model then model:FindFirstChild("OwnerLabel", true) else nil
	if label and label:IsA("TextLabel") then
		label.Text = text
	end
end

local function onPlayerAdded(player: Player)
	local index = PlotService.claim(player)
	if index == nil then
		warn(`[PlotService] Tidak ada plot kosong untuk {player.Name}. Pastikan Server Size = {Game.MAP.PLOT_COUNT}`)
		return
	end

	player:SetAttribute("PlotIndex", index)
	-- DisplayName sudah difilter oleh Roblox.
	setSign(index, string.format(Game.MESSAGES.PLOT_OWNER, player.DisplayName))

	local model = plotModels[index]
	local spawnPoint = if model then model:FindFirstChild("SpawnPoint") else nil
	if spawnPoint and spawnPoint:IsA("SpawnLocation") then
		player.RespawnLocation = spawnPoint
		-- Karakter yang terlanjur muncul di tempat lain dipindahkan.
		local character = player.Character
		if character then
			character:PivotTo(spawnPoint.CFrame + Vector3.new(0, Game.MAP.SPAWN_LIFT, 0))
		end
	end
end

local function onPlayerRemoving(player: Player)
	local index = PlotService.release(player)
	if index ~= nil then
		setSign(index, Game.MESSAGES.PLOT_EMPTY)
	end
end

function PlotService.Init()
	local map = workspace:FindFirstChild("Map")
	local plots = if map then map:FindFirstChild("Plots") else nil

	for index = 1, Game.MAP.PLOT_COUNT do
		local model = if plots then plots:FindFirstChild(`Plot{index}`) else nil
		if model then
			plotModels[index] = model
		else
			warn(`[PlotService] Plot{index} tidak ada. Jalankan tools/BuildPlaceholderMap.luau di Studio`)
		end
	end
end

function PlotService.Start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
end

return PlotService
