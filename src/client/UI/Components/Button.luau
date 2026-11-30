--!strict
-- Tombol dasar. Tombol nonaktif berwarna abu-abu dan tidak menjalankan apa pun.

local Theme = require(script.Parent.Parent.Theme)

export type Props = {
	name: string,
	text: string,
	size: UDim2,
	color: Color3,
	order: number,
	onActivated: () -> (),
}

export type Button = {
	instance: TextButton,
	setText: (text: string) -> (),
	setEnabled: (enabled: boolean) -> (),
}

local Button = {}

function Button.new(parent: Instance, props: Props): Button
	local button = Instance.new("TextButton")
	button.Name = props.name
	button.LayoutOrder = props.order
	button.Size = props.size
	button.BackgroundColor3 = props.color
	button.Font = Theme.FONT
	button.TextSize = Theme.SMALL_TEXT_SIZE
	button.TextWrapped = true
	button.TextColor3 = Theme.COLORS.text
	button.Text = props.text

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Theme.CORNER)
	corner.Parent = button

	local enabled = true
	button.Activated:Connect(function()
		if enabled then
			props.onActivated()
		end
	end)
	button.Parent = parent

	return {
		instance = button,
		setText = function(text: string)
			button.Text = text
		end,
		setEnabled = function(value: boolean)
			enabled = value
			button.AutoButtonColor = value
			button.BackgroundColor3 = if value then props.color else Theme.COLORS.disabled
		end,
	}
end

return Button
