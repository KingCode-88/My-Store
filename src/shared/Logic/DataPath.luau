--!strict
-- Mengubah satu nilai di dalam tabel data lewat "jalur" kunci, misalnya { "shops", "bakery", "level" }.
-- Dipakai server saat mengubah data dan client saat menerima DataSync.
-- Kunci jalur selalu teks. Untuk tabel berkunci angka, ganti seluruh tabelnya.

local DataPath = {}

-- true jika berhasil. false jika jalur kosong atau tabel perantaranya tidak ada.
-- value = nil menghapus kunci.
function DataPath.set(root: any, path: { string }, value: any): boolean
	if #path == 0 then
		return false
	end

	local node = root
	for index = 1, #path - 1 do
		if type(node) ~= "table" then
			return false
		end
		node = node[path[index]]
	end

	if type(node) ~= "table" then
		return false
	end

	node[path[#path]] = value
	return true
end

return DataPath
