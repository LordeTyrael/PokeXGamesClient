-- chunkname: @/assets/modules/game_minimap/trainer_radar.klua

Radar = {}

local _onReceiveOpCode, _setConfig, _applyAvailability, _startScanResults, _appendScanResults, _queueReveals, _onToggleFullMap, _canUseRadar, _isOnCooldown, _resetCooldownDisplay, _setCooldown, _updateButton, _animateCooldown, _isAiming, _startAiming, _stopAiming, _onAimMouseMove, _onAimMouseUp, _onAimKeyDown, _onAimMouseDown, _isPointOverMap, _updateAimDrag, _removePreviewCircle, _startWave, _stopWave, _finishWave, _removeWaveCircles, _clearResults, _getRadarColor, _revealPlayer, _revealReachedPlayers, _revealAllPending, _findMarkAt, _refreshMark, _formatSpottedLine, _isTileBlocked, _setAimBlocked, _setCharges, _scheduleChargeTick, _onChargeTick, _updateChargesDisplay, _updateButtonTooltip, _willNameBeHidden, _toggleHideName, _setHideName, _getHideNameButtonLine, _scheduleHideNameTick, _onHideNameTick, _syncHideNameOption, _getHideNameTooltip, _getMillisLeft, _getEndMillis, p_hideNameInfo
local p_scan = {
	wave = {},
	results = {}
}

function Radar.init()
	e_styler:import("trainer_radar")

	e_radarAimGrabber = UIWidget.create()
	e_radarSlot = e_styler:createWidget("RadarSlot", e_fullMapToolsPanel)
	e_radarButton = e_radarSlot:child("radarButton")
	e_radarChargeBar = e_radarSlot:child("chargeBar")
	e_radarProgressRect = e_radarButton:child("progressRect")
	e_radarGuarder = guarder.new(e_radarAimGrabber)

	e_radarGuarder:connect(e_fullMapWindow, "onVisibilityChange", function(_, visible)
		if not visible then
			_stopAiming()
			_finishWave()
		end
	end)
	e_radarGuarder:connect(g_ui, "onMouseReceiverChange", function(receiver, oldReceiver)
		if oldReceiver == e_radarAimGrabber then
			_stopAiming()
		end
	end)
	e_radarGuarder:connect(e_radarAimGrabber, "onKeyDown", _onAimKeyDown)
	e_radarGuarder:connect(g_game, "onToggleFullMap", _onToggleFullMap)
	g_game.handleExtended(RADAR_OPCODE, _onReceiveOpCode)
	_syncHideNameOption()
	_updateButton()

	if g_game.isOnline() then
		g_game.sendExtended(RADAR_OPCODE, "request-status")
	end
end

function Radar.terminate()
	_stopAiming()
	_stopWave()
	_clearResults()
	g_game.unhandleExtended(RADAR_OPCODE, _onReceiveOpCode)
	e_radarGuarder:destroy()
end

function Radar.offline()
	_stopAiming()
	_stopWave()
	_clearResults()
	e_radarGuarder:release("radar-charge-tick")
	e_radarGuarder:release("radar-hidename-tick")
	_resetCooldownDisplay()

	e_radarButton.config = nil
	e_radarButton.charges = nil
	p_hideNameInfo = nil

	_syncHideNameOption()
	_updateButton()
end

function onClickRadarButton()
	if _isAiming() then
		_stopAiming()

		return
	end

	if not _canUseRadar() then
		return
	end

	_startAiming()
end

function onClickPlayerMark(self)
	local menu

	for entry in ivalues(self.players) do
		if not entry.hidden then
			local label

			if entry.serverName then
				label = self.baseTextMessageRemote:format(entry.name, entry.serverName)
			else
				label = self.baseTextMessage:format(entry.name)
			end

			menu = menu or e_styler:createWidget("PopupMenu")

			menu:addOption(label, function()
				g_game.openPrivateChannel(entry.name)
			end)
		end
	end

	if menu then
		menu:display(g_mouse.getCursorPosition())
	end
end

