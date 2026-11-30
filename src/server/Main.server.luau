--!strict
-- Titik masuk server (GDD 5.2).
-- Memuat semua ModuleScript di Services/, memanggil Init() pada semuanya, lalu Start().

type Service = {
	Init: (() -> ())?,
	Start: (() -> ())?,
}

local function loadServices(): { Service }
	local services: { Service } = {}
	local folder = script.Parent:FindFirstChild("Services")
	if folder == nil then
		return services
	end

	local children = folder:GetChildren()
	-- Diurutkan berdasarkan nama supaya urutan muat selalu sama.
	table.sort(children, function(a: Instance, b: Instance)
		return a.Name < b.Name
	end)

	for _, child in children do
		if child:IsA("ModuleScript") then
			local service: Service = (require :: any)(child)
			table.insert(services, service)
		end
	end

	return services
end

print("Hello dari server!")

local services = loadServices()

-- Init: hanya menyiapkan state dan referensi.
for _, service in services do
	if service.Init then
		service.Init()
	end
end

-- Start: koneksi event dan loop dimulai di sini.
for _, service in services do
	if service.Start then
		service.Start()
	end
end

print(`[Server] {#services} service dimuat.`)
