--!strict
-- Memasang HUD dan memperbaruinya setiap data pemain berubah.

local Players = game:GetService("Players")

local DataController = require(script.Parent.DataController)
local Hud = require(script.Parent.Parent.UI.Screens.Hud)
local ShopViewModel = require(script.Parent.Parent.UI.ShopViewModel)

local HudController = {}

function HudController.Start()
	task.spawn(function()
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		local hud = Hud.new(playerGui)

		local camera = workspace.CurrentCamera
		local function updateLayout()
			local size = camera.ViewportSize
			hud.setPortrait(size.Y > size.X)
		end
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout)
		updateLayout()

		DataController.observe(function(data)
			hud.update(data)
			local shopType = ShopViewModel.getMeterShop(data)
			hud.setStock(if shopType then ShopViewModel.getStockMeter(data, shopType) else nil)
		end)
	end)
end

return HudController
