--!strict
-- Posisi plot dan petak di map (GDD 8.1). Hanya menghitung angka, tanpa Instance.
-- facing = arah depan di sumbu Z: 1 menghadap +Z, -1 menghadap -Z.

local Game = require(script.Parent.Parent.Config.Game)

local MAP = Game.MAP

export type Plot = { centerX: number, centerZ: number, facing: number }
export type Slot = { x: number, z: number, facing: number, buildingZ: number, decorZ: number }
export type Spawn = { x: number, z: number, facing: number }
export type Area = { x: number, z: number, width: number, depth: number }

local PlotLayout = {}

function PlotLayout.getPlotWidth(): number
	return MAP.SLOTS_PER_PLOT * MAP.SLOT_SIZE + (MAP.SLOTS_PER_PLOT - 1) * MAP.SLOT_GAP
end

-- Jarak setelah baris ke-row (mulai 0): jalan di antara pasangan yang berhadapan, jeda di antara pasangan.
local function gapAfter(row: number): number
	return if row % 2 == 0 then MAP.STREET_WIDTH else MAP.ROW_GAP
end

-- Lebar (X) dan panjang (Z) seluruh map. Pusat map ada di titik (0, 0).
function PlotLayout.getMapSize(): (number, number)
	local width = MAP.PLOT_COLUMNS * PlotLayout.getPlotWidth() + (MAP.PLOT_COLUMNS - 1) * MAP.COLUMN_GAP
	local depth = MAP.PLOT_ROWS * MAP.SLOT_SIZE
	for row = 0, MAP.PLOT_ROWS - 2 do
		depth += gapAfter(row)
	end
	return width, depth
end

-- Nomor plot 1..PLOT_COUNT: diisi per kolom, dari baris atas ke bawah.
function PlotLayout.getPlot(index: number): Plot
	assert(index % 1 == 0 and index >= 1 and index <= MAP.PLOT_COUNT, `Nomor plot tidak valid: {index}`)

	local column = (index - 1) // MAP.PLOT_ROWS
	local row = (index - 1) % MAP.PLOT_ROWS
	local width, depth = PlotLayout.getMapSize()
	local plotWidth = PlotLayout.getPlotWidth()

	local centerZ = -depth / 2 + MAP.SLOT_SIZE / 2
	for previous = 0, row - 1 do
		centerZ += MAP.SLOT_SIZE + gapAfter(previous)
	end

	return {
		centerX = -width / 2 + column * (plotWidth + MAP.COLUMN_GAP) + plotWidth / 2,
		centerZ = centerZ,
		facing = if row % 2 == 0 then 1 else -1,
	}
end

-- Petak 1 selalu berada di kiri orang yang berdiri di jalan menghadap bangunan.
function PlotLayout.getSlot(plotIndex: number, slot: number): Slot
	assert(slot % 1 == 0 and slot >= 1 and slot <= MAP.SLOTS_PER_PLOT, `Nomor petak tidak valid: {slot}`)

	local plot = PlotLayout.getPlot(plotIndex)
	local offset = -PlotLayout.getPlotWidth() / 2 + MAP.SLOT_SIZE / 2 + (slot - 1) * (MAP.SLOT_SIZE + MAP.SLOT_GAP)

	return {
		x = plot.centerX + plot.facing * offset,
		z = plot.centerZ,
		facing = plot.facing,
		buildingZ = plot.centerZ - plot.facing * (MAP.SLOT_SIZE - MAP.BUILDING_DEPTH) / 2,
		decorZ = plot.centerZ + plot.facing * (MAP.SLOT_SIZE - MAP.DECOR_DEPTH) / 2,
	}
end

-- Titik muncul pemilik: di jalan, di depan tengah plotnya.
function PlotLayout.getSpawn(plotIndex: number): Spawn
	local plot = PlotLayout.getPlot(plotIndex)
	return {
		x = plot.centerX,
		z = plot.centerZ + plot.facing * (MAP.SLOT_SIZE / 2 + MAP.SPAWN_DISTANCE),
		facing = plot.facing,
	}
end

-- Area jalan di antara dua plot yang berhadapan.
function PlotLayout.getStreets(): { Area }
	local streets: { Area } = {}
	for index = 1, MAP.PLOT_COUNT do
		local plot = PlotLayout.getPlot(index)
		if plot.facing == 1 then
			table.insert(streets, {
				x = plot.centerX,
				z = plot.centerZ + (MAP.SLOT_SIZE + MAP.STREET_WIDTH) / 2,
				width = PlotLayout.getPlotWidth(),
				depth = MAP.STREET_WIDTH,
			})
		end
	end
	return streets
end

return PlotLayout
