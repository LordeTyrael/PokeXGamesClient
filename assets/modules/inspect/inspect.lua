-- chunkname: @/assets/modules/inspect/inspect.klua

local _onBrowseListClick, _getObjectLabel, _setupBrowseList, _setObjectIcon, _updateInspectWindow, _updateWidgets, _getObjectColor, _showCopyContextMenu, _internalSelectOption, _tryParseRatio, _percentColor, _setBarValue, _tryParseTags, _addChip, _layoutChips, _updateLayoutChain, _rewrapDataRows, _sendStageWindow, _sendCreatureWindow, _polishSpinBox, _updateBottomSpacer, _openOnObjectEditor, _openOnMapEditor, _openOnTextEditor
local p_itemColorByRarity = {
	"white",
	"#42ff9f",
	"#42b5ff",
	"#bb68ff",
	"#ffd860"
}
local p_itemColorByValue = {
	{
		value = 1000000,
		color = "#42b5ff"
	},
	{
		value = 10000,
		color = "#ffd860"
	},
	{
		value = 100,
		color = "#c9c9c9"
	},
	{
		value = 0,
		color = "#795d43"
	}
}
local p_colors = {
	creature = "#42b5ff",
	self = "#6adb35",
	ground = "#a5a19e",
	hostile = "#ff6b6b",
	npc = "#42fff2"
}
local p_prefixByCreatureType = {
	npc = "[NPC]",
	player = "[Player]",
	monster = "[Monster]"
}
local p_windows = {}

local function _flattenForCopy(text)
	return (text:gsub("%s*\n%s*", " "))
end

local function _fileExists(path)
	local f = io.open(path, "r")

	if f then
		f:close()

		return true
	end

	return false
end

local function _restrictDragToHeader(window)
	function window:onDragEnter(mousePos)
		local header = self:getChildById("topBar")

		if header and not header:containsPoint(mousePos) then
			return false
		end

		self:breakAnchors()
		self:raise()

		self.movingReference = {
			x = mousePos.x - self:getX(),
			y = mousePos.y - self:getY()
		}

		return true
	end
end

local function _createMessageBox(inspectWindow)
	local menu = inspectWindow.contextMenu

	if menu and not menu:isDestroyed() then
		g_eventDispatcher.add(function()
			if not menu:isDestroyed() then
				menu:destroy()
			end
		end)
	end

	local dim = e_styler:createWidget("InspectMessageBoxDim", g_rootWidget)

	dim:fill("parent")

	local box = e_styler:createWidget("InspectMessageBox", g_rootWidget)

	dim:raise()
	box:raise()

	inspectWindow.messageBox = box

	if not inspectWindow.messageBoxHooked then
		inspectWindow.messageBoxHooked = true

		connect(inspectWindow, "onDestroy", function()
			local current = inspectWindow.messageBox

			if current and not current:isDestroyed() then
				current:destroy()
			end
		end)
	end

	connect(box, "onDestroy", function()
		if not dim:isDestroyed() then
			dim:destroy()
		end
	end)
	box:getChildById("description"):setTextHorizontalAutoResize(false)

	return box
end

local function _showOkBox(inspectWindow, icon, message)
	local box = _createMessageBox(inspectWindow)

	UIMessageBox.displayCustomBox(box, icon, message, {
		{
			text = tr("Ok")
		}
	})
end

local function _syncDataRowHeight(row, keyLabel, valueLabel)
	local height = math.max(keyLabel:getHeight(), valueLabel:getHeight()) + dpunittopixelsrounded("10sp")

	if row:getHeight() ~= height then
		row:setHeight(height)
		_updateLayoutChain(row:getParent())
	end
end

function _polishSpinBox(spinBox)
	for _, id in ipairs({
		"down",
		"up"
	}) do
		local button = spinBox:getChildById(id)

		if button then
			button:mergeStyle(OTMLNode.fromTable({
				["background-color"] = "alpha",
				["$hover !disabled"] = {
					["background-color"] = "alpha"
				},
				["$pressed"] = {
					["background-color"] = "alpha"
				}
			}))
		end
	end
end

local function _fitValueHeight(valueLabel)
	if valueLabel:getWidth() <= 0 then
		return
	end

	local textHeight = valueLabel:getTextSize(true).height

	if textHeight > 0 and textHeight ~= valueLabel:getHeight() then
		valueLabel:setHeight(textHeight)
	end
end

function _rewrapDataRows(dataList)
	for _, row in ipairs(dataList.dataRows or {}) do
		if not row:isDestroyed() then
			local keyLabel = row:getChildById("keyLabel")
			local valueLabel = row:getChildById("valueLabel")

			valueLabel:setText(row.copyText)
			_fitValueHeight(valueLabel)
			_syncDataRowHeight(row, keyLabel, valueLabel)
		end
	end
end

function _tryParseRatio(value)
	local current, max, percent = value:match("^([%d%.]+)%s*/%s*([%d%.]+)%s*%(([%d%.]+)%%%)$")

	if not current then
		return nil
	end

	return tonumber(current), tonumber(max), tonumber(percent)
end

function _percentColor(percent)
	if percent <= 30 then
		return "#a83a3a"
	elseif percent <= 60 then
		return "#a8842a"
	end

	return "#3f7a2f"
