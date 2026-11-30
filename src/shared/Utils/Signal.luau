--!strict
--[[
	Signal
	Lightweight, dependency-free event signal for intra-server and intra-client messaging.
]]

export type Connection = {
	Connected: boolean,
	Disconnect: (self: Connection) -> (),
}

export type Signal<T...> = {
	Connect: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	Once: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	Fire: (self: Signal<T...>, T...) -> (),
	Wait: (self: Signal<T...>) -> T...,
	Destroy: (self: Signal<T...>) -> (),
}

type InternalConnection = {
	Connected: boolean,
	_callback: (...any) -> (),
	_signal: any,
	Disconnect: (self: InternalConnection) -> (),
}

local Signal = {}
Signal.__index = Signal

function Signal.new<T...>(): Signal<T...>
	local self = setmetatable({
		_connections = {} :: { InternalConnection },
		_waitingThreads = {} :: { thread },
		_destroyed = false,
	}, Signal)

	return (self :: any) :: Signal<T...>
end

function Signal:Connect(callback: (...any) -> ()): Connection
	assert(not self._destroyed, "Cannot connect to a destroyed Signal")
	assert(type(callback) == "function", "Signal:Connect expects a function callback")

	local connection: InternalConnection
	connection = {
		Connected = true,
		_callback = callback,
		_signal = self,
		Disconnect = function(conn: InternalConnection)
			if not conn.Connected then
				return
			end
			conn.Connected = false
			local list = conn._signal._connections
			local idx = table.find(list, conn)
			if idx then
				table.remove(list, idx)
			end
		end,
	}

	table.insert(self._connections, connection)
	return (connection :: any) :: Connection
end

function Signal:Once(callback: (...any) -> ()): Connection
	local connection: Connection
	connection = self:Connect(function(...: any)
		if connection.Connected then
			connection:Disconnect()
		end
		callback(...)
	end)
	return connection
end

function Signal:Fire(...: any)
	if self._destroyed then
		return
	end

	-- Snapshot active connections so disconnects during callbacks stay safe.
	local snapshot = table.clone(self._connections)
	for _, connection in ipairs(snapshot) do
		if connection.Connected then
			task.spawn(connection._callback, ...)
		end
	end

	if #self._waitingThreads > 0 then
		local waiting = self._waitingThreads
		self._waitingThreads = {}
		for _, thread in ipairs(waiting) do
			task.spawn(thread, ...)
		end
	end
end

function Signal:Wait(): ...any
	assert(not self._destroyed, "Cannot wait on a destroyed Signal")
	table.insert(self._waitingThreads, coroutine.running())
	return coroutine.yield()
end

function Signal:Destroy()
	self._destroyed = true
	for _, connection in ipairs(self._connections) do
		connection.Connected = false
	end
	table.clear(self._connections)
	table.clear(self._waitingThreads)
end

return Signal
