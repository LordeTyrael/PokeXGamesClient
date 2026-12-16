-- chunkname: @/assets/modules/game_trainer_customization/outfits.klua

Outfit = {}

local _buildOutfitList, _buildGenderCatalog, _sortOutfits, _addGroupOutfit, _addUnlockedType, _updateFavoriteOutfits, _updateOutfitBonusFilter, _findOutfit, _findGenderCounterpart, _findFavoriteOutfit, _isSameOutfit, _hasOutfitBonus, _getOutfitBonuses, _getBonusesItemId, _formatBonusTooltip, _getOutfitGender, _getShownGender, _getShownCatalog, _getSelectedOutfit, _onChangeSelectedAddon, _onChangeSelectedColor, _onChangeSelectedCategory, _updatePreview, _updatePreviewFavorite, _updatePreviewBonuses, _updateStage, _updateAddons, _setOutfitColors, _copyCurrentColors, _selectColorBox, _loadFavorites, _saveFavorites, _onChangeFavorites, _updateConfirmButton, _showOutfit, _updateCardBonus, _getDisplayOutfit, p_receivedOutfits, p_genderCatalogs, p_currentOutfitColors, p_tauntEvent, p_baseOutfit, p_baseGender, p_addonRadioGroup, p_categoryRadioGroup, p_colorRadioGroup

function Outfit.init()
	e_currentOutfit = e_currentOutfitPanel:getChildById("outfit")
	e_currentOutfitName = e_currentOutfitPanel:getChildById("name")
	e_searchWidget = e_outfitToolbar:getChildById("search")

	initGrid(e_outfitsGrid, e_outfitsPageNav, e_toggleFavorites, e_outfitsFavoritesHint)

	p_colorRadioGroup = UIRadioGroup.create()

	for colorId = 0, OUTFIT_COLOR_COUNT - 1 do
		local colorBox = e_styler:createWidget("OutfitColorBox", e_colorBoxPanel)

		colorBox:setBackgroundColor(getOufitColor(colorId))

		colorBox.colorId = colorId

		p_colorRadioGroup:addWidget(colorBox)
	end

	p_categoryRadioGroup = UIRadioGroup.create()

	for _, child in ipairs(e_categoriesPanel:getChildren()) do
		p_categoryRadioGroup:addWidget(child)
	end

	p_addonRadioGroup = UIRadioGroup.create()

	e_guarder:connect(p_categoryRadioGroup, "onSelectionChange", _onChangeSelectedCategory)
	e_guarder:connect(p_colorRadioGroup, "onSelectionChange", _onChangeSelectedColor)
	e_guarder:connect(p_addonRadioGroup, "onSelectionChange", _onChangeSelectedAddon)
	e_guarder:connect(g_game, "onGameStart", _loadFavorites)
	e_copyTableButton:setVisible(gameutil.isDevServer())

	if g_game.isOnline() then
		_loadFavorites()
	end
end

function Outfit.parseOutfitList(params)
	local first = params.first

	if first then
		p_receivedOutfits = {}
		p_baseOutfit = params.outfit
	end

	local outfitList = params.outfitList

	for _, outfit in ipairs(outfitList) do
		outfit.outfit = {
			type = outfit.outfit
		}

		for _, bonus in ipairs(outfit.bonuses or {}) do
			bonus.endTime = g_clock.seconds() + bonus.remainingSeconds
		end

		table.insert(p_receivedOutfits, outfit)
	end

	local last = params.last

	if last then
		p_baseGender = params.gender

		_buildOutfitList()
		Outfit.open()
	end
end

function Outfit.open(lookType)
	local focusedType = lookType or p_baseOutfit.type

	e_genderFilter:setOn(_getOutfitGender(focusedType) == Gender.Female)
	e_searchWidget:clearText()
	_showOutfit(focusedType)
	e_searchWidget:unfocus()
end

