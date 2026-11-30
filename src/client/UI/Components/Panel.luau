--!strict
-- Jendela di tengah layar: judul, tombol tutup, dan isi yang bisa digulir.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Shared.Config.Game)
local Button = require(script.Parent.Button)
local Theme = require(script.Parent.Parent.Theme)

export type Panel = {
	gui: ScreenGui,
	content: ScrollingFrame,
	setTitle: (title: string) -> (),
	setVisible: (visible: boolean) -> (),
}

local Panel = {}

local function addList(parent: Instance, padding: number)
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, padding)
	layout.Parent = parent
end

Panel.addList = addList

-- maxSize: ukuran terbesar jendela dalam piksel (bawaan Theme.PANEL_MAX_SIZE).
function Panel.new(parent: Instance, name: string, displayOrder: number, onClose: () -> (), maxSize: Vector2?): Panel
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.Enabled = false
	gui.DisplayOrder = displayOrder
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	-- Active supaya ketukan di jendela tidak menembus ke dunia game.
	local window = Instance.new("Frame")
	window.Name = "Window"
	window.Active = true
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Position = UDim2.fromScale(0.5, 0.5)
	window.Size = UDim2.fromScale(0.94, 0.92)
	window.BackgroundColor3 = Theme.COLORS.panel

	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = maxSize or Theme.PANEL_MAX_SIZE
	limit.Parent = window

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Theme.CORNER * 2)
	corner.Parent = window

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Position = UDim2.fromOffset(Theme.PADDING * 2, Theme.PADDING)
	title.Size = UDim2.new(1, -(Theme.BUTTON_HEIGHT + Theme.PADDING * 4), 0, Theme.BUTTON_HEIGHT)
	title.BackgroundTransparency = 1
	title.Font = Theme.FONT
	title.TextSize = Theme.TEXT_SIZE
	title.TextColor3 = Theme.COLORS.text
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = ""
	title.Parent = window

	local close = Button.new(window, {
		name = "Close",
		text = Game.MESSAGES.BUTTON_CLOSE,
		size = UDim2.fromOffset(Theme.BUTTON_HEIGHT, Theme.BUTTON_HEIGHT),
		color = Theme.COLORS.error,
		order = 0,
		onActivated = onClose,
	})
	close.instance.AnchorPoint = Vector2.new(1, 0)
	close.instance.Position = UDim2.new(1, -Theme.PADDING, 0, Theme.PADDING)

	local content = Instance.new("ScrollingFrame")
	content.Name = "Content"
	content.Position = UDim2.fromOffset(Theme.PADDING * 2, Theme.BUTTON_HEIGHT + Theme.PADDING * 2)
	content.Size = UDim2.new(1, -Theme.PADDING * 3, 1, -(Theme.BUTTON_HEIGHT + Theme.PADDING * 3))
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.ScrollBarThickness = 6
	content.ScrollingDirection = Enum.ScrollingDirection.Y
	content.CanvasSize = UDim2.new()
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.Parent = window
	addList(content, Theme.PADDING)

	local inset = Instance.new("UIPadding")
	inset.PaddingRight = UDim.new(0, Theme.PADDING)
	inset.Parent = content

	window.Parent = gui
	gui.Parent = parent

	return {
		gui = gui,
		content = content,
		setTitle = function(text: string)
			title.Text = text
		end,
		setVisible = function(visible: boolean)
			gui.Enabled = visible
		end,
	}
end

return Panel
