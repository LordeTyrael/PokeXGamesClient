-- chunkname: @/assets/modules/netlib/extended.klua

local extendedCallbacks = {}

local function hasExtendedOpcode(opcode)
	return extendedCallbacks[opcode] ~= nil
end

local function _onLuaError(opcode, err)
	lTraceError(string.format("extended opcode %s parse failed.\n%s", opcode, err))
end

function ProtocolGame:onExtendedOpcode(opcode, buffer)
	if g_app.hasStartupOption("-debug-extended-opcodes") then
		local name = rawget(_G, "AdditionalExtendedIds") and table.find(AdditionalExtendedIds, opcode) or "?"

		lDebug("extended opcode %d = '%s' length = %d", opcode, name, #buffer)
	end

	local callbacks = extendedCallbacks[opcode]

	if callbacks then
		for v in values(callbacks) do
			xpcall(v.callback, function(err)
				_onLuaError(opcode, err)
			end, self, opcode, buffer)
		end
	else
		lError("extended opcode not handled %d", opcode)
	end
end

function ProtocolGame.registerExtendedOpcode(opcode, callback, force, func)
	if not callback or type(callback) ~= "function" then
		error("Invalid callback.")
	end

	if not opcode then
		error("Invalid opcode.")
	end

	if opcode < 0 or opcode > 255 then
		error("Invalid opcode. Range: 0-255")
	end

	func = func or callback

	if hasExtendedOpcode(opcode) and not force then
		error("Opcode is already taken.")
	end

	if not extendedCallbacks[opcode] then
		extendedCallbacks[opcode] = {}
	end

	moses.push(extendedCallbacks[opcode], {
		callback = callback,
		func = func
	})
end

function ProtocolGame.unregisterExtendedOpcode(opcode, func)
	if opcode < 0 or opcode > 255 then
		error("Invalid opcode. Range: 0-255")
	end

	if not hasExtendedOpcode(opcode) then
		error("Opcode is not registered.")
	end

	if not func then
		extendedCallbacks[opcode] = nil
	else
		moses.pull(extendedCallbacks[opcode], moses.findWhere(extendedCallbacks[opcode], {
			func = func
		}))

		if table.empty(extendedCallbacks[opcode]) then
			extendedCallbacks[opcode] = nil
		end
	end
end

function ProtocolGame.getUsedExtendedOpcodes()
	local t = {}

	for i, _ in pairs(extendedCallbacks) do
		table.insert(t, i)
	end

	table.sort(t)

	return t
end

function g_game.sendExtended(id, ...)
	local protocol = g_game.getProtocolGame()

	if not protocol or not protocol:isConnected() then
		return
	end

	local msg = OutputMessage.create()
	local size = select("#", ...)

	for i = 1, size do
		local arg = select(i, ...)

		msg:addData(arg)
	end

	protocol:sendExtendedOpcode(id, msg:getBuffer())
end

function g_game.handleExtended(id, func)
	ProtocolGame.registerExtendedOpcode(id, function(protocol, opcode, buffer)
		local msg = InputMessage.create()

		msg:setBuffer(buffer)

		local res = msg:getData()

		if type(res) ~= "table" then
			func(res)

			return
		end

		func(unpack(res, 1, table.maxn(res)))
	end, true, func)
end

function g_game.unhandleExtended(id, func)
	ProtocolGame.unregisterExtendedOpcode(id, func)
end