function Outfit.getCollection(categoryId, name)
	local unlockedCount = 0
	local totalCount = 0
	local catalog = p_genderCatalogs[p_baseGender]

	for _, outfitInfo in ipairs(catalog.list) do
		local group = outfitInfo.groupId and catalog.groups[outfitInfo.groupId]

		for _, outfit in ipairs(group and group.outfits or {
			outfitInfo
		}) do
			if not outfit.originalLooktype then
				totalCount = totalCount + 1

				if outfit.unlocked ~= false then
					unlockedCount = unlockedCount + 1
				end
			end
		end
	end

	return {
		categoryId = categoryId,
		type = CollectionType.Outfits,
		name = name,
		icon = {
			equipped = true,
			outfit = table.copy(p_baseOutfit)
		},
		unlockedCount = unlockedCount,
		totalCount = totalCount
	}
end

function Outfit.getAppliedOutfit(lookTypes)
	local outfit = table.copy(p_baseOutfit)

	outfit.type = p_baseGender == Gender.Female and lookTypes.female or lookTypes.male

	return outfit
end

function Outfit.doExecuteOutfitTaunt(lookType, frames)
	Outfit.resetTauntEvent()

	local tauntFunc
	local outfit = e_currentOutfit:getOutfit()

	e_tauntButton:disable()

	local exactSize = e_currentOutfit:getExactSize()

	for i = 1, #frames do
		outfit.type = frames[i].lookType

		e_currentOutfit:setOutfit(outfit)

		exactSize = math.max(exactSize, e_currentOutfit:getExactSize())
	end

	outfit.type = lookType

	e_currentOutfit:setOutfit(outfit)
	e_currentOutfit:setExactSize(exactSize)

	local currentFrame = 0

	function tauntFunc()
		outfit = e_currentOutfit:getOutfit()
		currentFrame = currentFrame + 1

		if currentFrame > #frames then
			outfit.type = lookType

			e_currentOutfit:setOutfit(outfit)
			Outfit.resetTauntEvent()
		else
			outfit.type = frames[currentFrame].lookType

			e_currentOutfit:setOutfit(outfit)
			e_currentOutfit:setExactSize(exactSize)
			e_currentOutfit:uncheck()

			if frames[currentFrame].finishRandomFrame then
				e_currentOutfit:check()
			end

			p_tauntEvent = g_eventDispatcher.schedule(tauntFunc, frames[currentFrame].during)
		end
	end

	tauntFunc()
end

function Outfit.resetTauntEvent()
	e_tauntButton:setEnabled(true)

	if p_tauntEvent then
		g_eventDispatcher.cancel(p_tauntEvent)

		p_tauntEvent = nil
	end
end

function Outfit.randomizeMainOutfitClothColors()
	local colors = {}

	for i = 1, #p_currentOutfitColors do
		colors[i] = math.random(1, OUTFIT_COLOR_COUNT - 1)
	end

	_setOutfitColors(colors)

	for i, child in ipairs(e_categoriesPanel:getChildren()) do
		if child:isChecked() then
			local colorBox = e_colorBoxPanel:getChildByIndex(p_currentOutfitColors[i])

			p_colorRadioGroup:selectWidget(colorBox)
		end
	end
end

function Outfit.confirmOutfit()
	local outfit = _getSelectedOutfit()
	local shownGender = _getShownGender()

	if shownGender ~= p_baseGender then
		g_game.sendExtended(e_opcode, "changeSex", {
			gender = shownGender,
			outfit = outfit
		})

		return
	end

	g_game.changeOutfit(outfit)

	p_baseOutfit = outfit

	_updateConfirmButton()
end

function Outfit.hasPendingOutfit()
	if e_currentOutfit.info.unlocked == false then
		return false
	end

	if _getShownGender() ~= p_baseGender then
		return true
	end

	return not _isSameOutfit(_getSelectedOutfit(), p_baseOutfit)
end

function Outfit.isBaseGender(gender)
	return gender == p_baseGender
end

function Outfit.updateBase(gender, outfit)
	p_baseGender = gender
	p_baseOutfit = outfit

	_updateConfirmButton()
