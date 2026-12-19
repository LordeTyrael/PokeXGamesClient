-- chunkname: @/assets/modules/uilib/uitable.klua

UITable = extends(UIWidget, "UITable")
TABLE_SORTING_ASC = 0
TABLE_SORTING_DESC = 1

function UITable.create()
	local table = UITable.internalCreate()

	table.headerRow = nil
	table.headerColumns = {}
	table.tableContainer = nil
	table.rows = {}
	table.columns = {}
	table.selectedRow = nil
	table.defaultColumnWidth = 80
	table.sortColumn = -1
	table.sortType = TABLE_SORTING_ASC
	table.sortColumns = {}
	table.defaultSortType = TABLE_SORTING_ASC
	table.multiSorting = false
	table.autoSort = false
	table.headerSorting = true
	table.lastRowId = 0

	return table
end

function UITable:onDestroy()
	self.virtualRows = nil
	self.rows = {}
	self.columns = {}
	self.headerRow = nil
	self.headerColumns = {}
	self.selectedRow = nil

	if self.tableContainer then
		self.tableContainer:destroyChildren()

		self.tableContainer = nil
	end
end

function UITable:onSetup()
	local header = self:getChildById("header")

	if header and not self:hasHeader() then
		self:setHeader(header)
	end
end

function UITable:onStyleApply(styleName, styleNode)
	UIWidget.onStyleApply(self, styleName, styleNode)

	for id, node in pairs(styleNode:children()) do
		local parsed = true
		local value = node:valueString()

		if node:tag() == "header-columns" then
			self:addHeader(OTMLNode.toTable(node))
		elseif node:tag() == "table-container" then
			self:setTableContainer(self:getSiblingWidget(value))
		else
			parsed = false
		end

		if parsed then
			node:justParsed()
		end
	end
end

function UITable:getNextRowId()
	self.lastRowId = self.lastRowId + 1

	return self.lastRowId
end

function UITable:setDefaultColumnWidth(width)
	self.defaultColumnWidth = width
end

function UITable:hasHeader()
	return self.headerRow ~= nil
end

function UITable:clearData()
	if self.virtualRows then
		self:setVirtualRows({})

		return
	end

	if not self.tableContainer then
		return
	end

	self:selectRow(nil)
	self.tableContainer:destroyChildren()

	self.columns = {}
	self.rows = {}
end

function UITable:setupHeader()
	self:removeHeader()

	local headerRow = self:getStyler():createWidget(self:getStyleName() .. "HeaderRow", self)

	headerRow:setId("header")

	self.headerColumns = {}
	self.headerRow = headerRow

	return headerRow
end

function UITable:setHeader(headerWidget)
	self:removeHeader()

	self.headerColumns = {}

	for colId, column in pairs(headerWidget:getChildren()) do
		column.colId = colId
		column.table = self

		table.insert(self.headerColumns, column)
	end

	self.headerRow = headerWidget
end

function UITable:addHeader(data)
	if not data or type(data) ~= "table" then
		lTraceError("UITable:addHeaderRow - table columns must be provided in a table")

		return
	end

	local headerRow = self:setupHeader()

	for colId, column in pairs(data) do
		local col = self:getStyler():createWidget(column.style or self:getStyleName() .. "HeaderColumn")

		self:addColumn(col, column, colId)
	end

	return headerRow
end

