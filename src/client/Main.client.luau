--!strict
-- Titik masuk client (GDD 5.2).
-- Memuat semua ModuleScript di Controllers/, memanggil Init() pada semuanya, lalu Start().

type Controller = {
	Init: (() -> ())?,
	Start: (() -> ())?,
}

local function loadControllers(): { Controller }
	local controllers: { Controller } = {}
	local folder = script.Parent:FindFirstChild("Controllers")
	if folder == nil then
		return controllers
	end

	local children = folder:GetChildren()
	-- Diurutkan berdasarkan nama supaya urutan muat selalu sama.
	table.sort(children, function(a: Instance, b: Instance)
		return a.Name < b.Name
	end)

	for _, child in children do
		if child:IsA("ModuleScript") then
			local controller: Controller = (require :: any)(child)
			table.insert(controllers, controller)
		end
	end

	return controllers
end

print("Hello dari client!")

local controllers = loadControllers()

-- Init: hanya menyiapkan state dan referensi.
for _, controller in controllers do
	if controller.Init then
		controller.Init()
	end
end

-- Start: koneksi event dan loop dimulai di sini.
for _, controller in controllers do
	if controller.Start then
		controller.Start()
	end
end

print(`[Client] {#controllers} controller dimuat.`)