end

function Outfit.toggleFilter(button)
	button:setOn(not button:isOn())
	reloadGrid(e_outfitsGrid)
end

function Outfit.toggleGender(button)
	button:setOn(not button:isOn())
	selectGridEntry(e_outfitsGrid, _findGenderCounterpart(_getShownCatalog(), e_outfitsGrid.selectedEntry))
end

function Outfit.toggleFavoriteOutfit()
	local outfit = _getSelectedOutfit()
	local favorite = _findFavoriteOutfit(outfit)

	if favorite then
		table.removevalue(g_localPlayer.favoriteOutfitList, favorite)
	else
		local newInfo = table.copy(e_currentOutfit.info)

		newInfo.outfit = {
			type = outfit.type,
			head = outfit.head,
			body = outfit.body,
			legs = outfit.legs,
			feet = outfit.feet
		}
		newInfo.groupId = nil

		table.insert(g_localPlayer.favoriteOutfitList, newInfo)
	end

	_onChangeFavorites()
end

function Outfit.removeFavorite(card)
	local function yesFunc()
		table.removevalue(g_localPlayer.favoriteOutfitList, card.entry)
		_onChangeFavorites()
	end

	local msgBox = UIMessageBox.displayYesNoBox("MessageBox", "xf128", card.removeFavoriteText, yesFunc)

	msgBox:setDestroyOnLoseFocus(true)
end

function Outfit.copyOutfitTable()
	local outfit = e_currentOutfit:getOutfit()
	local outfitColors = string.format("{ lookType = %d, lookHead = %d, lookBody = %d, lookLegs = %d, lookFeet = %d }", outfit.type, outfit.head, outfit.body, outfit.legs, outfit.feet)

	g_window.setClipboardText(outfitColors)
end

function Outfit.onSearchTextChange()
	reloadGrid(e_outfitsGrid)
end

function Outfit.onChangeSelectedOutfit(outfitInfo)
	local group = outfitInfo and outfitInfo.groupId and _getShownCatalog().groups[outfitInfo.groupId]
	local isGroup = group ~= nil and #group.outfits > 1

	e_addonsContentPanel:setVisible(isGroup)

	if isGroup then
		e_currentOutfitPanel:change()
		_updateAddons(group.outfits)

		return
	end

	e_currentOutfitPanel:unchange()
	Outfit.resetTauntEvent()

	if outfitInfo then
		_updatePreview(outfitInfo)
	end
end

function Outfit.createCard(grid, outfitInfo)
	local card = e_styler:createWidget("OutfitSelectorPanel", grid)

	card:setTooltip(outfitInfo.name:ucnonspaces())

	local displayOutfit = _getDisplayOutfit(outfitInfo)

	card:getChildById("outfit"):setOutfit(displayOutfit)
	card:setOn(outfitInfo.unlocked == false)
	updateCardLock(card, outfitInfo.shopInfo)
	_updateCardBonus(card, outfitInfo)

	if e_toggleFavorites:isOn() then
		card:change()
	end

	return card
end

function Outfit.getShownOutfits()
	local catalog = _getShownCatalog()
	local outfits = e_toggleFavorites:isOn() and catalog.favorites or catalog.list
	local searchText = e_searchWidget:getText():utf8lower()
	local isOutfitBonusFilterOn = e_outfitBonusFilter:isOn()

	if searchText == "" and not isOutfitBonusFilterOn then
		return outfits
	end

	local shownOutfits = {}

	for _, outfitInfo in ipairs(outfits) do
		local isSearchMatch = (outfitInfo.search or outfitInfo.name):utf8lower():find(searchText, 1, true)

		if isSearchMatch and (not isOutfitBonusFilterOn or _hasOutfitBonus(catalog, outfitInfo.outfit.type)) then
			table.insert(shownOutfits, outfitInfo)
		end
	end

	return shownOutfits
end