function UITable:addColumn(colWidget, config, id)
	if not self:hasHeader() then
		lTraceError("UITable:addColumn - Header not created.")

		return
	end

	id = id or #self.headerColumns + 1
	colWidget.colId = id
	colWidget.table = self

	if config then
		for key, value in pairs(config) do
			if (key == "width" or key == "height") and type(value) == "string" then
				colWidget:mergeStyle(OTMLNode.fromTable({
					[key] = value
				}))
			elseif key == "width" then
				colWidget:setWidth(value)
			elseif key == "height" then
				colWidget:setHeight(value)
			elseif key == "text" then
				colWidget:setText(value)
			elseif key == "icon" then
				colWidget:mergeStyle(OTMLNode.fromTable({
					["icon-source"] = value
				}))
			elseif key == "onClick" then
				connect(colWidget, "onClick", value)
			elseif key == "name" then
				colWidget.name = value
			elseif key == "sortfunc" then
				colWidget.sortfunc = value
			elseif key == "tooltip" then
				colWidget:setTooltip(value)
			elseif key == "phantom" then
				colWidget:setPhantom(value)
			end
		end
	end

	self.headerRow:addChild(colWidget)
	table.insert(self.headerColumns, colWidget)
	self:internalUpdateSortTooltip(colWidget)
	connect(colWidget, "onGeometryChange", function(widget, oldRect, newRect)
		if newRect.width == oldRect.width then
			return
		elseif oldRect.width == 0 then
			return
		elseif self.columnSyncPaused then
			return
		end

		for _, row in ipairs(self.rows) do
			local column = row:getChildById("col" .. widget.colId)

			if column and not column.defaultWidth then
				column:setWidth(newRect.width)
			end
		end
	end)
	connect(colWidget, "onVisibilityChange", function(widget, visible)
		for _, row in ipairs(self.rows) do
			local column = row:getChildById("col" .. widget.colId)

			if column then
				column:setVisible(visible)
			end
		end
	end)
end

function UITable:getColumnByIndex(index)
	if not self:hasHeader() then
		lTraceError("UITable:getColumnByIndex - Header not created.")

		return false
	end

	return self.headerRow:getChildByIndex(index)
end

function UITable:removeHeader()
	if self:hasHeader() then
		self.headerColumns = {}

		self.headerRow:destroy()

		self.headerRow = nil
	end
end

function UITable:setLayoutUpdatesEnabled(enabled)
	if self.tableContainer then
		self.tableContainer:setLayoutUpdatesEnabled(enabled)
	end
end

function UITable:addCustomRow(style)
	if not self.tableContainer then
		lTraceError("UITable:addRow - table container has not been set, cannot add rows.")

		return
	end

	local row = self:getStyler():createWidget(style)

	row.table = self

	local rowId = self:getNextRowId()

	row.rowId = rowId

	row:setId("row" .. rowId)

	self.columns[rowId] = {}

	self.tableContainer:addChild(row)
	table.insert(self.rows, row)

	if self.autoSort then
		local guarder = self:createOrGetGuarder()

		guarder:readdEvent("table_sort", function()
			self:sort()
		end)
	end

	return row
end

function UITable:addRow(data, height)
	if not self.tableContainer then
		lTraceError("UITable:addRow - table container has not been set, cannot add rows.")

		return
	end

	if not data or type(data) ~= "table" then
		lTraceError("UITable:addRow - table columns must be provided in a table.")

		return
	end

	local row = self:getStyler():createWidget(self:getStyleName() .. "Row")

	row:setEmitOnGeometryChange(false)
	row:setEmitOnLayoutUpdate(false)

	row.table = self

	if height then
		row:setHeight(height)
	end

	local rowId = self:getNextRowId()

	row.rowId = rowId

	row:setId("row" .. rowId)

	self.columns[rowId] = {}

	for colId, column in pairs(data) do
		local col = self:getStyler():createWidget(column.style or self:getStyleName() .. "Column", row)

		col:setEmitOnGeometryChange(false)
		col:setEmitOnLayoutUpdate(false)
		col:setId("col" .. colId)

		if column.width then
			col.defaultWidth = column.width

			col:setWidth(column.width)
		else
			local width = self.defaultColumnWidth
			local headerColumn = self.headerColumns[colId]

			if headerColumn then
				width = headerColumn:getWidth()
			end

			col:setWidth(width)
		end

		if column.height then
			col:setHeight(column.height)
		end

		if column.text then
			col:setText(column.text)
		end

		if column.html then
			col:setHTML(column.html)
		end

		if column.icon then
			col:setIconSource(column.icon)
		end

		if column.sortvalue then
			col.sortvalue = column.sortvalue
		else
			col.sortvalue = column.text or 0
		end

		if column.data then
			col.data = column.data
		end

		if column.color then
			col:setColor(column.color)
		end

		if column.click then
			if column.singleClick then
				function col.onClick()
					column.click(row, col)
				end
			else
				function col.onDoubleClick()
					column.click(row, col)

					return true
				end
			end
		end

		if column.mouseDown then
			function col:onMouseDown(mousePos, button)
				column.mouseDown(row, col, mousePos, button)
			end
		end

		if column.touchHold then
			function col:onTouchHold(finger, touchPos)
				column.touchHold(row, col, finger, touchPos)
			end
		end

		local headerColumn = self.headerColumns[colId]

		if headerColumn and not headerColumn:isVisible() then
			col:hide()
		end

		table.insert(self.columns[rowId], col)
	end

	self.tableContainer:addChild(row)
	table.insert(self.rows, row)

	if self.autoSort then
		local guarder = self:createOrGetGuarder()

		guarder:readdEvent("table_sort", function()
			self:sort()
		end)
	end

	return row
