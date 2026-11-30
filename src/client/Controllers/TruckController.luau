--!strict
-- Menampilkan truk kiriman milik pemain ini (GDD 8.3). Truk hanya ada di layarnya sendiri;
-- server tetap yang memutuskan apakah kiriman boleh diterima.
-- Model diambil dari ReplicatedStorage/Assets/Vehicles/Truck (tools/BuildTruckModel.luau).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Game = require(ReplicatedStorage.Shared.Config.Game)
local Products = require(ReplicatedStorage.Shared.Config.Products)
local TruckPath = require(ReplicatedStorage.Shared.Logic.TruckPath)
local Remotes = require(ReplicatedStorage.Shared.Net.Remotes)
local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local DataController = require(script.Parent.DataController)

local ASSET_TIMEOUT_SECONDS = 15
local LABEL_HEIGHT = 8

export type TruckInfo = {
	key: string, -- tetap sama walaupun nomor kiriman bergeser
	shopType: string,
	index: number, -- nomor kiriman saat ini (dipakai untuk ClaimDelivery)
	slot: number,
	order: number,
	arriveAt: number,
	totalSeconds: number,
}

type Truck = {
	model: Model,
	label: TextLabel,
	prompt: ProximityPrompt,
	info: TruckInfo,
}

local TruckController = {}

local function findSlot(data: Types.PlayerData, shopType: string): number
	for slot = 1, data.street.unlockedSlots do
		if data.street.slots[slot] == shopType then
			return slot
		end
	end
	-- TODO M5: toko yang sudah dicopot tetapi masih punya kiriman parkir di petak 1.
	return 1
end

-- Truk yang seharusnya terlihat untuk data ini.
function TruckController.getTrucks(data: Types.PlayerData): { TruckInfo }
	local trucks: { TruckInfo } = {}
	local seen: { [string]: number } = {}
	for shopType, shop in data.shops do
		local slot = findSlot(data, shopType)
		for index, delivery in shop.deliveries do
			local base = `{shopType}:{delivery.productId}:{delivery.arriveAt}`
			seen[base] = (seen[base] or 0) + 1
			table.insert(trucks, {
				key = `{base}:{seen[base]}`,
				shopType = shopType,
				index = index,
				slot = slot,
				order = index,
				arriveAt = delivery.arriveAt,
				totalSeconds = Products.LIST[delivery.productId].deliverySeconds,
			})
		end
	end
	return trucks
end

local function createTruck(template: Model, parent: Instance, info: TruckInfo, claim: (TruckInfo) -> ()): Truck
	local model = template:Clone()
	local root = model.PrimaryPart :: BasePart

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromScale(10, 2.5)
	billboard.StudsOffsetWorldSpace = Vector3.new(0, LABEL_HEIGHT, 0)
	billboard.MaxDistance = 200
	billboard.Parent = root

	local label = Instance.new("TextLabel")
	label.Name = "Timer"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 0.3
	label.BackgroundColor3 = Color3.fromRGB(30, 32, 42)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Parent = billboard

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "ClaimPrompt"
	prompt.ActionText = Game.MESSAGES.BUTTON_CLAIM
	prompt.ObjectText = Game.MESSAGES.TRUCK_NAME
	prompt.MaxActivationDistance = Game.TRUCK.PROMPT_DISTANCE
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt.Parent = root

	local truck: Truck = { model = model, label = label, prompt = prompt, info = info }
	prompt.Triggered:Connect(function()
		claim(truck.info)
	end)
	model.Parent = parent
	return truck
end

local function updateTruck(truck: Truck, plotIndex: number, now: number)
	local info = truck.info
	local remaining = info.arriveAt - now
	local pose = TruckPath.getPose(plotIndex, info.slot, remaining, info.totalSeconds, info.order)

	local position = Vector3.new(pose.x, Game.MAP.SURFACE_Y, pose.z)
	truck.model:PivotTo(CFrame.lookAt(position, position + Vector3.new(pose.headingX, 0, 0)))
	truck.label.Text = if pose.arrived then Game.MESSAGES.TRUCK_ARRIVED else Format.time(remaining)
	truck.prompt.Enabled = pose.arrived
end

local function run()
	local player = Players.LocalPlayer
	local assets = ReplicatedStorage:WaitForChild("Assets", ASSET_TIMEOUT_SECONDS)
	local vehicles = if assets then assets:WaitForChild("Vehicles", ASSET_TIMEOUT_SECONDS) else nil
	local template = if vehicles then vehicles:WaitForChild("Truck", ASSET_TIMEOUT_SECONDS) else nil
	if template == nil or not template:IsA("Model") or template.PrimaryPart == nil then
		warn("[TruckController] Model truk belum ada. Jalankan tools/BuildTruckModel.luau di Studio")
		return
	end

	local claimDelivery = Remotes.waitForEvent("ClaimDelivery")
	local function claim(info: TruckInfo)
		claimDelivery:FireServer({ shopType = info.shopType, index = info.index })
	end

	local folder = Instance.new("Folder")
	folder.Name = "ClientTrucks"
	folder.Parent = workspace

	local trucks: { [string]: Truck } = {}

	RunService.Heartbeat:Connect(function()
		local data = DataController.get()
		local plotIndex = player:GetAttribute("PlotIndex")
		if data == nil or type(plotIndex) ~= "number" then
			return
		end

		local now = workspace:GetServerTimeNow()
		local wanted: { [string]: true } = {}
		for _, info in TruckController.getTrucks(data) do
			wanted[info.key] = true
			local truck = trucks[info.key]
			if truck == nil then
				truck = createTruck(template, folder, info, claim)
				trucks[info.key] = truck
			end
			truck.info = info
			updateTruck(truck, plotIndex, now)
		end

		for key, truck in trucks do
			if not wanted[key] then
				truck.model:Destroy()
				trucks[key] = nil
			end
		end
	end)
end

function TruckController.Start()
	task.spawn(run)
end

return TruckController
