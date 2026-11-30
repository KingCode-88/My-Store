--!strict
-- Warna, font, dan ukuran UI. Semua komponen memakai nilai dari sini.

local Theme = {}

Theme.COLORS = {
	panel = Color3.fromRGB(30, 32, 42),
	text = Color3.fromRGB(255, 255, 255),
	iconText = Color3.fromRGB(40, 30, 10),
	coin = Color3.fromRGB(255, 205, 65),
	level = Color3.fromRGB(110, 190, 255),
}

Theme.PANEL_TRANSPARENCY = 0.15
Theme.FONT = Enum.Font.GothamBold
Theme.TEXT_SIZE = 20

-- Ukuran dalam piksel. Tinggi minimal 44 supaya nyaman di layar sentuh.
Theme.PILL_HEIGHT = 44
Theme.ICON_SIZE = 30
Theme.PADDING = 8

return Theme
