--!strict
-- Membuat model truk balok sementara di ReplicatedStorage/Assets/Vehicles (M2).
-- Jalankan lewat MCP execute_luau pada DataModel Edit, atau tempel di Command Bar saat game tidak berjalan.
-- Setelah itu simpan place-nya. Aman dijalankan ulang: hanya mengganti model buatan skrip ini.
--
-- Aturan model (dipakai TruckController): PrimaryPart "Root" di tengah bawah truk,
-- bagian depan menghadap LookVector Root (sumbu -Z), semua part terkunci dan bisa ditembus.

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GENERATOR = "BuildTruckModel"
local COLORS = {
	cargo = Color3.fromRGB(235, 235, 240),
	cab = Color3.fromRGB(60, 130, 210),
	window = Color3.fromRGB(170, 220, 240),
	wheel = Color3.fromRGB(35, 35, 38),
}

local model = Instance.new("Model")
model.Name = "Truck"
model:SetAttribute("GeneratedBy", GENERATOR)

local function makePart(name: string, size: Vector3, position: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = model
	return part
end

local root = makePart("Root", Vector3.new(1, 0.2, 1), Vector3.new(0, 0.1, 0), COLORS.cargo)
root.Transparency = 1
root.PivotOffset = CFrame.new(0, -0.1, 0)
model.PrimaryPart = root

makePart("Cargo", Vector3.new(4.4, 3.8, 5), Vector3.new(0, 3, 1.2), COLORS.cargo)
makePart("Cab", Vector3.new(4.4, 3, 2.4), Vector3.new(0, 2.6, -2.7), COLORS.cab)
makePart("Window", Vector3.new(3.6, 1.2, 0.1), Vector3.new(0, 3.3, -3.96), COLORS.window)

for name, offset in
	{
		WheelFrontLeft = Vector3.new(-2.2, 0.8, -2.6),
		WheelFrontRight = Vector3.new(2.2, 0.8, -2.6),
		WheelBackLeft = Vector3.new(-2.2, 0.8, 2.4),
		WheelBackRight = Vector3.new(2.2, 0.8, 2.4),
	}
do
	-- Sumbu silinder Roblox searah sumbu X, jadi roda tidak perlu diputar.
	local wheel = makePart(name, Vector3.new(0.8, 1.6, 1.6), offset, COLORS.wheel)
	wheel.Shape = Enum.PartType.Cylinder
end

local assets = ReplicatedStorage:FindFirstChild("Assets")
if assets == nil then
	assets = Instance.new("Folder")
	assets.Name = "Assets"
	assets.Parent = ReplicatedStorage
end
local folder = (assets :: Instance):FindFirstChild("Vehicles")
if folder == nil then
	folder = Instance.new("Folder")
	folder.Name = "Vehicles"
	folder.Parent = assets
end

local existing = (folder :: Instance):FindFirstChild("Truck")
if existing then
	assert(existing:GetAttribute("GeneratedBy") == GENERATOR, "Model Truck sudah ada dan bukan buatan skrip ini")
end

local recording = ChangeHistoryService:TryBeginRecording(GENERATOR)
if existing then
	existing:Destroy()
end
model.Parent = folder
if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end

return "Model truk dibuat"
