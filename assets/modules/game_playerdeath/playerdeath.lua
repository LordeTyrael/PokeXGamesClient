-- chunkname: @/assets/modules/game_playerdeath/playerdeath.klua

local _onReceiveOpCode, _requestDeaths, _refresh, _syncShopAlert, _isRecoverSeen, _updateBlessButtons, _addBlessButton, _updateBlessButton, _getBlessDisplayName, _updateSelection, _applySelection, _updateTopText, _formatExpPhrase, _formatExpireWarning, _formatRecoverableDeathsText, _formatRecoverConfirmation, _formatRecoverExp, _formatRecoverCost, _updateFeeInfo, _updateDaysSinceDeath, _updateTaxPaid, _formatColoredSpan, _formatReceiveExpLine, _updateReceiveExp, _notifyRecoverAvailable, _isRecoverNotified, _getRecoverDeathIdentifier, _getLastNotifiedKey, _getRecoverSeenKey, _markRecoverSeen, _markRecoverNotified, _showBlessSuggestion
local p_opcode = AdditionalExtendedIds.RecoverDeath
local p_minLevelToNotify = 150
local p_maxDaysToWarnExpire = 7

function init()
	e_styler = g_styler:fork("deathwindow")

	e_styler:import("recoverdeath")

	e_deathWindow = e_styler:createWidget("DeathWindow", g_gameRootPanel)
	e_recoverDeathWindow = e_styler:createWidget("RecoverDeathWindow", g_gameRootPanel)
	e_blessPanel = e_recoverDeathWindow:rchild("blessPanel")
	e_recoverButton = e_recoverDeathWindow:rchild("recover")
	e_topText = e_recoverDeathWindow:rchild("topText")
	e_receiveExp = e_recoverDeathWindow:rchild("receiveExp")
	e_guarder = guarder.new(e_deathWindow, e_recoverDeathWindow)

	e_guarder:connect(g_game, "onDeath", display)
	e_guarder:connect(g_game, "onGameEnd", hide)
	g_game.handleExtended(p_opcode, _onReceiveOpCode)
end

function terminate()
	e_guarder:destroy()
	g_game.unhandleExtended(p_opcode, _onReceiveOpCode)
end

function display()
	displayDeadMessage()
	openWindow()
end

function hide()
	e_deathWindow:hide()
	closeRecoverDeathWindow()
	_syncShopAlert(nil)
end

function displayDeadMessage()
	local advanceLabel = g_gameRootPanel:recursiveGetChildById("middleCenterLabel")

	if advanceLabel:isVisible() then
		return
	end

	modules.game_textmessage.displayGameMessage(tr("You fainted") .. ".")
end

function openWindow()
	e_deathWindow:show()
	e_deathWindow:raise()
	e_deathWindow:focus()
end

function openRecoverDeathWindow()
	if e_recoverDeathWindow:isExplicitlyVisible() then
		e_recoverDeathWindow:raiseActivate()

		return
	end

	_requestDeaths()
end

function closeRecoverDeathWindow()
	local wasVisible = e_recoverDeathWindow:isExplicitlyVisible()

	e_recoverDeathWindow:hide()

	if wasVisible then
		_showBlessSuggestion()
	end
end

function onChangeSelectedBless(self, selectedBless)
	_updateSelection(selectedBless)
end

function onOkClicked()
	modules.menu_game.relogin()
	hide()
end

function onCancelClicked()
	g_game.safeLogout()
	hide()
end

function purchaseRecover()
	local selectedBless = e_blessPanel:getFocusedChild()

	if not selectedBless then
		return
	end

	local blessInfo = selectedBless.blessInfo
	local deathDate = selectedBless.deathDate

	local function yesFunc()
		g_game.sendExtended(p_opcode, "recover-death", blessInfo.blessType, deathDate)
	end

	local msgBox = UIMessageBox.displayYesNoBox("MessageBox", "xf128", _formatRecoverConfirmation(blessInfo), yesFunc, nil, 3)

	msgBox:setDestroyOnLoseFocus(true)
end

function _onReceiveOpCode(params)
	local action = params.action

	if action == "recover-available" then
		_syncShopAlert(params.deathDate, params.shutdownId)
		_notifyRecoverAvailable(params.deathDate, params.shutdownId)
	elseif action == "recover-recommendation" then
		local recommendation = params.recommendation

		if not recommendation then
			closeRecoverDeathWindow()
			_syncShopAlert(nil)

			return
		end

		_markRecoverSeen(params.deathDate, params.shutdownId)
		_refresh(recommendation, params.deathDate, params.otherRecoverableDeathCount, params.daysLimit, params.maxDeathsCount)
		e_recoverDeathWindow:raiseActivate()
		_syncShopAlert(params.deathDate, params.shutdownId)
	end
end

