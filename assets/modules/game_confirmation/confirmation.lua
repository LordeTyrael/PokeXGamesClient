-- chunkname: @/assets/modules/game_confirmation/confirmation.klua

local p_opcode = AdditionalExtendedIds.Confirmation
local p_confirmations = {}
local CONFIRMATION_ACCEPT = -1
local CONFIRMATION_REJECT = -2

function init()
	e_styler = g_styler:fork("confirmation"):import("conversion"):import("choose_rewards")

	g_game.handleExtended(p_opcode, onReceiveOpCode)

	e_widgetGuarder = guarder.new()
	e_guarder = guarder.new(e_widgetGuarder)

	e_guarder:connect(g_game, "onGameEnd", offline)
	AntiBot.init()
end

function terminate()
	g_game.unhandleExtended(p_opcode, onReceiveOpCode)

	p_confirmations = {}

	e_guarder:destroy()
	AntiBot.terminate()
end

function offline()
	p_confirmations = {}

	e_widgetGuarder:releaseAll()
end

function onReceiveOpCode(params)
	local action = params.action

	if action == "confirmation-window" then
		parseConfirmationWindow(params.config)
	elseif action == "input-box-window" then
		parseInputBoxWindow(params.config)
	elseif action == "conversion" then
		parseConversionWindow(params.config)
	elseif action == "choose-rewards" then
		parseChooseRewardsWindow(params.config)
	elseif action == "antibot" then
		parseMinigame(params)
	elseif action == "minigame-result" then
		parseMinigameResult(params)
	end
end

function parseMinigame(params)
	AntiBot.onReceiveOpCode(params, params.minigame)
end

function parseMinigameResult(params)
	AntiBot.onReceiveResult(params, params.minigame)
end

function clearById(id, destroyWidget)
	e_widgetGuarder:release("confirmation-update-" .. id)
	e_widgetGuarder:release("confirmation-clear-" .. id)
	e_widgetGuarder:release("confirmation-time-to-confirm" .. id)

	local confirmation = p_confirmations[id]

	if not confirmation then
		return
	end

	if destroyWidget then
		e_widgetGuarder:release(confirmation)
	end

	p_confirmations[id] = nil
end

function _serializeInputs(id, results)
	local confirmation = p_confirmations[id]

	if not confirmation then
		return {}
	end

	local inputBox = confirmation
	local inputIds = inputBox.inputIds
	local data = {}

	for index, value in ipairs(results) do
		if type(value) == "table" then
			value = value.data or value.text
		end

		table.insert(data, {
			id = inputIds[index],
			value = value
		})
	end

	return data
end

function sendConfirmation(id, text)
	clearById(id, true)
	g_game.sendExtended(p_opcode, "callback", id, text)
end

function sendInputBoxResults(id, status, data)
	g_game.sendExtended(p_opcode, "input-box-results", id, status, data)
end

function sendConversion(id, amount)
	g_game.sendExtended(p_opcode, "conversion-result", id, amount)
end

function sendChooseReward(id, choices)
	g_game.sendExtended(p_opcode, "choose-reward-result", id, choices)
end

function parseInputBoxWindow(config)
	_destroyConfirmationWindows()

	local id = config.id
	local title = config.title

	local function onEnterFunction(...)
		local data = _serializeInputs(id, {
			...
		})

		sendInputBoxResults(id, true, data)
	end

	local function onEscapeFunction()
		sendInputBoxResults(id, false)
	end

	local inputBox = e_styler:createWidget("InputBox", g_gameRootPanel)

	inputBox:setText(title)
	inputBox:setCallbacks(onEnterFunction, onEscapeFunction)
	e_widgetGuarder:acquire(inputBox)
	connect(inputBox, "onDestroy", function()
		p_confirmations[id] = nil

		e_widgetGuarder:remove(inputBox)

		if inputBox.clockWidget then
			inputBox.clockWidget:destroy()
		end
	end)

	local time = config.time
	local timerEvent

	if time then
		local clockWidget = e_styler:createWidget("InputBoxConfirmationClock", g_gameRootPanel)

		clockWidget:addAnchor(AnchorEdge.Top, inputBox:getId(), AnchorEdge.Top)
		clockWidget:addAnchor(AnchorEdge.Right, inputBox:getId(), AnchorEdge.Right)
		clockWidget:on()

		inputBox.clockWidget = clockWidget
		timerEvent = {
			startedAt = g_clock.millis(),
			totalTime = time,
			clockWidget = clockWidget
		}

		connect(clockWidget, "onDestroy", function()
			timerEvent.clockWidget = nil
		end)
		e_widgetGuarder:recycleEvent("confirmation-update-" .. id, function()
			_updateTimer(timerEvent)
		end, 100)
		e_widgetGuarder:rescheduleEvent("confirmation-clear-" .. id, function()
			clearById(id, true)
		end, time)
	else
		local inputBoxGuarder = inputBox:createOrGetGuarder()

		inputBoxGuarder:connect(LocalPlayer, "onPositionChange", onEscapeFunction)
	end

	local inputs = config.inputs or {}

	for _, input in ipairs(inputs) do
		_parseInput(inputBox, input)
	end

	inputBox:display()

	inputBox.isInputBox = true
	p_confirmations[id] = inputBox

	if inputBox.clockWidget then
		inputBox.clockWidget:raise()
	end
