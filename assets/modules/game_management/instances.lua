-- chunkname: @/assets/modules/game_management/instances.klua

local _finishLoadingGroups, _parseCategories, _sortByOccupation, _isOccupied, _refreshRows, _buildRows, _addCategoryRows, _addGroupRows, _addInstanceRows, _getCategoryRow, _getGroupRow, _getLoadingRow, _getInstanceRow, _getDetailRows, _addDetailRow, _beginMeasureRows, _measureRow, _createRow, _renderRow, _toggleExpanded, _requestGroup, _matchesSearch, _showRowMenu, _showGroupMenu, _showInstanceMenu, _addJoinOption, _addOpenOptions, _getDiagnostic, _openFile, _openMap, _gotoPos, _copyText, _getInstanceId, _getInstanceTitle, _getStateText, _formatArea
local p_instancesOpCode = AdditionalExtendedIds.Management
local p_receivingGroups = {}
local p_categories = {}
local p_groupsById = {}
local p_expanded = {}
local p_loadingGroups = false

function initInstancesTab()
	e_instancesTable:setStyler(e_styler)
	e_instancesTable:setVirtualMode({
		spacerStyle = "InstancesTableSpacer",
		beginMeasure = _beginMeasureRows,
		measure = _measureRow,
		create = _createRow,
		render = _renderRow
	})
	e_guarder:connect(g_ui, "onScaleChange", function()
		e_instancesTable:refreshVirtualRows(true)
	end)
end

function updateInstancesTab(isTester)
	e_instancesButton:setVisible(not isTester)

	if not isTester and e_instancesTab:isVisible() then
		requestInstanceGroups()
	end
end

function requestInstanceGroups()
	if p_loadingGroups then
		return
	end

	p_loadingGroups = true

	e_refreshInstancesButton:disable()
	e_instancesList:hide()
	e_instancesLoadingLabel:show()
	g_game.sendExtended(p_instancesOpCode, "request-instance-groups")
end

function filterInstances()
	_refreshRows()
end

function onInstancesTabVisibilityChange(visible)
	if visible then
		requestInstanceGroups()
	else
		_finishLoadingGroups()
	end
end

function onReceiveInstanceGroups(params)
	if params.first then
		p_receivingGroups = {}
	end

	for _, group in ipairs(params.groups) do
		table.insert(p_receivingGroups, group)
	end

	if not params.last then
		return
	end

	p_categories = _parseCategories(p_receivingGroups)
	p_receivingGroups = {}
	p_groupsById = {}

	for _, category in ipairs(p_categories) do
		for _, group in ipairs(category.groups) do
			p_groupsById[tostring(group.id)] = group

			if p_expanded[category.expandKey] and p_expanded[group.expandKey] then
				_requestGroup(group)
			end
		end
	end

	_finishLoadingGroups()
	_refreshRows()
end

function onReceiveInstanceGroup(params)
	local group = p_groupsById[tostring(params.id)]

	if not group then
		return
	end

	if params.first then
		group.receivingInstances = {}
	end

	for _, instance in ipairs(params.instances) do
		table.insert(group.receivingInstances, instance)
	end

	if not params.last then
		return
	end

	for _, instance in ipairs(group.receivingInstances) do
		instance.expandKey = string.format("%s#%d", group.expandKey, instance.index)
		instance.searchText = string.format("%s %s", _getInstanceId(group, instance), table.concat(instance.players, " ")):utf8lower()
	end

	group.source = params.source
	group.mapPath = params.mapPath
	group.instances = _sortByOccupation(group.receivingInstances, "index")
	group.receivingInstances = nil
	group.loading = nil

	_refreshRows()
end

function onClickInstanceRow(row, mousePos, button)
	local entry = row.virtualEntry

	if not entry then
		return
	end

	if button == MouseButton.Right then
		_showRowMenu(entry, mousePos)

		return
	end

	_toggleExpanded(entry)
end

function onMouseUpInstanceRow(row, mousePos, button)
	local entry = row.virtualEntry

	if button ~= MouseButton.Right or not entry or entry.expandKey then
		return false
	end

	_showRowMenu(entry, mousePos)

	return true
end

function onClickGotoInstance(row)
	local entry = row.virtualEntry

	if entry then
		_gotoPos(entry.instance.pos)
	end
end