function _requestDeaths()
	g_game.sendExtended(p_opcode, "request-deaths")
end

function _refresh(recommendation, deathDate, otherRecoverableDeathCount, daysLimit, maxDeathsCount)
	local focused = e_blessPanel:getFocusedChild()
	local selectedTier

	if focused and focused.deathDate == deathDate then
		selectedTier = focused.blessInfo.blessType
	end

	_updateTopText(recommendation, otherRecoverableDeathCount, daysLimit, maxDeathsCount)
	_updateDaysSinceDeath(recommendation.daysSinceDeath)
	_updateTaxPaid(recommendation.taxPaid)
	_updateBlessButtons(recommendation.blessInfos, deathDate, recommendation.recoverRegion)
	_applySelection(selectedTier)
end

function _getBlessDisplayName(blessType)
	if blessType == "none" then
		return tr("None")
	elseif blessType == "basic" then
		return tr("Bless")
	end

	return string.format("%s %s", tr("Bless"), blessType:ucwords())
end

function _updateBlessButtons(blessInfos, deathDate, recoverRegion)
	e_blessPanel:destroyChildren()

	for info in ivalues(blessInfos) do
		_addBlessButton(info, deathDate, recoverRegion)
	end
end

function _addBlessButton(info, deathDate, recoverRegion)
	local button = e_styler:createWidget("RecoverDeathButton", e_blessPanel, info.blessType)

	button.blessInfo = info
	button.deathDate = deathDate
	button.recoverRegion = recoverRegion

	button:rchild("icon"):setImageSource("/assets/images_ui/game/shop/stuff/" .. info.clientIcon)
	_updateBlessButton(button, info)
end

function _updateBlessButton(button, info)
	button:setTooltip(_getBlessDisplayName(info.blessType))

	local fullCost = info.fullPrice
	local recoverCost = info.cost
	local diamondCostLabel = button:rchild("diamondCost")
	local fullDiamondCostLabel = button:rchild("fullDiamondCost")
	local dollarCostLabel = button:rchild("dollarCost")
	local fullDollarCostLabel = button:rchild("fullDollarCost")
	local dollarImage = button:rchild("dollarImage")
	local diamondImage = button:rchild("diamondImage")

	button:setEnabled(recoverCost ~= nil)

	local fullDiamondCost = fullCost.diamond or 0
	local fullDollarCost = fullCost.dollar or 0
	local diamondCost = recoverCost and recoverCost.diamond or fullDiamondCost
	local hasDiamondCost = diamondCost > 0 or fullDiamondCost > 0

	diamondCostLabel:setText(diamondCost)
	diamondCostLabel:setVisible(hasDiamondCost)
	diamondImage:setVisible(hasDiamondCost)

	if hasDiamondCost and diamondCost < fullDiamondCost then
		fullDiamondCostLabel:setText(fullDiamondCost)
		fullDiamondCostLabel:show()
	else
		fullDiamondCostLabel:clearText()
		fullDiamondCostLabel:hide()
	end

	local dollarCost = recoverCost and recoverCost.blessDollarCost or fullDollarCost
	local hasDollarCost = dollarCost > 0 or fullDollarCost > 0

	dollarCostLabel:setText(gameutil.formatThousands(dollarCost))
	dollarCostLabel:setVisible(hasDollarCost)
	dollarImage:setVisible(hasDollarCost)

	if hasDollarCost and dollarCost < fullDollarCost then
		fullDollarCostLabel:setText(gameutil.formatThousands(fullDollarCost))
		fullDollarCostLabel:show()
	else
		fullDollarCostLabel:clearText()
		fullDollarCostLabel:hide()
	end
end

function _syncShopAlert(deathDate, shutdownId)
	local recoverButton = modules.game_shop.getRecoverDeathButton()

	recoverButton:setVisible(deathDate ~= nil)

	if deathDate and not _isRecoverSeen(deathDate, shutdownId) then
		recoverButton:check()
	else
		recoverButton:uncheck()
	end

	modules.game_shop.updateMenuAlert()
end

function _isRecoverSeen(deathDate, shutdownId)
	return g_settings.getString(_getRecoverSeenKey(), "") == _getRecoverDeathIdentifier(deathDate, shutdownId)
end

function _updateSelection(selectedBless)
	local blessInfo = selectedBless and selectedBless.blessInfo
	local totalDiamond = e_recoverDeathWindow:rchild("totalDiamond")
	local totalDollar = e_recoverDeathWindow:rchild("totalDollar")
	local totalDollarImage = e_recoverDeathWindow:rchild("totalDollarImage")

	_updateFeeInfo(blessInfo)
	_updateReceiveExp(selectedBless)
	e_recoverButton:setEnabled(blessInfo ~= nil)

	if not blessInfo then
		totalDiamond:hide()
		totalDollar:hide()
		totalDollarImage:hide()

		return
	end

	totalDiamond:show()
	totalDiamond:setText(blessInfo.cost.diamond)

	local dollar = blessInfo.cost.dollar or 0

	totalDollar:setVisible(dollar > 0)
	totalDollarImage:setVisible(dollar > 0)

	if dollar > 0 then
		totalDollar:setText(string.format(totalDollar.baseText, tr(math.floor(dollar)), gameutil.formatThousands(dollar)))
	end