end

function parseConversionWindow(config)
	_destroyConfirmationWindows()

	local id = config.id
	local conversion = config.conversion
	local windowId = string.format("conversion-window-%d", id)
	local conversionWindow = e_styler:createWidget("ConversionWindow", g_gameRootPanel, windowId)

	conversionWindow.confirmationId = id
	conversionWindow.conversionConfig = conversion

	e_widgetGuarder:reacquire(windowId, conversionWindow)

	local fromItemsPanel = conversionWindow:rchild("fromItems")

	for item in ivalues(conversion.from) do
		local itemWidget = e_styler:createWidget("ConversionItem", fromItemsPanel, string.format("conversion-from-item-%d", item.itemId))

		itemWidget:setItemId(item.itemId)
		itemWidget:setItemCount(item.amount)
	end

	local toItemsPanel = conversionWindow:rchild("toItems")

	for item in ivalues(conversion.to) do
		local itemWidget = e_styler:createWidget("ConversionItem", toItemsPanel, string.format("conversion-from-item-%d", item.itemId))

		itemWidget:setItemId(item.itemId)
		itemWidget:setItemCount(item.amount)
	end

	if conversion.max then
		local countSlider = conversionWindow:rchild("countSlider")

		countSlider:setMaximum(conversion.max)
	end

	conversionWindow:raiseActivate()
end

function parseChooseRewardsWindow(config)
	_destroyConfirmationWindows()

	local id = config.id
	local windowId = string.format("choose-reward-window-%d", id)
	local chooseRewardWindow = e_styler:createWidget("ChooseRewardsWindow", g_gameRootPanel, windowId)

	chooseRewardWindow:setText(config.title:ucnonspaces())

	chooseRewardWindow.confirmationId = id
	chooseRewardWindow.chooseReward = config.chooseReward
	chooseRewardWindow.reward = config.reward

	e_widgetGuarder:reacquire(windowId, chooseRewardWindow)
	_setupChooseReward(config.chooseReward, chooseRewardWindow)
	_setupReward(chooseRewardWindow)
end

function _setupChooseReward(rewards, parent)
	local optionsReward = parent:rchild("optionsReward")

	for reward in ivalues(rewards) do
		local optionsPanel = e_styler:createWidget("OptionsPanel", optionsReward)
		local optionsContent = optionsPanel:rchild("options")
		local chooseAmountLabel = optionsPanel:rchild("chooseAmount")

		if reward.chooseAmount > 1 then
			chooseAmountLabel:setText(string.format(tr("Choose %d rewards from the following:"), reward.chooseAmount))
		else
			chooseAmountLabel:setText(string.format(tr("Choose %d reward from the following:"), reward.chooseAmount))
		end

		optionsPanel.remainingChoices = reward.chooseAmount
		optionsPanel.defaultChoices = reward.chooseAmount
		optionsPanel.mainParent = parent

		for option in ivalues(reward.options) do
			local optionWidget = e_styler:createWidget("RewardOption", optionsContent)

			optionWidget.data = option

			if option.itemId then
				optionWidget:change()

				local itemWidget = optionWidget:rchild("item")

				itemWidget:setItemId(option.itemId)

				local amount = option.amount

				if amount and (amount[1] > 1 or amount[2] > 1) then
					if amount[1] == amount[2] then
						local realItem = itemWidget:getItem()

						if realItem:isStackable() then
							itemWidget:setItemCount(amount[1])
						else
							itemWidget:setOwnCount(amount[1])
						end
					else
						local amountStr = tr("The amount of this reward will vary between %s and %s.", amount[1], amount[2])

						option.tooltip = option.tooltip and string.format("%s\n%s", option.tooltip, amountStr) or amountStr
					end
				end

				optionWidget:rchild("name"):setText(option.name)
			elseif option.pokemonName then
				optionWidget:rchild("image"):setImageSource(gameutil.getPokeImage(option.pokemonId, option.shinyId))
				optionWidget:rchild("name"):setText(option.pokemonName:ucnonspaces())
			end

			if option.tooltip then
				local infoIcon = optionWidget:rchild("info")

				infoIcon:setTooltip(option.tooltip)
				infoIcon:show()
			end
		end
	end
