-- chunkname: @/assets/modules/tableview/tableview.klua

local _open, _createWindow, _placeWindow, _resetCopyButton, _addRows, _fitColumns, _getTextSortValue, _padNumber, _getHeaderLineText, _getEntryLineText, _escapeCopyText, _onHeaderGeometryChange, _onWindowDragEnter, _onCopyKeyDown, _onCellMouseDown, _onHeaderColumnMouseDown, _onHeaderColumnMouseClick
local p_windows = {}
local p_lastWindow

function init()
	e_styler = g_rootStyler:fork("tableview")
	e_guarder = guarder.new()

	e_guarder:connect(g_game, "onGameEnd", offline)
	g_game.handleExtended(TABLEVIEW_OPCODE, onReceiveOpCode)
end

function terminate()
	g_game.unhandleExtended(TABLEVIEW_OPCODE, onReceiveOpCode)
	offline()
	e_guarder:destroy()
end

function offline()
	for index = #p_windows, 1, -1 do
		close(p_windows[index])
	end
end

function close(window)
	local index = window and table.find(p_windows, window)

	if not index then
		return
	end

	window = table.remove(p_windows, index)

	if p_lastWindow == window then
		p_lastWindow = nil
	end

	e_guarder:release(window.copyButton)
	e_guarder:release(window)
end

function onReceiveOpCode(params)
	if type(params) ~= "table" then
		return
	end

	if params.action == "open" then
		_open(params)
	elseif params.action == "rows" and p_lastWindow then
		_addRows(p_lastWindow, params.rows)
		p_lastWindow:raise()
	end
end

function copyRows(window)
	if not window then
		return
	end

	local lines = {
		_getHeaderLineText(window)
	}

	for _, entry in ipairs(window.tableWidget:getVirtualRows()) do
		table.insert(lines, _getEntryLineText(entry))
	end

	g_window.setClipboardText(table.concat(lines, "\n"))
	window.copyButton:setText(tr("Copied"))
	e_guarder:rescheduleEvent(window.copyButton, function()
		_resetCopyButton(window)
	end, 1500)
end

