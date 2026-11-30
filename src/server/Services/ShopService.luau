--!strict
-- Membangun toko di plot pemain sesuai street.slots (GDD 8.1 dan 8.2).
-- Model diambil dari ReplicatedStorage/Assets/Shops (tools/BuildShopModels.luau).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Shared.Config.Game)
local PlotLayout = require(ReplicatedStorage.Shared.Logic.PlotLayout)
local Shops = require(ReplicatedStorage.Shared.Config.Shops)
local Types = require(ReplicatedStorage.Shared.Types)
local DataService = require(script.Parent.DataService)
local PlotService = require(script.Parent.PlotService)

export type Placement = { slot: number, shopType: string }

local ShopService = {}

-- Model toko yang sedang berdiri: pemain -> shopType -> model.
local built: { [Player]: { [string]: Model } } = {}

-- Toko yang harus berdiri: petak terbuka yang berisi jenis toko yang dikenal.
function ShopService.getPlacements(data: Types.PlayerData): { Placement }
	local placements: { Placement } = {}
	for slot = 1, data.street.unlockedSlots do
		local shopType = data.street.slots[slot]
		if shopType and Shops.LIST[shopType] then
			table.insert(placements, { slot = slot, shopType = shopType })
		end
	end
	return placements
end

-- Tombol "Kelola Toko" di meja kasir. Client menyembunyikannya dari selain pemilik.
local function addManagePrompt(model: Model, ownerUserId: number, shopType: string)
	local counter = model:FindFirstChild("Counter")
	if counter == nil then
		warn(`[ShopService] Model toko "{shopType}" tidak punya Counter`)
		return
	end

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ManagePrompt"
	prompt.ActionText = Game.MESSAGES.PROMPT_MANAGE
	prompt.ObjectText = Shops.LIST[shopType].displayName
	prompt.MaxActivationDistance = Game.SHOP.PROMPT_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("OwnerUserId", ownerUserId)
	prompt:SetAttribute("ShopType", shopType)
	CollectionService:AddTag(prompt, Game.SHOP.PROMPT_TAG)
	prompt.Parent = counter
end

-- Menghapus semua toko milik pemain.
function ShopService.clear(player: Player)
	local models = built[player]
	if models == nil then
		return
	end
	for _, model in models do
		model:Destroy()
	end
	built[player] = nil
end

-- Membangun ulang seluruh toko pemain di plotnya.
function ShopService.build(player: Player, data: Types.PlayerData)
	ShopService.clear(player)

	local plotIndex = PlotService.getPlotIndex(player)
	if plotIndex == nil then
		return
	end
	local plotModel = PlotService.getPlotModel(plotIndex)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local templates = if assets then assets:FindFirstChild("Shops") else nil
	if plotModel == nil or templates == nil then
		warn("[ShopService] Map atau model toko tidak ada. Jalankan skrip di folder tools/ lewat Studio")
		return
	end

	local models: { [string]: Model } = {}
	built[player] = models

	for _, placement in ShopService.getPlacements(data) do
		local template = templates:FindFirstChild(placement.shopType)
		local slotModel = plotModel:FindFirstChild(`Slot{placement.slot}`)
		local pad = if slotModel then slotModel:FindFirstChild("BuildingPad") else nil

		if slotModel == nil or pad == nil or not pad:IsA("BasePart") then
			warn(`[ShopService] Petak {placement.slot} di Plot{plotIndex} tidak lengkap`)
		elseif template == nil or not template:IsA("Model") then
			warn(`[ShopService] Model toko "{placement.shopType}" belum ada`)
		else
			local model = template:Clone()
			model.Name = "Shop"
			model:SetAttribute("ShopType", placement.shopType)
			model:SetAttribute("OwnerUserId", player.UserId)

			-- Di permukaan petak, menghadap ke jalan.
			local facing = PlotLayout.getSlot(plotIndex, placement.slot).facing
			local position = pad.Position + Vector3.new(0, pad.Size.Y / 2, 0)
			model:PivotTo(CFrame.lookAt(position, position + Vector3.new(0, 0, facing)))
			addManagePrompt(model, player.UserId, placement.shopType)
			model.Parent = slotModel
			models[placement.shopType] = model
		end
	end
end

function ShopService.getModel(player: Player, shopType: string): Model?
	local models = built[player]
	return if models then models[shopType] else nil
end

function ShopService.Start()
	DataService.profileLoaded:connect(ShopService.build)
	Players.PlayerRemoving:Connect(ShopService.clear)

	-- Data yang sudah terlanjur dimuat sebelum service ini mulai.
	for _, player in Players:GetPlayers() do
		local data = DataService.get(player)
		if data then
			ShopService.build(player, data)
		end
	end
end

return ShopService