function onRadarHideNameOptionToggled(shouldHideName)
	if not p_hideNameInfo then
		return
	end

	if shouldHideName == _willNameBeHidden(p_hideNameInfo) then
		return
	end

	_syncHideNameOption()

	local changeDelay = gameutil.convertTime(p_hideNameInfo.changeDelaySeconds)
	local message = tr("Other players will see your name when using the radar again, and in return you will see their names as well.\nThe change is not immediate: your name will only become visible %s after you confirm, and cannot be undone until then.\nAre you sure you want to show your name in the radar again?", changeDelay)

	if shouldHideName then
		message = tr("Other players won't see your name when using the radar, but in return you won't see theirs either.\nThe change is not immediate: your name will only be hidden %s after you confirm, and cannot be undone until then.\nAre you sure you want to hide your name from the radar?", changeDelay)
	end

	g_game.displayYesNoBox(message, _toggleHideName, nil, true, nil, nil, nil, 5)
end

function _onReceiveOpCode(params)
	local action = params.action

	if action == "scan-config" then
		_setConfig(params.disabled, params.minLevel, params.radius, params.blockedAreas, params.unlocked, params.vipOnly, params.bypassLimits)
	elseif action == "scan-availability" then
		_applyAvailability(params.cooldownSeconds, params.cooldownFullSeconds, params.charges, params.maxCharges, params.nextChargeIn)
	elseif action == "hide-name" then
		_setHideName(params.hidden, params.applyIn, params.changeDelaySeconds)
	elseif action == "scan-result" then
		if params.first then
			_startScanResults(tostring(params.requestId), params.center)
		end

		_appendScanResults(tostring(params.requestId), nil, params.players)
	elseif action == "scan-result-remote" then
		_appendScanResults(tostring(params.requestId), params.server, params.players)
	elseif action == "scan-denied" then
		_finishWave()
	end
end

function _setConfig(disabled, minLevel, radius, blockedAreas, unlocked, vipOnly, bypassLimits)
	e_radarButton.config = {
		disabled = disabled,
		minLevel = minLevel,
		radius = radius,
		blockedAreas = blockedAreas,
		unlocked = unlocked,
		vipOnly = vipOnly,
		bypassLimits = bypassLimits
	}

	_updateButton()
end

function _applyAvailability(cooldownSeconds, cooldownFullSeconds, charges, maxCharges, nextChargeIn)
	_setCooldown(cooldownSeconds, cooldownFullSeconds)
	_setCharges(charges, maxCharges, nextChargeIn)
end

function _startScanResults(requestId, center)
	_clearResults()

	p_scan.results = {
		requestId = requestId,
		center = center,
		pendingReveals = {}
	}

	e_radarGuarder:rescheduleEvent("radar-results-expire", _clearResults, RADAR_RESULT_VISIBLE_TIME)
end

function _appendScanResults(requestId, serverName, players)
	if requestId ~= p_scan.results.requestId then
		return
	end

	_queueReveals(players, serverName)
end

function _queueReveals(players, serverName)
	if not players then
		return
	end

	local results = p_scan.results

	for player in ivalues(players) do
		local dx = player.pos.x - results.center.x
		local dy = player.pos.y - results.center.y

		table.insert(results.pendingReveals, {
			player = player,
			server = serverName,
			distance = math.sqrt(dx * dx + dy * dy)
		})
	end

	if not e_radarGuarder:isAcquired("radar-wave-tick") then
		_revealAllPending()
	end
end

function _onToggleFullMap(isOpen)
	if not isOpen then
		e_radarGuarder:release("radar-charge-tick")

		return
	end

	g_game.sendExtended(RADAR_OPCODE, "request-scan-config")
end

function _canUseRadar()
	local config = e_radarButton.config
	local charges = e_radarButton.charges

	if not config or not charges or not config.unlocked then
		return false
	end

	if config.bypassLimits then
		return true
	end

	return not _isOnCooldown() and charges.count > 0
end

function _isOnCooldown()
	return _getMillisLeft(e_radarButton.cooldownEndMillis) > 0
end

