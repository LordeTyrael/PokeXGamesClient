-- chunkname: @/assets/modules/game_analyzer/analyzer.klua

local _parseItems, _parsePokemons, _parseOutfits, _parseSession, _parseData, _parsePause, _parseUnpause, _parseExperiences, _parseLoots, _parseSupplies, _parseKills, _parseDamages, _onReceiveOpCode, _getSessionDuration, _getExperienceStatistics, _getTimeToNextLevel, _formatDuration, _getDamageStatistics, _getItemPrice, _getLootStatistics, _createDropItemDescription, _getSuppliesStatistics, _getPokemonInfo, _getPlayerOutfit, _getKillsStatistics, _getFlowMaxRows, _updateFlowButton, _getOrCreateWidget, _hideWidgets, _setPanelData, _fillSessionData, _fillExperienceData, _fillDamagePartyData, _fillDamageSoloData, _fillItems, _fillPlayer, _fillDrops, _fillSupplies, _fillKills, _updateExperience, _updateDamage, _updateDrops, _updateSupplies, _updateProfit, _updateKills, _updateTimedStatistics, _updateAllSessionData, _updateSession, p_sessions, p_itemsName, p_npcPrices, p_marketPrices, p_buyPrices, p_customPrices, p_ignoredPriceItems, p_pokemons, p_ignoredPokemons, p_outfits, p_lastDataValue, p_hiddenPanels, p_flowPanels

function init()
	e_styler = g_styler:fork("analyzer")

	e_styler:import("widgets/experience")
	e_styler:import("widgets/drops")
	e_styler:import("widgets/supplies")
	e_styler:import("widgets/kills")
	e_styler:import("widgets/damage")
	e_styler:import("widgets/damageDealt")
	e_styler:import("widgets/damageTaken")

	e_analyzerWindow = e_styler:createWidget("AnalyzerWindow")

	e_analyzerWindow:setup(g_gameRootPanel:getChildById("gameRightPanel"))
	e_analyzerWindow.contentsScrollBar:hide()

	e_expPanel = e_styler:createWidget("ExperienceWindow")
	e_dropsPanel = e_styler:createWidget("DropsWindow")
	e_suppliesPanel = e_styler:createWidget("SuppliesWindow")
	e_killsPanel = e_styler:createWidget("KillsWindow")
	e_damagePanel = e_styler:createWidget("DamageWindow")
	e_damageDealtPanel = e_styler:createWidget("DamageDealtWindow")
	e_damageTakenPanel = e_styler:createWidget("DamageTakenWindow")

	local dockWindows = {
		toggleExpButton = e_expPanel,
		toggleDropsButton = e_dropsPanel,
		toggleSuppliesButton = e_suppliesPanel,
		toggleKillsButton = e_killsPanel,
		toggleDamageButton = e_damagePanel,
		toggleDamageDealtButton = e_damageDealtPanel,
		toggleDamageTakenButton = e_damageTakenPanel
	}

	e_options = e_analyzerWindow:rchild("options")

	e_options:show()

	e_guarder = guarder.new(e_analyzerWindow)
	e_guarderDock = guarder.new()
	e_guarderEvents = guarder.new()

	for button, window in pairs(dockWindows) do
		window:setup(e_docks, true)

		window.button = button

		e_guarderDock:acquire(window)
		e_guarderDock:connect(window, "onOpen", onChangeWindowVisibility)
		e_guarderDock:connect(window, "onClose", onChangeWindowVisibility)
	end

	e_guarder:connect(e_options, "onClick", toggleAnalyzerOptions)
	e_guarder:connect(g_game, "onGameStart", online)
	e_guarder:connect(g_game, "onGameEnd", offline)
	e_guarder:connect(e_analyzerWindow, "onOpen", onChangeWindowVisibility)
	e_guarder:connect(e_analyzerWindow, "onClose", onChangeWindowVisibility)
	onChangeWindowVisibility(e_analyzerWindow)
	g_game.handleExtended(AdditionalExtendedIds.Analyzer, _onReceiveOpCode)

	local killsFlowLayout = e_killsPanel:rchild("flowPanel"):getLayout()

	e_guarderDock:connect(killsFlowLayout, "onNumRowsChange", onFlowLayoutChange)
	e_guarderDock:connect(killsFlowLayout, "onHiddenWidgetsChange", onFlowLayoutChange)

	local grids = {
		e_damageDealtBody:child("gridPanel"),
		e_damageTakenBody:child("gridPanel")
	}
	local orderedElements = {}

	for element, id in pairs(Elements) do
		table.insert(orderedElements, {
			id = id,
			name = element
		})
	end

	table.sort(orderedElements, function(a, b)
		return a.id < b.id
	end)

	for _, grid in ipairs(grids) do
		for _, element in ipairs(orderedElements) do
			local widget = e_styler:createWidget("AnalyzerElementalPanel", grid)

			widget:setId("element" .. element.id)

			widget.elementId = element.id

			if element.id == Elements.Melee then
				widget:child("icon"):setIconSource("@FontAwesome-flat-13sp-xf2a7")
				widget:child("icon"):setTooltip(ElementNames[element.name])
			else
				gameutil.updateMoveElement(widget:child("icon"), element.id, true)
			end
		end
	end

	p_sessions = {}

	loadSettings()
	_updateSession()

	for _, window in pairs(dockWindows) do
		onChangeWindowVisibility(window)
	end

	e_analyzerOptions:setVisible(g_settings.getBoolean("analyzer-options-visible", true))
end

function terminate()
	saveSettings()
	g_game.unhandleExtended(AdditionalExtendedIds.Analyzer, _onReceiveOpCode)
	e_guarderEvents:destroy()
	e_guarderDock:destroy()
	e_guarder:destroy()
end

function online()
	loadSettings()
end

function offline()
	saveSettings()

	p_sessions = {}

	_updateSession()
end

function loadSettings()
	s_settings = g_settings.get("analyzer") or {}

	if s_settings.prices then
		for _, v in ipairs(s_settings.prices) do
			if not p_customPrices then
				p_customPrices = {}
			end

			p_customPrices[v.itemId] = v.price
		end
	end

	if s_settings.ignoredPriceItems then
		for _, itemId in ipairs(s_settings.ignoredPriceItems) do
			if not p_ignoredPriceItems then
				p_ignoredPriceItems = {}
			end

			p_ignoredPriceItems[itemId] = true
		end
	end

	if s_settings.ignoredPokemons then
		for _, pokemonName in ipairs(s_settings.ignoredPokemons) do
			if not p_ignoredPokemons then
				p_ignoredPokemons = {}
			end

			p_ignoredPokemons[pokemonName] = true
		end
	end

	if s_settings.damagePanels then
		e_hideDamageButton:setOn(s_settings.damagePanels.damage or false)
		e_hideDamageDealtButton:setOn(s_settings.damagePanels.damageDealt or false)
		e_hideDamageTakenButton:setOn(s_settings.damagePanels.damageTaken or false)
	end

	if s_settings.hiddenPanels then
		for _, data in pairs(s_settings.hiddenPanels) do
			local parent = data.parent
			local parentWidget = getDockParent(parent)

			if parentWidget then
				for _, child in pairs(data.childs) do
					local widget = parentWidget:rchild(child)

					if widget then
						if not p_hiddenPanels then
							p_hiddenPanels = {}
						end

						if not p_hiddenPanels[parent] then
							p_hiddenPanels[parent] = {}
						end

						p_hiddenPanels[parent][child] = true

						widget:setChecked(true)
					end
				end
			end
		end
	end

	if s_settings.flowPanels then
		for _, parent in ipairs(s_settings.flowPanels) do
			if not p_flowPanels then
				p_flowPanels = {}
			end

			local parentWidget = getDockParent(parent)

			if parentWidget then
				local flowButton = parentWidget:rchild("toggleFlow")

				if flowButton then
					flowButton:setChecked(true)
				end
			end

			p_flowPanels[parent] = true
		end
	end
end

function saveSettings()
	if p_customPrices then
		local prices = {}

		for itemId, price in pairs(p_customPrices) do
			table.insert(prices, {
				itemId = itemId,
				price = price
			})
		end

		s_settings.prices = prices
	end

	if p_ignoredPriceItems then
		local items = {}

		for itemId in pairs(p_ignoredPriceItems) do
			table.insert(items, itemId)
		end

		s_settings.ignoredPriceItems = items
	end

	if p_ignoredPokemons then
		local pokemons = {}

		for pokemonName in pairs(p_ignoredPokemons) do
			table.insert(pokemons, pokemonName)
		end

		s_settings.ignoredPokemons = pokemons
	end

	s_settings.damagePanels = {
		damage = e_hideDamageButton:isOn(),
		damageDealt = e_hideDamageDealtButton:isOn(),
		damageTaken = e_hideDamageTakenButton:isOn()
	}

	if p_hiddenPanels then
		local hiddenPanels = {}

		for parent, childs in pairs(p_hiddenPanels) do
			local widgets = {}

			for child in pairs(childs) do
				table.insert(widgets, child)
			end

			table.insert(hiddenPanels, {
				parent = parent,
				childs = widgets
			})
		end

		s_settings.hiddenPanels = hiddenPanels
	end

	if p_flowPanels then
		local flowPanels = {}

		for parent in pairs(p_flowPanels) do
			table.insert(flowPanels, parent)
		end

		s_settings.flowPanels = flowPanels
	end

	g_settings.set("analyzer", s_settings)

	s_settings = {}

	e_analyzerWindow:saveSettings()
	e_expPanel:saveSettings()
	e_dropsPanel:saveSettings()
	e_suppliesPanel:saveSettings()
	e_killsPanel:saveSettings()
	e_damagePanel:saveSettings()
	e_damageDealtPanel:saveSettings()
	e_damageTakenPanel:saveSettings()
end

function toggle()
	local isOpen = e_analyzerWindow:isOpen()

	if isOpen then
		e_analyzerWindow:close()
	else
		e_analyzerWindow:open()
	end
end

function getAnalyzerWindow()
	return e_analyzerWindow
end

function getTopMenuButton()
	return modules.game_topmenu.getButton("analyzerButton")
end

function onChangeWindowVisibility(self)
	local visible = self:isExplicitlyVisible()

	if self == e_analyzerWindow then
		local topMenuButton = getTopMenuButton()

		topMenuButton:setOn(visible)
		emit(modules.game_analyzer, "onChangeAnalyzerWindowVisibility", visible)
	else
		local button = e_analyzerOptions:child(self.button)

		if not button:isChanged() then
			button:setOn(not visible)
		end
	end
end