end

function _setupReward(panel)
	local reward = panel.reward
	local fixedRewardsPanel = panel:rchild("fixedRewards")

	fixedRewardsPanel:destroyChildren()

	if reward.experience and reward.experience > 0 then
		local widget = e_styler:createWidget("FixedImageReward", fixedRewardsPanel)

		widget:setImageSource("/assets/images_ui/game/exp")
		widget:setTooltip(reward.experience)
	end

	if reward.nwExperience and reward.nwExperience > 0 then
		local widget = e_styler:createWidget("FixedImageReward", fixedRewardsPanel)

		widget:setImageSource("/assets/images_ui/game/expnw")
		widget:setTooltip(reward.nwExperience)
	end

	for rewardConfig in ivalues(_.append(reward.fixedRewards, reward.chanceRewards)) do
		if rewardConfig.pokemonId then
			local widget = e_styler:createWidget("FixedImageReward", fixedRewardsPanel)

			widget:setImageSource(gameutil.getPokeImage(rewardConfig.pokemonId, rewardConfig.shinyId))
			widget:setTooltip(rewardConfig.name:ucnonspaces())
		elseif rewardConfig.id then
			local widget = e_styler:createWidget("FixedItemReward", fixedRewardsPanel)

			widget:setItemId(rewardConfig.id)

			local amount = rewardConfig.amount

			if amount and amount[1] > 1 and amount[1] == amount[2] then
				local realItem = widget:getItem()

				if realItem:isStackable() then
					widget:setItemCount(amount[1])
				else
					widget:setOwnCount(amount[1])
				end
			end
		end
	end

	panel.choices = {}

	local optionsReward = panel:rchild("optionsReward")

	for i, child in ipairs(optionsReward:getChildren()) do
		for option in ivalues(child:rchild("options"):getChildren()) do
			if option:isChecked() then
				local data = option.data

				if not panel.choices[i] then
					panel.choices[i] = {}
				end

				table.insert(panel.choices[i], data.index)

				local widget

				if data.itemId then
					widget = e_styler:createWidget("FixedItemReward", fixedRewardsPanel)

					widget:setItemId(data.itemId)
				elseif data.pokemonName then
					widget = e_styler:createWidget("FixedImageReward", fixedRewardsPanel)

					widget:setImageSource(gameutil.getPokeImage(data.pokemonId, data.shinyId))
					widget:setTooltip(data.pokemonName:ucnonspaces())
				end

				if widget then
					widget.sortIndex = i

					local amount = data.amount

					if amount and amount[1] > 1 and amount[1] == amount[2] then
						local realItem = widget:getItem()

						if realItem:isStackable() then
							widget:setItemCount(amount[1])
						else
							widget:setOwnCount(amount[1])
						end
					end
				end
			end
		end
	end

	fixedRewardsPanel:sort(SortOrder.Ascending, function(a, b)
		if not a.sortIndex or not b.sortIndex then
			return a.sortIndex
		end

		return a.sortIndex < b.sortIndex
	end)

	local rewardsCount = fixedRewardsPanel:getChildCount()

	panel:rchild("receiveLabel"):setVisible(rewardsCount > 0)
	panel:rchild("italicLabel"):setVisible(not (rewardsCount > 0))

	local layout = fixedRewardsPanel:getLayout()

	if rewardsCount > 7 then
		layout:setAlign(AlignmentFlag.Left)
	else
		layout:setAlign(AlignmentFlag.Center)
	end
end

function _parseInput(inputBox, input)
	local inputType = input.type

	if not inputType then
		return
	end

	local inputWidget, inputWidgets

	if inputType == "line-edit" then
		inputWidget = inputBox:addLineEdit(input.label, input.defaultValue or "", input.maxLength)

		if input.textHidden then
			inputWidget:setTextHidden(true)
		end
	elseif inputType == "text-edit" then
		inputWidget = inputBox:addTextEdit(input.label, input.defaultValue or "", input.maxLength, input.visibleLines)
	elseif inputType == "check-box" then
		inputWidget = inputBox:addCheckBox(input.label, input.checked)
	elseif inputType == "check-boxes" then
		inputWidgets = inputBox:addScrollableCheckBoxes(input.boxes)
	elseif inputType == "combo-box" then
		local options = {}
		local index = 1

		for option in ivalues(input.options) do
			options[index] = {
				option.text,
				option.data
			}
			index = index + 1
		end

		inputWidget = inputBox:addComboBox(input.label, options)
	elseif inputType == "spin-box" then
		inputWidget = inputBox:addSpinBox(input.label, input.min, input.max, input.value, input.step)
	elseif inputType == "label" then
		inputWidget = inputBox:addLabel(input.label)
	else
		print("unhandle input type: " .. tostring(inputType))

		return
	end

	if inputWidgets then
		for index, widget in ipairs(inputWidgets) do
			widget:setId(input.id .. index)

			inputBox.inputIds = inputBox.inputIds or {}

			table.insert(inputBox.inputIds, input.id .. index)
		end
	else
		inputWidget:setId(input.id)

		inputBox.inputIds = inputBox.inputIds or {}

		table.insert(inputBox.inputIds, input.id)
	end