end

function _applySelection(selectedTier)
	local button = selectedTier and e_blessPanel:getChildById(selectedTier)

	if button and not button:isEnabled() then
		button = nil
	end

	e_blessPanel:focusChild(button)
end

function _updateTopText(recommendation, otherRecoverableDeathCount, daysLimit, maxDeathsCount)
	local hasKiller = recommendation.killerName ~= ""
	local hasBless = recommendation.bless ~= "none"
	local expText = _formatExpPhrase(recommendation.expLost.regular, recommendation.expLost.improved)
	local text

	if hasKiller and hasBless then
		text = string.format(e_topText.baseTextKillerBless, recommendation.level, recommendation.killerName, _getBlessDisplayName(recommendation.bless), expText)
	elseif hasKiller then
		text = string.format(e_topText.baseTextKiller, recommendation.level, recommendation.killerName, expText)
	elseif hasBless then
		text = string.format(e_topText.baseTextBless, recommendation.level, _getBlessDisplayName(recommendation.bless), expText)
	else
		text = string.format(e_topText.baseText, recommendation.level, expText)
	end

	local recoverRegion = recommendation.recoverRegion

	if recoverRegion then
		text = text .. " " .. string.format(e_topText.baseTextRegion, recoverRegion:ucwords())
	end

	local expireWarning = _formatExpireWarning(recommendation.daysToExpire)

	if expireWarning then
		text = text .. " " .. expireWarning
	end

	local revokeWarning = string.format(e_topText.baseTextRevokeOffer, maxDeathsCount, daysLimit)

	text = text .. " " .. revokeWarning

	local recoverableDeathsText = _formatRecoverableDeathsText(otherRecoverableDeathCount)

	if recoverableDeathsText then
		text = text .. " " .. recoverableDeathsText
	end

	text = text .. "<br><br>" .. e_topText.baseTextChooseBless

	e_topText:setHTML(text)
end

function _formatExpPhrase(regular, improved)
	local parts = {}

	if regular > 0 then
		table.insert(parts, _formatColoredSpan("pallet-blue-idle", string.format("%s %s", tr(math.floor(regular)), tr("experience"))))
	end

	if improved > 0 then
		table.insert(parts, _formatColoredSpan("pallet-red-idle", string.format("%s %s", tr(math.floor(improved)), tr("improved experience"))))
	end

	if table.empty(parts) then
		return tr("no experience")
	end

	return string.formatStrings(parts)
end

function _formatExpireWarning(daysToExpire)
	if daysToExpire > p_maxDaysToWarnExpire then
		return
	end

	local baseText = daysToExpire == 1 and e_topText.baseTextExpireSingular or e_topText.baseTextExpire

	return string.format(baseText, daysToExpire)
end

function _formatRecoverableDeathsText(otherRecoverableDeathCount)
	if otherRecoverableDeathCount <= 0 then
		return
	end

	local baseText = otherRecoverableDeathCount == 1 and e_topText.baseTextRecoverableDeathsSingular or e_topText.baseTextRecoverableDeaths

	return string.format(baseText, otherRecoverableDeathCount)
end

function _formatRecoverConfirmation(blessInfo)
	local lines = {
		_formatRecoverExp(blessInfo),
		_formatRecoverCost(blessInfo.cost),
		e_recoverDeathWindow:rchild("recoverNote"):getText(),
		tr("Do you want to continue?")
	}

	return table.concat(lines, "\n")
end

function _formatRecoverExp(blessInfo)
	local regularExp = math.floor(blessInfo.regularExp)
	local improvedExp = math.floor(blessInfo.improvedExp)

	if regularExp > 0 and improvedExp > 0 then
		return tr("You will recover %s experience points and %s improved experience points.", tr(regularExp), tr(improvedExp))
	elseif improvedExp > 0 then
		return tr("You will recover %s improved experience points.", tr(improvedExp))
	end

	return tr("You will recover %s experience points.", tr(regularExp))
end

function _formatRecoverCost(cost)
	local diamond = cost.diamond or 0
	local dollar = cost.dollar or 0

	if diamond > 0 and dollar > 0 then
		return tr("It will cost %s diamonds and %s dollars.", tr(diamond), tr(math.floor(dollar)))
	elseif dollar > 0 then
		return tr("It will cost %s dollars.", tr(math.floor(dollar)))
	end

	return tr("It will cost %s diamonds.", tr(diamond))
