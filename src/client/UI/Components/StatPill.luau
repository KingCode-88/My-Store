--!strict
-- Kotak kecil berujung bulat: ikon lingkaran + satu teks. Lebarnya mengikuti panjang teks.

local Theme = require(script.Parent.Parent.Theme)

export type Props = {
	name: string,
	icon: string, -- satu karakter di dalam lingkaran
	iconColor: Color3,
	order: number,
}

export type StatPill = {
	frame: Frame,
	setText: (text: string) -> (),
}

local StatPill = {}

local function round(parent: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = parent
end

function StatPill.new(parent: Instance, props: Props): StatPill
	local frame = Instance.new("Frame")
	frame.Name = props.name
	frame.LayoutOrder = props.order
	frame.Size = UDim2.fromOffset(0, Theme.PILL_HEIGHT)
	frame.AutomaticSize = Enum.AutomaticSize.X
	frame.BackgroundColor3 = Theme.COLORS.panel
	frame.BackgroundTransparency = Theme.PANEL_TRANSPARENCY
	round(frame)

	local padding = Instance.new("UIPadding")
	local edge = (Theme.PILL_HEIGHT - Theme.ICON_SIZE) // 2
	padding.PaddingLeft = UDim.new(0, edge)
	padding.PaddingRight = UDim.new(0, Theme.PADDING * 2)
	padding.Parent = frame

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, Theme.PADDING)
	layout.Parent = frame

	local icon = Instance.new("TextLabel")
	icon.Name = "Icon"
	icon.LayoutOrder = 1
	icon.Size = UDim2.fromOffset(Theme.ICON_SIZE, Theme.ICON_SIZE)
	icon.BackgroundColor3 = props.iconColor
	icon.Font = Theme.FONT
	icon.TextSize = Theme.TEXT_SIZE
	icon.TextColor3 = Theme.COLORS.iconText
	icon.Text = props.icon
	round(icon)
	icon.Parent = frame

	local value = Instance.new("TextLabel")
	value.Name = "Value"
	value.LayoutOrder = 2
	value.Size = UDim2.fromOffset(0, Theme.PILL_HEIGHT)
	value.AutomaticSize = Enum.AutomaticSize.X
	value.BackgroundTransparency = 1
	value.Font = Theme.FONT
	value.TextSize = Theme.TEXT_SIZE
	value.TextColor3 = Theme.COLORS.text
	value.Text = ""
	value.Parent = frame

	frame.Parent = parent

	return {
		frame = frame,
		setText = function(text: string)
			value.Text = text
		end,
	}
end

return StatPill