end

function UITable:removeRow(row, destroy)
	if self.selectedRow == row then
		self:selectRow(nil)
	end

	row.table = nil
	self.columns[row.rowId] = nil

	table.removevalue(self.rows, row)
	self.tableContainer:removeChild(row)

	if destroy then
		row:destroy()
	end
end

function UITable:removeRows()
	for i, row in ipairs(self.rows) do
		row.table = nil
	end

	self.selectedRow = nil
	self.columns = {}
	self.rows = {}
	self.lastRowId = 0

	self.tableContainer:destroyChildren()
end

function UITable:toggleSorting(enabled)
	self.autoSort = enabled
end

function UITable:toggleHeaderSorting(enabled)
	self.headerSorting = enabled
end

function UITable:toggleMultiSorting(enabled, tooltip)
	self.multiSorting = enabled
	self.multiSortTooltipText = enabled and tooltip or nil

	for _, column in ipairs(self.headerColumns) do
		self:internalUpdateSortTooltip(column)
	end
end

function UITable:internalUpdateSortTooltip(column)
	if column:getTooltip() and not column.multiSortTooltip then
		return
	end

	column.multiSortTooltip = self.multiSortTooltipText and true or nil

	column:setTooltip(self.multiSortTooltipText)
end

function UITable:setDefaultSortType(sortType)
	self.defaultSortType = sortType
end

function UITable:setSorting(colId, sortType)
	self.headerColumns[colId]:focus()

	if sortType then
		self.sortType = sortType
	elseif self.sortColumn == colId then
		if self.sortType == TABLE_SORTING_ASC then
			self.sortType = TABLE_SORTING_DESC
		else
			self.sortType = TABLE_SORTING_ASC
		end
	else
		self.sortType = self.defaultSortType
	end

	self.sortColumn = colId
	self.sortColumns = {
		{
			colId = colId,
			sortType = self.sortType
		}
	}

	self:updateSortIcons()
end

function UITable:addSorting(colId, sortType)
	if #self.sortColumns == 0 then
		self:setSorting(colId, sortType)

		return
	end

	local current

	for _, sortColumn in ipairs(self.sortColumns) do
		if sortColumn.colId == colId then
			current = sortColumn

			break
		end
	end

	if not sortType then
		if current then
			sortType = current.sortType == TABLE_SORTING_ASC and TABLE_SORTING_DESC or TABLE_SORTING_ASC
		else
			sortType = self.defaultSortType
		end
	end

	if current then
		current.sortType = sortType
	else
		table.insert(self.sortColumns, {
			colId = colId,
			sortType = sortType
		})
	end

	self.sortType = self.sortColumns[1].sortType

	self:updateSortIcons()
end

function UITable:getSortColumns()
	return self.sortColumns
end

function UITable:toggleSortIcons(enabled)
	self.sortIcons = enabled

	self:updateSortIcons()
end

function UITable:updateSortIcons()
	if not self.sortIcons then
		return
	end

	local sortTypes = {}

	for _, sortColumn in ipairs(self.sortColumns) do
		sortTypes[sortColumn.colId] = sortColumn.sortType
	end

	for colId, column in pairs(self.headerColumns) do
		column:setCustomState("sortasc", sortTypes[colId] == TABLE_SORTING_ASC)
		column:setCustomState("sortdesc", sortTypes[colId] == TABLE_SORTING_DESC)
	end
