--!strict
-- Membangun map balok sementara di Workspace (M1). Jalankan lewat MCP execute_luau pada DataModel Edit,
-- atau tempel di Command Bar Studio saat game tidak berjalan. Setelah itu simpan place-nya.
-- Aman dijalankan ulang: hanya mengganti Map yang dibuat oleh skrip ini.

local ChangeHistoryService = game:GetService("ChangeHistoryService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GENERATOR = "BuildPlaceholderMap"
local PAD_THICKNESS = 0.2
local SIGN_HEIGHT = 10
local SPAWN_SIZE = Vector3.new(6, 1, 6)
local SLOT_NUMBER_PIXELS_PER_STUD = 8 -- makin kecil, angka petak makin besar
local COLORS = {
	slotNumber = Color3.fromRGB(70, 45, 20),
	street = Color3.fromRGB(80, 82, 88),
	building = Color3.fromRGB(214, 178, 130),
	decor = Color3.fromRGB(126, 176, 105),
	signBackground = Color3.fromRGB(40, 40, 48),
}

-- Salinan Shared supaya selalu memakai isi terbaru (bukan cache require).
local shared_ = ReplicatedStorage:WaitForChild("Shared"):Clone() :: any
local load = require :: any
local Game = load(shared_.Config.Game)
local PlotLayout = load(shared_.Logic.PlotLayout)

local function makePart(name: string, size: Vector3, position: Vector3, color: Color3, parent: Instance): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function makeLabel(name: string, text: string, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.5
	label.Text = text
	label.Parent = parent
	return label
end

local existing = workspace:FindFirstChild("Map")
if existing then
	assert(existing:GetAttribute("GeneratedBy") == GENERATOR, "Workspace.Map sudah ada dan bukan buatan skrip ini")
end

local recording = ChangeHistoryService:TryBeginRecording(GENERATOR)

local map = Instance.new("Model")
map.Name = "Map"
map:SetAttribute("GeneratedBy", GENERATOR)

local streets = Instance.new("Folder")
streets.Name = "Streets"
streets.Parent = map

for index, area in PlotLayout.getStreets() do
	makePart(
		`Street{index}`,
		Vector3.new(area.width, PAD_THICKNESS, area.depth),
		Vector3.new(area.x, PAD_THICKNESS / 2, area.z),
		COLORS.street,
		streets
	)
end

local plots = Instance.new("Folder")
plots.Name = "Plots"
plots.Parent = map

for plotIndex = 1, Game.MAP.PLOT_COUNT do
	local plot = PlotLayout.getPlot(plotIndex)
	local model = Instance.new("Model")
	model.Name = `Plot{plotIndex}`
	model:SetAttribute("PlotIndex", plotIndex)
	model.Parent = plots

	for slotIndex = 1, Game.MAP.SLOTS_PER_PLOT do
		local slot = PlotLayout.getSlot(plotIndex, slotIndex)
		local slotModel = Instance.new("Model")
		slotModel.Name = `Slot{slotIndex}`
		slotModel:SetAttribute("SlotIndex", slotIndex)
		slotModel.Parent = model

		local building = makePart(
			"BuildingPad",
			Vector3.new(Game.MAP.SLOT_SIZE, PAD_THICKNESS, Game.MAP.BUILDING_DEPTH),
			Vector3.new(slot.x, PAD_THICKNESS / 2, slot.buildingZ),
			COLORS.building,
			slotModel
		)
		makePart(
			"DecorPad",
			Vector3.new(Game.MAP.SLOT_SIZE, PAD_THICKNESS, Game.MAP.DECOR_DEPTH),
			Vector3.new(slot.x, PAD_THICKNESS / 2, slot.decorZ),
			COLORS.decor,
			slotModel
		)

		local surface = Instance.new("SurfaceGui")
		surface.Face = Enum.NormalId.Top
		surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		surface.PixelsPerStud = SLOT_NUMBER_PIXELS_PER_STUD
		surface.Parent = building
		local number = makeLabel("SlotNumber", tostring(slotIndex), surface)
		number.TextColor3 = COLORS.slotNumber
		number.TextStrokeTransparency = 1
		-- Angka tegak jika dilihat dari jalan di depannya.
		number.Rotation = 90 * slot.facing
	end

	local spawnData = PlotLayout.getSpawn(plotIndex)
	local spawnPosition = Vector3.new(spawnData.x, SPAWN_SIZE.Y / 2, spawnData.z)
	local spawnPoint = Instance.new("SpawnLocation")
	spawnPoint.Name = "SpawnPoint"
	spawnPoint.Anchored = true
	spawnPoint.CanCollide = false
	spawnPoint.CanTouch = false
	spawnPoint.CanQuery = false
	spawnPoint.Transparency = 1
	spawnPoint.Neutral = true
	spawnPoint.Duration = 0
	spawnPoint.Size = SPAWN_SIZE
	-- Karakter muncul menghadap ke bangunan.
	spawnPoint.CFrame = CFrame.lookAt(spawnPosition, spawnPosition - Vector3.new(0, 0, spawnData.facing))
	spawnPoint:ClearAllChildren()
	spawnPoint.Parent = model

	local frontZ = plot.centerZ + plot.facing * Game.MAP.SLOT_SIZE / 2
	local sign =
		makePart("Sign", Vector3.one, Vector3.new(plot.centerX, SIGN_HEIGHT, frontZ), COLORS.signBackground, model)
	sign.Transparency = 1
	sign.CanCollide = false
	sign.CanQuery = false

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromScale(30, 5)
	billboard.MaxDistance = 250
	billboard.Parent = sign
	local label = makeLabel("OwnerLabel", Game.MESSAGES.PLOT_EMPTY, billboard)
	label.BackgroundColor3 = COLORS.signBackground
	label.BackgroundTransparency = 0.3
end

if existing then
	existing:Destroy()
end
map.Parent = workspace
shared_:Destroy()

if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end

return `Map dibangun: {#plots:GetChildren()} plot, {#streets:GetChildren()} jalan`