function _resetCooldownDisplay()
	e_radarProgressRect:cancelTransitions()
	e_radarProgressRect:setPercent(100)
	e_radarProgressRect:clearText()

	e_radarButton.cooldownEndMillis = nil
end

function _setCooldown(remainingSeconds, fullSeconds)
	e_radarButton.cooldownEndMillis = _getEndMillis(remainingSeconds)

	if not e_radarButton.cooldownEndMillis then
		_resetCooldownDisplay()

		return
	end

	_animateCooldown(remainingSeconds, fullSeconds)
end

function _updateButton()
	local config = e_radarButton.config
	local charges = e_radarButton.charges
	local isAvailable = config ~= nil and charges ~= nil and not config.disabled

	e_radarSlot:setVisible(isAvailable)
	FullMap.refreshToolsPanel()

	if not isAvailable then
		return
	end

	local isLocked = not config.unlocked

	e_radarButton:setCustomState("locked", isLocked)
	e_radarButton:setCustomState("depleted", not isLocked and charges.count <= 0)

	if isLocked then
		e_radarChargeBar:setPercent(0)
	else
		_updateChargesDisplay(charges)
	end

	_updateButtonTooltip(config, charges, p_hideNameInfo)
end

function _animateCooldown(remainingSeconds, fullSeconds)
	local total = fullSeconds or remainingSeconds
	local startPercent = math.clamp(100 * (1 - remainingSeconds / total), 0, 100)

	e_radarProgressRect:cancelTransitions()
	e_radarProgressRect:setPercent(startPercent)

	local lastUpdateTime
	local transition = e_radarProgressRect:applyTransition("percent", 100, remainingSeconds * 1000 .. "ms")

	transition:setValueCallback(function(widget, value)
		local millisLeft = _getMillisLeft(e_radarButton.cooldownEndMillis)

		if millisLeft <= 0 then
			widget:setPercent(100)
			widget:clearText()

			return
		end

		local newPercent = math.floor(value)

		if lastUpdateTime and g_clock.millis() - lastUpdateTime < 100 and widget:getPercent() == newPercent then
			return
		end

		lastUpdateTime = g_clock.millis()

		widget:setText(gameutil.convertTimeMillis(millisLeft, 10))
		widget:setPercent(newPercent)
	end)
	transition:setFinishedCallback(function(widget)
		widget:setPercent(100)
		widget:clearText()

		e_radarButton.cooldownEndMillis = nil

		_updateButton()
	end)
end

function _isAiming()
	return e_radarGuarder:isAcquired("radar-aim-move")
end

function _startAiming()
	if g_ui.isMouseGrabbed() then
		return
	end

	e_radarAimGrabber:grabMouse()
	e_radarAimGrabber:grabKeyboard()
	g_mouse.pushCursor("crosshair")
	e_radarAimGrabber:bindMouseUp(nil, _onAimMouseUp)
	e_radarButton:setCustomState("aiming", true)
	e_radarGuarder:reconnect("radar-aim-move", g_mouse, "onMouseMove", _onAimMouseMove)
	e_radarGuarder:reconnect("radar-aim-down", g_mouse, "onMouseDown", _onAimMouseDown)
	_onAimMouseMove(g_mouse.getCursorPosition())
end

function _stopAiming()
	if not _isAiming() then
		return
	end

	e_radarGuarder:release("radar-aim-move")
	e_radarGuarder:release("radar-aim-down")

	e_radarAimGrabber.dragReference = nil
	e_radarAimGrabber.dragging = nil

	_removePreviewCircle()
	_setAimBlocked(false)
	g_mouse.popCursor("crosshair")
	e_radarAimGrabber:ungrabMouse()
	e_radarAimGrabber:ungrabKeyboard()
	e_radarButton:setCustomState("aiming", false)
end