end

function _updateFeeInfo(feeConfig)
	local dailyRate = e_recoverDeathWindow:rchild("dailyRate")
	local feeNote = e_recoverDeathWindow:rchild("feeNote")
	local feeNoteIcon = e_recoverDeathWindow:rchild("feeNoteIcon")

	if feeConfig then
		dailyRate:show()
		dailyRate:setText(gameutil.formatThousands(feeConfig.extraCostPerDay))
		feeNote:setText(string.format(feeNote.baseText, gameutil.formatThousands(feeConfig.maxCost)))
		feeNote:show()
		feeNoteIcon:show()

		return
	end

	dailyRate:hide()
	feeNote:hide()
	feeNoteIcon:hide()
end

function _updateDaysSinceDeath(days)
	local daysSinceDeath = e_recoverDeathWindow:rchild("daysSinceDeath")
	local baseText = days == 1 and daysSinceDeath.baseTextSingular or daysSinceDeath.baseText

	daysSinceDeath:setText(string.format(baseText, days))
end

function _updateTaxPaid(taxPaid)
	local taxPaidHolder = e_recoverDeathWindow:rchild("taxPaidHolder")

	taxPaidHolder:setVisible(taxPaid > 0)
	taxPaidHolder:rchild("taxPaid"):setText(gameutil.formatThousands(taxPaid))
end

function _formatColoredSpan(colorAlias, text)
	return string.format("<span style=\"color:%s\">%s</span>", gameutil.colorToHtmlRGBA(colorAlias), text)
end

function _formatReceiveExpLine(colorAlias, text)
	return string.format("<div>%s</div>", _formatColoredSpan(colorAlias, text))
end

function _updateReceiveExp(selectedBless)
	if not selectedBless then
		e_receiveExp:hide()

		return
	end

	local info = selectedBless.blessInfo
	local lines = {}

	if info.regularExp > 0 then
		local regionName = selectedBless.recoverRegion and selectedBless.recoverRegion:ucwords()
		local baseText = regionName and e_receiveExp.baseTextRegularRegion or e_receiveExp.baseTextRegular
		local text = string.format(baseText, tr(math.floor(info.regularExp)), regionName)

		table.insert(lines, _formatReceiveExpLine("pallet-blue-idle", text))
	end

	if info.improvedExp > 0 then
		local text = string.format(e_receiveExp.baseTextImproved, tr(math.floor(info.improvedExp)))

		table.insert(lines, _formatReceiveExpLine("pallet-red-idle", text))
	end

	if table.empty(lines) then
		e_receiveExp:hide()

		return
	end

	e_receiveExp:setHTML(table.concat(lines, ""))
	e_receiveExp:show()
end

function _notifyRecoverAvailable(deathDate, shutdownId)
	if not deathDate or g_localPlayer:getLevel() < p_minLevelToNotify then
		return
	end

	if _isRecoverSeen(deathDate, shutdownId) or _isRecoverNotified(deathDate, shutdownId) then
		return
	end

	_markRecoverNotified(deathDate, shutdownId)

	local params = {
		temporary = true,
		type = "recover-death",
		title = tr("Fainted"),
		description = tr("Recover your experience now!")
	}
	local notification = modules.game_notification.addNotification(params.title, params.description, "xe485", 5000, openRecoverDeathWindow)

	notification.params = params
end

function _isRecoverNotified(deathDate, shutdownId)
	return g_settings.getString(_getLastNotifiedKey(), "") == _getRecoverDeathIdentifier(deathDate, shutdownId)
end

function _getRecoverDeathIdentifier(deathDate, shutdownId)
	return string.format("%d-%d", deathDate, shutdownId)
end

function _getLastNotifiedKey()
	return "recoverdeath-last-notified-" .. g_game.getCharacterName()
end

function _getRecoverSeenKey()
	return "recoverdeath-seen-" .. g_game.getCharacterName()
end

function _markRecoverSeen(deathDate, shutdownId)
	g_settings.set(_getRecoverSeenKey(), _getRecoverDeathIdentifier(deathDate, shutdownId))
end

function _markRecoverNotified(deathDate, shutdownId)
	g_settings.set(_getLastNotifiedKey(), _getRecoverDeathIdentifier(deathDate, shutdownId))
end

function _showBlessSuggestion()
	if g_localPlayer.bless.value ~= "none" then
		return
	end

	local function yesFunc()
		modules.game_shop.openInItem(tr("Bless"), "market")
	end

	local blessSuggestionText = tr("We noticed you are not blessed. We recommend getting a blessing to stay protected on your next faint. Do you want to buy now?")
	local msgBox = UIMessageBox.displayYesNoBox("MessageBox", "xf128", blessSuggestionText, yesFunc)

	msgBox:setDestroyOnLoseFocus(true)
end