function _buildOutfitList()
	local outfits = _sortOutfits(p_receivedOutfits)

	p_receivedOutfits = nil
	p_genderCatalogs = {
		[Gender.Male] = _buildGenderCatalog(outfits, Gender.Male),
		[Gender.Female] = _buildGenderCatalog(outfits, Gender.Female)
	}

	_updateFavoriteOutfits()
	_updateOutfitBonusFilter()
end

function _buildGenderCatalog(outfits, gender)
	local catalog = {
		list = {},
		groups = {},
		unlockedTypes = {},
		bonuses = {}
	}

	for _, outfit in ipairs(outfits) do
		if outfit.gender == nil or outfit.gender == gender then
			catalog.bonuses[outfit.outfit.type] = outfit.bonuses

			if outfit.groupId then
				_addGroupOutfit(catalog, outfit)
			else
				table.insert(catalog.list, outfit)
				_addUnlockedType(catalog, outfit)
			end
		end
	end

	for _, group in pairs(catalog.groups) do
		local names = {}
		local bonuses

		for _, outfit in ipairs(group.outfits) do
			table.insert(names, outfit.name)

			bonuses = bonuses or catalog.bonuses[outfit.outfit.type]
		end

		group.entry.search = table.concat(names, "-")

		for _, outfit in ipairs(group.outfits) do
			catalog.bonuses[outfit.outfit.type] = bonuses
		end
	end

	return catalog
end

function _sortOutfits(outfits)
	local unlocked = {}
	local inShop = {}
	local locked = {}

	for _, outfit in ipairs(outfits) do
		if outfit.unlocked ~= false then
			table.insert(unlocked, outfit)
		elseif outfit.shopInfo and outfit.shopInfo.available then
			table.insert(inShop, outfit)
		else
			table.insert(locked, outfit)
		end
	end

	table.insertTable(unlocked, inShop)
	table.insertTable(unlocked, locked)

	return unlocked
end

function _addGroupOutfit(catalog, outfit)
	local group = catalog.groups[outfit.groupId]

	if not group then
		local entry = {
			outfit = {
				type = outfit.outfit.type
			},
			name = outfit.name,
			groupId = outfit.groupId,
			unlocked = outfit.unlocked,
			shopInfo = outfit.shopInfo
		}

		group = {
			entry = entry,
			outfits = {}
		}
		catalog.groups[outfit.groupId] = group

		table.insert(catalog.list, entry)
	end

	table.insert(group.outfits, outfit)
	_addUnlockedType(catalog, outfit)

	if outfit.tauntLooktype then
		local tauntOutfit = table.recursivecopy(outfit)

		tauntOutfit.outfit.type = outfit.tauntLooktype
		tauntOutfit.originalLooktype = outfit.outfit.type
		tauntOutfit.tauntInfo = outfit.tauntFrames

		if outfit.tauntUnlocked ~= nil then
			tauntOutfit.unlocked = outfit.tauntUnlocked
		end

		table.insert(group.outfits, tauntOutfit)
		_addUnlockedType(catalog, tauntOutfit)
	end
end

function _addUnlockedType(catalog, outfit)
	if outfit.unlocked ~= false then
		catalog.unlockedTypes[outfit.outfit.type] = true
	end
end

function _updateFavoriteOutfits()
	for _, catalog in pairs(p_genderCatalogs) do
		catalog.favorites = {}

		for _, favorite in ipairs(g_localPlayer.favoriteOutfitList) do
			if catalog.unlockedTypes[favorite.outfit.type] then
				table.insert(catalog.favorites, favorite)
			end
		end
	end
end

function _updateOutfitBonusFilter()
	local bonuses = {}

	for _, catalog in pairs(p_genderCatalogs) do
		for _, outfitBonuses in pairs(catalog.bonuses) do
			for _, bonus in ipairs(outfitBonuses) do
				table.insert(bonuses, bonus)
			end
		end
	end

	local hasOutfitBonus = not table.empty(bonuses)

	e_outfitBonusFilter:setVisible(hasOutfitBonus)

	if not hasOutfitBonus then
		e_outfitBonusFilter:setOn(false)

		return
	end

	local itemId = _getBonusesItemId(bonuses)

	e_outfitBonusFilter:getChildById("icon"):setItemId(itemId)
