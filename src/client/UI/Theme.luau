--!strict
-- Warna, font, dan ukuran UI. Semua komponen memakai nilai dari sini.

local Theme = {}

Theme.COLORS = {
	panel = Color3.fromRGB(30, 32, 42),
	text = Color3.fromRGB(255, 255, 255),
	iconText = Color3.fromRGB(40, 30, 10),
	coin = Color3.fromRGB(255, 205, 65),
	level = Color3.fromRGB(110, 190, 255),
	stock = Color3.fromRGB(150, 220, 120),
	row = Color3.fromRGB(48, 52, 68),
	mutedText = Color3.fromRGB(200, 204, 220),
	warningText = Color3.fromRGB(255, 205, 120),
	button = Color3.fromRGB(46, 150, 90),
	secondaryButton = Color3.fromRGB(75, 90, 130),
	disabled = Color3.fromRGB(95, 97, 108),
	success = Color3.fromRGB(40, 120, 75),
	error = Color3.fromRGB(165, 62, 62),
}

Theme.SMALL_TEXT_SIZE = 16
Theme.BUTTON_HEIGHT = 44
Theme.CORNER = 8
Theme.PANEL_MAX_SIZE = Vector2.new(560, 480)
Theme.POPUP_MAX_SIZE = Vector2.new(440, 220)
Theme.TOAST_SECONDS = 3

Theme.PANEL_TRANSPARENCY = 0.15
Theme.FONT = Enum.Font.GothamBold
Theme.TEXT_SIZE = 20

-- Ukuran dalam piksel. Tinggi minimal 44 supaya nyaman di layar sentuh.
Theme.PILL_HEIGHT = 44
Theme.ICON_SIZE = 30
Theme.PADDING = 8

return Theme
