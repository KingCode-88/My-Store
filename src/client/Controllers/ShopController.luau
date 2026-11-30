--!strict
-- Membuka Panel Toko lewat ProximityPrompt dan mengirim niat pemain ke server.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Shared.Config.Game)
local Remotes = require(ReplicatedStorage.Shared.Net.Remotes)
local DataController = require(script.Parent.DataController)
local ShopPanel = require(script.Parent.Parent.UI.Screens.ShopPanel)
local ShopViewModel = require(script.Parent.Parent.UI.ShopViewModel)

-- Seberapa sering hitung mundur truk diperbarui.
local REFRESH_SECONDS = 1

local ShopController = {}

local function run()
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local orderStock = Remotes.waitForEvent("OrderStock")
	local claimDelivery = Remotes.waitForEvent("ClaimDelivery")
	local unlockProduct = Remotes.waitForEvent("UnlockProduct")

	local openShop: string? = nil
	local selected: { [string]: number } = {}
	local panel: ShopPanel.ShopPanel

	local function refresh()
		local data = DataController.get()
		if openShop and data and data.shops[openShop] then
			panel.render(ShopViewModel.build(data, openShop, workspace:GetServerTimeNow(), selected))
		end
	end

	panel = ShopPanel.new(playerGui, {
		order = function(productId, batches)
			orderStock:FireServer({ shopType = openShop, productId = productId, batches = batches })
		end,
		unlock = function(productId)
			unlockProduct:FireServer({ shopType = openShop, productId = productId })
		end,
		claim = function(index)
			claimDelivery:FireServer({ shopType = openShop, index = index })
		end,
		setBatches = function(productId, batches)
			selected[productId] = math.max(batches, 1)
			refresh()
		end,
		close = function()
			openShop = nil
			panel.setVisible(false)
		end,
	})

	local function isOwn(prompt: Instance): boolean
		return prompt:GetAttribute("OwnerUserId") == player.UserId
	end

	-- Tombol toko milik pemain lain disembunyikan di layar ini.
	local function setup(prompt: Instance)
		if prompt:IsA("ProximityPrompt") then
			prompt.Enabled = isOwn(prompt)
		end
	end
	CollectionService:GetInstanceAddedSignal(Game.SHOP.PROMPT_TAG):Connect(setup)
	for _, prompt in CollectionService:GetTagged(Game.SHOP.PROMPT_TAG) do
		setup(prompt)
	end

	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt)
		local shopType = prompt:GetAttribute("ShopType")
		if CollectionService:HasTag(prompt, Game.SHOP.PROMPT_TAG) and isOwn(prompt) and type(shopType) == "string" then
			openShop = shopType
			table.clear(selected)
			refresh()
			panel.setVisible(true)
		end
	end)

	DataController.changed:connect(refresh)
	while true do
		task.wait(REFRESH_SECONDS)
		refresh()
	end
end

function ShopController.Start()
	task.spawn(run)
end

return ShopController
