--!strict
-- Membuat model toko balok sementara di ReplicatedStorage/Assets/Shops (M2).
-- Jalankan lewat MCP execute_luau pada DataModel Edit, atau tempel di Command Bar saat game tidak berjalan.
-- Setelah itu simpan place-nya. Aman dijalankan ulang: hanya mengganti model buatan skrip ini.
--
-- Aturan model (dipakai ShopService):
--   * PrimaryPart "Root" ada di tengah lantai; seluruh model muat dalam area bangunan 24x16.
--   * Bagian depan toko menghadap LookVector Root (sumbu -Z).
--   * Part "Counter" adalah meja kasir (tempat interaksi pemain).

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GENERATOR = "BuildShopModels"

-- Salinan Shared supaya selalu memakai isi terbaru (bukan cache require).
local shared_ = ReplicatedStorage:WaitForChild("Shared"):Clone() :: any
local Shops = (require :: any)(shared_.Config.Shops)

local STYLES = {
	bakery = {
		wall = Color3.fromRGB(236, 208, 164),
		roof = Color3.fromRGB(170, 82, 52),
		counter = Color3.fromRGB(140, 94, 58),
		sign = Color3.fromRGB(92, 52, 30),
		goods = Color3.fromRGB(214, 140, 60),
	},
}

-- Posisi relatif terhadap tengah lantai. Depan toko = Z negatif.
local function makePart(model: Model, name: string, size: Vector3, position: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = model
	return part
end

local function buildShop(shopType: string): Model
	local style = (STYLES :: any)[shopType]
	local model = Instance.new("Model")
	model.Name = shopType
	model:SetAttribute("GeneratedBy", GENERATOR)

	local root = makePart(model, "Root", Vector3.new(1, 0.2, 1), Vector3.new(0, 0.1, 0), style.wall)
	root.Transparency = 1
	root.CanCollide = false
	root.CanQuery = false
	-- Pivot model tepat di permukaan lantai.
	root.PivotOffset = CFrame.new(0, -0.1, 0)
	model.PrimaryPart = root

	makePart(model, "BackWall", Vector3.new(22, 10, 1), Vector3.new(0, 5, 6.5), style.wall)
	makePart(model, "LeftWall", Vector3.new(1, 10, 12), Vector3.new(-10.5, 5, 0), style.wall)
	makePart(model, "RightWall", Vector3.new(1, 10, 12), Vector3.new(10.5, 5, 0), style.wall)
	makePart(model, "Roof", Vector3.new(23, 1, 15), Vector3.new(0, 10.5, 0), style.roof)
	makePart(model, "Counter", Vector3.new(14, 3, 2), Vector3.new(0, 1.5, -4), style.counter)

	for index, x in { -4, 0, 4 } do
		local goods = makePart(model, `Goods{index}`, Vector3.new(2.4, 1, 1.2), Vector3.new(x, 3.5, -4), style.goods)
		goods.CanCollide = false
	end

	local sign = makePart(model, "SignBoard", Vector3.new(16, 3, 0.6), Vector3.new(0, 12.5, -6.5), style.sign)
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 30
	surface.Parent = sign
	local label = Instance.new("TextLabel")
	label.Name = "ShopName"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Text = Shops.LIST[shopType].displayName
	label.Parent = surface

	return model
end

local function getFolder(parent: Instance, name: string): Instance
	local folder = parent:FindFirstChild(name)
	if folder == nil then
		folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = parent
	end
	return folder :: Instance
end

local recording = ChangeHistoryService:TryBeginRecording(GENERATOR)
local shopsFolder = getFolder(getFolder(ReplicatedStorage, "Assets"), "Shops")

local built: { string } = {}
for shopType in STYLES do
	local existing = shopsFolder:FindFirstChild(shopType)
	if existing then
		assert(
			existing:GetAttribute("GeneratedBy") == GENERATOR,
			`Model {shopType} sudah ada dan bukan buatan skrip ini`
		)
		existing:Destroy()
	end
	buildShop(shopType).Parent = shopsFolder
	table.insert(built, shopType)
end
shared_:Destroy()

if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end

return `Model toko dibuat: {table.concat(built, ", ")}`
