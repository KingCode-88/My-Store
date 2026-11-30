--!strict
-- Posisi truk di jalan berdasarkan sisa waktu kirim (GDD 8.3). Fungsi murni.
-- Truk masuk dari ujung kanan plot (dilihat dari jalan), lalu parkir di depan tokonya.

local Game = require(script.Parent.Parent.Config.Game)
local PlotLayout = require(script.Parent.PlotLayout)

export type Pose = {
	x: number,
	z: number,
	headingX: number, -- arah depan truk di sumbu X: 1 atau -1
	arrived: boolean,
}

local TruckPath = {}

-- order: urutan truk yang menuju toko yang sama (1, 2, ...), supaya tidak bertumpuk.
function TruckPath.getPose(
	plotIndex: number,
	slot: number,
	remainingSeconds: number,
	totalSeconds: number,
	order: number
): Pose
	local plot = PlotLayout.getPlot(plotIndex)
	local half = Game.MAP.SLOT_SIZE / 2

	local startX = plot.centerX + plot.facing * (PlotLayout.getPlotWidth() / 2 + Game.TRUCK.ENTRY_MARGIN)
	local parkX = PlotLayout.getSlot(plotIndex, slot).x + plot.facing * (order - 1) * Game.TRUCK.PARK_SPACING
	local progress = math.clamp(1 - remainingSeconds / math.max(totalSeconds, 1), 0, 1)

	return {
		x = startX + (parkX - startX) * progress,
		z = plot.centerZ + plot.facing * (half + Game.TRUCK.LANE_OFFSET),
		headingX = -plot.facing,
		arrived = remainingSeconds <= 0,
	}
end

return TruckPath