function onClickCopyInstanceDetail(row)
	local entry = row.virtualEntry

	if entry then
		_copyText(entry.copyText)
	end
end

function _finishLoadingGroups()
	p_loadingGroups = false

	e_refreshInstancesButton:enable()
	e_instancesLoadingLabel:hide()
	e_instancesList:show()
end

function _parseCategories(groups)
	local categories = {}
	local categoriesByName = {}

	for _, group in ipairs(groups) do
		local category = categoriesByName[group.category]

		if not category then
			category = {
				inUseCount = 0,
				count = 0,
				name = group.category,
				groups = {}
			}
			category.expandKey = category.name
			category.searchText = category.name:utf8lower()
			categoriesByName[group.category] = category

			table.insert(categories, category)
		end

		group.expandKey = string.format("%s/%s", group.category, group.name)
		group.searchText = group.name:utf8lower()
		group.playersSearchText = table.concat(group.players, " "):utf8lower()

		table.insert(category.groups, group)

		category.inUseCount = category.inUseCount + group.inUseCount
		category.count = category.count + group.count
	end

	for _, category in ipairs(categories) do
		_sortByOccupation(category.groups, "name")
	end

	return _sortByOccupation(categories, "name")
end

function _sortByOccupation(list, tieField)
	table.sort(list, function(a, b)
		local aOccupied = _isOccupied(a)
		local bOccupied = _isOccupied(b)

		if aOccupied ~= bOccupied then
			return aOccupied
		end

		return a[tieField] < b[tieField]
	end)

	return list
end

function _isOccupied(entry)
	if entry.inUseCount then
		return entry.inUseCount > 0
	end

	return entry.inUse
end

function _refreshRows()
	e_instancesTable:setVirtualRows(_buildRows())
end

function _buildRows()
	local text = e_instanceSearchEdit:getText():utf8lower()
	local rows = {}

	for _, category in ipairs(p_categories) do
		_addCategoryRows(rows, category, text)
	end

	return rows
end

function _addCategoryRows(rows, category, text)
	local categoryMatches = _matchesSearch(category.searchText, text)
	local groupRows = {}

	for _, group in ipairs(category.groups) do
		_addGroupRows(groupRows, group, text, categoryMatches)
	end

	if not categoryMatches and #groupRows == 0 then
		return
	end

	table.insert(rows, _getCategoryRow(category))

	if not p_expanded[category.expandKey] then
		return
	end

	for _, row in ipairs(groupRows) do
		table.insert(rows, row)
	end
end

function _addGroupRows(rows, group, text, categoryMatches)
	local groupMatches = categoryMatches or _matchesSearch(group.searchText, text)
	local groupVisible = groupMatches or _matchesSearch(group.playersSearchText, text)
	local instanceRows = {}

	for _, instance in ipairs(group.instances or {}) do
		if groupMatches or _matchesSearch(instance.searchText, text) then
			_addInstanceRows(instanceRows, group, instance)

			groupVisible = true
		end
	end

	if not groupVisible then
		return
	end

	table.insert(rows, _getGroupRow(group))

	if not p_expanded[group.expandKey] then
		return
	end

	if not group.instances then
		table.insert(rows, _getLoadingRow(group))

		return
	end

	for _, row in ipairs(instanceRows) do
		table.insert(rows, row)
	end
end

function _addInstanceRows(rows, group, instance)
	table.insert(rows, _getInstanceRow(group, instance))

	if not p_expanded[instance.expandKey] then
		return
	end

	for _, row in ipairs(_getDetailRows(group, instance)) do
		table.insert(rows, row)
	end
end

function _getCategoryRow(category)
	if not category.row then
		category.row = {
			depth = 0,
			expandKey = category.expandKey,
			text = tr("%s - %d/%d in use", category.name, category.inUseCount, category.count)
		}
	end

	return category.row
end

function _getGroupRow(group)
	if not group.row then
		group.row = {
			depth = 1,
			group = group,
			expandKey = group.expandKey,
			text = tr("%s - %d/%d in use", group.name, group.inUseCount, group.count)
		}
	end

	return group.row
end

function _getLoadingRow(group)
	if not group.loadingRow then
		group.loadingRow = {
			loading = true,
			group = group
		}
	end

	return group.loadingRow
end