function _onAimMouseMove(mousePos)
	if _updateAimDrag(mousePos) then
		return
	end

	local tilePos = e_minimapWidget:getTilePosition(mousePos)

	if not tilePos then
		_removePreviewCircle()
		_setAimBlocked(false)

		return
	end

	local config = e_radarButton.config
	local previewCircle = e_radarAimGrabber.previewCircle

	if previewCircle and previewCircle.pos.x == tilePos.x and previewCircle.pos.y == tilePos.y and previewCircle.pos.z == tilePos.z then
		return
	end

	local blocked = _isTileBlocked(tilePos, config.blockedAreas)

	_setAimBlocked(blocked)

	local colorBase = blocked and RADAR_BLOCKED_COLOR_ALIAS or RADAR_COLOR_ALIAS
	local fillColor = _getRadarColor(RadarPreview.fillAlpha, colorBase)
	local borderColor = _getRadarColor(RadarPreview.borderAlpha, colorBase)

	_removePreviewCircle()

	if RadarPreview.filled then
		g_minimap.addCircle(tilePos, config.radius, fillColor, true)
	end

	g_minimap.addCircle(tilePos, config.radius, borderColor, false)

	e_radarAimGrabber.previewCircle = {
		pos = tilePos,
		radius = config.radius,
		fillColor = fillColor,
		borderColor = borderColor
	}
end

function _onAimMouseUp(grabber, mousePosition, mouseButton)
	if not _isAiming() then
		return false
	end

	if mouseButton ~= MouseButton.Left then
		_stopAiming()

		return true
	end

	local wasDragging = e_radarAimGrabber.dragging

	e_radarAimGrabber.dragReference = nil
	e_radarAimGrabber.dragging = nil

	if wasDragging then
		return true
	end

	if _isPointOverMap(mousePosition) then
		local tilePos = e_minimapWidget:getTilePosition(mousePosition)

		if tilePos then
			local config = e_radarButton.config

			if _isTileBlocked(tilePos, config.blockedAreas) then
				displayFadeMessage(tr("Blocked Area"), mousePosition)

				return true
			end

			g_game.sendExtended(RADAR_OPCODE, "scan", {
				x = tilePos.x,
				y = tilePos.y,
				z = tilePos.z
			})
			g_sounds.asyncPlaySoundEffectEx(RADAR_SOUND, g_sounds.getInterfaceVolume())
			_startWave(tilePos, config.radius)
		end
	end

	_stopAiming()

	return true
end

function _onAimKeyDown(grabber, key)
	if not _isAiming() then
		return false
	end

	if g_keyboard.getKeyCombo(key) == "Escape" then
		_stopAiming()

		return true
	end

	return false
end

function _onAimMouseDown(mouseButton, mousePosition)
	if _isPointOverMap(mousePosition) then
		if mouseButton == MouseButton.Left then
			e_radarAimGrabber.dragReference = mousePosition
		end

		return
	end

	if e_fullMapToolsPanel:recursiveGetChildByPos(mousePosition, true) then
		return
	end

	_stopAiming()
end

function _isPointOverMap(mousePosition)
	return g_rootWidget:recursiveGetChildByPos(mousePosition, false) == e_minimapWidget
end

function _updateAimDrag(mousePos)
	local dragReference = e_radarAimGrabber.dragReference

	if not dragReference then
		return false
	end

	if not e_radarAimGrabber.dragging then
		if math.distance(dragReference, mousePos) < dpunittopixels(RADAR_MIN_DRAG_DISTANCE) then
			return false
		end

		e_radarAimGrabber.dragging = true

		e_minimapWidget:onDragEnter(dragReference)
	end

	e_minimapWidget:onDragMove(mousePos)

	return true
end

function _removePreviewCircle()
	local previewCircle = e_radarAimGrabber.previewCircle

	if not previewCircle then
		return
	end

	if RadarPreview.filled then
		g_minimap.removeCircle(previewCircle.pos, previewCircle.radius, previewCircle.fillColor, true)
	end

	g_minimap.removeCircle(previewCircle.pos, previewCircle.radius, previewCircle.borderColor, false)

	e_radarAimGrabber.previewCircle = nil
end

