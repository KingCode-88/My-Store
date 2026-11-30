--!strict
-- HUD: koin, level, dan meteran stok (GDD Bagian 10). Elemen lain ditambahkan di milestone berikutnya.
-- Meteran stok berada di bawah baris atas karena baris atas HP tidak cukup lebar.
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
	setStock: (text: string?) -> (), -- nil menyembunyikan meteran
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

	local stockGui = Instance.new("ScreenGui")
	stockGui.Name = "HudStock"
	stockGui.ResetOnSpawn = false
	stockGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	stockGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local stock = StatPill.new(stockGui, { name = "Stock", icon = "S", iconColor = Theme.COLORS.stock, order = 1 })
	stock.frame.Visible = false
	stockGui.Parent = parent

	local function placeStock(portrait: boolean)
		-- Tegak: di bawah baris koin, rata kanan. Mendatar: tengah atas.
		local anchorX = if portrait then 1 else 0.5
		local offsetX = if portrait then -Theme.PADDING else 0
		local offsetY = if portrait then Theme.PILL_HEIGHT + Theme.PADDING * 3 else Theme.PADDING
		stock.frame.AnchorPoint = Vector2.new(anchorX, 0)
		stock.frame.Position = UDim2.new(anchorX, offsetX, 0, offsetY)
	end
	placeStock(false)

	return {
		gui = gui,
		setStock = function(text: string?)
			stock.frame.Visible = text ~= nil
			stock.setText(text or "")
		end,
		update = function(data: Types.PlayerData)
			coins.setText(string.format(Game.MESSAGES.HUD_COINS, Format.number(data.coins)))
			level.setText(string.format(Game.MESSAGES.HUD_LEVEL, data.level))
		end,
		setPortrait = function(portrait: boolean)
			placeStock(portrait)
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