function toggleAnalyzerOptions()
	e_analyzerOptions:setVisible(not e_analyzerOptions:isVisible())
	g_settings.set("analyzer-options-visible", e_analyzerOptions:isVisible())
end

function togglePanel(self)
	local widget = self:getParent():getParent()

	widget:setChecked(not widget:isChecked())
end

function toggleAnalyzerButtonVisibility(self, panel)
	local close = self:isChanged() or self:isOn()

	if close then
		panel:close()
	else
		panel:open()
	end
end

function onDockChange(self)
	local parent = self:getParent()

	if self:getDockParent() == (parent and parent.dockFamily) then
		self:on()
	end

	local panel = self:rchild("flowPanel")

	if panel then
		panel:on()
	end
end

function onUndockChange(self)
	local parent = self:getParent()

	if self:getDockParent() ~= (parent and parent.dockFamily) then
		self:off()
	end

	local panel = self:rchild("flowPanel")

	if panel then
		panel:off()
	end
end

function togglePlay()
	if e_playButton:isChanged() then
		return
	end

	local currentSession = s_settings.currentSession
	local session = currentSession and p_sessions[currentSession]

	if not session then
		e_playButton:setOn(false)
		g_game.sendExtended(AdditionalExtendedIds.Analyzer, {
			action = "create",
			isParty = s_settings.currentSession == "party"
		})

		return
	end

	local playing = not e_playButton:isOn()
	local isParty = session.sessionType == "party"

	if playing then
		g_game.sendExtended(AdditionalExtendedIds.Analyzer, {
			action = "resume",
			isParty = isParty,
			sessionId = session.id
		})
	else
		g_game.sendExtended(AdditionalExtendedIds.Analyzer, {
			action = "pause",
			isParty = isParty,
			sessionId = session.id
		})
	end

	e_playButton:setEnabled(false)
end

function resetSession()
	if e_resetButton:isChanged() then
		return
	end

	local currentSession = s_settings.currentSession
	local session = currentSession and p_sessions[currentSession]

	if not session then
		return
	end

	UIMessageBox.displayYesNoBox("MessageBox", "xf071", tr("Are you sure you want to reset this session?"), function()
		e_playButton:setOn(false)
		g_game.sendExtended(AdditionalExtendedIds.Analyzer, {
			action = "create",
			isParty = session.sessionType == "party"
		})
	end)
end

function toggleCopyOptions()
	local copyOptions = e_styler:createWidget("PopupMenu", g_rootWidget)
	local rect = e_copyOptionsButton:getRect()
	local centerX = rect.x + rect.width / 2
	local centerY = rect.y + rect.height / 2
	local optionsRect = copyOptions:getRect()
	local pos = {
		x = centerX - optionsRect.width / 2,
		y = centerY - optionsRect.height / 2
	}

	copyOptions:addOption(tr("Copy TSV"), function()
		copyAnalyzerDataToClipboard("tsv")
	end)
	copyOptions:addOption(tr("Copy Json"), function()
		copyAnalyzerDataToClipboard("json")
	end)
	copyOptions:display(pos)
end