end

function _findOutfit(catalog, lookType)
	for _, outfitInfo in ipairs(catalog.list) do
		if not outfitInfo.groupId and outfitInfo.outfit.type == lookType then
			return outfitInfo, outfitInfo
		end
	end

	for _, group in pairs(catalog.groups) do
		for _, outfitInfo in ipairs(group.outfits) do
			if outfitInfo.outfit.type == lookType then
				return outfitInfo, group.entry
			end
		end
	end
end

function _findGenderCounterpart(catalog, entry)
	if table.find(catalog.list, entry) then
		return entry
	end

	local counterpart = entry and table.findbyfield(catalog.list, "name", entry.name)

	if counterpart then
		return counterpart
	end

	local _, baseEntry = _findOutfit(catalog, p_baseOutfit.type)

	return baseEntry or catalog.list[1]
end

function _findFavoriteOutfit(outfit)
	for _, favorite in ipairs(g_localPlayer.favoriteOutfitList) do
		if _isSameOutfit(favorite.outfit, outfit) then
			return favorite
		end
	end
end

function _isSameOutfit(outfit, otherOutfit)
	return outfit.type == otherOutfit.type and outfit.head == otherOutfit.head and outfit.body == otherOutfit.body and outfit.legs == otherOutfit.legs and outfit.feet == otherOutfit.feet
end

function _hasOutfitBonus(catalog, lookType)
	return catalog.bonuses[lookType] ~= nil
end

function _getOutfitBonuses(catalog, lookType)
	return catalog.bonuses[lookType] or {}
end

function _getBonusesItemId(bonuses)
	local bonusType = bonuses[1].type

	for _, bonus in ipairs(bonuses) do
		if bonus.type ~= bonusType then
			return MULTIPLE_OUTFIT_BONUSES_ITEM_ID
		end
	end

	return ConfigByOutfitBonusType[bonusType].itemId
end

function _formatBonusTooltip(bonuses)
	local bonusTexts = {}

	for _, bonus in ipairs(bonuses) do
		local bonusText = string.format(ConfigByOutfitBonusType[bonus.type].text, bonus.value)

		table.insert(bonusTexts, string.format("<highlight>%s</highlight>", bonusText))
	end

	local text = string.format(e_outfitBonusList.baseTextTooltip, string.formatStrings(bonusTexts))

	return string.format("<span style=\"display:inline-block;text-align:center\">%s</span>", text)
end

function _getOutfitGender(lookType)
	if _findOutfit(p_genderCatalogs[p_baseGender], lookType) then
		return p_baseGender
	end

	local otherGender = p_baseGender == Gender.Male and Gender.Female or Gender.Male

	return _findOutfit(p_genderCatalogs[otherGender], lookType) and otherGender or p_baseGender
end

function _getShownGender()
	return e_genderFilter:isOn() and Gender.Female or Gender.Male
end

function _getShownCatalog()
	return p_genderCatalogs[_getShownGender()]
end

function _getSelectedOutfit()
	local outfit = e_currentOutfit:getOutfit()

	if not e_tauntButton:isEnabled() then
		outfit.type = e_tauntButton.lookType
	end

	return outfit
end

function _onChangeSelectedAddon(radioGroup, widget)
	Outfit.resetTauntEvent()

	if widget then
		_updatePreview(widget.entry)
	end
end

