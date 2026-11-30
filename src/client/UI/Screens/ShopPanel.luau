--!strict
-- Panel Toko (GDD Bagian 10): rating, truk, kiriman, dan daftar produk.
-- Baris dibuat sekali lalu diperbarui, supaya tombol tidak hilang saat sedang ditekan.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Shared.Config.Game)
local Button = require(script.Parent.Parent.Components.Button)
local Label = require(script.Parent.Parent.Components.Label)
local Panel = require(script.Parent.Parent.Components.Panel)
local ShopViewModel = require(script.Parent.Parent.ShopViewModel)
local Theme = require(script.Parent.Parent.Theme)

export type Handlers = {
	order: (productId: string, batches: number) -> (),
	unlock: (productId: string) -> (),
	claim: (index: number) -> (),
	setBatches: (productId: string, batches: number) -> (),
	close: () -> (),
}

export type ShopPanel = {
	gui: ScreenGui,
	render: (view: ShopViewModel.View) -> (),
	setVisible: (visible: boolean) -> (),
}

local ShopPanel = {}

local CLAIM_WIDTH = 110
local STEP_WIDTH = Theme.BUTTON_HEIGHT

local function makeBox(parent: Instance, name: string, order: number, background: boolean): Frame
	local box = Instance.new("Frame")
	box.Name = name
	box.LayoutOrder = order
	box.Size = UDim2.fromScale(1, 0)
	box.AutomaticSize = Enum.AutomaticSize.Y
	box.BackgroundColor3 = Theme.COLORS.row
	box.BackgroundTransparency = if background then 0 else 1
	box.BorderSizePixel = 0
	if background then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, Theme.CORNER)
		corner.Parent = box

		local padding = Instance.new("UIPadding")
		local space = UDim.new(0, Theme.PADDING)
		padding.PaddingTop, padding.PaddingBottom = space, space
		padding.PaddingLeft, padding.PaddingRight = space, space
		padding.Parent = box
	end
	box.Parent = parent
	return box
end

function ShopPanel.new(parent: Instance, handlers: Handlers): ShopPanel
	local panel = Panel.new(parent, "ShopPanel", 10, handlers.close)
	local rating = Label.new(panel.content, "Rating", 1, Theme.COLORS.coin)
	local trucks = Label.new(panel.content, "Trucks", 2, Theme.COLORS.mutedText)
	local deliveries = makeBox(panel.content, "Deliveries", 3, false)
	Panel.addList(deliveries, Theme.PADDING)
	local products = makeBox(panel.content, "Products", 4, false)
	Panel.addList(products, Theme.PADDING)

	local deliveryRows: { [number]: (ShopViewModel.DeliveryRow?) -> () } = {}
	local productRows: { [string]: (ShopViewModel.ProductRow) -> () } = {}

	local function createDeliveryRow(index: number)
		local box = makeBox(deliveries, `Delivery{index}`, index, true)
		local label = Label.new(box, "Text", 1)
		label.Size = UDim2.new(1, -(CLAIM_WIDTH + Theme.PADDING), 0, Theme.BUTTON_HEIGHT)
		label.AutomaticSize = Enum.AutomaticSize.None
		local claim = Button.new(box, {
			name = "Claim",
			text = Game.MESSAGES.BUTTON_CLAIM,
			size = UDim2.fromOffset(CLAIM_WIDTH, Theme.BUTTON_HEIGHT),
			color = Theme.COLORS.button,
			order = 2,
			onActivated = function()
				handlers.claim(index)
			end,
		})
		claim.instance.AnchorPoint = Vector2.new(1, 0)
		claim.instance.Position = UDim2.fromScale(1, 0)

		return function(row: ShopViewModel.DeliveryRow?)
			box.Visible = row ~= nil
			if row then
				label.Text = row.text
				claim.setEnabled(row.ready)
			end
		end
	end

	local function createProductRow(productId: string, order: number)
		local box = makeBox(products, productId, order, true)
		Panel.addList(box, Theme.PADDING / 2)
		local name = Label.new(box, "Name", 1, nil, Theme.TEXT_SIZE)
		local info = Label.new(box, "Info", 2, Theme.COLORS.mutedText)

		local controls = makeBox(box, "Controls", 3, false)
		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Padding = UDim.new(0, Theme.PADDING)
		layout.Parent = controls

		local current: ShopViewModel.ProductRow? = nil

		local function stepButton(buttonName: string, text: string, buttonOrder: number, delta: number)
			return Button.new(controls, {
				name = buttonName,
				text = text,
				size = UDim2.fromOffset(STEP_WIDTH, Theme.BUTTON_HEIGHT),
				color = Theme.COLORS.secondaryButton,
				order = buttonOrder,
				onActivated = function()
					if current then
						handlers.setBatches(productId, current.batches + delta)
					end
				end,
			})
		end

		local minus = stepButton("Minus", "−", 1, -1)
		local plus = stepButton("Plus", "+", 2, 1)
		local action = Button.new(controls, {
			name = "Action",
			text = "",
			size = UDim2.new(1, -(STEP_WIDTH + Theme.PADDING) * 2, 0, Theme.BUTTON_HEIGHT),
			color = Theme.COLORS.button,
			order = 3,
			onActivated = function()
				if current == nil then
					return
				elseif current.unlocked then
					handlers.order(productId, current.batches)
				else
					handlers.unlock(productId)
				end
			end,
		})
		local note = Label.new(box, "Note", 4, Theme.COLORS.warningText)

		return function(row: ShopViewModel.ProductRow)
			current = row
			name.Text = row.name
			info.Text = row.info
			note.Text = row.note
			note.Visible = row.note ~= ""

			minus.instance.Visible = row.unlocked
			plus.instance.Visible = row.unlocked
			minus.setEnabled(row.batches > 1)
			plus.setEnabled(row.batches < row.maxBatches)
			action.instance.Size = if row.unlocked
				then UDim2.new(1, -(STEP_WIDTH + Theme.PADDING) * 2, 0, Theme.BUTTON_HEIGHT)
				else UDim2.new(1, 0, 0, Theme.BUTTON_HEIGHT)
			action.setText(row.buttonText)
			action.setEnabled(row.enabled)
		end
	end

	return {
		gui = panel.gui,
		setVisible = panel.setVisible,
		render = function(view: ShopViewModel.View)
			panel.setTitle(view.title)
			rating.Text = view.rating
			trucks.Text = view.trucks

			for index, row in view.deliveries do
				if deliveryRows[index] == nil then
					deliveryRows[index] = createDeliveryRow(index)
				end
				deliveryRows[index](row)
			end
			for index, update in deliveryRows do
				if view.deliveries[index] == nil then
					update(nil)
				end
			end

			for order, row in view.products do
				if productRows[row.productId] == nil then
					productRows[row.productId] = createProductRow(row.productId, order)
				end
				productRows[row.productId](row)
			end
		end,
	}
end

return ShopPanel
