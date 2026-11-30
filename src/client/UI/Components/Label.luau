--!strict
-- Teks selebar induknya; tingginya mengikuti isi.

local Theme = require(script.Parent.Parent.Theme)

local Label = {}

function Label.new(parent: Instance, name: string, order: number, color: Color3?, textSize: number?): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.LayoutOrder = order
	label.Size = UDim2.fromScale(1, 0)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.BackgroundTransparency = 1
	label.Font = Theme.FONT
	label.TextSize = textSize or Theme.SMALL_TEXT_SIZE
	label.TextColor3 = color or Theme.COLORS.text
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = ""
	label.Parent = parent
	return label
end

return Label