function _onChangeSelectedColor(radioGroup, currentColorBox, previousColorBox)
	if not currentColorBox then
		return
	end

	local categoryWidget = p_categoryRadioGroup:getSelectedWidget()

	p_currentOutfitColors[categoryWidget.categoryId] = currentColorBox.colorId

	local color = getOufitColor(currentColorBox.colorId)

	categoryWidget:setIconColor(color)

	local mainOutfit = e_currentOutfit:getOutfit()

	_copyCurrentColors(mainOutfit)
	e_currentOutfit:setOutfit(mainOutfit, true)

	for _, card in ipairs(e_outfitsGrid:getChildren()) do
		card:getChildById("outfit"):setOutfit(_getDisplayOutfit(card.entry))
	end

	for _, widget in ipairs(e_addonsPanel:getChildren()) do
		widget:getChildById("outfit"):setOutfit(_getDisplayOutfit(widget.entry))
	end

	_updatePreviewFavorite(e_currentOutfit.info)
	_updateConfirmButton()
end

function _onChangeSelectedCategory(radioGroup, currentCategory, previousCategory)
	if not currentCategory then
		return
	end

	_selectColorBox(p_currentOutfitColors[currentCategory.categoryId])
end

function _updatePreview(outfitInfo)
	_updateStage(outfitInfo, _getDisplayOutfit(outfitInfo))
	_updatePreviewFavorite(outfitInfo)
	_updateConfirmButton()
	updateShopLink(e_outfitShopLink, outfitInfo.unlocked == false and outfitInfo.shopInfo or nil)
end

function _updatePreviewFavorite(outfitInfo)
	local isFavorite = _findFavoriteOutfit(_getSelectedOutfit()) ~= nil

	updatePreviewFavorite(e_outfitFavoriteButton, outfitInfo.unlocked ~= false, isFavorite)
end

function _updatePreviewBonuses(lookType)
	for _, bonusWidget in ipairs(e_outfitBonusList:getChildren()) do
		if bonusWidget ~= e_outfitBonusEvent then
			bonusWidget:destroy()
		end
	end

	local catalog = _getShownCatalog()
	local bonuses = _getOutfitBonuses(catalog, lookType)
	local endTime

	for index, bonus in ipairs(bonuses) do
		local config = ConfigByOutfitBonusType[bonus.type]
		local tooltip = _formatBonusTooltip({
			bonus
		})
		local bonusWidget = e_styler:createWidget("OutfitBonusWidget", e_outfitBonusList)

		e_outfitBonusList:moveChildToIndex(bonusWidget, index)
		bonusWidget:getChildById("icon"):setItemId(config.itemId)
		bonusWidget:getChildById("text"):setText(string.format(config.valueText, bonus.value))
		bonusWidget:setTooltip(tooltip)

		endTime = math.min(endTime or bonus.endTime, bonus.endTime)
	end

	if endTime then
		local remainingSeconds = endTime - g_clock.seconds()
		local remainingTime = gameutil.convertTime(remainingSeconds)

		e_outfitBonusEvent:setText(gameutil.convertTimeMillis(remainingSeconds * 1000))
		e_outfitBonusEvent:setTooltip(string.format(e_outfitBonusEvent.baseTextTooltip, remainingTime))
	end

	e_outfitBonusEvent:setVisible(endTime ~= nil)
	e_outfitBonusPanel:setCustomState("hasBonus", not table.empty(bonuses))
end

function _updateStage(outfitInfo, outfit)
	e_currentOutfit:setOutfit(outfit)

	e_currentOutfit.info = outfitInfo

	e_currentOutfitName:setText(outfitInfo.name:ucnonspaces())
	_setOutfitColors({
		outfit.head,
		outfit.body,
		outfit.legs,
		outfit.feet
	})

	local category = p_categoryRadioGroup:getSelectedWidget()

	if category then
		_selectColorBox(p_currentOutfitColors[category.categoryId])
	end

	local frames = outfitInfo.tauntInfo

	e_tauntButton:uncheck()

	if not table.empty(frames) then
		e_tauntButton:setVisible(true)

		e_tauntButton.lookType = outfit.type
		e_tauntButton.frames = frames

		e_randomTauntInfo:setVisible(table.findbyfield(frames, "finishRandomFrame", true) ~= nil)
	else
		e_tauntButton:setVisible(false)
		e_randomTauntInfo:setVisible(false)
	end

	_updatePreviewBonuses(outfit.type)
