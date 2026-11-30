--!strict
-- Event buatan sendiri untuk komunikasi antar modul (tanpa BindableEvent).

export type Callback = (...any) -> ()

export type Connection = {
	connected: boolean,
	disconnect: (self: Connection) -> (),
}

export type Signal = {
	connect: (self: Signal, callback: Callback) -> Connection,
	once: (self: Signal, callback: Callback) -> Connection,
	fire: (self: Signal, ...any) -> (),
	disconnectAll: (self: Signal) -> (),
}

type Entry = {
	callback: Callback,
	connection: Connection,
}

local Signal = {}

function Signal.new(): Signal
	local entries: { Entry } = {}

	local function connect(_self: Signal, callback: Callback): Connection
		local connection: Connection = {
			connected = true,
			disconnect = function(self: Connection)
				if not self.connected then
					return
				end
				self.connected = false
				for index, entry in entries do
					if entry.connection == self then
						table.remove(entries, index)
						break
					end
				end
			end,
		}
		table.insert(entries, { callback = callback, connection = connection })
		return connection
	end

	local function once(self: Signal, callback: Callback): Connection
		local connection: Connection
		connection = connect(self, function(...: any)
			if connection.connected then
				connection:disconnect()
				callback(...)
			end
		end)
		return connection
	end

	local function fire(_self: Signal, ...: any)
		-- Disalin supaya perubahan koneksi saat fire tidak mengacaukan urutan.
		for _, entry in table.clone(entries) do
			if entry.connection.connected then
				-- task.spawn: error di satu callback tidak menghentikan yang lain.
				task.spawn(entry.callback, ...)
			end
		end
	end

	local function disconnectAll(_self: Signal)
		for _, entry in entries do
			entry.connection.connected = false
		end
		table.clear(entries)
	end

	return {
		connect = connect,
		once = once,
		fire = fire,
		disconnectAll = disconnectAll,
	}
end

return Signal
