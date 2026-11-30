--!strict
-- Menampilkan pesan dari server (Remote Notify).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Game = require(ReplicatedStorage.Shared.Config.Game)
local Remotes = require(ReplicatedStorage.Shared.Net.Remotes)
local Notices = require(script.Parent.Parent.UI.Screens.Notices)

local NotifyController = {}

function NotifyController.Start()
	task.spawn(function()
		local notices = Notices.new(Players.LocalPlayer:WaitForChild("PlayerGui"))
		-- Pesan yang tiba sebelum terhubung disimpan Roblox, jadi hasil offline tidak hilang.
		Remotes.waitForEvent("Notify").OnClientEvent:Connect(function(payload: any)
			if type(payload) ~= "table" or type(payload.text) ~= "string" then
				return
			end
			if payload.kind == "offline" then
				notices.popup(Game.MESSAGES.OFFLINE_TITLE, payload.text)
			else
				notices.toast(tostring(payload.kind), payload.text)
			end
		end)
	end)
end

return NotifyController
