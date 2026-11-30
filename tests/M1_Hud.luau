--!strict
-- Uji HUD (M1 tahap 5). Jalankan lewat MCP execute_luau pada DataModel Edit.

local StarterPlayer = game:GetService("StarterPlayer")

local client = (StarterPlayer :: any).StarterPlayerScripts.Client:Clone()
local load = require :: any

local passed = 0
local failures: { string } = {}

local function check(name: string, condition: boolean)
	if condition then
		passed += 1
	else
		table.insert(failures, name)
	end
end

local sandbox = Instance.new("Folder")

local ok, err = pcall(function()
	local Hud = load(client.UI.Screens.Hud)
	local Theme = load(client.UI.Theme)
	local hud = Hud.new(sandbox)

	check("HUD terpasang", hud.gui.Parent == sandbox)
	check("tetap ada setelah muncul ulang", hud.gui.ResetOnSpawn == false)
	check("di area baris atas", hud.gui.ScreenInsets == Enum.ScreenInsets.TopbarSafeInsets)

	local bar = hud.gui.Bar
	local coins, level = bar.Coins, bar.Level
	check("tinggi minimal 44", Theme.PILL_HEIGHT >= 44 and coins.Size.Y.Offset >= 44 and level.Size.Y.Offset >= 44)
	check("teks sebelum data", coins.Value.Text == "..." and level.Value.Text == "...")

	hud.update({ coins = 750, level = 1 })
	check("koin 750", coins.Value.Text == "750 koin")
	check("level 1", level.Value.Text == "Level 1")

	hud.update({ coins = 1250000, level = 30 })
	check("koin disingkat", coins.Value.Text == "1.2M koin")
	check("level 30", level.Value.Text == "Level 30")

	hud.setPortrait(true)
	check("tegak: di bawah baris atas", hud.gui.ScreenInsets == Enum.ScreenInsets.CoreUISafeInsets)
	check("tegak: tinggi baris tetap", bar.Size.Y.Scale == 0 and bar.Size.Y.Offset >= Theme.PILL_HEIGHT)
	hud.setPortrait(false)
	check("mendatar: kembali ke baris atas", hud.gui.ScreenInsets == Enum.ScreenInsets.TopbarSafeInsets)
	check("mendatar: tinggi penuh", bar.Size == UDim2.fromScale(1, 1))
end)

sandbox:Destroy()
client:Destroy()

if not ok then
	table.insert(failures, "error: " .. tostring(err))
end

local report = `LULUS: {passed}, GAGAL: {#failures}`
if #failures > 0 then
	report ..= "\n- " .. table.concat(failures, "\n- ")
end
return report