end

function parseConfirmationWindow(config)
	if not config.stackable then
		_destroyConfirmationWindows()
	end

	local id = config.id

	local function onEnterFunction()
		sendConfirmation(id, CONFIRMATION_ACCEPT)

		return true
	end

	local function onEscapeFunction()
		sendConfirmation(id, CONFIRMATION_REJECT)
	end

	local messageBox = e_styler:createWidget("ConfirmationMessageBox", g_gameRootPanel, "confirmation-" .. id)

	messageBox:setText(config.message)

	local idealWidth = messageBox:getPaddingLeft() + messageBox:getPaddingRight()
	local delayedButtons = {}
	local timeToConfirm = config.timeToConfirm and config.timeToConfirm > 0 and config.timeToConfirm

	for index, btn in ipairs(config.buttons) do
		local isLastButton = index == #config.buttons
		local text = isLastButton and btn.text or timeToConfirm or btn.text
		local button = messageBox:addButton(text, function()
			sendConfirmation(id, index)
		end, index ~= #config.buttons and "MessageBoxButtonMain" or "MessageBoxButton")

		idealWidth = idealWidth + button:getWidth()

		if timeToConfirm and not isLastButton then
			table.insert(delayedButtons, {
				widget = button,
				text = btn.text,
				time = timeToConfirm - 1
			})
			button:disable()
		end
	end

	if timeToConfirm then
		e_widgetGuarder:recycleEvent("confirmation-time-to-confirm" .. id, function()
			local needRelease

			for _, button in ipairs(delayedButtons) do
				if button.time <= 0 then
					button.widget:setText(button.text)
					button.widget:enable()

					needRelease = true
				else
					button.widget:setText(button.time)

					button.time = button.time - 1
				end
			end

			if needRelease then
				e_widgetGuarder:release("confirmation-time-to-confirm" .. id)
				connect(messageBox, "onEnter", onEnterFunction)
			end
		end, 1000)
	else
		connect(messageBox, "onEnter", onEnterFunction)
	end

	idealWidth = idealWidth + (#config.buttons - 1) * messageBox:getLayout():getSpacing()
	idealWidth = math.max(messageBox:getTextSize(true).width, idealWidth)

	connect(messageBox, "onEscape", onEscapeFunction)
	connect(messageBox, "onDestroy", function(self)
		if self.clockWidget then
			self.clockWidget:destroy()
		end
	end)
	e_widgetGuarder:acquire(messageBox)

	local time = config.time

	if time then
		local clockWidget = e_styler:createWidget("ConfirmationClock", g_gameRootPanel, "clock-widget-" .. id)

		clockWidget:addAnchor(AnchorEdge.VerticalCenter, messageBox:getId(), AnchorEdge.VerticalCenter)
		clockWidget:addAnchor(AnchorEdge.Left, messageBox:getId(), AnchorEdge.Left)
		clockWidget:on()

		messageBox.clockWidget = clockWidget

		local timerEvent = {
			startedAt = g_clock.millis(),
			totalTime = time,
			clockWidget = clockWidget
		}

		connect(clockWidget, "onDestroy", function()
			timerEvent.clockWidget = nil
		end)
		e_widgetGuarder:recycleEvent("confirmation-update-" .. id, function()
			_updateTimer(timerEvent)
		end, 100)
		e_widgetGuarder:rescheduleEvent("confirmation-clear-" .. id, function()
			clearById(id, true)
		end, time)
	else
		local messageBoxGuarder = messageBox:createOrGetGuarder()

		messageBoxGuarder:connect(LocalPlayer, "onPositionChange", onEscapeFunction)
		messageBox:setTextPaddingLeft(dpunittopixels("40sp"))
	end

	messageBox:applyTransition("width", idealWidth, "200ms")
	messageBox:applyTransition("height", messageBox:getTextSize(true).height, "200ms")
	messageBox:on()
	messageBox:focus()
	messageBox:raise()

	messageBox.isConfirmationWindow = true
	messageBox.stackable = config.stackable
	p_confirmations[id] = messageBox

	if messageBox.clockWidget then
		messageBox.clockWidget:raise()
	end
end

function _updateTimer(timerEvent)
	if not timerEvent.clockWidget then
		return
	end

	local progress = timerEvent.clockWidget:child("timeConfirmation")
	local percent = 100 - (g_clock.millis() - timerEvent.startedAt) / timerEvent.totalTime * 100

	progress:setPercent(percent)
end

function _destroyConfirmationWindows()
	for id, messageBox in pairs(p_confirmations) do
		if messageBox.isInputBox then
			sendInputBoxResults(id, false)
		elseif messageBox.isConfirmationWindow and not messageBox.stackable then
			sendConfirmation(id, CONFIRMATION_REJECT)
		end
	end
end

function onConversionConfirm(self)
	local countSlider = self:rchild("countSlider")
	local amount = countSlider:getValue()

	sendConversion(self.confirmationId, amount)
	e_widgetGuarder:release(self:getId())
end

function onConversionCancel(self)
	sendConversion(self.confirmationId, 0)
	e_widgetGuarder:release(self:getId())
end

function onConversionChangeCountSlider(self, value)
	local conversionWindow = self:getParent():getParent()
	local conversion = conversionWindow.conversionConfig
	local fromItemsPanel = conversionWindow:rchild("fromItems")

	for index, itemWidget in ipairs(fromItemsPanel:getChildren()) do
		local conversionBaseAmount = conversion.from[index].amount

		itemWidget:setItemCount(conversionBaseAmount * value)
	end

	local toItemsPanel = conversionWindow:rchild("toItems")

	for index, itemWidget in ipairs(toItemsPanel:getChildren()) do
		local conversionBaseAmount = conversion.to[index].amount

		itemWidget:setItemCount(conversionBaseAmount * value)
	end
end

function onChooseRewardConfirm(self)
	local content = self:rchild("optionsReward")

	for i, child in ipairs(content:getChildren()) do
		if child.remainingChoices > 0 then
			g_game.displayErrorBox(tr("Please select all the rewards before confirming."), true)

			return
		end
	end

	local function yesFunc()
		sendChooseReward(self.confirmationId, self.choices)
		e_widgetGuarder:release(self:getId())
	end

	local rewardNames = {}

	for i, reward in ipairs(self.choices) do
		for _, index in ipairs(reward) do
			local option = self.chooseReward[i].options[index]
			local name = option.name or option.pokemonName

			if name then
				table.insert(rewardNames, name)
			end
		end
	end

	local msg

	if table.size(rewardNames) == 1 then
		msg = tr("You chose: %s. Are you sure you want to confirm your choice?", rewardNames[1]:ucnonspaces())
	else
		msg = tr("You chose: %s. Are you sure you want to confirm your choices?", string.formatStrings(rewardNames, tr("and"), string.ucnonspaces))
	end

	g_game.displayYesNoBox(msg, yesFunc, nil, true, nil, nil, nil, 3)
end

function onChooseRewardsCancel(self)
	sendChooseReward(self.confirmationId, {})
	e_widgetGuarder:release(self:getId())
end

function chooseOption(self)
	local optionsPanel = self:getParent():getParent()
	local optionsContent = optionsPanel:rchild("options")

	optionsContent:recursiveForwardTransitions()

	local mainParent = optionsPanel.mainParent

	if self:isChecked() then
		optionsPanel.remainingChoices = optionsPanel.remainingChoices + 1

		self:uncheck()
		mainParent:rchild("confirm"):disable()
		_setupReward(mainParent)

		return
	end

	if optionsPanel.defaultChoices == 1 then
		for child in ivalues(optionsContent:getChildren()) do
			child:uncheck()
		end

		self:check()

		optionsPanel.remainingChoices = 0
	elseif optionsPanel.remainingChoices > 0 then
		optionsPanel.remainingChoices = optionsPanel.remainingChoices - 1

		self:check()
	else
		for child in ivalues(optionsContent:getChildren()) do
			if child:isChecked() then
				optionsContent:ensureChildVisible(child)
				child:on()
				child:off()
			end
		end
	end

	mainParent:rchild("confirm"):enable()

	for child in ivalues(mainParent:rchild("optionsReward"):getChildren()) do
		if child.remainingChoices > 0 then
			mainParent:rchild("confirm"):disable()

			break
		end
	end

	_setupReward(mainParent)
end