end

function UITable:getSortType()
	return self.sortType
end

function UITable:getSortTypeName()
	if self.sortType == TABLE_SORTING_DESC then
		return "DESC"
	else
		return "ASC"
	end
end

function UITable:getSortColumn()
	return self.sortColumn
end

function UITable:getSortColumnName()
	if self.sortColumn and self.headerColumns[self.sortColumn] then
		return self.headerColumns[self.sortColumn].name
	end

	return nil
end

function UITable:sort()
	if self.virtualRows then
		self.virtualRows.previousEntries = nil

		self:sortVirtualRows()

		return
	end

	if self.sortColumn <= 0 then
		return
	end

	local sortColumns = {}

	for _, sortColumn in ipairs(self.sortColumns) do
		local column = self.headerColumns[sortColumn.colId]

		if column then
			table.insert(sortColumns, {
				colId = sortColumn.colId,
				sortType = sortColumn.sortType,
				sortfunc = column.sortfunc
			})
		end
	end

	if #sortColumns == 0 then
		return
	end

	self:selectRow(nil)

	local order = {}

	for index, row in ipairs(self.rows) do
		order[row] = index
	end

	table.sort(self.rows, function(rowA, rowB)
		for _, sortColumn in ipairs(sortColumns) do
			local colA = rowA:getChildByIndex(sortColumn.colId)
			local colB = rowB:getChildByIndex(sortColumn.colId)

			if sortColumn.sortfunc then
				if sortColumn.sortfunc(colA, colB, sortColumn.sortType) then
					return true
				elseif sortColumn.sortfunc(colB, colA, sortColumn.sortType) then
					return false
				end
			elseif colA.sortvalue ~= colB.sortvalue then
				if sortColumn.sortType == TABLE_SORTING_DESC then
					return colA.sortvalue > colB.sortvalue
				end

				return colA.sortvalue < colB.sortvalue
			end
		end

		return order[rowA] < order[rowB]
	end)

	if self.tableContainer then
		self.tableContainer:setLayoutUpdatesEnabled(false)
		self.tableContainer:removeChildren()
	end

	self.columns = {}

	for _, row in ipairs(self.rows) do
		if self.tableContainer then
			self.tableContainer:addChild(row)
		end

		self.columns[row.rowId] = {}

		for _, column in pairs(row:getChildren()) do
			table.insert(self.columns[row.rowId], column)
		end
	end

	if self.tableContainer then
		self.tableContainer:setLayoutUpdatesEnabled(true)
	end
end

function UITable:selectRow(selectedRow)
	if self.virtualRows then
		return self:internalSelectVirtualRowWidget(selectedRow)
	end

	if selectedRow == self.selectedRow then
		return
	end

	local previousSelectedRow = self.selectedRow

	self.selectedRow = selectedRow

	if previousSelectedRow then
		previousSelectedRow:setChecked(false)
	end

	if selectedRow then
		selectedRow:setChecked(true)
	end

	emit(self, "onSelectionChange", selectedRow, previousSelectedRow)
end

function UITable:getSelectedRow()
	return self.selectedRow
end

function UITable:setTableContainer(tableContainer)
	self.tableContainer = tableContainer
end

function UITable:getTableContainer()
	return self.tableContainer
end

function UITable:getRows()
	return self.rows
end

function UITable:getRowById(id)
	for _, row in ipairs(self.rows) do
		if row:getId() == tostring(id) then
			return row
		end
	end
end