local function prettyJson(json)
	local output = {}
	local depth = 0
	local insideString = false
	local escaped = false

	for i = 1, #json do
		local char = json:sub(i, i)

		if insideString then
			output[#output + 1] = char

			if escaped then
				escaped = false
			elseif char == "\\" then
				escaped = true
			elseif char == "\"" then
				insideString = false
			end
		elseif char == "\"" then
			insideString = true
			output[#output + 1] = char
		elseif char == "{" or char == "[" then
			depth = depth + 1
			output[#output + 1] = char .. "\n" .. string.rep("  ", depth)
		elseif char == "}" or char == "]" then
			depth = depth - 1
			output[#output + 1] = "\n" .. string.rep("  ", depth) .. char
		elseif char == "," then
			output[#output + 1] = ",\n" .. string.rep("  ", depth)
		elseif char == ":" then
			output[#output + 1] = ": "
		elseif not char:match("%s") then
			output[#output + 1] = char
		end
	end

	local result = table.concat(output)

	result = result:gsub("{%s*}", "{}")
	result = result:gsub("%[%s*%]", "[]")

	return result
end

function copyAnalyzerDataToClipboard(outputFormat)
	outputFormat = outputFormat or "tsv"

	local session = s_settings.currentSession and p_sessions[s_settings.currentSession]

	if not session then
		return
	end

	local labels = {
		session = {
			json = "Session",
			tsv = tr("Session")
		},
		field = {
			json = "Field",
			tsv = tr("Field")
		},
		value = {
			json = "Value",
			tsv = tr("Value")
		},
		sessionType = {
			json = "Session type",
			tsv = tr("Session type")
		},
		sessionId = {
			json = "Session ID",
			tsv = tr("Session ID")
		},
		status = {
			json = "Status",
			tsv = tr("Status")
		},
		active = {
			json = "Active",
			tsv = tr("Active")
		},
		paused = {
			json = "Paused",
			tsv = tr("Paused")
		},
		start = {
			json = "Start",
			tsv = tr("Start")
		},
		duration = {
			json = "Duration",
			tsv = tr("Duration")
		},
		durationSeconds = {
			json = "Duration seconds",
			tsv = tr("Duration seconds")
		},
		pausedSeconds = {
			json = "Paused seconds",
			tsv = tr("Paused seconds")
		},
		experience = {
			json = "Experience",
			tsv = tr("Experience")
		},
		experiencePerHour = {
			json = "Experience per hour",
			tsv = tr("Experience per hour")
		},
		timeToNextLevel = {
			json = "Time to next level",
			tsv = tr("Time to next level")
		},
		timeToNextLevelSeconds = {
			json = "Time to next level seconds",
			tsv = tr("Time to next level seconds")
		},
		rawGains = {
			json = "Raw gains",
			tsv = tr("Raw gains")
		},
		rawGainsPerHour = {
			json = "Raw gains per hour",
			tsv = tr("Raw gains per hour")
		},
		supplies = {
			json = "Supplies",
			tsv = tr("Supplies")
		},
		suppliesPerHour = {
			json = "Supplies per hour",
			tsv = tr("Supplies per hour")
		},
		profit = {
			json = "Profit",
			tsv = tr("Profit")
		},
		profitPerHour = {
			json = "Profit per hour",
			tsv = tr("Profit per hour")
		},
		kills = {
			json = "Kills",
			tsv = tr("Kills")
		},
		killsPerHour = {
			json = "Kills per hour",
			tsv = tr("Kills per hour")
		},
		rareKills = {
			json = "Rare kills",
			tsv = tr("Rare kills")
		},
		rareKillsPerHour = {
			json = "Rare kills per hour",
			tsv = tr("Rare kills per hour")
		},
		damageTaken = {
			json = "Damage taken",
			tsv = tr("Damage taken")
		},
		damageTakenPerSecond = {
			json = "Damage taken per second",
			tsv = tr("Damage taken per second")
		},
		damageDealt = {
			json = "Damage dealt",
			tsv = tr("Damage dealt")
		},
		damageDealtPerSecond = {
			json = "Damage dealt per second",
			tsv = tr("Damage dealt per second")
		},
		player = {
			json = "Player",
			tsv = tr("Player")
		},
		drops = {
			json = "Drops",
			tsv = tr("Drops")
		},
		item = {
			json = "Item",
			tsv = tr("Item")
		},
		count = {
			json = "Count",
			tsv = tr("Count")
		},
		unitPrice = {
			json = "Unit price",
			tsv = tr("Unit price")
		},
		variable = {
			json = "Variable",
			tsv = tr("Variable")
		},
		totalPrice = {
			json = "Total price",
			tsv = tr("Total price")
		},
		ignored = {
			json = "Ignored",
			tsv = tr("Ignored")
		},
		enemiesDefeated = {
			json = "Enemies Defeated",
			tsv = tr("Enemies Defeated")
		},
		enemy = {
			json = "Enemy",
			tsv = tr("Enemy")
		},
		rare = {
			json = "Rare",
			tsv = tr("Rare")
		},
		damage = {
			json = "Damage",
			tsv = tr("Damage")
		},
		element = {
			json = "Element",
			tsv = tr("Element")
		},
		yes = {
			json = "Yes",
			tsv = tr("Yes")
		},
		no = {
			json = "No",
			tsv = tr("No")
		}
	}
	local lines = {}
	local jsonData = {}
	local jsonSection, jsonHeaders, jsonObjectSection

	local function resolveText(value, format)
		if type(value) == "table" and value.json and value.tsv then
			return value[format]
		end

		return value
	end

	local function sanitizeCell(value)
		value = resolveText(value, "tsv")

		if value == nil then
			return ""
		end

		if type(value) == "boolean" then
			value = value and labels.yes.tsv or labels.no.tsv
		elseif type(value) ~= "string" then
			value = tostring(value)
		end

		value = value:gsub("[\t\r\n]+", " ")

		if value:match("^[=+%-@]") then
			value = "'" .. value
		end

		return value
	end

	local function jsonCell(value)
		value = resolveText(value, "json")

		if value == nil or value == "" then
			return cjson.null
		end

		return value
	end

	local function addRow(...)
		local values = {
			...
		}
		local excelValues = {}

		for index, value in ipairs(values) do
			excelValues[index] = sanitizeCell(value)
		end

		table.insert(lines, table.concat(excelValues, "\t"))

		if not jsonHeaders then
			jsonHeaders = {}

			for index, value in ipairs(values) do
				jsonHeaders[index] = resolveText(value, "json")
			end

			return
		end

		if jsonObjectSection then
			local key = resolveText(values[1], "json")

			jsonData[jsonSection][key] = jsonCell(values[2])

			return
		end

		local row = {}

		for index, header in ipairs(jsonHeaders) do
			row[header] = jsonCell(values[index])
		end

		table.insert(jsonData[jsonSection], row)
	end

	local function addSection(title, asObject)
		if #lines > 0 then
			table.insert(lines, "")
		end

		table.insert(lines, sanitizeCell(title))

		jsonSection = resolveText(title, "json")
		jsonHeaders = nil
		jsonObjectSection = asObject or false
		jsonData[jsonSection] = {}
	end

	local function sortedKeys(values)
		local keys = {}

		if values then
			for key in pairs(values) do
				table.insert(keys, key)
			end
		end

		table.sort(keys, function(a, b)
			if type(a) == "number" and type(b) == "number" then
				return a < b
			end

			return tostring(a) < tostring(b)
		end)

		return keys
	end

	local duration = _getSessionDuration(session)
	local totalExperience, experiencePerHour = _getExperienceStatistics(session)
	local _, totalRawGains, rawGainsPerHour = _getLootStatistics(session)
	local _, suppliesBalance, suppliesPerHour = _getSuppliesStatistics(session)
	local _, totalKills, totalRareKills, killsPerHour, rareKillsPerHour = _getKillsStatistics(session)
	local totalProfit = totalRawGains - suppliesBalance
	local profitPerHour

	if duration > 30 then
		profitPerHour = math.floor(totalProfit * 3600 / duration)
	end

	local totalDamageTaken = 0
	local totalDamageDealt = 0

	if session.allDamages then
		for _, pokemons in pairs(session.allDamages) do
			for _, elements in pairs(pokemons) do
				for _, damage in pairs(elements) do
					totalDamageTaken = totalDamageTaken + damage[1]
					totalDamageDealt = totalDamageDealt + damage[2]
				end
			end
		end
	end

	local damageTakenPerSecond, damageDealtPerSecond

	if duration > 30 then
		damageTakenPerSecond = math.floor(totalDamageTaken / duration)
		damageDealtPerSecond = math.floor(totalDamageDealt / duration)
	end

	local timeToNextLevel

	if experiencePerHour > 0 then
		timeToNextLevel = _getTimeToNextLevel(experiencePerHour)
	end

	addSection(labels.session, true)
	addRow(labels.field, labels.value)
	addRow(labels.sessionType, session.sessionType)
	addRow(labels.sessionId, session.id)
	addRow(labels.status, session.pauseStart == 0 and labels.active or labels.paused)
	addRow(labels.start, session.start ~= 0 and os.date("%Y-%m-%d %H:%M:%S", session.start) or "")
	addRow(labels.duration, _formatDuration(duration))
	addRow(labels.durationSeconds, duration)
	addRow(labels.pausedSeconds, session.previousPauseDuration or 0)
	addRow(labels.experience, totalExperience)
	addRow(labels.experiencePerHour, experiencePerHour ~= -1 and math.floor(experiencePerHour) or "")
	addRow(labels.timeToNextLevel, timeToNextLevel and _formatDuration(timeToNextLevel) or "")
	addRow(labels.timeToNextLevelSeconds, timeToNextLevel or "")
	addRow(labels.rawGains, math.floor(totalRawGains))
	addRow(labels.rawGainsPerHour, rawGainsPerHour ~= -1 and math.floor(rawGainsPerHour) or "")
	addRow(labels.supplies, math.floor(suppliesBalance))
	addRow(labels.suppliesPerHour, suppliesPerHour ~= -1 and math.floor(suppliesPerHour) or "")
	addRow(labels.profit, math.floor(totalProfit))
	addRow(labels.profitPerHour, profitPerHour or "")
	addRow(labels.kills, totalKills)
	addRow(labels.killsPerHour, killsPerHour ~= -1 and math.floor(killsPerHour) or "")
	addRow(labels.rareKills, totalRareKills)
	addRow(labels.rareKillsPerHour, rareKillsPerHour ~= -1 and math.floor(rareKillsPerHour) or "")
	addRow(labels.damageTaken, totalDamageTaken)
	addRow(labels.damageTakenPerSecond, damageTakenPerSecond or "")
	addRow(labels.damageDealt, totalDamageDealt)
	addRow(labels.damageDealtPerSecond, damageDealtPerSecond or "")

	if e_expPanel:isVisible() then
		addSection(labels.experience)
		addRow(labels.player, labels.experience)

		for _, player in ipairs(sortedKeys(session.experiences)) do
			local playerExperience = 0

			for _, experience in ipairs(session.experiences[player]) do
				playerExperience = playerExperience + experience[1]
			end

			addRow(player, playerExperience)
		end
	end

	if e_dropsPanel:isVisible() then
		addSection(labels.drops)
		addRow(labels.player, labels.item, labels.count, labels.unitPrice, labels.totalPrice, labels.ignored)

		for _, player in ipairs(sortedKeys(session.allLoots)) do
			for _, itemId in ipairs(sortedKeys(session.allLoots[player])) do
				local count = session.allLoots[player][itemId]
				local unitPrice, ignored = _getItemPrice(itemId)

				addRow(player, p_itemsName and p_itemsName[itemId] or "", count, unitPrice, unitPrice * count, ignored)
			end
		end
	end

	if e_suppliesPanel:isVisible() then
		addSection(labels.supplies)
		addRow(labels.player, labels.item, labels.count, labels.unitPrice, labels.totalPrice, labels.ignored)

		for _, player in ipairs(sortedKeys(session.allSupplies)) do
			for _, itemId in ipairs(sortedKeys(session.allSupplies[player])) do
				local supply = session.allSupplies[player][itemId]
				local count = supply.count
				local unitPrice, ignored = _getItemPrice(itemId, true)

				if supply.price > 0 then
					addRow(player, p_itemsName and p_itemsName[itemId] or "", count, labels.variable, supply.price / 100, ignored)
				else
					addRow(player, p_itemsName and p_itemsName[itemId] or "", count, unitPrice, unitPrice * count, ignored)
				end
			end
		end
	end

	if e_killsPanel:isVisible() then
		addSection(labels.enemiesDefeated)
		addRow(labels.player, labels.enemy, labels.count, labels.rare, labels.ignored)

		for _, player in ipairs(sortedKeys(session.allKills)) do
			for _, pokemonName in ipairs(sortedKeys(session.allKills[player])) do
				local pokemonInfo = _getPokemonInfo(pokemonName)
				local ignored = p_ignoredPokemons and p_ignoredPokemons[pokemonName] or false

				addRow(player, pokemonName, session.allKills[player][pokemonName], pokemonInfo.rare, ignored)
			end
		end
	end

	local elementNames = {}

	for elementName, elementId in pairs(Elements) do
		elementNames[elementId] = elementName
	end

	if e_damagePanel:isVisible() or e_damageDealtPanel:isVisible() or e_damageTakenPanel:isVisible() then
		addSection(labels.damage)
		addRow(labels.player, labels.enemy, labels.element, labels.damageTaken, labels.damageDealt)

		for _, player in ipairs(sortedKeys(session.allDamages)) do
			for _, pokemonName in ipairs(sortedKeys(session.allDamages[player])) do
				for _, elementId in ipairs(sortedKeys(session.allDamages[player][pokemonName])) do
					local damage = session.allDamages[player][pokemonName][elementId]

					addRow(player, pokemonName, elementNames[elementId] or "", damage[1], damage[2])
				end
			end
		end
	end

	if outputFormat == "json" then
		g_window.setClipboardText(prettyJson(cjson.encode(jsonData)))
	else
		g_window.setClipboardText(table.concat(lines, "\n"))
	end
end

function swapSession()
	if s_settings.currentSession == "player" then
		s_settings.currentSession = "party"
	else
		s_settings.currentSession = "player"
	end

	_updateSession()
end

function openStatisticsMenu(self, mousePos, mouseButton)
	if mouseButton ~= MouseButton.Right then
		return
	end

	local menu = e_styler:createRootWidget("PopupMenu")
	local childCount = self:getChildCount()
	local children = self:getChildren()
	local i = childCount
	local data = {}

	while i > 0 do
		local child = children[i]

		local function toggleFunction(widget)
			local checked = not widget:isChecked()

			widget:setChecked(checked)

			local mdiWindow = getMDIParent(self)

			if checked then
				if not p_hiddenPanels then
					p_hiddenPanels = {}
				end

				if not p_hiddenPanels[mdiWindow:getId()] then
					p_hiddenPanels[mdiWindow:getId()] = {}
				end

				p_hiddenPanels[mdiWindow:getId()][widget:getId()] = true
			elseif p_hiddenPanels and p_hiddenPanels[mdiWindow:getId()] then
				p_hiddenPanels[mdiWindow:getId()][widget:getId()] = nil

				if table.size(p_hiddenPanels[mdiWindow:getId()]) == 0 then
					p_hiddenPanels[mdiWindow:getId()] = nil
				end
			end
		end

		if child:getStyleName() == "AnalyzerStatisticsPanel" then
			local title = child:child("title")

			table.insert(data, {
				text = title:getText(),
				checked = child:isChecked(),
				func = function()
					toggleFunction(child)
				end
			})
		else
			local previous = children[i - 1]

			if previous and previous:getStyleName() == "AnalyzerStatisticsPanel" then
				table.insert(data, {
					text = previous:child("title"):getText(),
					checked = child:isChecked(),
					func = function()
						toggleFunction(child)
						toggleFunction(previous)
					end
				})

				i = i - 1
			end
		end

		i = i - 1
	end

	i = #data

	while i > 0 do
		local v = data[i]

		if v.checked then
			menu:addOption(tr("Show %s", v.text), v.func)
		else
			menu:addOption(tr("Hide %s", v.text), v.func)
		end

		i = i - 1
	end

	menu:display(mousePos)
end

function editItemPrice(item)
	local priceWindow = e_styler:createWidget("AnalyzerPriceWindow", g_gameRootPanel)
	local previewItem = priceWindow:rchild("previewItem")
	local itemId = item:getItemId()

	previewItem:setItemId(itemId)

	local lineEdit = priceWindow:rchild("lineEdit")
	local customPrice = p_customPrices and p_customPrices[itemId]

	if customPrice then
		if customPrice < 1 then
			lineEdit:setText(customPrice)
		else
			lineEdit:setText(gameutil.formatThousands(customPrice))
		end
	end

	local npcPrice = 0

	if item.supply then
		npcPrice = p_buyPrices and p_buyPrices[itemId] or 0
	else
		npcPrice = p_npcPrices and p_npcPrices[itemId] or 0
	end

	local fixedPrice = item.totalPrice > 0

	lineEdit:setEnabled(not fixedPrice)

	if fixedPrice then
		lineEdit:setPlaceholder(tr("This item's price cannot be edited"))
	else
		lineEdit:setPlaceholder(tr("Using NPC price") .. string.format(" $%s", gameutil.formatThousands(npcPrice)))
		lineEdit:focus()
	end

	local checkBox = priceWindow:rchild("check")

	checkBox:setChecked(p_ignoredPriceItems and p_ignoredPriceItems[itemId])

	local marketLabel = priceWindow:rchild("marketLabel")
	local marketPrice

	if p_marketPrices then
		marketPrice = p_marketPrices[itemId]
	end

	marketLabel:setVisible(not fixedPrice)

	if marketPrice and marketPrice > 0 then
		marketLabel:setText(tr("Market Price: %s", string.format("$%s", gameutil.formatThousands(marketPrice / 100))))
	else
		marketLabel:setText(tr("Market Price: %s", tr("Not enough data")))
	end

	priceWindow:setCallbacks(function()
		if not p_customPrices then
			p_customPrices = {}
		end

		if not p_ignoredPriceItems then
			p_ignoredPriceItems = {}
		end

		local text = lineEdit:getText()

		if text == "" then
			p_customPrices[itemId] = nil
		else
			local number = tonumber(text)

			if number and number < 1 then
				p_customPrices[itemId] = number
			else
				p_customPrices[itemId] = gameutil.getTextMoneyValue(text)
			end
		end

		if checkBox:isChecked() then
			p_ignoredPriceItems[itemId] = true
		else
			p_ignoredPriceItems[itemId] = nil
		end

		local session = s_settings.currentSession and p_sessions[s_settings.currentSession]

		if session then
			_updateDrops(session, false)
			_updateSupplies(session, false)
			_updateProfit(session, false)
		end
	end)
	priceWindow:setDestroyOnLoseFocus(true)
	priceWindow:display()
end

function updateCreatureTooltip(button, creature)
	if p_ignoredPokemons and p_ignoredPokemons[creature.name] then
		button:setTooltip(tr("Unignore") .. " " .. creature.name)
	else
		button:setTooltip(tr("Ignore") .. " " .. creature.name)
	end
end

function toggleCreature(button, creature)
	if not p_ignoredPokemons then
		p_ignoredPokemons = {}
	end

	local changed = not button:isChanged()

	if changed then
		p_ignoredPokemons[creature.name] = true
	else
		p_ignoredPokemons[creature.name] = nil
	end

	updateCreatureTooltip(button, creature)

	local session = s_settings.currentSession and p_sessions[s_settings.currentSession]

	if session then
		_updateKills(session, false)
	end
end

function onFlowStateChange(self)
	local layout = self:getLayout()

	if not layout:isUIFlowLayout() then
		return
	end

	local flowButton = self:getParent():child("toggleFlow")

	if self:isOn() then
		flowButton:setChanged(self:isChecked())
		layout:setMaxRows(self:isChanged() and 0 or _getFlowMaxRows(self))
	else
		flowButton:setChanged(true)
		layout:setMaxRows(0)
	end

	_updateFlowButton(self)
end

function onFlowLayoutChange(self)
	local flowPanel = self:getParentWidget()

	e_guarder:addEvent(function()
		_updateFlowButton(flowPanel)
	end)
end

function onFlowCheckedChange(self)
	local checked = self:isChecked()
	local parent = self:getParent()
	local panel = parent:child("flowPanel")

	panel:setChanged(checked)

	if not p_flowPanels then
		p_flowPanels = {}
	end

	local mdiWindow = getMDIParent(self)

	if checked then
		p_flowPanels[mdiWindow:getId()] = true
	else
		p_flowPanels[mdiWindow:getId()] = nil
	end
end

function getGameParent()
	return g_game.isWatching() and g_gameWatchRootPanel or g_gameRootPanel
end

function getDockParent(widget)
	local gameRightPanel = getGameParent():child("gameRightPanel")
	local gameLeftPanel = getGameParent():child("gameLeftPanel")
	local parentWidget = g_rootWidget:child(widget)

	parentWidget = parentWidget or getGameParent():child(widget)
	parentWidget = parentWidget or gameRightPanel:child(widget)
	parentWidget = parentWidget or gameLeftPanel:child(widget)
	parentWidget = parentWidget or e_docks:child(widget)

	return parentWidget
end

function getMDIParent(widget)
	local current = widget

	while current do
		if current:getClassName() == "UIMDIWindow" then
			return current
		end

		current = current:getParent()
	end

	return nil
end

function _parseItems(names, npcPrices, marketPrices, buyPrices)
	if names then
		if not p_itemsName then
			p_itemsName = {}
		end

		for itemId, name in pairs(names) do
			p_itemsName[itemId] = name
		end
	end

	if npcPrices then
		if not p_npcPrices then
			p_npcPrices = {}
		end

		for itemId, price in pairs(npcPrices) do
			p_npcPrices[itemId] = price
		end
	end

	if marketPrices then
		if not p_marketPrices then
			p_marketPrices = {}
		end

		for itemId, price in pairs(marketPrices) do
			p_marketPrices[itemId] = price
		end
	end

	if buyPrices then
		if not p_buyPrices then
			p_buyPrices = {}
		end

		for itemId, price in pairs(buyPrices) do
			p_buyPrices[itemId] = price
		end
	end
end

function _parsePokemons(pokemons)
	if pokemons then
		if not p_pokemons then
			p_pokemons = {}
		end

		for pokemonName, pokemon in pairs(pokemons) do
			p_pokemons[pokemonName] = pokemon
		end
	end
end

function _parseOutfits(outfits)
	if outfits then
		if not p_outfits then
			p_outfits = {}
		end

		for name, outfit in pairs(outfits) do
			p_outfits[name] = outfit
		end
	end
end

function _parseSession(params)
	local session = params.session
	local sessionType = params.sessionType
	local leader = params.leader

	if session then
		session.leader = leader
		session.sessionType = sessionType

		local time = os.time()

		if session.durationSinceStart ~= -1 then
			session.start = time - session.durationSinceStart
		else
			session.start = 0
		end

		if session.currentPauseDuration ~= -1 then
			session.pauseStart = time - session.currentPauseDuration
		else
			session.pauseStart = 0
		end
	end

	p_sessions[sessionType] = session

	e_guarder:rescheduleEvent("update-session", function()
		if not s_settings.currentSession then
			s_settings.currentSession = sessionType
		elseif table.size(p_sessions) == 1 and not p_sessions[s_settings.currentSession] then
			if s_settings.currentSession == "party" then
				s_settings.currentSession = "player"
			else
				s_settings.currentSession = "party"
			end
		end

		_updateSession()
	end, 200)
end

function _parseData(params)
	local sessionId = params.sessionId

	for _, session in pairs(p_sessions) do
		if session.id == sessionId then
			local experiencesChanged = _parseExperiences(params.experiences, session)
			local lootsChanged = _parseLoots(params.loots, session)
			local suppliesChanged = _parseSupplies(params.supplies, session)
			local killsChanged = _parseKills(params.kills, session)
			local damagesChanged = _parseDamages(params.damages, session)

			_parseItems(params.names, params.npcPrices, params.marketPrices, params.buyPrices)
			_parsePokemons(params.pokemons)
			_parseOutfits(params.outfits)

			if s_settings.currentSession == session.sessionType then
				if experiencesChanged then
					_updateExperience(session, false)
				end

				if lootsChanged then
					_updateDrops(session, false)
				end

				if suppliesChanged then
					_updateSupplies(session, false)
				end

				if lootsChanged or suppliesChanged then
					_updateProfit(session, false)
				end

				if killsChanged then
					_updateKills(session, false)
				end

				if damagesChanged then
					_updateDamage(session, false)
				end
			end

			break
		end
	end
end

function _parsePause(params)
	local sessionId = params.sessionId

	for _, session in pairs(p_sessions) do
		if session.id == sessionId then
			session.pauseStart = os.time()

			e_playButton:setOn(false)
			e_playButton:setEnabled(true)
			_updateSession()

			break
		end
	end
end

function _parseUnpause(params)
	local sessionId = params.sessionId

	for _, session in pairs(p_sessions) do
		if session.id == sessionId then
			session.previousPauseDuration = session.previousPauseDuration + params.duration
			session.pauseStart = 0

			e_playButton:setOn(true)
			e_playButton:setEnabled(true)
			_updateSession()

			break
		end
	end
end

function _parseExperiences(experiences, session)
	if not experiences then
		return false
	end

	if session.sessionType == "player" then
		experiences = {
			[g_localPlayer:getName()] = experiences
		}
	end

	if not session.experiences then
		session.experiences = {}
	end

	for name, data in pairs(experiences) do
		if not session.experiences[name] then
			session.experiences[name] = {}
		end

		if type(data) == "table" then
			for _, value in ipairs(data) do
				table.insert(session.experiences[name], value)
			end
		else
			local exp = data

			table.insert(session.experiences[name], {
				exp,
				os.time() - session.start
			})
		end
	end

	return true
end

function _parseLoots(loots, session)
	if not loots then
		return false
	end

	if session.sessionType == "player" then
		loots = {
			[g_localPlayer:getName()] = loots
		}
	end

	if not session.loots then
		session.loots = {}
	end

	for name, items in pairs(loots) do
		if not session.loots[name] then
			session.loots[name] = {}
		end

		for itemId, data in pairs(items) do
			if not session.loots[name][itemId] then
				session.loots[name][itemId] = {}
			end

			if type(data) == "table" then
				for _, value in ipairs(data) do
					table.insert(session.loots[name][itemId], value)
				end
			else
				local count = data

				table.insert(session.loots[name][itemId], {
					count,
					os.time() - session.start
				})
			end
		end
	end

	for player, sessionLoots in pairs(session.loots) do
		for itemId, data in pairs(sessionLoots) do
			if not session.allLoots then
				session.allLoots = {}
			end

			if not session.allLoots[player] then
				session.allLoots[player] = {}
			end

			local count = 0

			for _, v in ipairs(data) do
				count = count + v[1]
			end

			session.allLoots[player][itemId] = count
		end
	end

	return true
end

function _parseSupplies(supplies, session)
	if not supplies then
		return false
	end

	if session.sessionType == "player" then
		supplies = {
			[g_localPlayer:getName()] = supplies
		}
	end

	if not session.supplies then
		session.supplies = {}
	end

	for name, items in pairs(supplies) do
		if not session.supplies[name] then
			session.supplies[name] = {}
		end

		for itemId, data in pairs(items) do
			if not session.supplies[name][itemId] then
				session.supplies[name][itemId] = {}
			end

			if data[1] then
				for _, value in ipairs(data) do
					table.insert(session.supplies[name][itemId], value)
				end
			else
				local supply = data

				table.insert(session.supplies[name][itemId], {
					supply.count,
					os.time() - session.start,
					supply.price
				})
			end
		end
	end

	for player, sessionSupplies in pairs(session.supplies) do
		for itemId, data in pairs(sessionSupplies) do
			if not session.allSupplies then
				session.allSupplies = {}
			end

			if not session.allSupplies[player] then
				session.allSupplies[player] = {}
			end

			if not session.allSupplies[player][itemId] then
				session.allSupplies[player][itemId] = {}
			end

			local count = 0
			local price = 0

			for _, v in ipairs(data) do
				count = count + v[1]
				price = price + (v[3] or 0)
			end

			session.allSupplies[player][itemId].count = count
			session.allSupplies[player][itemId].price = price
		end
	end

	return true
end

function _parseKills(kills, session)
	if not kills then
		return false
	end

	if session.sessionType == "player" then
		kills = {
			[g_localPlayer:getName()] = kills
		}
	end

	if not session.kills then
		session.kills = {}
	end

	for name, pokemons in pairs(kills) do
		if not session.kills[name] then
			session.kills[name] = {}
		end

		for pokemonName, data in pairs(pokemons) do
			if not session.kills[name][pokemonName] then
				session.kills[name][pokemonName] = {}
			end

			if type(data) == "table" then
				for _, value in ipairs(data) do
					table.insert(session.kills[name][pokemonName], value)
				end
			else
				local count = data

				table.insert(session.kills[name][pokemonName], {
					count,
					os.time() - session.start
				})
			end
		end
	end

	for player, sessionKills in pairs(session.kills) do
		for pokemonName, data in pairs(sessionKills) do
			if not session.allKills then
				session.allKills = {}
			end

			if not session.allKills[player] then
				session.allKills[player] = {}
			end

			local count = 0

			for _, v in ipairs(data) do
				count = count + v[1]
			end

			session.allKills[player][pokemonName] = count
		end
	end

	return true
end

function _parseDamages(damages, session)
	if not damages then
		return false
	end

	if session.sessionType == "player" then
		damages = {
			[g_localPlayer:getName()] = damages
		}
	end

	if not session.damages then
		session.damages = {}
	end

	for name, pokemons in pairs(damages) do
		if not session.damages[name] then
			session.damages[name] = {}
		end

		for pokemonName, elements in pairs(pokemons) do
			if not session.damages[name][pokemonName] then
				session.damages[name][pokemonName] = {}
			end

			for elementType, data in pairs(elements) do
				if not session.damages[name][pokemonName][elementType] then
					session.damages[name][pokemonName][elementType] = {}
				end

				local content = data[1]

				if type(content) == "table" then
					for _, value in ipairs(data) do
						table.insert(session.damages[name][pokemonName][elementType], value)
					end
				else
					local taken = content
					local dealt = data[2]

					table.insert(session.damages[name][pokemonName][elementType], {
						taken,
						dealt,
						os.time() - session.start
					})
				end
			end
		end
	end

	for player, pokemons in pairs(session.damages) do
		for pokemonName, elements in pairs(pokemons) do
			if not session.allDamages then
				session.allDamages = {}
			end

			if not session.allDamages[player] then
				session.allDamages[player] = {}
			end

			if not session.allDamages[player][pokemonName] then
				session.allDamages[player][pokemonName] = {}
			end

			for elementType, damage in pairs(elements) do
				local totalDamageTaken = 0
				local totalDamageDealt = 0

				for _, data in ipairs(damage) do
					totalDamageTaken = totalDamageTaken + data[1]
					totalDamageDealt = totalDamageDealt + data[2]
				end

				session.allDamages[player][pokemonName][elementType] = {
					totalDamageTaken,
					totalDamageDealt
				}
			end
		end
	end

	return true
end

function _onReceiveOpCode(params)
	local action = params.action

	if action == "session" then
		_parseSession(params)
	elseif action == "data" then
		_parseData(params)
	elseif action == "pause" then
		_parsePause(params)
	elseif action == "unpause" then
		_parseUnpause(params)
	end
end

function _getSessionDuration(session)
	if session.start == 0 then
		return 0
	end

	local endTime = session.pauseStart == 0 and os.time() or session.pauseStart

	return math.max(endTime - session.start - session.previousPauseDuration, 0)
end

function _getExperienceStatistics(session)
	local totalExperience = 0
	local experiencePerHour = 0
	local name = g_localPlayer:getName()

	if not session.experiences or not session.experiences[name] then
		return totalExperience, experiencePerHour
	end

	local experiences = session.experiences[name]

	for _, experience in ipairs(experiences) do
		totalExperience = totalExperience + experience[1]
	end

	local elapsedSeconds = _getSessionDuration(session)

	if elapsedSeconds > 30 then
		experiencePerHour = math.floor(totalExperience * 3600 / elapsedSeconds)
	else
		experiencePerHour = -1
	end

	return totalExperience, experiencePerHour
end

function _getTimeToNextLevel(expPerHour)
	if expPerHour <= 0 then
		return 0
	end

	local nextLevelExp = gameutil.getExpForLevel(g_localPlayer:getLevel() + 1)
	local remainingExp = nextLevelExp - g_localPlayer:getExperience()

	return math.floor(remainingExp * 3600 / expPerHour)
end

function _formatDuration(seconds)
	local _, hour, min, sec = gameutil.getTimeSplit(seconds)

	return string.format("%02d:%02d:%02d", hour, min, sec)
end

function _getDamageStatistics(session)
	if session and session.allDamages then
		if session.sessionType == "party" then
			local totalDamageTaken = {}
			local totalDamageDealt = {}

			for player, pokemons in pairs(session.allDamages) do
				for pokemonName, elements in pairs(pokemons) do
					for _, damage in pairs(elements) do
						if not totalDamageTaken[player] then
							totalDamageTaken[player] = {}
						end

						if not totalDamageDealt[player] then
							totalDamageDealt[player] = {}
						end

						totalDamageTaken[player][pokemonName] = (totalDamageTaken[player][pokemonName] or 0) + damage[1]
						totalDamageDealt[player][pokemonName] = (totalDamageDealt[player][pokemonName] or 0) + damage[2]
					end
				end
			end

			return totalDamageTaken, totalDamageDealt
		else
			local totalDamageTaken = 0
			local totalDamageDealt = 0
			local damageTaken = {}
			local damageDealt = {}

			for player, pokemons in pairs(session.allDamages) do
				for pokemonName, elements in pairs(pokemons) do
					for elementType, damage in pairs(elements) do
						if not damageTaken[player] then
							damageTaken[player] = {}
						end

						if not damageDealt[player] then
							damageDealt[player] = {}
						end

						if not damageTaken[player][pokemonName] then
							damageTaken[player][pokemonName] = {}
						end

						if not damageDealt[player][pokemonName] then
							damageDealt[player][pokemonName] = {}
						end

						damageTaken[player][pokemonName][elementType] = damage[1]
						damageDealt[player][pokemonName][elementType] = damage[2]
						totalDamageTaken = totalDamageTaken + damage[1]
						totalDamageDealt = totalDamageDealt + damage[2]
					end
				end
			end

			return damageTaken, damageDealt, totalDamageTaken, totalDamageDealt
		end
	end
end

function _getItemPrice(itemId, supply, force)
	local itemPrice = 0
	local ignored = p_ignoredPriceItems and p_ignoredPriceItems[itemId]

	if not ignored or force then
		local npcPrice = 0

		if supply then
			npcPrice = p_buyPrices and p_buyPrices[itemId] or 0
		else
			npcPrice = p_npcPrices and p_npcPrices[itemId] or 0
		end

		itemPrice = p_customPrices and p_customPrices[itemId] or npcPrice
	end

	return itemPrice, ignored
end

function _getLootStatistics(session)
	local totalRawGains = 0
	local rawGainsPerHour = -1
	local loots

	if session and session.allLoots then
		if session.sessionType == "party" then
			local allLoots = session.allLoots

			loots = {}

			for name, items in pairs(allLoots) do
				loots[name] = {}

				for itemId, count in pairs(items) do
					local price = count * _getItemPrice(itemId)

					totalRawGains = totalRawGains + price
					loots[name][itemId] = {
						count = count
					}
				end
			end
		else
			local allLoots = session.allLoots[g_localPlayer:getName()]

			loots = {}

			for itemId, count in pairs(allLoots) do
				local price = count * _getItemPrice(itemId)

				totalRawGains = totalRawGains + price
				loots[itemId] = {
					count = count
				}
			end
		end

		local elapsedSeconds = _getSessionDuration(session)

		if elapsedSeconds > 30 then
			rawGainsPerHour = totalRawGains * 3600 / elapsedSeconds
		end
	end

	return loots, totalRawGains, rawGainsPerHour
end

function _createDropItemDescription(itemWidget)
	local itemId = itemWidget:getItemId()
	local count = itemWidget:getOwnCount()

	if p_ignoredPriceItems and p_ignoredPriceItems[itemId] then
		itemWidget:setChanged(true)
	else
		itemWidget:setChanged(false)
	end

	local itemPrice, ignored = _getItemPrice(itemId, itemWidget.supply, true)
	local price = count * itemPrice
	local itemName = p_itemsName and p_itemsName[itemId] or ""
	local unitPrice, totalPrice

	if itemWidget.totalPrice and itemWidget.totalPrice > 0 then
		unitPrice = tr("Variable")
		totalPrice = gameutil.formatPreciseMoney(itemWidget.totalPrice)
	else
		unitPrice = itemPrice == 0 and tr("No price") or gameutil.formatPreciseMoney(itemPrice * 100)
		totalPrice = price == 0 and tr("No price") or gameutil.formatPreciseMoney(price * 100)
	end

	itemWidget.hideLook = true

	itemWidget:setTooltip(tr("%dx %s\nUnit price: %s\nTotal price: %s%s", count, itemName, unitPrice, totalPrice, ignored and tr("\nItem ignored by trainer") or ""))
end

function _getSuppliesStatistics(session)
	local suppliesBalance = 0
	local suppliesPerHour = -1
	local supplies

	if session and session.allSupplies then
		if session.sessionType == "party" then
			supplies = session.allSupplies

			for _, items in pairs(supplies) do
				for itemId, supply in pairs(items) do
					local price

					if supply.price > 0 then
						price = supply.price / 100
					else
						price = supply.count * _getItemPrice(itemId, true)
					end

					suppliesBalance = suppliesBalance + price
				end
			end
		else
			supplies = session.allSupplies[g_localPlayer:getName()]

			for itemId, supply in pairs(supplies) do
				local price

				if supply.price > 0 then
					price = supply.price / 100
				else
					price = supply.count * _getItemPrice(itemId, true)
				end

				suppliesBalance = suppliesBalance + price
			end
		end

		local elapsedSeconds = _getSessionDuration(session)

		if elapsedSeconds > 30 then
			suppliesPerHour = suppliesBalance * 3600 / elapsedSeconds
		end
	end

	return supplies, suppliesBalance, suppliesPerHour
end

function _getPokemonInfo(pokemonName)
	return p_pokemons and p_pokemons[pokemonName] or {
		rare = false,
		lookType = 0
	}
end

function _getPlayerOutfit(name)
	return p_outfits and p_outfits[name] or {
		type = 0
	}
end

function _getKillsStatistics(session)
	local totalKills = 0
	local totalRareKills = 0
	local killsPerHour = -1
	local rareKillsPerHour = 0
	local kills

	if session and session.allKills then
		if session.sessionType == "party" then
			kills = {}

			for _, data in pairs(session.allKills) do
				for pokemonName, count in pairs(data) do
					kills[pokemonName] = count + (kills[pokemonName] or 0)
				end
			end
		else
			kills = session.allKills[g_localPlayer:getName()]
		end

		for pokemonName, count in pairs(kills) do
			if not p_ignoredPokemons or not p_ignoredPokemons[pokemonName] then
				local info = _getPokemonInfo(pokemonName)

				totalKills = totalKills + count

				if info.rare then
					totalRareKills = totalRareKills + count
				end
			end
		end

		local elapsedSeconds = _getSessionDuration(session)

		if elapsedSeconds > 30 then
			killsPerHour = totalKills * 3600 / elapsedSeconds
			rareKillsPerHour = totalRareKills * 3600 / elapsedSeconds
		end
	end

	return kills, totalKills, totalRareKills, killsPerHour, rareKillsPerHour
end

function _getFlowMaxRows(flowPanel)
	local styleName = flowPanel:getStyleName()

	if styleName == "AnalyzerCreatureFlowPanel" then
		return MaxCreatureFlowRows
	elseif styleName == "AnalyzerItemFlowPanel" then
		return MaxItemFlowRows
	end

	return 0
end

function _updateFlowButton(flowPanel)
	local parent = flowPanel:getParent()
	local flowButton = parent and parent:child("toggleFlow")

	if not flowButton then
		return
	end

	if flowButton:isChanged() then
		flowButton:hide()

		return
	end

	local layout = flowPanel:getLayout()

	flowButton:setVisible(layout:hasHiddenWidgets() or layout:getNumRows() > _getFlowMaxRows(flowPanel))
end

function _getOrCreateWidget(index, style, parent)
	local widget = parent:getChildByIndex(index)
	local created = false

	if not widget then
		widget = e_styler:createWidget(style, parent)
		created = true
	end

	return widget, created
end

function _hideWidgets(index, parent)
	for i = index, parent:getChildCount() do
		local widget = parent:getChildByIndex(i)

		if widget then
			widget:hide()
		end
	end
end

function _setPanelData(panel, title, data)
	panel:child("title"):setText(title)

	if not data then
		return
	end

	local panelData = panel:child("data")

	panelData:setOn(data.state == "positive")
	panelData:setChanged(data.state == "negative")

	local value = panelData:child("value")

	if data.transition then
		if not p_lastDataValue then
			p_lastDataValue = {}
		end

		local currentSession = s_settings.currentSession or "player"

		if not p_lastDataValue[currentSession] then
			p_lastDataValue[currentSession] = {}
		end

		local from = p_lastDataValue[currentSession][panel:getId()] or 0
		local to = data.value

		if from ~= to then
			value:hide()

			local effectLabel = panelData:child("effect")

			effectLabel:setOpacity(1)
			effectLabel:setColor(value:getColor())
			effectLabel:cancelTransitions()
			effectLabel:setCustomState("animated", true)

			local transition = TransitionEffectFloat.spawn(effectLabel, function(action, value)
				if type(data.func) == "function" then
					effectLabel:setText(data.func(math.ceil(value)))
				else
					effectLabel:setText(math.ceil(value))
				end
			end, p_lastDataValue[currentSession][panel:getId()] or 0, data.value, 1, EaseEquation.Quartic, EaseFunction.Out)

			transition:getFirstTransitionEffect():setFinishedCallback(function()
				value:show()
				effectLabel:applyTransition("opacity", "0.0", "1s cubic ease-out")
			end)
		end

		p_lastDataValue[currentSession][panel:getId()] = data.value
	end

	if type(data.func) == "function" then
		value:setText(data.func(data.value))
	else
		value:setText(data.text or data.value)
	end
end

function _fillSessionData(session)
	local timerLabel = e_sessionBody:rchild("sessionTimerLabel")
	local isParty = s_settings.currentSession == "party"

	if isParty then
		e_sessionHeader:child("title"):setText(tr("Party Session"))
	else
		e_sessionHeader:child("title"):setText(tr("Session"))
	end

	if session then
		if session.leader ~= nil then
			e_playButton:setChanged(not session.leader)
			e_resetButton:setChanged(not session.leader)

			if session.leader then
				e_playButton:setTooltip("")
				e_resetButton:setTooltip("")
			else
				e_playButton:setTooltip(tr("Only the party leader can perform this action."))
				e_resetButton:setTooltip(tr("Only the party leader can perform this action."))
			end
		else
			e_playButton:setChanged(false)
			e_resetButton:setChanged(false)
			e_playButton:setTooltip("")
			e_resetButton:setTooltip("")
		end

		e_playButton:setOn(session.pauseStart == 0)
		timerLabel:setText(_formatDuration(_getSessionDuration(session)))
		_updateAllSessionData(session, true)

		if session.pauseStart == 0 then
			if session.start ~= 0 then
				e_guarderEvents:cycleEvent(function()
					timerLabel:setText(_formatDuration(_getSessionDuration(session)))
				end, 500)
				e_guarderEvents:cycleEvent(function()
					_updateTimedStatistics(session)
				end, 30000)
			end

			timerLabel:off()
		else
			timerLabel:on()
		end
	else
		e_playButton:setChanged(false)
		e_resetButton:setChanged(false)
		e_playButton:setTooltip("")
		e_resetButton:setTooltip("")
		e_playButton:setOn(false)
		timerLabel:setText(_formatDuration(0))
		timerLabel:off()
		_setPanelData(e_sessionBody:child("expSessionPanel"), tr("Experience"), {
			text = "0"
		})
		_setPanelData(e_sessionBody:child("profitSessionPanel"), tr("Profit"), {
			text = "$0"
		})
		_setPanelData(e_sessionBody:child("profitSessionHourPanel"), tr("Profit per hour"), {
			text = "..."
		})
		_setPanelData(e_sessionBody:child("defeatedPanel"), tr("Defeated"), {
			text = "0"
		})
		_setPanelData(e_sessionBody:child("damageDealtSessionPanel"), tr("Damage dealt"), {
			text = "0"
		})
		_setPanelData(e_sessionBody:child("damageTakenSessionPanel"), tr("Damage taken"), {
			text = "0"
		})
		_fillExperienceData()

		if isParty then
			e_hideDamageButton:unchange()
			e_hideDamageDealtButton:change()
			e_hideDamageTakenButton:change()
			_fillDamagePartyData()
		else
			e_hideDamageDealtButton:unchange()
			e_hideDamageTakenButton:unchange()
			e_hideDamageButton:change()
			_fillDamageSoloData(e_damageDealtBody)
			_fillDamageSoloData(e_damageTakenBody)
		end

		_fillDrops()
		_fillSupplies()
		_fillKills()
	end
end

function _fillExperienceData(totalExperience, expPerHour, timeToNextLevel, updateRate)
	_setPanelData(e_expBody:child("totalExpPanel"), tr("Total"), {
		transition = true,
		value = totalExperience or 0,
		func = function(data)
			return string.format("%s", gameutil.formatThousands(data))
		end
	})

	if updateRate == false then
		return
	end

	if expPerHour and expPerHour ~= -1 then
		_setPanelData(e_expBody:child("expPerHourPanel"), tr("Per hour"), {
			text = string.format("%s", gameutil.formatThousands(math.floor(expPerHour or 0)))
		})
	else
		_setPanelData(e_expBody:child("expPerHourPanel"), tr("Per hour"), {
			text = "..."
		})
	end

	_setPanelData(e_expBody:child("nextLevelPanel"), tr("Next level in"), {
		text = _formatDuration(timeToNextLevel or 0)
	})
end

function _fillDamagePartyData(totalDamageTaken, totalDamageDealt)
	local creaturesComboBox = e_damageBody:child("creaturesComboBox")

	creaturesComboBox.onOptionChange = nil

	creaturesComboBox:clearOptions()

	local playersPanel = e_damageBody:child("playersPanel")
	local groupIndex = 1

	if totalDamageTaken and totalDamageDealt then
		local monsters = {}
		local players = {}

		for player, pokemons in pairs(totalDamageTaken) do
			players[player] = true

			for pokemon in pairs(pokemons) do
				monsters[pokemon] = true
			end
		end

		for player, pokemons in pairs(totalDamageDealt) do
			players[player] = true

			for pokemon in pairs(pokemons) do
				monsters[pokemon] = true
			end
		end

		local sortedPlayers = {}

		for player in pairs(players) do
			table.insert(sortedPlayers, player)
		end

		table.sort(sortedPlayers)

		local sortedPokemons = {}

		for pokemon in pairs(monsters) do
			table.insert(sortedPokemons, pokemon)
		end

		table.sort(sortedPokemons)
		creaturesComboBox:show()
		creaturesComboBox:addOption(tr("All enemies"))

		for _, pokemon in ipairs(sortedPokemons) do
			creaturesComboBox:addOption(pokemon, pokemon)
		end

		local function fillDamageData(player, damageGraphs, pokemon)
			local highestDamage = 1
			local totalDamageTakenValue = 0

			for pokemonName, damage in pairs(totalDamageTaken[player]) do
				if not pokemon or pokemon == pokemonName then
					totalDamageTakenValue = totalDamageTakenValue + damage
				end
			end

			highestDamage = math.max(highestDamage, totalDamageTakenValue)

			local totalDamageDealtValue = 0

			for pokemonName, damage in pairs(totalDamageDealt[player]) do
				if not pokemon or pokemon == pokemonName then
					totalDamageDealtValue = totalDamageDealtValue + damage
				end
			end

			highestDamage = math.max(highestDamage, totalDamageDealtValue)

			local percentDealt = totalDamageDealtValue / highestDamage * 100
			local damageDealtLabel = damageGraphs:child("damageDealtLabel")
			local damageDealtBar = damageGraphs:child("damageDealtBar")

			damageDealtBar:applyTransition("percent", percentDealt, "1s cubic")

			if totalDamageDealtValue > 0 then
				damageDealtLabel:on()
				damageDealtLabel:setText(gameutil.formatThousands(totalDamageDealtValue))
			else
				damageDealtLabel:off()
			end

			local percentTaken = totalDamageTakenValue / highestDamage * 100
			local damageTakenLabel = damageGraphs:child("damageTakenLabel")
			local damageTakenBar = damageGraphs:child("damageTakenBar")

			damageTakenBar:applyTransition("percent", percentTaken, "1s cubic")

			if totalDamageTakenValue > 0 then
				damageTakenLabel:on()
				damageTakenLabel:setText(gameutil.formatThousands(totalDamageTakenValue))
			else
				damageTakenLabel:off()
			end
		end

		local function updateData(comboBox, text, pokemon)
			creaturesComboBox.selectedText = pokemon
			groupIndex = 1

			for _, player in ipairs(sortedPlayers) do
				local playerPanel = _getOrCreateWidget(groupIndex, "AnalyzerPanel", playersPanel)

				playerPanel:setDraggable(false)
				playerPanel:show()

				local playerHeader = _getOrCreateWidget(1, "AnalyzerHeader", playerPanel)
				local playerTitle, created = _getOrCreateWidget(1, "AnalyzerTitleLabel", playerHeader)
				local playerButton = _getOrCreateWidget(2, "AnalyzerPanelToggleButton", playerHeader)

				if created then
					connect(playerTitle, "onClick", togglePanel)
					connect(playerButton, "onClick", togglePanel)
				end

				local damageGraphs = _getOrCreateWidget(2, "AnalyzerPlayerGraph", playerPanel)

				damageGraphs:child("outfit"):setOutfit(_getPlayerOutfit(player))
				fillDamageData(player, damageGraphs, pokemon)

				local previousPlayer = playerPanel.supplyPlayer

				playerPanel.supplyPlayer = player

				playerTitle:setText(player or "")
				playerTitle:setMarginLeft(0)

				if previousPlayer ~= player or not playerPanel:isChecked() then
					playerPanel:setChecked(false)
				end

				groupIndex = groupIndex + 1
			end

			_hideWidgets(groupIndex, playersPanel)
		end

		creaturesComboBox.onOptionChange = updateData

		if creaturesComboBox.selectedText then
			creaturesComboBox:setCurrentOption(creaturesComboBox.selectedText)
		else
			updateData()
		end
	else
		creaturesComboBox:hide()
		_hideWidgets(1, playersPanel)
	end
end

function _fillDamageSoloData(body, damages, session, updateRate)
	local creaturesComboBox = body:child("creaturesComboBox")

	creaturesComboBox.onOptionChange = nil

	creaturesComboBox:clearOptions()

	local elementalPanel = body:child("elementalPanel")
	local elementGridPanel = body:child("gridPanel")

	if damages then
		local monsters = {}
		local pokemons = damages[g_localPlayer:getName()]

		for pokemonName, elements in pairs(pokemons) do
			local totalDamage = 0

			for _, damage in pairs(elements) do
				totalDamage = totalDamage + damage
			end

			if totalDamage > 0 then
				table.insert(monsters, pokemonName)
			end
		end

		table.sort(monsters)
		creaturesComboBox:show()
		creaturesComboBox:addOption(tr("All enemies"))

		for _, pokemon in ipairs(monsters) do
			creaturesComboBox:addOption(pokemon, pokemon)
		end

		local function fillDamageData(pokemon)
			local elementsDamage = {}
			local totalDamage = 0

			for pokemonName, elements in pairs(pokemons) do
				if not pokemon or pokemonName == pokemon then
					for id, damage in pairs(elements) do
						elementsDamage[id] = (elementsDamage[id] or 0) + damage
						totalDamage = totalDamage + damage
					end
				end
			end

			local widgets = {}

			for _, widget in ipairs(elementGridPanel:getChildren()) do
				table.insert(widgets, widget)
			end

			for _, widget in ipairs(widgets) do
				local damage = elementsDamage[widget.elementId]

				if damage and damage > 0 then
					local percent = totalDamage > 0 and 100 * damage / totalDamage or 0

					if percent >= 100 then
						widget:child("value"):setText(string.format("%s", gameutil.formatThousands(damage)))
					else
						widget:child("value"):setText(string.format("%s (%d%%)", gameutil.formatThousands(damage), math.round(percent, 1, true)))
					end

					widget.percent = percent

					widget:show()
				else
					widget.percent = 0

					widget:hide()
				end
			end

			table.sort(widgets, function(a, b)
				if a.elementId == 0 then
					return b.elementId ~= 0
				end

				if b.elementId == 0 then
					return false
				end

				return a.percent > b.percent
			end)
			elementGridPanel:setLayoutUpdatesEnabled(false)
			elementGridPanel:removeChildren()

			for _, widget in ipairs(widgets) do
				elementGridPanel:addChild(widget)
			end

			elementGridPanel:setLayoutUpdatesEnabled(true)
			_setPanelData(body:child("totalDamagePanel"), tr("Total"), {
				text = string.format("%s", gameutil.formatThousands(totalDamage or 0))
			})

			if updateRate ~= false then
				local elapsedSeconds = _getSessionDuration(session)

				if elapsedSeconds > 30 then
					local damagePerSec = totalDamage / elapsedSeconds

					_setPanelData(body:child("totalDamagePerSecPanel"), tr("Per second"), {
						text = string.format("%s", gameutil.formatThousands(math.floor(damagePerSec)))
					})
				else
					_setPanelData(body:child("totalDamagePerSecPanel"), tr("Per second"), {
						text = "..."
					})
				end
			end
		end

		local function updateData(comboBox, text, pokemon)
			creaturesComboBox.selectedText = pokemon

			fillDamageData(pokemon)
		end

		creaturesComboBox.onOptionChange = updateData

		elementalPanel:show()

		if creaturesComboBox.selectedText then
			creaturesComboBox:setCurrentOption(creaturesComboBox.selectedText)
		else
			updateData()
		end
	else
		for _, child in ipairs(elementGridPanel:getChildren()) do
			child:hide()
		end

		elementalPanel:hide()
		creaturesComboBox:hide()
		_setPanelData(body:child("totalDamagePanel"), tr("Total"), {
			text = string.format("%s", 0)
		})
		_setPanelData(body:child("totalDamagePerSecPanel"), tr("Per second"), {
			text = "..."
		})
	end

	_setPanelData(elementalPanel, tr("By element"))
end

function _fillItems(items, playerPanel, supply)
	local data = {}

	if items then
		for itemId, item in pairs(items) do
			table.insert(data, {
				itemId = itemId,
				count = item.count,
				price = item.price or 0
			})
		end
	end

	table.sort(data, function(a, b)
		local priceA, ignoredA = _getItemPrice(a.itemId, supply)
		local priceB, ignoredB = _getItemPrice(b.itemId, supply)

		if ignoredA ~= ignoredB then
			return not ignoredA
		end

		if a.price > 0 then
			priceA = a.price
		else
			priceA = priceA * a.count
		end

		if b.price > 0 then
			priceB = b.price
		else
			priceB = priceB * b.count
		end

		if priceA == priceB then
			return a.itemId < b.itemId
		end

		return priceB < priceA
	end)

	local index = 1

	for _, dataItem in ipairs(data) do
		local itemWidget = _getOrCreateWidget(index, "AnalyzerItem", playerPanel)

		itemWidget:setItemId(dataItem.itemId)
		itemWidget:setOwnCount(dataItem.count)

		itemWidget.supply = supply
		itemWidget.totalPrice = dataItem.price

		itemWidget:show()

		if dataItem.count >= 10000 then
			itemWidget:setText(gameutil.formatThousands(dataItem.count))
		else
			itemWidget:setText(string.format("%d", dataItem.count))
		end

		_createDropItemDescription(itemWidget)

		index = index + 1
	end

	_hideWidgets(index, playerPanel)
end

function _fillPlayer(groupIndex, player, items, showHeader, playersPanel, supply)
	local playerPanel = _getOrCreateWidget(groupIndex, "AnalyzerPanel", playersPanel)

	playerPanel:show()

	local playerHeader = _getOrCreateWidget(1, "AnalyzerHeader", playerPanel)
	local playerTitle, created = _getOrCreateWidget(1, "AnalyzerTitleLabel", playerHeader)
	local playerButton = _getOrCreateWidget(2, "AnalyzerPanelToggleButton", playerHeader)
	local playerSuppliesPanel = _getOrCreateWidget(2, "AnalyzerItemFlowPanel", playerPanel)
	local flowButton = _getOrCreateWidget(3, "AnalyzerFlowButton", playerPanel)
	local mdiWindow = getMDIParent(playerSuppliesPanel)

	if p_flowPanels and p_flowPanels[mdiWindow:getId()] then
		flowButton:check()
	else
		flowButton:uncheck()
	end

	if mdiWindow.isDocked and mdiWindow:isDocked() then
		playerSuppliesPanel:on()
	else
		playerSuppliesPanel:off()
	end

	if created then
		connect(playerTitle, "onClick", togglePanel)
		connect(playerButton, "onClick", togglePanel)
		connect(playerSuppliesPanel:getLayout(), "onNumRowsChange", onFlowLayoutChange)
		connect(playerSuppliesPanel:getLayout(), "onHiddenWidgetsChange", onFlowLayoutChange)
	end

	local previousPlayer = playerPanel.supplyPlayer

	playerPanel.supplyPlayer = player

	playerTitle:setText(player or "")
	playerTitle:setMarginLeft(0)

	if showHeader then
		playerHeader:show()
	else
		playerHeader:hide()
	end

	if not showHeader or previousPlayer ~= player or not playerPanel:isChecked() then
		playerPanel:setChecked(false)
	end

	_fillItems(items, playerSuppliesPanel, supply)

	return groupIndex + 1
end

function _fillDrops(loots, sessionType, totalRawGains, rawGainsPerHour, updateRate)
	local playersPanel = e_dropsBody:child("playersPanel")
	local groupIndex = 1

	if loots then
		if sessionType == "party" then
			local players = {}

			for player in pairs(loots) do
				table.insert(players, player)
			end

			table.sort(players)

			for _, player in ipairs(players) do
				groupIndex = _fillPlayer(groupIndex, player, loots[player], true, playersPanel)
			end
		else
			groupIndex = _fillPlayer(groupIndex, g_localPlayer:getName(), loots, false, playersPanel)
		end
	end

	local itemsPanel = e_dropsBody:child("itemsPanel")

	if loots and not itemsPanel:isChecked() then
		itemsPanel:show()
	else
		itemsPanel:hide()
	end

	_setPanelData(itemsPanel, tr("Items"))
	_hideWidgets(groupIndex, playersPanel)

	totalRawGains = totalRawGains or 0

	_setPanelData(e_dropsBody:child("rawGainsPanel"), tr("Total"), {
		text = string.format("$%s", gameutil.formatThousands(math.floor(totalRawGains))),
		state = totalRawGains > 0 and "positive"
	})

	if updateRate ~= false then
		if rawGainsPerHour ~= -1 then
			rawGainsPerHour = rawGainsPerHour or 0

			_setPanelData(e_dropsBody:child("rawGainsHourPanel"), tr("Per hour"), {
				text = string.format("$%s", gameutil.formatThousands(math.floor(rawGainsPerHour))),
				state = rawGainsPerHour > 0 and "positive"
			})
		else
			_setPanelData(e_dropsBody:child("rawGainsHourPanel"), tr("Per hour"), {
				text = "..."
			})
		end
	end
end

function _fillSupplies(supplies, sessionType, suppliesBalance, suppliesPerHour, updateRate)
	local playersPanel = e_suppliesBody:child("playersPanel")
	local groupIndex = 1

	if supplies then
		if sessionType == "party" then
			local players = {}

			for player in pairs(supplies) do
				table.insert(players, player)
			end

			table.sort(players)

			for _, player in ipairs(players) do
				groupIndex = _fillPlayer(groupIndex, player, supplies[player], true, playersPanel, true)
			end
		else
			groupIndex = _fillPlayer(groupIndex, g_localPlayer:getName(), supplies, false, playersPanel, true)
		end
	end

	local itemsPanel = e_suppliesBody:child("itemsPanel")

	if supplies and not itemsPanel:isChecked() then
		itemsPanel:show()
	else
		itemsPanel:hide()
	end

	_setPanelData(itemsPanel, tr("Items"))
	_hideWidgets(groupIndex, playersPanel)

	suppliesBalance = suppliesBalance or 0

	_setPanelData(e_suppliesBody:child("balancePanel"), tr("Total"), {
		text = string.format("$%s", gameutil.formatThousands(math.floor(suppliesBalance or 0))),
		state = suppliesBalance > 0 and "negative"
	})

	if updateRate ~= false then
		if suppliesPerHour ~= -1 then
			suppliesPerHour = suppliesPerHour or 0

			_setPanelData(e_suppliesBody:child("balanceHourPanel"), tr("Per hour"), {
				text = string.format("$%s", gameutil.formatThousands(math.floor(suppliesPerHour))),
				state = suppliesPerHour > 0 and "negative"
			})
		else
			_setPanelData(e_suppliesBody:child("balanceHourPanel"), tr("Per hour"), {
				text = "..."
			})
		end
	end
end

function _fillKills(kills, totalKills, totalRareKills, killsPerHour, rareKillsPerHour, updateRate)
	local pokemonsPanel = e_killsBody:child("flowPanel")
	local index = 1

	if kills then
		local data = {}

		for pokemonName, count in pairs(kills) do
			table.insert(data, {
				name = pokemonName,
				count = count
			})
		end

		table.sort(data, function(a, b)
			local ignoredA = p_ignoredPokemons and p_ignoredPokemons[a.name] or false
			local ignoredB = p_ignoredPokemons and p_ignoredPokemons[b.name] or false

			if ignoredA ~= ignoredB then
				return not ignoredA
			end

			local rareA = _getPokemonInfo(a.name).rare
			local rareB = _getPokemonInfo(b.name).rare

			if rareA ~= rareB then
				return rareA
			end

			if a.count ~= b.count then
				return a.count > b.count
			end

			return a.name < b.name
		end)

		for _, v in ipairs(data) do
			local pokemonInfo = _getPokemonInfo(v.name)
			local creature = _getOrCreateWidget(index, "AnalyzerCreature", pokemonsPanel)

			creature:child("outfit"):setOutfit({
				type = pokemonInfo.lookType
			})
			creature:child("outfit"):setDirection(2)
			creature:child("count"):setFont("Lato", "rounded", math.min(dpunittopixels("0.8em"), dpunittopixels("13sp")))

			if p_ignoredPokemons and p_ignoredPokemons[v.name] then
				creature:setChanged(true)
			else
				creature:setChanged(false)
			end

			creature:setTooltip(tr("%dx %s", v.count, v.name))
			creature:show()

			creature.name = v.name

			updateCreatureTooltip(creature:child("button"), creature)

			if v.count >= 10000 then
				local text = gameutil.formatThousands(v.count)

				creature:child("count"):setText(text)
			else
				creature:child("count"):setText(string.format("%d", v.count))
			end

			index = index + 1
		end
	end

	local enemiesPanel = e_killsBody:child("enemiesPanel")

	if kills and not enemiesPanel:isChecked() then
		enemiesPanel:show()
	else
		enemiesPanel:hide()
	end

	_setPanelData(enemiesPanel, tr("Enemies"))
	_hideWidgets(index, pokemonsPanel)
	_setPanelData(e_killsBody:child("totalPanel"), tr("Total"), {
		text = string.format("%s", math.floor(totalKills or 0))
	})
	_setPanelData(e_killsBody:child("totalRarePanel"), tr("Total rares"), {
		text = string.format("%s", math.floor(totalRareKills or 0))
	})

	if updateRate ~= false then
		if killsPerHour ~= -1 then
			_setPanelData(e_killsBody:child("totalPerHourPanel"), tr("Per hour"), {
				text = string.format("%s", math.floor(killsPerHour or 0))
			})
			_setPanelData(e_killsBody:child("totalRarePerHourPanel"), tr("Rares per hour"), {
				text = string.format("%s", math.floor(rareKillsPerHour or 0))
			})
		else
			_setPanelData(e_killsBody:child("totalPerHourPanel"), tr("Per hour"), {
				text = "..."
			})
			_setPanelData(e_killsBody:child("totalRarePerHourPanel"), tr("Rares per hour"), {
				text = "..."
			})
		end
	end
end

function _updateExperience(session, updateRate)
	local totalExperience, expPerHour = _getExperienceStatistics(session)
	local timeToNextLevel = updateRate and _getTimeToNextLevel(expPerHour) or 0

	_setPanelData(e_sessionBody:child("expSessionPanel"), tr("Experience"), {
		transition = true,
		value = totalExperience,
		func = gameutil.formatThousands
	})
	_fillExperienceData(totalExperience, expPerHour, timeToNextLevel, updateRate)
end

function _updateDamage(session, updateRate)
	local isParty = session.sessionType == "party"
	local totalDamageTakenValue = 0
	local totalDamageDealtValue = 0

	if isParty then
		local totalDamageTaken, totalDamageDealt = _getDamageStatistics(session)

		e_hideDamageButton:unchange()
		e_hideDamageDealtButton:change()
		e_hideDamageTakenButton:change()
		_fillDamagePartyData(totalDamageTaken, totalDamageDealt)

		if totalDamageTaken then
			for _, pokemons in pairs(totalDamageTaken) do
				for _, damage in pairs(pokemons) do
					totalDamageTakenValue = totalDamageTakenValue + damage
				end
			end
		end

		if totalDamageDealt then
			for _, pokemons in pairs(totalDamageDealt) do
				for _, damage in pairs(pokemons) do
					totalDamageDealtValue = totalDamageDealtValue + damage
				end
			end
		end
	else
		local damageTaken, damageDealt, totalDamageTaken, totalDamageDealt = _getDamageStatistics(session)

		e_hideDamageDealtButton:unchange()
		e_hideDamageTakenButton:unchange()
		e_hideDamageButton:change()
		_fillDamageSoloData(e_damageDealtBody, damageDealt, session, updateRate)
		_fillDamageSoloData(e_damageTakenBody, damageTaken, session, updateRate)

		totalDamageTakenValue = totalDamageTaken or 0
		totalDamageDealtValue = totalDamageDealt or 0
	end

	_setPanelData(e_sessionBody:child("damageDealtSessionPanel"), tr("Damage dealt"), {
		transition = true,
		value = totalDamageDealtValue,
		func = gameutil.formatThousands
	})
	_setPanelData(e_sessionBody:child("damageTakenSessionPanel"), tr("Damage taken"), {
		transition = true,
		value = totalDamageTakenValue,
		func = gameutil.formatThousands
	})
end

function _updateDrops(session, updateRate)
	local loots, totalRawGains, rawGainsPerHour = _getLootStatistics(session)

	_fillDrops(loots, session.sessionType, totalRawGains, rawGainsPerHour, updateRate)
end

function _updateSupplies(session, updateRate)
	local supplies, suppliesBalance, suppliesPerHour = _getSuppliesStatistics(session)

	_fillSupplies(supplies, session.sessionType, suppliesBalance, suppliesPerHour, updateRate)
end

function _updateProfit(session, updateRate)
	local _, totalRawGains = _getLootStatistics(session)
	local _, suppliesBalance = _getSuppliesStatistics(session)
	local totalProfit = totalRawGains - suppliesBalance

	_setPanelData(e_sessionBody:child("profitSessionPanel"), tr("Profit"), {
		transition = true,
		value = math.abs(math.floor(totalProfit)),
		func = function(data)
			return string.format("$%s", gameutil.formatThousands(data))
		end,
		state = totalProfit > 0 and "positive" or totalProfit < 0 and "negative"
	})

	if not updateRate then
		return
	end

	local elapsedSeconds = _getSessionDuration(session)

	if elapsedSeconds <= 30 then
		_setPanelData(e_sessionBody:child("profitSessionHourPanel"), tr("Profit per hour"), {
			text = "..."
		})

		return
	end

	local totalProfitPerHour = totalProfit * 3600 / elapsedSeconds

	_setPanelData(e_sessionBody:child("profitSessionHourPanel"), tr("Profit per hour"), {
		text = string.format("$%s", gameutil.formatThousands(math.abs(math.floor(totalProfitPerHour)))),
		state = totalProfitPerHour > 0 and "positive" or totalProfitPerHour < 0 and "negative"
	})
end

function _updateKills(session, updateRate)
	local kills, totalKills, totalRareKills, killsPerHour, rareKillsPerHour = _getKillsStatistics(session)

	_fillKills(kills, totalKills, totalRareKills, killsPerHour, rareKillsPerHour, updateRate)

	if totalKills > 0 then
		_setPanelData(e_sessionBody:child("defeatedPanel"), tr("Defeated"), {
			transition = true,
			value = totalKills
		})
	else
		_setPanelData(e_sessionBody:child("defeatedPanel"), tr("Defeated"), {
			text = "0"
		})
	end
end

function _updateTimedStatistics(session)
	local currentSession = s_settings.currentSession and p_sessions[s_settings.currentSession]

	if currentSession ~= session then
		return
	end

	_updateExperience(session, true)
	_updateDrops(session, true)
	_updateSupplies(session, true)
	_updateProfit(session, true)
	_updateKills(session, true)

	if session.sessionType ~= "party" then
		_updateDamage(session, true)
	end
end

function _updateAllSessionData(session, updateRate)
	_updateExperience(session, updateRate)
	_updateDamage(session, updateRate)
	_updateDrops(session, updateRate)
	_updateSupplies(session, updateRate)
	_updateProfit(session, updateRate)
	_updateKills(session, updateRate)
end

function _updateSession()
	e_guarderEvents:releaseAll()

	if s_settings.currentSession and s_settings.currentSession == "party" then
		e_swapButton:check()
	else
		e_swapButton:uncheck()
	end

	local session = s_settings.currentSession and p_sessions[s_settings.currentSession]

	_fillSessionData(session)
end
