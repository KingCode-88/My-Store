--!strict
-- Tipe pelanggan (GDD 8.5). Baru berisi yang dibutuhkan M2.
-- Pelanggan lain, syarat buka, pengali belanja, dan keinginan level 2-4 diisi di M3.

export type CustomerDefinition = {
	shopType: string,
	displayName: string,
	tier: number,
	-- Indeks = level pelanggan. Level di atas daftar memakai entri terakhir.
	wantsByLevel: { { string } },
}

local Customers = {}

Customers.LIST = {
	bakery_c1 = {
		shopType = "bakery",
		displayName = "Pelajar",
		tier = 1,
		wantsByLevel = {
			{ "bread_white" },
		},
	},
} :: { [string]: CustomerDefinition }

-- Produk yang diinginkan pelanggan pada level tertentu. Kosong jika pelanggan tidak dikenal.
function Customers.getWants(customerId: string, level: number): { string }
	local customer = Customers.LIST[customerId]
	if customer == nil then
		return {}
	end
	return customer.wantsByLevel[math.clamp(level, 1, #customer.wantsByLevel)]
end

return Customers