end

function _updateLayoutChain(widget)
	while widget do
		if widget.updateLayout then
			widget:updateLayout()
		end

		widget = widget:getParent()
	end
end

function _setBarValue(bar, percent, text)
	local fill = bar:getChildById("fill")
	local valueText = bar:getChildById("valueText")

	valueText:setText(text)
	fill:setBackgroundColor(_percentColor(percent))

	local function updateFillWidth()
		local width = math.floor(bar:getWidth() * math.min(math.max(percent, 0), 100) / 100)

		fill:setWidth(width)
	end

	if bar:getWidth() > 0 then
		updateFillWidth()
	end

	function bar.onGeometryChange(widget, oldRect, newRect)
		if oldRect.width ~= newRect.width then
			updateFillWidth()
		end
	end
end

function _tryParseTags(value)
	local inner = value:match("^{%s*(.-)%s*}$")

	if not inner then
		return nil
	end

	if not inner:gsub("\"[^\"]*\"", ""):match("^[%s,]*$") then
		return nil
	end

	local tags = {}

	for tag in inner:gmatch("\"([^\"]*)\"") do
		table.insert(tags, tag)
	end

	if #tags == 0 then
		return nil
	end

	return tags
end

local function _registerSelectable(dataList, widget)
	table.insert(dataList.selectables, widget)
	connect(widget, "onFocusChange", function(self, focused)
		if not focused then
			return
		end

		for _, other in ipairs(dataList.selectables) do
			if other ~= self and not other:isDestroyed() then
				other:clearSelection()
			end
		end
	end)
end

function _addChip(container, tag, dataList)
	local chip = e_styler:createWidget("InspectDataChip", container)

	chip:setText(tag)
	chip:setWidth(chip:getTextSize(true).width + dpunittopixelsrounded("2sp"))

	if dataList then
		_registerSelectable(dataList, chip)
	end

	return chip
end

function _layoutChips(row, container, tags)
	local availableWidth = container:getWidth()

	if availableWidth <= 0 then
		return
	end

	local chipHeight = dpunittopixelsrounded("20sp")

	if not row.chipsPadding then
		row.chipsPadding = row:getHeight() - chipHeight
	end

	if not row.chips then
		row.chips = {}

		for _, tag in ipairs(tags) do
			local chip = _addChip(container, tag, row.dataList)

			table.insert(row.chips, chip)
		end
	end

	local gap = dpunittopixelsrounded("4sp")
	local x = 0
	local y = 0
	local lineHeight = chipHeight

	for _, chip in ipairs(row.chips) do
		local chipWidth = chip:getWidth()

		lineHeight = math.max(lineHeight, chip:getHeight())

		if x > 0 and availableWidth < x + chipWidth then
			x = 0
			y = y + lineHeight + gap
		end

		chip:setMarginLeft(x)
		chip:setMarginTop(y)

		x = x + chipWidth + gap
	end

	local totalHeight = y + lineHeight + dpunittopixelsrounded("2sp")

	container:setHeight(totalHeight)

	local height = totalHeight + row.chipsPadding

	if height ~= row:getHeight() then
		row:setHeight(height)
		_updateLayoutChain(row:getParent())
		g_eventDispatcher.add(function()
			if not row:isDestroyed() then
				_updateLayoutChain(row:getParent())
			end
		end)
	end
end

function init()
	e_styler = g_rootStyler:fork("inspect")
	e_guarder = guarder.new()

	e_guarder:connect(g_game, "onGameEnd", destroyWindows)
end

function terminate()
	e_guarder:destroy()
	destroyWindows()
end

function loadWindowRect(window, offsetX, offsetY)
	local settings = g_settings.getTable("text-window")
	local size = settings and settings.size or {
		width = g_window.getWidth() / 2,
		height = g_window.getHeight() / 2
	}

	window:setSize(size)

	local pos = settings and settings.pos or {
		x = (g_window.getWidth() - window:getWidth()) / 2,
		y = (g_window.getHeight() - window:getHeight()) / 2
	}

	pos.x = pos.x + (offsetX or 0)
	pos.y = pos.y + (offsetY or 0)

	window:setPosition(pos)
	window:bindRectToParent()
end

function saveWindowRect(window)
	local settings = {
		size = window:getSize(),
		pos = window:getPosition()
	}

	g_settings.set("text-window", settings)
end

function destroyWindow(okButton, textWindow)
	saveWindowRect(textWindow)
	textWindow:destroy()
	table.removevalue(p_windows, textWindow)

	return true
end

function destroyWindows()
	if table.empty(p_windows) then
		return
	end

	for _, window in pairs(p_windows) do
		saveWindowRect(window)
		window:destroy()
	end

	p_windows = {}
end

local function _internalReverseObjects(objects)
	local reversedObjects = {}

	for i = #objects, 1, -1 do
		table.insert(reversedObjects, objects[i])
	end

	return reversedObjects
end

