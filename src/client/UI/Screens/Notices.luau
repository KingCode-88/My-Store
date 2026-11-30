--!strict
-- Pesan singkat (hilang sendiri) dan pop-up yang harus ditutup pemain.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Shared.Config.Game)
local Button = require(script.Parent.Parent.Components.Button)
local Label = require(script.Parent.Parent.Components.Label)
local Panel = require(script.Parent.Parent.Components.Panel)
local Theme = require(script.Parent.Parent.Theme)

export type Notices = {
	toast: (kind: string, text: string) -> (),
	popup: (title: string, text: string) -> (),
}

local Notices = {}

local TOAST_SIZE = Vector2.new(420, 52)

function Notices.new(parent: Instance): Notices
	local gui = Instance.new("ScreenGui")
	gui.Name = "Toast"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 30
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local message = Instance.new("TextLabel")
	message.Name = "Message"
	message.Visible = false
	message.AnchorPoint = Vector2.new(0.5, 0)
	-- Di bawah meteran stok.
	message.Position = UDim2.new(0.5, 0, 0, Theme.PILL_HEIGHT * 2 + Theme.PADDING * 4)
	message.Size = UDim2.new(0.9, 0, 0, TOAST_SIZE.Y)
	message.Font = Theme.FONT
	message.TextSize = Theme.SMALL_TEXT_SIZE
	message.TextColor3 = Theme.COLORS.text
	message.TextWrapped = true

	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = TOAST_SIZE
	limit.Parent = message

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Theme.CORNER)
	corner.Parent = message

	message.Parent = gui
	gui.Parent = parent

	local panel: Panel.Panel
	panel = Panel.new(parent, "Popup", 20, function()
		panel.setVisible(false)
	end, Theme.POPUP_MAX_SIZE)
	local body = Label.new(panel.content, "Body", 1, nil, Theme.TEXT_SIZE)
	body.TextXAlignment = Enum.TextXAlignment.Center
	Button.new(panel.content, {
		name = "Ok",
		text = Game.MESSAGES.BUTTON_OK,
		size = UDim2.new(1, 0, 0, Theme.BUTTON_HEIGHT),
		color = Theme.COLORS.button,
		order = 2,
		onActivated = function()
			panel.setVisible(false)
		end,
	})

	-- Hanya pesan terbaru yang boleh menyembunyikan toast.
	local latest = 0

	return {
		toast = function(kind: string, text: string)
			latest += 1
			local token = latest
			message.Text = text
			message.BackgroundColor3 = if kind == "error" then Theme.COLORS.error else Theme.COLORS.success
			message.Visible = true
			task.delay(Theme.TOAST_SECONDS, function()
				if token == latest then
					message.Visible = false
				end
			end)
		end,
		popup = function(title: string, text: string)
			panel.setTitle(title)
			body.Text = text
			panel.setVisible(true)
		end,
	}
end

return Notices