end

function _updateAddons(outfits)
	e_addonsPanel:destroyChildren()
	p_addonRadioGroup:removeWidgets()

	local previewType = e_currentOutfit:getOutfit().type
	local widgetToSelect

	for _, outfitInfo in ipairs(outfits) do
		local widget = e_styler:createWidget("AddonSelectorWidget", e_addonsPanel)

		widget.entry = outfitInfo

		widget:setTooltip(outfitInfo.name:ucnonspaces())

		local displayOutfit = _getDisplayOutfit(outfitInfo)

		widget:getChildById("outfit"):setOutfit(displayOutfit)
		widget:setOn(outfitInfo.unlocked == false)
		updateCardLock(widget, outfitInfo.shopInfo)
		p_addonRadioGroup:addWidget(widget)

		if outfitInfo.outfit.type == previewType or not widgetToSelect and outfitInfo.outfit.type == p_baseOutfit.type then
			widgetToSelect = widget
		end
	end

	p_addonRadioGroup:selectWidget(widgetToSelect or p_addonRadioGroup:getFirstWidget())
end

function _setOutfitColors(colors)
	p_currentOutfitColors = colors

	for i, color in ipairs(colors) do
		e_categoriesPanel:getChildByIndex(i):setIconColor(getOufitColor(color))
	end
end

function _copyCurrentColors(outfit)
	outfit.head = p_currentOutfitColors[1]
	outfit.body = p_currentOutfitColors[2]
	outfit.legs = p_currentOutfitColors[3]
	outfit.feet = p_currentOutfitColors[4]
end

function _selectColorBox(colorId)
	p_colorRadioGroup:selectWidget(e_colorBoxPanel:getChildByIndex(colorId + 1))
end

function _loadFavorites()
	if not g_account then
		return
	end

	local list = g_settings.getTable(FAVORITE_OUTFITS_SETTING .. g_account:getSettingsHash())

	list = list or g_settings.getTable(LEGACY_FAVORITE_OUTFITS_SETTING)
	g_localPlayer.favoriteOutfitList = list or {}
end

function _saveFavorites()
	g_settings.set(FAVORITE_OUTFITS_SETTING .. g_account:getSettingsHash(), g_localPlayer.favoriteOutfitList)
end

function _onChangeFavorites()
	_saveFavorites()
	_updateFavoriteOutfits()
	_updatePreviewFavorite(e_currentOutfit.info)

	if e_toggleFavorites:isOn() then
		reloadGrid(e_outfitsGrid, e_outfitsGrid.page)
	end
end

function _updateConfirmButton()
	local hasPending = Outfit.hasPendingOutfit()

	e_confirmButton:setEnabled(hasPending)
end

function _showOutfit(lookType)
	local outfit = table.copy(p_baseOutfit)

	outfit.type = lookType

	local outfitInfo, entry = _findOutfit(_getShownCatalog(), lookType)

	_updateStage(outfitInfo or {
		name = e_currentOutfitPanel.unknownNameText
	}, outfit)
	p_categoryRadioGroup:selectWidget(p_categoryRadioGroup:getFirstWidget())
	selectGridEntry(e_outfitsGrid, entry)
end

function _updateCardBonus(card, outfitInfo)
	local catalog = _getShownCatalog()
	local bonuses = _getOutfitBonuses(catalog, outfitInfo.outfit.type)

	if table.empty(bonuses) then
		return
	end

	local itemId = _getBonusesItemId(bonuses)
	local tooltip = _formatBonusTooltip(bonuses)
	local bonus = card:getChildById("bonus")

	bonus:setItemId(itemId)
	bonus:setTooltip(tooltip)
	bonus:setVisible(true)
end

function _getDisplayOutfit(outfitInfo)
	local outfit = table.copy(outfitInfo.outfit)

	if not outfit.head then
		_copyCurrentColors(outfit)
	end

	return outfit
end