function UITable:setVirtualMode(options)
	if self.virtualRows then
		lTraceError("UITable:setVirtualMode - virtual mode is already configured")

		return
	end

	if not self.tableContainer then
		lTraceError("UITable:setVirtualMode - configure the table container first")

		return
	end

	if #self.rows ~= 0 then
		lTraceError("UITable:setVirtualMode - the table must be empty")

		return
	end

	options = self:internalValidateVirtualOptions(options)

	if not options then
		return
	end

	self.virtualRows = {
		totalHeight = 0,
		measurePending = true,
		selectionVersion = 0,
		options = options,
		entries = {},
		positions = {
			0
		},
		heights = {},
		indexes = {},
		order = {}
	}

	local container = self.tableContainer
	local view = self.virtualRows

	view.top = self:internalCreateVirtualSpacer(options.spacerStyle)
	view.bottom = self:internalCreateVirtualSpacer(options.spacerStyle)

	container:setAutoEnsureChildVisible(false)

	local owner = self:createOrGetGuarder()

	owner:connect(container, "onScrollChange", function()
		self:refreshVirtualRows()
	end)
	owner:connect(container, "onGeometryChange", function(widget, oldRect, newRect)
		self:pendingVirtualRowsRefresh(oldRect.width ~= newRect.width)
	end)

	for _, column in ipairs(self.headerColumns) do
		owner:connect(column, "onGeometryChange", function(widget, oldRect, newRect)
			if oldRect.width ~= newRect.width then
				self:pendingVirtualRowsRefresh(true)
			end
		end)
	end

	container:bindKeyPress("Up", function()
		self:moveVirtualSelection(-1)
	end)
	container:bindKeyPress("Down", function()
		self:moveVirtualSelection(1)
	end)
	container:bindKeyPress("Home", function()
		self:selectVirtualRow(1)
	end)
	container:bindKeyPress("End", function()
		self:selectVirtualRow(#view.entries)
	end)
	container:bindKeyPress("PageUp", function()
		self:moveVirtualSelection(-1, true)
	end)
	container:bindKeyPress("PageDown", function()
		self:moveVirtualSelection(1, true)
	end)
end

function UITable:internalValidateVirtualOptions(options)
	if options == nil then
		options = {}
	end

	if type(options) ~= "table" then
		lTraceError("UITable:internalValidateVirtualOptions - options must be a table")

		return
	end

	if options.spacerStyle ~= nil and (type(options.spacerStyle) ~= "string" or not options.spacerStyle:find("%S")) then
		lTraceError("UITable:internalValidateVirtualOptions - spacerStyle must be a non-empty style name when provided")

		return
	end

	for _, name in ipairs({
		"beginMeasure",
		"measure",
		"create",
		"render",
		"release",
		"sortValue",
		"cellMouseDown"
	}) do
		local callback = options[name]

		if callback ~= nil and type(callback) ~= "function" then
			lTraceError("UITable:internalValidateVirtualOptions - %s must be a function when provided", name)

			return
		end
	end

	local overscan = options.overscan

	if overscan == nil then
		overscan = 3
	end

	if type(overscan) ~= "number" or not (overscan >= 0) or not (overscan < math.huge) or overscan ~= math.floor(overscan) then
		lTraceError("UITable:internalValidateVirtualOptions - overscan must be a finite non-negative integer")

		return
	end

	options.overscan = overscan
	options.beginMeasure = options.beginMeasure or UITable.internalDefaultVirtualBeginMeasure
	options.measure = options.measure or UITable.internalDefaultVirtualMeasure
	options.create = options.create or UITable.internalDefaultVirtualCreate
	options.render = options.render or UITable.internalDefaultVirtualRender
	options.sortValue = options.sortValue or UITable.internalDefaultVirtualSortValue

	return options
end

function UITable:updateVirtualRowLayout(row, height, index)
	if row:getHeight() ~= height then
		row:setHeight(height)
	end

	for colId, cell in ipairs(row:getChildren()) do
		local width = self.headerColumns[colId]:getWidth()

		if cell:getWidth() ~= width then
			cell:setWidth(width)
		end

		if cell:getHeight() ~= height then
			cell:setHeight(height)
		end
	end

	row:setCustomState("virtualeven", index % 2 == 0)
end

function UITable:updateVirtualSortKeys(entries)
	for _, entry in ipairs(entries) do
		entry.sortKeys = entry.sortKeys or {}
	end

	for colId = 1, #self.headerColumns do
		local numbers = {}
		local hasText = false

		for _, entry in ipairs(entries) do
			if entry.numeric[colId] then
				table.insert(numbers, entry.sortValues[colId])
			else
				hasText = true
			end
		end

		if hasText and #numbers > 0 then
			table.sort(numbers)

			local ranks = {}

			for rank, number in ipairs(numbers) do
				ranks[number] = ranks[number] or string.format("\x01%010d", rank)
			end

			for _, entry in ipairs(entries) do
				local value = entry.sortValues[colId]

				entry.sortKeys[colId] = entry.numeric[colId] and ranks[value] or "\x02" .. value
			end
		else
			for _, entry in ipairs(entries) do
				entry.sortKeys[colId] = entry.sortValues[colId]
			end
		end
	end
end

function UITable:filterVirtualRows(entries, query)
	query = query:lower()

	local filtered = entries

	if query ~= "" then
		filtered = {}

		for _, entry in ipairs(entries) do
			if entry.searchText:find(query, 1, true) then
				table.insert(filtered, entry)
			end
		end
	end

	self:selectRow(nil)
	self:setVirtualRows(filtered)

	return filtered
end

function UITable:internalCreateVirtualSpacer(styleName)
	styleName = styleName or self:getStyleName() .. "Spacer"

	if self:getStyler():getElement(styleName) then
		return self:getStyler():createWidget(styleName, self.tableContainer)
	end

	local spacer = UIWidget.create()

	spacer:setHeight(0)
	spacer:setFocusable(false)
	spacer:setPhantom(true)
	self.tableContainer:addChild(spacer)

	return spacer
end

function UITable:internalDefaultVirtualBeginMeasure()
	local measureRow = self:getStyler():createWidget(self:getStyleName() .. "Row")
	local context = {
		rowHeight = measureRow:getHeight()
	}

	measureRow:destroy()

	return context
end

function UITable.internalDefaultVirtualMeasure(entry, context)
	return context.rowHeight * (entry.lineCount or 1)
end

function UITable:internalDefaultVirtualCreate()
	local mouseDown = self.virtualRows.options.cellMouseDown
	local cells = {}

	for colId = 1, #self.headerColumns do
		cells[colId] = {
			mouseDown = mouseDown
		}
	end

	local firstColumnStyle = self:getStyleName() .. "FirstColumn"

	if cells[1] and self:getStyler():getElement(firstColumnStyle) then
		cells[1].style = firstColumnStyle
	end

	return self:addRow(cells)
end

function UITable:internalDefaultVirtualRender(row, entry, height, index)
	self:updateVirtualRowLayout(row, height, index)

	for colId, cell in ipairs(row:getChildren()) do
		cell:setText(entry.texts[colId] or "")

		if entry.numeric then
			cell:setCustomState("numeric", entry.numeric[colId] == true)
		end
	end
end

function UITable.internalDefaultVirtualSortValue(entry, colId)
	return (entry.sortKeys or entry.sortValues)[colId]
end

function UITable:getVirtualRows()
	return self.virtualRows and self.virtualRows.entries or {}
end

function UITable:getVirtualSelectedEntry()
	return self.virtualRows and self.virtualRows.selected
end

function UITable:getVirtualRow(entry)
	for _, row in ipairs(self.rows) do
		if row.virtualEntry == entry then
			return row
		end
	end
end

function UITable:setVirtualRows(entries)
	local view = self.virtualRows

	view.entries = {}
	view.order = {}

	for i, entry in ipairs(entries) do
		view.entries[i] = entry
		view.order[entry] = i
	end

	if view.selected and not view.order[view.selected] then
		self:selectRow(nil)
	end

	if #entries == 0 then
		view.updating = true

		for _, row in ipairs(self.rows) do
			if row:isFocused() then
				row:unfocus()
			end

			row.virtualEntry = nil
			row.virtualIndex = nil

			if view.options.release then
				view.options.release(row)
			end

			row:setChecked(false)
			row:hide()
		end

		view.positions = {
			0
		}
		view.heights = {}
		view.indexes = {}
		view.previousEntries = {}
		view.totalHeight = 0

		view.top:setHeight(0)
		view.bottom:setHeight(0)

		local scrollbar = self.tableContainer.verticalScrollBar

		if scrollbar then
			scrollbar:setMaximum(0)
		end

		view.updating = false
	end

	self:sortVirtualRows()
end

function UITable:sortVirtualRows()
	local view = self.virtualRows

	if self.sortColumn > 0 and view.options.sortValue then
		table.sort(view.entries, function(a, b)
			for _, sortColumn in ipairs(self.sortColumns) do
				local first = view.options.sortValue(a, sortColumn.colId)
				local second = view.options.sortValue(b, sortColumn.colId)

				if first ~= second then
					if sortColumn.sortType == TABLE_SORTING_DESC then
						return second < first
					end

					return first < second
				end
			end

			return view.order[a] < view.order[b]
		end)
	end

	self:refreshVirtualRows(true)
	emit(self, "onVirtualRowsChange")
end

function UITable:pendingVirtualRowsRefresh(measure)
	local view = self.virtualRows

	if not view then
		return
	end

	view.measurePending = view.measurePending or measure

	self:createOrGetGuarder():readdEvent("virtual-rows-refresh", function()
		if self.virtualRows then
			self:refreshVirtualRows()
		end
	end)
end

function UITable:internalVirtualRowAt(offset, count)
	local view = self.virtualRows
	local low, high = 1, count or #view.entries

	while low < high do
		local mid = math.floor((low + high) / 2)

		if offset >= view.positions[mid + 1] then
			low = mid + 1
		else
			high = mid
		end
	end

	return low
end

function UITable:refreshVirtualRows(measure)
	local view = self.virtualRows

	if not view or view.updating then
		return
	end

	local ok, err = pcall(self.internalRefreshVirtualRows, self, measure)

	if not ok then
		view.updating = false

		self.tableContainer:setLayoutUpdatesEnabled(true)
		error(err, 0)
	end
end

function UITable:internalRefreshVirtualRows(measure)
	local view = self.virtualRows

	if not view or view.updating then
		return
	end

	view.measurePending = view.measurePending or measure

	local container = self.tableContainer
	local viewport = container:getPaddingRect().height

	if viewport <= 0 or not container:isVisible() then
		return
	end

	local context

	if view.measurePending then
		context = view.options.beginMeasure(self)

		if not context then
			return
		end
	end

	view.updating = true

	local scrollbar = container.verticalScrollBar
	local offset = scrollbar and scrollbar:getValue() or 0

	if view.measurePending then
		local anchorIndex = view.previousEntries and #view.previousEntries > 0 and self:internalVirtualRowAt(offset, #view.previousEntries) or 1
		local anchor = view.previousEntries and view.previousEntries[anchorIndex]
		local within = offset - (view.positions[anchorIndex] or 0)

		view.positions = {
			0
		}
		view.heights = {}
		view.indexes = {}

		local height = 0

		for i, entry in ipairs(view.entries) do
			local size = math.max(1, math.ceil(view.options.measure(entry, context)))

			height = height + size
			view.heights[i] = size
			view.indexes[entry] = i
			view.positions[i + 1] = height
		end

		view.totalHeight = height

		if anchor and view.indexes[anchor] then
			local index = view.indexes[anchor]

			offset = view.positions[index] + math.min(math.max(0, within), view.heights[index] - 1)
		end

		view.previousEntries = {}

		for i, entry in ipairs(view.entries) do
			view.previousEntries[i] = entry
		end

		view.measurePending = false
	end

	local maximum = math.max(0, view.totalHeight - viewport)

	offset = math.max(0, math.min(offset, maximum))

	local first = 1
	local last = 0

	if #view.entries > 0 then
		local margin = view.options.overscan

		first = math.max(1, self:internalVirtualRowAt(offset) - margin)
		last = math.min(#view.entries, self:internalVirtualRowAt(offset + viewport - 1) + margin)
	end

	local wanted = {}
	local existing = {}
	local available = {}
	local ordered = {}

	for i = first, last do
		wanted[view.entries[i]] = true
	end

	for _, row in ipairs(self.rows) do
		if row.virtualEntry and wanted[row.virtualEntry] then
			existing[row.virtualEntry] = row
		else
			available[#available + 1] = row
		end
	end

	container:setLayoutUpdatesEnabled(false)

	self.selectedRow = nil

	for i = first, last do
		local entry = view.entries[i]
		local row = existing[entry] or table.remove(available)

		row = row or view.options.create(self, entry)

		if row.virtualEntry ~= entry and row:isFocused() then
			row:unfocus()
		end

		row.virtualEntry = entry
		row.virtualIndex = i

		view.options.render(self, row, entry, view.heights[i], i)
		row:setChecked(view.selected == entry)

		if view.selected == entry then
			self.selectedRow = row
		end

		row:on()
		row:show()

		ordered[#ordered + 1] = row

		if row:getIndex() ~= #ordered + 1 then
			container:moveChildToIndex(row, #ordered + 1)
		end
	end

	for _, row in ipairs(available) do
		if row:isFocused() then
			row:unfocus()
		end

		row.virtualEntry = nil
		row.virtualIndex = nil

		if view.options.release then
			view.options.release(row)
		end

		row:setChecked(false)
		row:hide()

		ordered[#ordered + 1] = row
	end

	self.rows = ordered

	view.top:setHeight(first <= last and view.positions[first] or 0)
	view.bottom:setHeight(first <= last and view.totalHeight - view.positions[last + 1] or 0)

	if view.bottom:getIndex() ~= #ordered + 2 then
		container:moveChildToIndex(view.bottom, #ordered + 2)
	end

	container:setLayoutUpdatesEnabled(true)

	if scrollbar then
		scrollbar:setMinimum(0)
		scrollbar:setMaximum(maximum)
		scrollbar:setValue(offset)
	end

	view.updating = false
end

function UITable:internalSelectVirtualRowWidget(row)
	local view = self.virtualRows

	if view.updating then
		return
	end

	local entry = row and row.virtualEntry

	if entry == view.selected then
		return
	end

	local previous = self.selectedRow

	if previous then
		previous:setChecked(false)
	end

	view.selected = entry
	view.selectionVersion = view.selectionVersion + 1
	self.selectedRow = row

	if row then
		row:setChecked(true)
	end

	emit(self, "onSelectionChange", row, previous)
end

function UITable:selectVirtualRow(index)
	local view = self.virtualRows

	if not view or #view.entries == 0 then
		return
	end

	self:refreshVirtualRows()

	index = math.max(1, math.min(index, #view.entries))

	local top = view.positions[index]
	local bottom = view.positions[index + 1]

	if not bottom then
		return
	end

	local scrollbar = self.tableContainer.verticalScrollBar

	if scrollbar then
		local offset = scrollbar:getValue()
		local viewport = self.tableContainer:getPaddingRect().height

		if top < offset or viewport < bottom - top then
			offset = top
		elseif bottom > offset + viewport then
			offset = bottom - viewport
		end

		scrollbar:setValue(offset)
	end

	self:refreshVirtualRows()

	local row = self:getVirtualRow(view.entries[index])

	if row then
		self:selectRow(row)
		row:focus()
	end

	return row
end

function UITable:moveVirtualSelection(direction, page)
	local view = self.virtualRows

	if #view.entries == 0 then
		return
	end

	self:refreshVirtualRows()

	local index = view.selected and view.indexes[view.selected] or direction > 0 and 0 or #view.entries + 1

	if page then
		local scrollbar = self.tableContainer.verticalScrollBar

		if not scrollbar then
			return
		end

		scrollbar:setValue(scrollbar:getValue() + direction * self.tableContainer:getPaddingRect().height)
		self:refreshVirtualRows()

		local row = self:getVirtualRow(view.entries[self:internalVirtualRowAt(scrollbar:getValue())])

		if row then
			self:selectRow(row)
			row:focus()
		end

		return
	end

	self:selectVirtualRow(index + direction)
end

UITableRow = extends(UIWidget, "UITableRow")

function UITableRow:onFocusChange(focused)
	if focused and self.table then
		self.table:selectRow(self)
	end
end

UITableHeaderColumn = extends(UIButton, "UITableHeaderColumn")

function UITableHeaderColumn:onClick()
	if self.table then
		if self.table.multiSorting and g_keyboard.isShiftPressed() then
			self.table:addSorting(self.colId)
		else
			self.table:setSorting(self.colId)
		end

		if self.table.headerSorting then
			self.table:sort()
		end

		emit(self.table, "onHeaderColumnClick", self, self.colId)
	end
end