local function _sortObjects(objects)
	local rankByType = {
		item = 2,
		ground = 3,
		creature = 1
	}
	local indexed = {}

	for index, object in ipairs(objects) do
		table.insert(indexed, {
			index = index,
			object = object
		})
	end

	table.sort(indexed, function(a, b)
		local rankA = rankByType[a.object.type] or 2
		local rankB = rankByType[b.object.type] or 2

		if rankA ~= rankB then
			return rankA < rankB
		end

		return a.index < b.index
	end)

	local sorted = {}

	for _, entry in ipairs(indexed) do
		table.insert(sorted, entry.object)
	end

	return sorted
end

function displayInspectWindow(position, groundId, objects)
	if table.empty(objects) then
		return
	end

	objects = _sortObjects(_internalReverseObjects(objects))

	local inspectWindow = e_styler:createWidget("InspectWindow", g_rootWidget)

	inspectWindow:setOn(true)
	inspectWindow:bindRectToParent()
	inspectWindow:focus()
	_restrictDragToHeader(inspectWindow)
	inspectWindow:recursiveGetChildById("closeButtonTop"):setTooltip(tr("Close"))
	inspectWindow:recursiveGetChildById("warnButton"):setTooltip(tr("This object is on a different floor."))

	inspectWindow.lookPosition = position
	inspectWindow.groundId = groundId

	_setupBrowseList(inspectWindow, objects)

	local objectsPanel = inspectWindow:getChildById("objectsPanel")

	if objectsPanel then
		objectsPanel:getChildById("countLabel"):setText(#objects == 1 and tr("1 object") or string.format(tr("%d objects"), #objects))
	end

	_updateInspectWindow(inspectWindow, objects[1])
	loadWindowRect(inspectWindow, #p_windows * 20, #p_windows * 20)
	table.insert(p_windows, inspectWindow)
end

function onClickInspectWindow(widget, pos, button)
	if button ~= MouseButton.Right then
		return
	end

	local inspectWindow = widget.inspectWindow

	_showCopyContextMenu(inspectWindow, pos)
end

function _onBrowseListClick(widget)
	local inspectWindow = widget.inspectWindow
	local object = widget.object

	_updateInspectWindow(inspectWindow, object)
	widget:select()
end

function _getObjectLabel(object)
	local data = object.data

	if object.type == "ground" then
		return string.format("[Ground] [%s]", data.itemId)
	elseif object.type == "item" then
		return string.format("[Item] [%s]", data.itemId)
	elseif object.type == "creature" then
		local prefix = p_prefixByCreatureType[data.creatureType]

		return string.format("%s %s", prefix, data.name)
	end
end

function _setObjectIcon(iconBase, object)
	local objectData = object.data
	local color = _getObjectColor(object)

	iconBase:setBorderColor(color)

	if object.type == "creature" then
		local icon = iconBase:rchild("comboBoxCreatureIcon")

		icon:show()
		iconBase:rchild("comboBoxItemIcon"):hide()

		local creature = g_map.getCreatureById(objectData.cid)

		if creature then
			icon:setOutfit(creature:getOutfit())
			icon:setColorMap(creature:getColorMap())
		else
			local lookType = objectData.lookType

			if lookType then
				icon:setOutfit({
					type = lookType
				})
			else
				local outfit = objectData.outfit

				if outfit then
					icon:setOutfit({
						type = outfit.lookType,
						head = outfit.lookHead,
						body = outfit.lookBody,
						legs = outfit.lookLegs,
						feet = outfit.lookFeet,
						addons = outfit.lookAddons,
						auxType = outfit.lookTypeEx
					})
				end
			end
		end
	else
		local icon = iconBase:rchild("comboBoxItemIcon")

		icon:show()
		iconBase:rchild("comboBoxCreatureIcon"):hide()
		icon:setItemId(objectData.itemId)
	end
end

function _setupBrowseList(inspectWindow, objects)
	local objectsPanel = inspectWindow:getChildById("objectsPanel")
	local browseList = objectsPanel:getChildById("browseList")

	for _, object in ipairs(objects) do
		local browseObject = e_styler:createWidget("InspectBrowseObjectButton", browseList)

		browseObject.inspectWindow = inspectWindow
		browseObject.object = object

		connect(browseObject, "onClick", _onBrowseListClick)
		browseObject:setText(_getObjectLabel(object))

		local iconBase = browseObject:getChildById("icon")

		_setObjectIcon(iconBase, object)

		local color = _getObjectColor(object)

		browseObject:setImageColor(color)
		browseObject:mergeStyle(OTMLNode.fromTable({
			color = color,
			["$selected"] = {
				color = color
			}
		}))
	end
end

function _updateInspectWindow(inspectWindow, object)
	local text = object.description

	inspectWindow.inspectWindowText = text
	inspectWindow.inspectWindowObject = object

	_updateWidgets(inspectWindow, object)
end

function _updateWidgets(inspectWindow, object)
	local color = _getObjectColor(object)
	local playerPos = g_localPlayer:getPosition()

	if playerPos.z ~= inspectWindow.lookPosition.z and inspectWindow.lookPosition.x ~= 65535 then
		local warnButton = inspectWindow:recursiveGetChildById("warnButton")

		if warnButton then
			warnButton:setIconColor(color)
			warnButton:show()
		end
	end

	local objectPanel = inspectWindow:getChildById("objectPanel")

	if not objectPanel then
		return
	end

	local dataList = objectPanel:getChildById("dataList")

	if not dataList then
		return
	end

	dataList.inspectWindow = inspectWindow

	local categoryNav = objectPanel:getChildById("categoryNav")

	categoryNav:destroyChildren()
	dataList:destroyChildren()

	local text = object.description or ""
	local currentContainer = dataList
	local lastKey = ""
	local currentTextRow

	inspectWindow.categories = {}

	local dataRows = {}

	dataList.dataRows = dataRows
	dataList.selectables = {}

	if not dataList.rewrapHooked then
		dataList.rewrapHooked = true

		connect(dataList, "onGeometryChange", function(widget, oldRect, newRect)
			if oldRect.width ~= newRect.width then
				_rewrapDataRows(widget)
			end
		end)
	end

	g_eventDispatcher.add(function()
		if not dataList:isDestroyed() then
			_rewrapDataRows(dataList)
		end
	end)

	for line in string.gmatch(text, "[^\r\n]+") do
		local trimmed = line:match("^%s*(.-)%s*$")

		if trimmed ~= "" then
			local catMatch = trimmed:match("^~~~ %[%[ (.-) %]%]")
			local key, value = trimmed:match("^%-?%s*(.-): (.*)")

			if catMatch then
				currentTextRow = nil

				local categoryWidget = e_styler:createWidget("InspectCategory", dataList)
				local header = categoryWidget:getChildById("header")

				header:getChildById("title"):setText(catMatch)

				currentContainer = categoryWidget:getChildById("content")

				table.insert(inspectWindow.categories, {
					header = header,
					name = catMatch
				})

				local navButton = e_styler:createWidget("InspectCategoryNavButton", categoryNav)

				navButton:setText(catMatch)
				connect(navButton, "onClick", function()
					dataList:ensureChildVisibleOnTop(categoryWidget)
				end)

				lastKey = ""
			elseif key and value and not key:match("^\"") and not key:match("^%[") then
				lastKey = key

				local current, max, percent = _tryParseRatio(value)
				local tags = not current and _tryParseTags(value) or nil

				if current then
					currentTextRow = nil

					local row = e_styler:createWidget("InspectDataBarRow", currentContainer)
					local keyLabel = row:getChildById("keyLabel")

					keyLabel:setText(key .. ":")
					_setBarValue(row:getChildById("bar"), percent, value)
					_registerSelectable(dataList, row:getChildById("bar"):getChildById("valueText"))
					connect(row:getChildById("copyButton"), "onClick", function()
						_internalSelectOption(value, tr("Value copied"))
					end)
					row:setHeight(math.max(row:getHeight(), keyLabel:getHeight() + dpunittopixelsrounded("10sp")))
				elseif tags then
					currentTextRow = nil

					local row = e_styler:createWidget("InspectDataChipsRow", currentContainer)

					row.dataList = dataList

					row:getChildById("keyLabel"):setText(key .. ":")
					connect(row:getChildById("copyButton"), "onClick", function()
						_internalSelectOption(value, tr("Value copied"))
					end)

					local chipsContainer = row:getChildById("chips")

					function chipsContainer.onGeometryChange(widget, oldRect, newRect)
						if oldRect.width ~= newRect.width then
							_layoutChips(row, widget, tags)
						end
					end

					_layoutChips(row, chipsContainer, tags)
				else
					local row = e_styler:createWidget("InspectDataRow", currentContainer)
					local keyLabel = row:getChildById("keyLabel")
					local valueLabel = row:getChildById("valueLabel")

					_registerSelectable(dataList, valueLabel)

					row.copyText = value

					keyLabel:setText(key .. ":")
					valueLabel:setText(value)
					connect(row:getChildById("copyButton"), "onClick", function()
						_internalSelectOption(_flattenForCopy(row.copyText), tr("Value copied"))
					end)

					function valueLabel.onGeometryChange(widget, oldRect, newRect)
						if oldRect.width ~= newRect.width then
							_fitValueHeight(valueLabel)
							_syncDataRowHeight(row, keyLabel, valueLabel)
						end
					end

					_syncDataRowHeight(row, keyLabel, valueLabel)

					currentTextRow = row

					table.insert(dataRows, row)
				end
			else
				local rightTrimmed = line:match("^(.-)%s*$")

				if currentTextRow then
					local keyLabel = currentTextRow:getChildById("keyLabel")
					local valueLabel = currentTextRow:getChildById("valueLabel")

					currentTextRow.copyText = currentTextRow.copyText .. "\n" .. rightTrimmed

					valueLabel:setText(currentTextRow.copyText)
					_fitValueHeight(valueLabel)
					_syncDataRowHeight(currentTextRow, keyLabel, valueLabel)
				else
					local row = e_styler:createWidget("InspectDataRow", currentContainer)
					local keyLabel = row:getChildById("keyLabel")
					local valueLabel = row:getChildById("valueLabel")

					_registerSelectable(dataList, valueLabel)
					keyLabel:setText(lastKey ~= "" and lastKey .. ":" or "")
					keyLabel:setOpacity(0)
					valueLabel:setText(rightTrimmed)

					row.copyText = rightTrimmed

					connect(row:getChildById("copyButton"), "onClick", function()
						_internalSelectOption(_flattenForCopy(row.copyText), tr("Value copied"))
					end)

					function valueLabel.onGeometryChange(widget, oldRect, newRect)
						if oldRect.width ~= newRect.width then
							_fitValueHeight(valueLabel)
							_syncDataRowHeight(row, keyLabel, valueLabel)
						end
					end

					_syncDataRowHeight(row, keyLabel, valueLabel)

					currentTextRow = row

					table.insert(dataRows, row)
				end
			end
		end
	end

	for _, category in ipairs(inspectWindow.categories) do
		for _, row in ipairs(category.header:getParent():getChildById("content"):getChildren()) do
			local copyButton = row:getChildById("copyButton")

			if copyButton then
				copyButton:setTooltip(tr("Copy value"))
			end
		end
	end

	local lastEntry = inspectWindow.categories[#inspectWindow.categories]

	dataList.lastCategory = lastEntry and lastEntry.header:getParent() or nil
	dataList.categoryCount = #inspectWindow.categories
	dataList.bottomSpacer = e_styler:createWidget("InspectBottomSpacer", dataList)

	if not dataList.spacerHooked then
		dataList.spacerHooked = true

		connect(dataList, "onGeometryChange", function(widget, oldRect, newRect)
			if oldRect.height ~= newRect.height then
				_updateBottomSpacer(widget)
			end
		end)
	end

	if dataList.lastCategory then
		connect(dataList.lastCategory, "onGeometryChange", function(widget, oldRect, newRect)
			if oldRect.height ~= newRect.height then
				_updateBottomSpacer(dataList)
			end
		end)
	end

	_updateLayoutChain(dataList)
	g_eventDispatcher.add(function()
		if not dataList:isDestroyed() then
			_updateBottomSpacer(dataList)
		end
	end)
end

function _updateBottomSpacer(dataList)
	local spacer = dataList.bottomSpacer
	local lastCategory = dataList.lastCategory

	if not spacer or spacer:isDestroyed() or not lastCategory or lastCategory:isDestroyed() then
		return
	end

	local height = 0

	if (dataList.categoryCount or 0) > 1 then
		height = math.max(0, dataList:getHeight() - lastCategory:getHeight())
	end

	if spacer:getHeight() ~= height then
		spacer:setHeight(height)
		_updateLayoutChain(dataList)
	end
end

function _getObjectColor(object)
	local data = object.data
	local thingName = data.name or data.itemName
	local creatureType = data.creatureType

	if creatureType then
		if data.cid == g_localPlayer:getId() then
			return p_colors.self
		elseif data.creatureType == "npc" then
			return p_colors.npc
		elseif data.hostile then
			return p_colors.hostile
		else
			return p_colors.creature
		end
	end

	if object.type == "ground" then
		return p_colors.ground
	end

	if thingName then
		local rarity = data.rarity
		local rarityColor = p_itemColorByRarity[rarity]

		if rarity and rarityColor then
			return rarityColor
		end

		local value = data.worth

		if value then
			for _, v in ipairs(p_itemColorByValue) do
				if value >= v.value then
					return v.color
				end
			end
		end
	end

	return "white"
end

function _internalSelectOption(text, msg)
	g_window.setClipboardText(text)
	displayFadeMessage(msg, g_mouse.getCursorPosition(), 1000, true)
end

local function _internalExecuteCommand(command)
	g_game.talk(command)
	displayFadeMessage(command .. " command executed", g_mouse.getCursorPosition(), 1000, true)
end

function _showCopyContextMenu(inspectWindow, mousePos)
	local menu = e_styler:createWidget("LunaPopupMenu")

	inspectWindow.contextMenu = menu

	local object = inspectWindow.inspectWindowObject
	local data = object.data
	local positionStr = data.positionStr

	if not positionStr then
		local lookPosition = inspectWindow.lookPosition

		positionStr = string.format("{ x = %.3f, y = %.3f, z = %s }", lookPosition.x, lookPosition.y, lookPosition.z)
	end

	mousePos = mousePos or {
		x = inspectWindow:getX() + inspectWindow:getWidth() * 0.5,
		y = inspectWindow:getY() + inspectWindow:getHeight() * 0.8
	}

	menu:addOption(tr("Copy Position"), function()
		_internalSelectOption(positionStr, tr("Position copied"))
	end)

	if data.relativePosition then
		menu:addOption(tr("Copy Relative Position"), function()
			_internalSelectOption(string.format("{ x = %d, y = %d, z = %d }", data.relativePosition.x, data.relativePosition.y, data.relativePosition.z), tr("Relative Position copied"))
		end)
	end

	local type = object.type

	if modules.diagnostic then
		if type == "creature" and (data.creatureFile or data.creatureFileXML) and g_app.getCompactName() == "pxgme" then
			if data.creatureFile then
				menu:addOption(tr("Copy File"), function()
					_internalSelectOption(data.creatureFile.path, tr("File Copied"))
				end)
			end

			if data.creatureFileXML then
				menu:addOption(tr("Copy XML File"), function()
					_internalSelectOption(data.creatureFileXML.path, tr("XML File Copied"))
				end)
			end
		end

		menu:addOption(tr("Open on Object Editor"), function()
			local categoryId, thingId

			if data.outfit then
				if data.outfit.lookTypeEx > 0 then
					categoryId = 0
					thingId = data.outfit.lookTypeEx
				else
					categoryId = 1
					thingId = data.outfit.lookType
				end
			else
				categoryId = type == "creature" and 1 or 0
				thingId = data.itemId or data.lookType
			end

			_openOnObjectEditor(inspectWindow, categoryId, thingId)
		end)

		if data.mapPath then
			local position = inspectWindow.lookPosition

			if data.relativePosition then
				position = data.relativePosition
			end

			menu:addOption(tr("Open on Map Editor"), function()
				_openOnMapEditor(inspectWindow, data.mapPath, position, data.itemId)
			end)
		end

		if g_app.getCompactName() == "rpgclient" then
			menu:addOption(tr("Get Quick Join"), function()
				_internalExecuteCommand("/getQuickJoin")
			end)
			menu:addOption(tr("Get Open Map"), function()
				_internalExecuteCommand("/getOpenMap")
			end)
		end

		if type == "creature" and data.creatureFile or data.spellFiles or data.creatureFileXML then
			local files

			if data.creatureFile then
				files = files or {}

				table.insert(files, {
					data.creatureFile.text,
					function()
						_openOnTextEditor(inspectWindow, data.creatureFile.path)
					end
				})
			end

			if data.spellFiles then
				files = files or {}

				for _, spellFile in ipairs(data.spellFiles) do
					if spellFile.path then
						table.insert(files, {
							spellFile.text,
							function()
								_openOnTextEditor(inspectWindow, spellFile.path)
							end
						})
					elseif spellFile.subSpells then
						if #spellFile.subSpells == 1 then
							table.insert(files, {
								spellFile.text,
								function()
									_openOnTextEditor(inspectWindow, spellFile.subSpells[1].path)
								end
							})
						else
							local subSpells = {}

							for _, subSpellFile in ipairs(spellFile.subSpells) do
								table.insert(subSpells, {
									subSpellFile.text,
									function()
										_openOnTextEditor(inspectWindow, subSpellFile.path)
									end
								})
							end

							table.insert(files, {
								spellFile.text,
								[4] = subSpells
							})
						end
					end
				end
			end

			if files then
				menu:addOption(tr("Open Script"), nil, nil, files)
			end

			if data.creatureFileXML then
				menu:addOption(tr("Open XML"), nil, nil, {
					{
						data.creatureFileXML.text,
						function()
							_openOnTextEditor(inspectWindow, data.creatureFileXML.path)
						end
					}
				})
			end
		end
	end

	if type == "ground" then
		menu:addOption(tr("Copy ItemId"), function()
			_internalSelectOption(data.itemId, tr("ItemId copied"))
		end)
	elseif type == "item" then
		menu:addOption(tr("Copy ItemId"), function()
			_internalSelectOption(data.itemId, tr("ItemId copied"))
		end)

		if data.itemName then
			menu:addOption(tr("Copy ItemName"), function()
				_internalSelectOption(data.itemName, tr("ItemName copied"))
			end)
		end
	elseif type == "creature" then
		local creatureType = data.creatureType

		if creatureType == "monster" then
			if data.spawnName and data.spawnName ~= "" and g_app.getCompactName() == "pxgme" then
				menu:addOption(tr("Copy SpawnName"), function()
					_internalSelectOption(data.spawnName, tr("SpawnName copied"))
				end)
			end
		elseif creatureType == "npc" and data.spawnName then
			menu:addOption(tr("Copy SpawnName"), function()
				_internalSelectOption(data.spawnName, tr("SpawnName copied"))
			end)
			menu:addOption(tr("Set Stage"), function()
				_sendStageWindow(inspectWindow, object)
			end)
		end

		if data.lookType and g_app.getCompactName() == "pxgme" then
			menu:addOption(tr("Copy LookType"), function()
				_internalSelectOption(data.lookType, tr("LookType copied"))
			end)
		elseif data.outfit then
			menu:addOption(tr("Copy LookType"), function()
				_internalSelectOption(data.outfit.lookType, tr("LookType copied"))
			end)
			menu:addOption(tr("Copy Outfit"), function()
				local outfit = data.outfit
				local addons = ""

				if outfit.lookAddons and outfit.lookAddons ~= 0 then
					addons = string.format(", lookAddons = %d", outfit.lookAddons)
				end

				local typeEx = ""

				if outfit.lookTypeEx and outfit.lookTypeEx ~= 0 then
					typeEx = string.format(", lookTypeEx = %d", outfit.lookTypeEx)
				end

				local outfitColors = string.format("{ lookType = %d, lookHead = %d, lookBody = %d, lookLegs = %d, lookFeet = %d%s%s }", outfit.lookType, outfit.lookHead, outfit.lookBody, outfit.lookLegs, outfit.lookFeet, addons, typeEx)

				_internalSelectOption(outfitColors, tr("Outfit copied"))
			end)
		end

		menu:addOption(tr("Copy Cid"), function()
			_internalSelectOption(data.cid, tr("Cid copied"))
		end)
		menu:addOption(tr("Copy Text"), function()
			_internalSelectOption(object.description, tr("Text copied"))
		end)
		menu:addOption(tr("Edit Outfit"), function()
			_sendCreatureWindow(inspectWindow, object)
		end)
	end

	menu:display(mousePos)
end

function _sendStageWindow(inspectWindow, object)
	local data = object.data
	local stageWindow = e_styler:createWidget("StageWindow", inspectWindow)

	stageWindow.npcSpawnName = data.spawnName

	stageWindow:setOn(true)
	stageWindow:focus()
	stageWindow:centerIn("parent")
	stageWindow:raise()
	_restrictDragToHeader(stageWindow)

	local spinBox = stageWindow:rchild("spinBox")

	spinBox:setMinimum(1)
	spinBox:setMaximum(1000)
	_polishSpinBox(spinBox)

	local currentStage = data.currentNpcStage

	spinBox:setValue(currentStage or 1)

	local function cancelCallback()
		if not stageWindow:isDestroyed() then
			stageWindow:destroy()

			return true
		end
	end

	local cancelButton = stageWindow:rchild("cancelButton")

	cancelButton.onClick = cancelCallback

	connect(stageWindow, "onEscape", cancelCallback)
end

function onConfirmStageWindow(stageWindow)
	local inspectWindow = stageWindow:getParent()
	local spinBox = stageWindow:rchild("spinBox")
	local spawnName = stageWindow.npcSpawnName
	local stage = spinBox:getValue()

	if g_app.getCompactName() == "pxgme" then
		g_game.talk(string.format("/setNpcStage %s,%s", spawnName, stage))
	else
		g_game.talk(string.format("/setNpcStage %s;%s", spawnName, stage))
	end

	displayFadeMessage(string.format("'%s' stage set to %s", spawnName, stage), g_mouse.getCursorPosition(), 1000, true)
	stageWindow:destroy()

	if g_keyboard.isShiftPressed() then
		saveWindowRect(inspectWindow)
		inspectWindow:destroy()
		table.removevalue(p_windows, inspectWindow)
	end
end

function _sendCreatureWindow(inspectWindow, object)
	local data = object.data
	local creature = g_map.getCreatureById(data.cid)

	if not creature then
		return
	end

	local currentDisp = creature:getJumpOffset()
	local currentDispY = currentDisp.x
	local currentDispX = currentDisp.y
	local currentJumpSink = creature:getJumpSink()
	local currentDirection = creature:getDirection()
	local creatureWindow = e_styler:createWidget("CreatureWindow", inspectWindow)

	creatureWindow:setOn(true)
	creatureWindow:focus()
	creatureWindow:centerIn("parent")
	creatureWindow:raise()
	_restrictDragToHeader(creatureWindow)

	local previewIcon = creatureWindow:rchild("previewIcon")
	local frame = creatureWindow:rchild("spinBoxFrame")
	local direction = creatureWindow:rchild("spinBoxDirection")
	local x = creatureWindow:rchild("spinBoxDispX")
	local y = creatureWindow:rchild("spinBoxDispY")

	_polishSpinBox(frame)
	_polishSpinBox(direction)
	_polishSpinBox(x)
	_polishSpinBox(y)

	local animationPhases = creature:getAnimationPhases()

	frame:setMinimum(0)
	frame:setTooltip(tr("0 = keep animating"))
	frame:setMaximum(animationPhases)

	if animationPhases <= 1 then
		frame:disable()
	end

	direction:setMinimum(0)
	direction:setMaximum(3)
	x:setMinimum(-32)
	y:setMinimum(-32)
	x:setMaximum(32)
	y:setMaximum(32)

	local function updatePreviewOffset()
		local exactSize = previewIcon:getExactSize()
		local scale = 1

		if exactSize > 0 then
			scale = math.min(previewIcon:getWidth(), previewIcon:getHeight()) / exactSize
		end

		previewIcon:setMarginLeft(-x:getValue() * scale)
		previewIcon:setMarginTop(-y:getValue() * scale)
	end

	local applyingInitialValues = false

	local function applyInitialValues()
		if creatureWindow:isDestroyed() then
			return
		end

		applyingInitialValues = true

		previewIcon:setOutfit(creature:getOutfit())
		previewIcon:setColorMap(creature:getColorMap())
		previewIcon:setDirection(currentDirection)
		frame:setValue(0)
		frame:setText(0)
		direction:setValue(currentDirection)
		direction:setText(currentDirection)
		x:setValue(currentDisp.x)
		x:setText(currentDisp.x)
		y:setValue(currentDisp.y)
		y:setText(currentDisp.y)
		updatePreviewOffset()

		applyingInitialValues = false
	end

	applyInitialValues()
	g_eventDispatcher.add(applyInitialValues)

	local directionCount = previewIcon:getNumPatternX()

	if directionCount <= 1 then
		direction:getParent():setVisible(false)
	else
		direction:setMaximum(math.min(3, directionCount - 1))
	end

	function frame:onValueChange(value)
		if applyingInitialValues then
			return
		end

		creature:clearCustomAnimationPhases()

		if value > 0 then
			creature:addCustomAnimationPhase(value - 1)
			previewIcon:setAnimationFrameLock(value - 1)
		else
			previewIcon:unlockAnimationFrame()
		end
	end

	function direction:onValueChange(value)
		if applyingInitialValues then
			return
		end

		creature:setDirection(value)
		previewIcon:setDirection(value)
	end

	function x:onValueChange(value)
		if applyingInitialValues then
			return
		end

		local xDisp = value
		local yDisp = y:getValue()

		creature:setJumpSink(false)
		creature:setJumpOffset(xDisp, yDisp)
		updatePreviewOffset()
	end

	function y:onValueChange(value)
		if applyingInitialValues then
			return
		end

		local xDisp = x:getValue()
		local yDisp = value

		creature:setJumpSink(false)
		creature:setJumpOffset(xDisp, yDisp)
		updatePreviewOffset()
	end

	local confirmed = false

	local function restoreCreature()
		creature:setJumpSink(currentJumpSink)
		creature:setJumpOffset(currentDispY, currentDispX)
		creature:setDirection(currentDirection)
		creature:clearCustomAnimationPhases()
	end

	connect(creatureWindow, "onDestroy", function()
		if not confirmed then
			restoreCreature()
		end
	end)

	local okButton = creatureWindow:rchild("okButton")

	function okButton.onClick()
		confirmed = true

		creatureWindow:destroy()
	end

	local function cancelCallback()
		restoreCreature()

		if not creatureWindow:isDestroyed() then
			creatureWindow:destroy()

			return true
		end
	end

	local cancelButton = creatureWindow:rchild("cancelButton")

	cancelButton.onClick = cancelCallback

	connect(creatureWindow, "onEscape", cancelCallback)
end

function _openOnObjectEditor(inspectWindow, categoryId, thingId)
	if not modules.diagnostic then
		lError("\"%s\" failed because \"diagnostic\" module is not loaded. Make sure you have the \"-dh\" parameter on your client.", tr("Open on Object Editor"))

		return
	end

	local objectEditor = g_settings.get("object-editor-path")

	if not objectEditor then
		_showOkBox(inspectWindow, "xf071", tr("Object Editor path not found. Configure it on Developer Options menu (Ctrl+F7)."))

		return
	end

	if not _fileExists(objectEditor) then
		_showOkBox(inspectWindow, "xf071", tr("Failed to spawn: %s.", objectEditor))

		return
	end

	modules.diagnostic.openObjectEditor(categoryId, thingId)
end

function _openOnMapEditor(inspectWindow, map, position, itemId)
	if not modules.diagnostic then
		lError("\"%s\" failed because \"diagnostic\" module is not loaded. Make sure you have the \"-dh\" parameter on your client.", tr("Open on Map Editor"))

		return
	end

	local mapEditor = g_settings.get("map-editor-path")

	if not mapEditor then
		_showOkBox(inspectWindow, "xf071", tr("Map Editor path not found. Configure it on Developer Options menu (Ctrl+F7)."))

		return
	end

	if not _fileExists(mapEditor) then
		_showOkBox(inspectWindow, "xf071", tr("Failed to spawn: %s.", mapEditor))

		return
	end

	local sourcePath = g_settings.get("lua-source-path")

	if not sourcePath then
		_showOkBox(inspectWindow, "xf071", tr("Server Project Files path not found. Configure it on Developer Options menu (Ctrl+F7)."))

		return
	end

	sourcePath = sourcePath:gsub("\\", "/")

	local mapFile = string.format("%s/%s", sourcePath, map)
	local mapPath = mapFile:gsub("%.[^%.]+$", "")
	local found

	for _, ext in ipairs({
		"lmap",
		"otbm"
	}) do
		if _fileExists(string.format("%s.%s", mapPath, ext)) then
			found = true

			break
		end
	end

	if not found then
		_showOkBox(inspectWindow, "xf071", tr("Map not found on '%s'", mapFile))

		return
	end

	modules.diagnostic.openMapEditor(map, position, itemId)
end

function _openOnTextEditor(inspectWindow, file)
	if not modules.diagnostic then
		lError("\"%s\" failed because \"diagnostic\" module is not loaded. Make sure you have the \"-dh\" parameter on your client.", tr("Open on Text Editor"))

		return
	end

	local textEditor = g_settings.get("text-editor-path")

	if not textEditor then
		_showOkBox(inspectWindow, "xf071", tr("Text Editor path not found. Configure it on Developer Options menu (Ctrl+F7)."))

		return
	end

	if not _fileExists(textEditor) then
		_showOkBox(inspectWindow, "xf071", tr("Failed to spawn: %s.", textEditor))

		return
	end

	local paths = modules.diagnostic.getServerProjectFiles()
	local rawFile = "/" .. file:gsub(":%d+$", "")
	local cleanFile = rawFile:gsub("^/", "")
	local found = false

	for _, possiblePath in ipairs(paths or {}) do
		if _fileExists(possiblePath .. "/" .. cleanFile) then
			found = true

			break
		end
	end

	if not found then
		_showOkBox(inspectWindow, "xf071", tr("Unable to find file %s", rawFile))

		return
	end

	modules.diagnostic.openTextEditor(paths, file)
end