function _getInstanceRow(group, instance)
	if not instance.row then
		instance.row = {
			depth = 2,
			group = group,
			instance = instance,
			expandKey = instance.expandKey,
			text = _getInstanceTitle(instance)
		}
	end

	return instance.row
end

function _getDetailRows(group, instance)
	if instance.detailRows then
		return instance.detailRows
	end

	local rows = {}

	if instance.pos then
		local position = gameutil.formatPos(instance.pos)
		local positionRow = _addDetailRow(rows, group, instance, tr("Position"), position, position)

		positionRow.isPosition = true
	end

	_addDetailRow(rows, group, instance, tr("State"), _getStateText(instance))

	if #instance.players > 0 then
		local players = table.concat(instance.players, ", ")

		_addDetailRow(rows, group, instance, tr("Players"), players, players)
	end

	if group.source then
		_addDetailRow(rows, group, instance, tr("File"), group.source, group.source)
	end

	if group.mapPath then
		local mapPath = group.mapPath:gsub("^branches/[^/]+/", "")

		_addDetailRow(rows, group, instance, tr("Map"), mapPath, mapPath)
	end

	instance.detailRows = rows

	return rows
end

function _addDetailRow(rows, group, instance, keyText, text, copyText)
	local row = {
		group = group,
		instance = instance,
		keyText = keyText,
		text = text,
		copyText = copyText,
		odd = #rows % 2 == 1
	}

	table.insert(rows, row)

	return row
end

function _beginMeasureRows()
	return {
		headerHeight = dpunittopixelsrounded("30sp"),
		loadingHeight = dpunittopixelsrounded("22sp"),
		detailHeight = dpunittopixelsrounded("24sp")
	}
end

function _measureRow(entry, context)
	if entry.expandKey then
		return context.headerHeight
	elseif entry.loading then
		return context.loadingHeight
	end

	return context.detailHeight
end

function _createRow(tbl)
	local row = tbl:addCustomRow("InstanceRow")

	row.header = row:getChildById("header")
	row.loadingLabel = row:getChildById("loadingLabel")
	row.keyLabel = row:getChildById("keyLabel")
	row.valueLabel = row:getChildById("valueLabel")
	row.copyButton = row:getChildById("copyButton")
	row.gotoButton = row:getChildById("gotoButton")

	return row
end

function _renderRow(tbl, row, entry, height)
	if row:getHeight() ~= height then
		row:setHeight(height)
	end

	local isHeader = entry.expandKey ~= nil
	local isDetail = entry.keyText ~= nil

	row:setCustomState("detail", isDetail)
	row:setCustomState("odd", entry.odd == true)
	row.header:setVisible(isHeader)
	row.loadingLabel:setVisible(entry.loading == true)
	row.keyLabel:setVisible(isDetail)
	row.valueLabel:setVisible(isDetail)
	row.copyButton:setVisible(entry.copyText ~= nil)
	row.gotoButton:setVisible(entry.isPosition == true)

	if isHeader then
		row.header:setText(entry.text)
		row.header:setOn(p_expanded[entry.expandKey] == true)
		row.header:setMarginLeft(entry.depth * dpunittopixelsrounded("20sp"))
	elseif isDetail then
		row.keyLabel:setText(entry.keyText)
		row.valueLabel:setText(entry.text)
	end
end

function _toggleExpanded(entry)
	local expanded = not p_expanded[entry.expandKey]

	p_expanded[entry.expandKey] = expanded or nil

	local group = entry.group

	if expanded and group and not entry.instance and not group.instances then
		_requestGroup(group)
	end

	_refreshRows()
end

function _requestGroup(group)
	if group.loading then
		return
	end

	group.loading = true

	g_game.sendExtended(p_instancesOpCode, "request-instance-group", tostring(group.id))
end

function _matchesSearch(searchText, text)
	return text == "" or searchText:find(text, 1, true) ~= nil
end

function _showRowMenu(entry, mousePos)
	if entry.instance then
		_showInstanceMenu(entry.group, entry.instance, mousePos)
	elseif entry.group then
		_showGroupMenu(entry.group, mousePos)
	end
end