function _startWave(centerPos, radius)
	_stopWave()

	local startTime = g_clock.millis()

	p_scan.wave = {
		centerPos = centerPos,
		circles = {}
	}

	e_radarGuarder:recycleEvent("radar-wave-tick", function()
		local progress = (g_clock.millis() - startTime) / RadarWave.duration

		if progress >= 1 then
			_finishWave()

			return
		end

		_removeWaveCircles()

		p_scan.wave.circles = {}

		local waveRadius = math.max(1, math.floor(progress * radius))

		_revealReachedPlayers(waveRadius)

		local fade = 1 - progress

		for ring = 0, RadarWave.ringCount - 1 do
			local ringRadius = waveRadius - ring * RadarWave.ringSpacing

			if ringRadius > 0 then
				local alpha = RadarWave.maxAlpha * fade * (1 - ring / RadarWave.ringCount)
				local color = _getRadarColor(alpha)

				for offset = 0, RadarWave.ringThickness - 1 do
					local lineRadius = ringRadius - offset

					if lineRadius > 0 then
						g_minimap.addCircle(centerPos, lineRadius, color, false)
						table.insert(p_scan.wave.circles, {
							fill = false,
							radius = lineRadius,
							color = color
						})
					end
				end
			end
		end

		if RadarWave.filled then
			local fillAlpha = RadarWave.fillMaxAlpha * fade
			local fillColor = _getRadarColor(fillAlpha)

			g_minimap.addCircle(centerPos, waveRadius, fillColor, true)
			table.insert(p_scan.wave.circles, {
				fill = true,
				radius = waveRadius,
				color = fillColor
			})
		end
	end, RadarWave.tickInterval, true)
end

function _stopWave()
	e_radarGuarder:release("radar-wave-tick")
	_removeWaveCircles()

	p_scan.wave = {}
end

function _finishWave()
	_revealAllPending()
	_stopWave()
end

function _removeWaveCircles()
	local wave = p_scan.wave

	if not wave.circles then
		return
	end

	for circle in ivalues(wave.circles) do
		g_minimap.removeCircle(wave.centerPos, circle.radius, circle.color, circle.fill)
	end

	wave.circles = nil
end

function _clearResults()
	e_radarGuarder:release("radar-results-expire")

	p_scan.results = {}

	e_minimapWidget:removeAlternativeWidgetsByTag(RADAR_WIDGETS_TAG)
end

function _getRadarColor(alpha, colorAlias)
	local color = Color.fromAlias(colorAlias or RADAR_COLOR_ALIAS)

	color.a = math.clamp(math.floor(alpha), 0, 255)

	return color
end

function _revealPlayer(player, serverName)
	local playerPos = player.pos
	local entry = {
		name = player.name,
		hidden = player.hidden or player.name == nil,
		serverName = serverName
	}
	local widget = _findMarkAt(playerPos)

	if widget then
		table.insert(widget.players, entry)
		_refreshMark(widget)

		return
	end

	widget = e_styler:createWidget("RadarPlayerMark")
	widget.sourcePos = playerPos
	widget.players = {
		entry
	}

	if not entry.hidden then
		widget:child("outfit"):setOutfit(player.outfit)
	end

	_refreshMark(widget)
	addMultifloorAlternativeWidget(widget, playerPos, -10, nil, true, RADAR_WIDGETS_TAG)
end

function _revealReachedPlayers(waveRadius)
	local pendingReveals = p_scan.results.pendingReveals

	if not pendingReveals then
		return
	end

	local remaining = {}

	for pending in ivalues(pendingReveals) do
		if waveRadius >= pending.distance then
			_revealPlayer(pending.player, pending.server)
		else
			table.insert(remaining, pending)
		end
	end

	p_scan.results.pendingReveals = remaining
end

function _revealAllPending()
	_revealReachedPlayers(math.huge)

	p_scan.results.pendingReveals = {}
end

function _findMarkAt(pos)
	for widget in ivalues(e_minimapWidget:getAlternativeWidgetsByTag(RADAR_WIDGETS_TAG)) do
		local source = widget.sourcePos

		if source.x == pos.x and source.y == pos.y and source.z == pos.z then
			return widget
		end
	end
end