function filterRows(window)
	if not window or not window.entries then
		return
	end

	local filtered = window.tableWidget:filterVirtualRows(window.entries, window.searchEdit:getText())

	window.countLabel:setText(string.format(tr("Showing %d of %d rows"), #filtered, #window.entries))
end

function _open(params)
	if type(params.header) ~= "table" or #params.header == 0 then
		return
	end

	local window = _createWindow()

	window.titleLabel:setText(tostring(params.title or ""))

	window.entries = {}
	window.columnWeights = {}
	window.totalWeight = 0

	local columns = {}

	for index, column in ipairs(params.header) do
		local text = column
		local weight = 1

		if type(column) == "table" then
			text = column.text
			weight = tonumber(column.weight) or 1
		end

		if weight <= 0 then
			weight = 1
		end

		window.columnWeights[index] = weight
		window.totalWeight = window.totalWeight + weight

		table.insert(columns, {
			text = tostring(text or "")
		})
	end

	columns[#columns].style = "LunaDataTableHeaderLastColumn"

	local tableWidget = window.tableWidget
	local header = tableWidget:addHeader(columns)

	header.tableWindow = window
	header.onGeometryChange = _onHeaderGeometryChange

	for _, column in ipairs(tableWidget.headerColumns) do
		column.onClick = _onHeaderColumnMouseClick

		connect(column, "onMouseDown", _onHeaderColumnMouseDown)
	end

	local sortColumn = tonumber(params.sortColumn)

	if not tableWidget.headerColumns[sortColumn] then
		sortColumn = 1
	end

	tableWidget:setSorting(sortColumn, TABLE_SORTING_ASC)
	tableWidget:setVirtualMode({
		cellMouseDown = _onCellMouseDown
	})
	_addRows(window, params.rows or {})
	_placeWindow(window)
	window:show()
	window:raise()
	window:focus()

	p_lastWindow = window
end

function _createWindow()
	local window = e_styler:createWidget("TableViewWindow", g_rootWidget)

	window.onDragEnter = _onWindowDragEnter
	window.topBar = window:recursiveGetChildById("topBar")
	window.titleLabel = window:recursiveGetChildById("titleLabel")
	window.searchEdit = window:recursiveGetChildById("searchEdit")
	window.copyButton = window:recursiveGetChildById("copyButton")
	window.tableWidget = window:recursiveGetChildById("table")
	window.tableContainer = window:recursiveGetChildById("tableContainer")
	window.countLabel = window:recursiveGetChildById("countLabel")

	local closeButton = window:recursiveGetChildById("closeButton")

	closeButton.tableWindow = window
	window.searchEdit.tableWindow = window
	window.copyButton.tableWindow = window
	window.tableWidget.tableWindow = window

	local tableWidget = window.tableWidget

	tableWidget:setStyler(e_styler)
	tableWidget:setTableContainer(window.tableContainer)
	tableWidget:setDefaultSortType(TABLE_SORTING_DESC)
	tableWidget:toggleMultiSorting(true, tr("Click to sort, Shift+click to add a sort column"))
	tableWidget:toggleSortIcons(true)
	window:bindKeyDown("Ctrl+C", _onCopyKeyDown)
	e_guarder:acquire(window)
	table.insert(p_windows, window)

	return window
end

function _placeWindow(window)
	window:breakAnchors()

	if p_lastWindow then
		local lastPosition = p_lastWindow:getPosition()

		window:setPosition({
			x = lastPosition.x + 20,
			y = lastPosition.y + 20
		})
	else
		local rootSize = g_rootWidget:getSize()
		local windowSize = window:getSize()

		window:setPosition({
			x = math.floor((rootSize.width - windowSize.width) / 2),
			y = math.floor((rootSize.height - windowSize.height) / 2)
		})
	end

	window:bindRectToParent()
end

function _resetCopyButton(window)
	window.copyButton:setText(tr("Copy table"))
end

function _addRows(window, rows)
	if type(rows) ~= "table" then
		return
	end

	local columnCount = #window.tableWidget.headerColumns
	local entries = window.entries

	for _, values in ipairs(rows) do
		if type(values) == "table" then
			local entry = {
				lineCount = 1,
				texts = {},
				numeric = {},
				sortValues = {}
			}
			local searchTexts = {}

			for colId = 1, columnCount do
				local value = values[colId]
				local text = tostring(value or "")
				local _, breakCount = text:gsub("\n", "")

				entry.lineCount = math.max(entry.lineCount, breakCount + 1)

				if type(value) == "number" then
					entry.numeric[colId] = true
					entry.sortValues[colId] = value
				else
					entry.sortValues[colId] = _getTextSortValue(text)
				end

				entry.texts[colId] = text
				searchTexts[colId] = text:lower()
			end

			entry.searchText = table.concat(searchTexts, "\t")

			table.insert(entries, entry)
		end
	end

	window.tableWidget:updateVirtualSortKeys(entries)
	_fitColumns(window)
	filterRows(window)
end

function _fitColumns(window)
	local tableWidget = window.tableWidget
	local headerRow = tableWidget.headerRow
	local rowWidth = headerRow and headerRow:getWidth() or 0

	if rowWidth <= 0 or window.totalWeight <= 0 then
		return
	end

	local headerColumns = tableWidget.headerColumns
	local lastIndex = #headerColumns
	local usedWidth = 0

	for index, column in ipairs(headerColumns) do
		local width = rowWidth - usedWidth

		if index < lastIndex then
			width = math.floor(rowWidth * window.columnWeights[index] / window.totalWeight)
		end

		usedWidth = usedWidth + width

		column:setWidth(width)
	end
end

function _getTextSortValue(text)
	return (text:lower():gsub("%d+", _padNumber))
end

function _padNumber(digits)
	return string.rep("0", 12 - #digits) .. digits
end

function _getHeaderLineText(window)
	local texts = {}

	for _, column in ipairs(window.tableWidget.headerColumns) do
		table.insert(texts, _escapeCopyText(column:getText()))
	end

	return table.concat(texts, "\t")
end

function _getEntryLineText(entry)
	local texts = {}

	for colId, text in ipairs(entry.texts) do
		texts[colId] = _escapeCopyText(text)
	end

	return table.concat(texts, "\t")
end

function _escapeCopyText(text)
	return (text:gsub("\\", "\\\\"):gsub("\r", "\\r"):gsub("\n", "\\n"):gsub("\t", "\\t"))
end

function _onHeaderGeometryChange(header, oldRect, newRect)
	if oldRect.width ~= newRect.width then
		_fitColumns(header.tableWindow)
	end
end

function _onCopyKeyDown(window)
	local entry = window.tableWidget:getVirtualSelectedEntry()

	if entry then
		g_window.setClipboardText(_getEntryLineText(entry))

		return true
	end

	copyRows(window)

	return true
end

function _onCellMouseDown(row, cell, mousePos, button)
	if button ~= MouseButton.Right then
		return
	end

	local entry = row.virtualEntry

	if not entry then
		return
	end

	row.table:selectRow(row)

	local menu = e_styler:createWidget("LunaPopupMenu")

	menu:addOption(tr("Copy row"), function()
		g_window.setClipboardText(_getEntryLineText(entry))
	end)
	menu:display(mousePos)
end

function _onWindowDragEnter(window, mousePos)
	if not window.topBar:containsPoint(mousePos) then
		return false
	end

	return UIWindow.onDragEnter(window, mousePos)
end

function _onHeaderColumnMouseClick(column, mousePos, button)
	if button ~= MouseButton.Left then
		return false
	end

	return UITableHeaderColumn.onClick(column)
end

function _onHeaderColumnMouseDown(column, mousePos, button)
	if button ~= MouseButton.Right then
		return
	end

	local window = column.table.tableWindow
	local colId = column.colId
	local menu = e_styler:createWidget("LunaPopupMenu")

	menu:addOption(tr("Copy column"), function()
		local lines = {
			_escapeCopyText(column:getText())
		}

		for _, entry in ipairs(window.tableWidget:getVirtualRows()) do
			table.insert(lines, _escapeCopyText(entry.texts[colId]))
		end

		g_window.setClipboardText(table.concat(lines, "\n"))
	end)
	menu:display(mousePos)

	return true
end