function _showGroupMenu(group, mousePos)
	local menu = e_styler:createRootWidget("PopupMenu")

	_addJoinOption(menu, group)
	menu:addOption(tr("Copy group name"), function()
		_copyText(group.name)
	end)
	_addOpenOptions(menu, group)
	menu:addSeparator()
	menu:addOption(tr("Refresh list"), requestInstanceGroups)
	menu:display(mousePos)
end

function _showInstanceMenu(group, instance, mousePos)
	local menu = e_styler:createRootWidget("PopupMenu")

	if instance.pos then
		menu:addOption(tr("Go to instance"), function()
			_gotoPos(instance.pos)
		end)
	end

	_addJoinOption(menu, group)

	if #instance.players > 0 then
		local followOptions = {}
		local gotoOptions = {}

		for _, name in ipairs(instance.players) do
			table.insert(followOptions, {
				name,
				function()
					g_game.talk("/spy " .. name)
				end
			})
			table.insert(gotoOptions, {
				name,
				function()
					g_game.talk("/goto " .. name)
				end
			})
		end

		menu:addOption(tr("Follow player"), nil, nil, followOptions)
		menu:addOption(tr("Go to player"), nil, nil, gotoOptions)
	end

	_addOpenOptions(menu, group, instance)
	menu:addSeparator()
	menu:addOption(tr("Copy id"), function()
		_copyText(_getInstanceId(group, instance))
	end)

	if instance.pos then
		menu:addOption(tr("Copy position"), function()
			_copyText(gameutil.formatPos(instance.pos))
		end)
	end

	if instance.topLeft and instance.bottomRight then
		menu:addOption(tr("Copy area"), function()
			_copyText(_formatArea(instance))
		end)
	end

	menu:addSeparator()
	menu:addOption(tr("Refresh list"), requestInstanceGroups)
	menu:display(mousePos)
end

function _addJoinOption(menu, group)
	if group.category == "Cinematic" then
		menu:addOption(tr("Join cinematic"), function()
			g_game.talk("/cinematic " .. group.name)
		end)
	end
end

function _addOpenOptions(menu, group, instance)
	if not group.source and not group.mapPath then
		return
	end

	menu:addSeparator()

	if group.source then
		menu:addOption(tr("Open file"), function()
			_openFile(group.source)
		end)
	end

	if group.mapPath then
		menu:addOption(tr("Open on Map Editor"), function()
			_openMap(group.mapPath, instance and instance.relativePos)
		end)
	end
end

function _getDiagnostic()
	local diagnostic = modules.diagnostic

	if not diagnostic then
		g_game.displayErrorBox(tr("The \"diagnostic\" module is not loaded. Make sure you have the \"-dh\" parameter on your client."))

		return
	end

	return diagnostic
end

function _openFile(file)
	local diagnostic = _getDiagnostic()

	if not diagnostic then
		return
	end

	local paths = diagnostic.getServerProjectFiles()

	if not paths then
		g_game.displayErrorBox(tr("Server Project Files path not found. Configure it on Developer Options menu (Ctrl+F7)."))

		return
	end

	diagnostic.openTextEditor(paths, file)
end

function _openMap(mapPath, pos)
	local diagnostic = _getDiagnostic()

	if diagnostic then
		diagnostic.openMapEditor(mapPath, pos)
	end
end

function _gotoPos(pos)
	if not pos then
		return
	end

	g_game.talk(string.format("/gotoxy %d %d %d", pos.x, pos.y, pos.z))
end

function _copyText(text)
	g_window.setClipboardText(text)
	displayFadeMessage(tr("Value copied"), g_mouse.getCursorPosition(), 1000, true)
end

function _getInstanceId(group, instance)
	if instance.id then
		return tostring(instance.id)
	end

	return string.format("%s#%d", group.name, instance.index)
end

function _getInstanceTitle(instance)
	local title = instance.id and tostring(instance.id) or string.format("#%d", instance.index)

	if #instance.players > 0 then
		return string.format("%s - %s", title, table.concat(instance.players, ", "))
	elseif instance.inUse then
		return string.format("%s - %s", title, tr("Occupied"))
	end

	return string.format("%s - %s", title, tr("Available"))
end

function _getStateText(instance)
	if instance.inUse or #instance.players > 0 then
		return tr("Occupied")
	end

	return tr("Available")
end

function _formatArea(instance)
	return string.format("%s - %s", gameutil.formatPos(instance.topLeft), gameutil.formatPos(instance.bottomRight))
end
