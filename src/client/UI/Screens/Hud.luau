--!strict
-- HUD: koin dan level (GDD Bagian 10). Elemen lain ditambahkan di milestone berikutnya.
-- Layar mendatar: di baris atas Roblox, di sebelah tombol bawaan, supaya tidak tertutup jendela chat.
-- Layar tegak: baris atas terlalu sempit, jadi turun ke bawahnya dan rata kanan.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Shared.Config.Game)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Types = require(ReplicatedStorage.Shared.Types)
local StatPill = require(script.Parent.Parent.Components.StatPill)
local Theme = require(script.Parent.Parent.Theme)

export type Hud = {
	gui: ScreenGui,
	update: (data: Types.PlayerData) -> (),
	setPortrait: (portrait: boolean) -> (),
}

local Hud = {}

function Hud.new(parent: Instance): Hud
	local gui = Instance.new("ScreenGui")
	gui.Name = "Hud"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.Size = UDim2.fromScale(1, 1)
	bar.BackgroundTransparency = 1
	bar.Parent = gui

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, Theme.PADDING)
	padding.PaddingRight = UDim.new(0, Theme.PADDING)
	padding.Parent = bar

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, Theme.PADDING)
	layout.Parent = bar

	local coins = StatPill.new(bar, { name = "Coins", icon = "K", iconColor = Theme.COLORS.coin, order = 1 })
	local level = StatPill.new(bar, { name = "Level", icon = "★", iconColor = Theme.COLORS.level, order = 2 })
	coins.setText(Game.MESSAGES.HUD_LOADING)
	level.setText(Game.MESSAGES.HUD_LOADING)

	gui.Parent = parent

	return {
		gui = gui,
		update = function(data: Types.PlayerData)
			coins.setText(string.format(Game.MESSAGES.HUD_COINS, Format.number(data.coins)))
			level.setText(string.format(Game.MESSAGES.HUD_LEVEL, data.level))
		end,
		setPortrait = function(portrait: boolean)
			if portrait then
				gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
				bar.Size = UDim2.new(1, 0, 0, Theme.PILL_HEIGHT + Theme.PADDING * 2)
				layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
			else
				gui.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
				bar.Size = UDim2.fromScale(1, 1)
				layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
			end
		end,
	}
end

return Hud