function _refreshMark(widget)
	local players = widget.players
	local countIcon = widget:child("countIcon")
	local hasVisible = false
	local hasRemote = false
	local lines = {}

	for entry in ivalues(players) do
		hasVisible = hasVisible or not entry.hidden
		hasRemote = hasRemote or entry.serverName ~= nil

		table.insert(lines, _formatSpottedLine(widget, entry))
	end

	widget:setCustomState("unidentified", not hasVisible)
	widget:child("chatIcon"):setVisible(hasVisible)
	widget:child("serverIcon"):setVisible(hasRemote)
	countIcon:setVisible(#players > 1)
	countIcon:setText(#players)
	widget:setTooltip(table.concat(lines, "\n"))
end

function _formatSpottedLine(widget, entry)
	local name = entry.name

	if entry.hidden then
		name = RADAR_HIDDEN_LABEL
	end

	if entry.serverName then
		return widget.baseTextSpotted:format(name, entry.serverName)
	end

	return name
end

function _isTileBlocked(pos, blockedAreas)
	if not blockedAreas then
		return false
	end

	for area in ivalues(blockedAreas) do
		if pos.x >= area.topLeft.x and pos.x <= area.bottomRight.x and pos.y >= area.topLeft.y and pos.y <= area.bottomRight.y and pos.z <= area.topLeft.z and pos.z >= area.bottomRight.z then
			return true
		end
	end

	return false
end

function _setAimBlocked(blocked)
	local wasBlocked = e_radarAimGrabber.blocked == true

	if blocked == wasBlocked then
		return
	end

	e_radarAimGrabber.blocked = blocked

	if blocked then
		g_mouse.pushCursor("no")
	else
		g_mouse.popCursor("no")
	end
end

function _setCharges(count, maxCharges, nextChargeIn, regenSeconds)
	local current = e_radarButton.charges or {}
	local charges = {
		count = count,
		max = maxCharges or current.max or 0,
		nextRegenEndMillis = _getEndMillis(nextChargeIn)
	}

	e_radarButton.charges = charges

	_scheduleChargeTick(charges)
	_updateButton()
end

function _scheduleChargeTick(charges)
	if charges.nextRegenEndMillis and isFullMapView() then
		e_radarGuarder:recycleEvent("radar-charge-tick", _onChargeTick, 1000)
	else
		e_radarGuarder:release("radar-charge-tick")
	end
end

function _onChargeTick()
	local charges = e_radarButton.charges

	if _getMillisLeft(charges.nextRegenEndMillis) <= 0 then
		_setCharges(charges.count, charges.max, nil)
		g_game.sendExtended(RADAR_OPCODE, "request-availability")

		return
	end

	_updateButton()
end

function _updateChargesDisplay(charges)
	local count = charges.count
	local max = charges.max
	local percent = max > 0 and math.clamp(count / max * 100, 0, 100) or 0

	e_radarChargeBar:setPercent(percent)
end

function _updateButtonTooltip(config, charges, hideNameInfo)
	local lines = {
		e_radarButton.baseTextTitle,
		e_radarButton.baseTextDescription
	}

	if not config.unlocked then
		local requirement = e_radarButton.baseTextLevelRequired

		if config.vipOnly then
			requirement = e_radarButton.baseTextLevelAndVipRequired
		end

		table.insert(lines, requirement:format(config.minLevel))
	elseif charges.count >= charges.max then
		table.insert(lines, e_radarButton.baseTextFullyCharged)
	elseif charges.nextRegenEndMillis then
		local millisLeft = _getMillisLeft(charges.nextRegenEndMillis)
		local nextChargeTime = gameutil.convertTimeMillis(millisLeft, 0)

		table.insert(lines, e_radarButton.baseTextNextCharge:format(charges.count, charges.max, nextChargeTime))
	end

	local hideNameLine = _getHideNameButtonLine(hideNameInfo)

	if hideNameLine then
		table.insert(lines, hideNameLine)
	end

	e_radarButton:setTooltip(table.concat(lines, "\n"))
end

function _willNameBeHidden(hideNameInfo)
	if _getMillisLeft(hideNameInfo.applyEndMillis) > 0 then
		return not hideNameInfo.hidden
	end

	return hideNameInfo.hidden
end

function _toggleHideName()
	if not p_hideNameInfo then
		return
	end

	if _getMillisLeft(p_hideNameInfo.applyEndMillis) > 0 then
		return
	end

	g_game.sendExtended(RADAR_OPCODE, "toggle-hide-name")
end

function _setHideName(hidden, applyInSeconds, changeDelaySeconds)
	p_hideNameInfo = {
		hidden = hidden,
		applyEndMillis = _getEndMillis(applyInSeconds),
		changeDelaySeconds = changeDelaySeconds
	}

	_scheduleHideNameTick(p_hideNameInfo)
	_syncHideNameOption()
	_updateButton()
end

function _getHideNameButtonLine(hideNameInfo)
	if not hideNameInfo then
		return
	end

	local millisLeft = _getMillisLeft(hideNameInfo.applyEndMillis)

	if millisLeft > 0 then
		local baseText = e_radarButton.baseTextNameShowing

		if _willNameBeHidden(hideNameInfo) then
			baseText = e_radarButton.baseTextNameHiding
		end

		local timeLeft = gameutil.convertTime(math.ceil(millisLeft / 1000))

		return baseText:format(timeLeft)
	end

	if hideNameInfo.hidden then
		return e_radarButton.baseTextNameHidden
	end
end

function _scheduleHideNameTick(hideNameInfo)
	if hideNameInfo.applyEndMillis then
		e_radarGuarder:recycleEvent("radar-hidename-tick", _onHideNameTick, 1000)
	else
		e_radarGuarder:release("radar-hidename-tick")
	end
end

function _onHideNameTick()
	if _getMillisLeft(p_hideNameInfo.applyEndMillis) <= 0 then
		_setHideName(not p_hideNameInfo.hidden, nil, p_hideNameInfo.changeDelaySeconds)
		g_game.sendExtended(RADAR_OPCODE, "request-hide-name")

		return
	end

	_syncHideNameOption()
	_updateButton()
end

function _syncHideNameOption()
	local label = modules.menu_options.getOptionWidget(RADAR_HIDENAME_OPTION_KEY, false)

	if not label then
		return
	end

	local checkbox = modules.menu_options.getOptionWidget(RADAR_HIDENAME_OPTION_KEY, true)

	if not checkbox then
		return
	end

	if not p_hideNameInfo then
		label:hide()

		return
	end

	label:show()

	local targetHideName = _willNameBeHidden(p_hideNameInfo)
	local isAvailable = _getMillisLeft(p_hideNameInfo.applyEndMillis) <= 0

	checkbox:setChecked(targetHideName)
	checkbox:setEnabled(isAvailable)
	checkbox:setPhantom(not isAvailable)
	label:setTooltip(_getHideNameTooltip(p_hideNameInfo, targetHideName))
end

function _getHideNameTooltip(hideNameInfo, targetHideName)
	local lines = {
		RadarHideNameTexts.description
	}
	local millisLeft = _getMillisLeft(hideNameInfo.applyEndMillis)

	if millisLeft > 0 then
		local pendingText = RadarHideNameTexts.pendingShow

		if targetHideName then
			pendingText = RadarHideNameTexts.pendingHide
		end

		local timeLeft = gameutil.convertTime(math.ceil(millisLeft / 1000))

		table.insert(lines, pendingText:format(timeLeft))
		table.insert(lines, RadarHideNameTexts.pendingLocked)
	elseif hideNameInfo.changeDelaySeconds then
		local changeDelay = gameutil.convertTime(hideNameInfo.changeDelaySeconds)

		table.insert(lines, RadarHideNameTexts.idleDelay:format(changeDelay))
	end

	return table.concat(lines, "\n")
end

function _getMillisLeft(endMillis)
	if not endMillis then
		return 0
	end

	return math.max(0, endMillis - g_clock.millis())
end

function _getEndMillis(seconds)
	if not seconds or seconds <= 0 then
		return
	end

	return g_clock.millis() + seconds * 1000
end
