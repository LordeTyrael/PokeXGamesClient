-- chunkname: @/assets/modules/game_trainer_customization/trainer_customization.klua

local _onReceiveOpCode, _requestCollections, _parseCollections, _parseChangeSex, _applyFocus, _createCollectionSelector, _showView, _formatDescription, _hasEquippedGroupSkin, _isOutfitsOpen, _getOutfitsCollection, _isShopAvailable, _refreshPageNav, _resolvePageNav, _loadGridPage, _getEntryPage, _getLastGridPage, _createGridCard, _getShownGridEntries, _onSelectGridEntry, _onChangeSelectedCard, p_pendingFocus

function init()
	g_game.handleExtended(e_opcode, _onReceiveOpCode)

	e_styler = g_styler:fork("trainer_customization"):import("collections"):import("outfits")
	e_guarder = guarder.new()

	e_guarder:connect(g_game, "onGameEnd", hideWindow)

	e_customizationWindow = e_styler:createWidget("TrainerCustomizationWindow", g_gameRootPanel)

	e_guarder:acquire(e_customizationWindow)
	Outfit.init()
	Collections.init()
end

function terminate()
	g_game.unhandleExtended(e_opcode, _onReceiveOpCode)
	e_guarder:destroy()
end

function hideWindow()
	Outfit.resetTauntEvent()
	e_customizationWindow:hide()

	p_pendingFocus = nil
end

function onEscape()
	confirmLeave(hideWindow)
end

function openCollection(collection, focus)
	local isOutfits = collection.type == CollectionType.Outfits

	e_openedCollection:setCustomState("outfits", isOutfits)

	if isOutfits then
		Outfit.open(focus and focus.lookType)
	else
		Collections.open(collection)
	end

	_showView(e_openedCollection, collection)

	if focus and not isOutfits then
		Collections.focusSkin(focus)
	end
end

function closeCollection()
	confirmLeave(function()
		_showView(e_collectionsList)
	end)
end

function onChangeHoveredCollection(widget, collection, hovered)
	if collection.type ~= CollectionType.Effects then
		return
	end

	setEffect(widget, collection.icon)

	if hovered then
		widget:getEffect():unlockAnimationFrame()
	end
end

function updateCollectionSelector(collection)
	local selector = e_collectionsListPanel:getChildById(collection.categoryId)

	selector.collection = collection

	local countLabel = selector:getChildById("count")

	countLabel:setText(string.format(countLabel.baseText, collection.unlockedCount, collection.totalCount))

	local icon = collection.icon

	if collection.type == CollectionType.Effects then
		setEffect(selector:rchild("effect"), icon)
	elseif collection.type == CollectionType.Skins then
		selector:rchild("outfit"):setOutfit(Outfit.getAppliedOutfit(icon.lookTypes))
	else
		selector:rchild("outfit"):setOutfit(icon.outfit)
	end

	if collection.groups then
		selector:setOn(not _hasEquippedGroupSkin(collection.groups))
	else
		selector:setOn(not icon.equipped)
	end
end

function setEffect(widget, info)
	widget:setEffectId(info.effectId)

	local effect = widget:getEffect()

	effect:setAnimationFrameLock(info.previewFrame or 0)
end

function changeDirection(outfit)
	local direction = outfit:getDirection()
	local nextDirection = direction + 1

	if nextDirection > 3 then
		nextDirection = 0
	end

	outfit:setDirection(nextDirection)
end

function toggleWalk(outfit)
	if not outfit.isWalking then
		outfit:setForceAnimateWalkAlways(true, 400)

		outfit.isWalking = true
	else
		outfit:setForceAnimateWalkAlways(false, 400)

		outfit.isWalking = false
	end
end

function confirmChanges()
	if not hasPendingChanges() then
		return
	end

	if _isOutfitsOpen() then
		Outfit.confirmOutfit()
		updateCollectionSelector(_getOutfitsCollection())

		return
	end

	Collections.confirmSkin()
end

function hasPendingChanges()
	if not e_openedCollection:isVisible() then
		return false
	end

	if _isOutfitsOpen() then
		return Outfit.hasPendingOutfit()
	end

	return Collections.hasPendingSkin()
end

function confirmLeave(onLeave)
	if not hasPendingChanges() then
		onLeave()

		return
	end

	local function confirmAndLeave()
		confirmChanges()
		onLeave()
	end

	g_game.displayOptionsBox({
		destroyOnLoseFocus = true,
		message = e_customizationWindow.pendingChangesText,
		buttons = {
			{
				text = tr("Confirm"),
				callback = confirmAndLeave
			},
			{
				text = tr("Discard"),
				callback = onLeave
			},
			{
				text = tr("Cancel")
			}
		}
	})
end

function openShop(shopInfo)
	if not _isShopAvailable(shopInfo) then
		return
	end

	confirmLeave(function()
		modules.game_shop.openInItem(shopInfo.name, shopInfo.category)
		hideWindow()
	end)
end

function updateShopLink(link, shopInfo)
	link:setText(shopInfo and formatShopText(shopInfo) or "")
	link:setEnabled(_isShopAvailable(shopInfo))
	link:setVisible(shopInfo ~= nil)
end

function formatShopText(shopInfo)
	if shopInfo.available then
		return e_customizationWindow.shopAvailableText
	end

	return string.format(e_customizationWindow.shopEventText, shopInfo.name)
end

function updateCardLock(card, shopInfo, lockedText)
	local padlock = card:rchild("locked")

	card:setCustomState("shop", _isShopAvailable(shopInfo))
	padlock:setTooltip(shopInfo and formatShopText(shopInfo) or lockedText or padlock.baseText)
end

function updatePreviewFavorite(button, canFavorite, isFavorite)
	button:setEnabled(canFavorite)

	if isFavorite then
		button:check()
	else
		button:uncheck()
	end
end

function initGrid(grid, pageNav, favoritesFilter, favoritesHint)
	grid.pageNav = pageNav
	grid.favoritesFilter = favoritesFilter
	grid.favoritesHint = favoritesHint
	grid.radioGroup = UIRadioGroup.create()

	e_guarder:connect(grid.radioGroup, "onSelectionChange", _onChangeSelectedCard)
end

function selectGridEntry(grid, entry)
	grid.selectedEntry = entry

	reloadGrid(grid)
	_onSelectGridEntry(grid, entry)
end

function reloadGrid(grid, page)
	grid.shownEntries = _getShownGridEntries(grid)

	_loadGridPage(grid, page or _getEntryPage(grid, grid.selectedEntry))
	grid.favoritesHint:setVisible(grid.favoritesFilter:isOn() and #grid.shownEntries == 0)
end

function changeGridPage(grid, changeTo)
	_loadGridPage(grid, _resolvePageNav(changeTo, grid.page, _getLastGridPage(grid)))
end

function onSearchTextChange(toolbar)
	if toolbar == e_outfitToolbar then
		Outfit.onSearchTextChange()
	else
		Collections.onSearchTextChange()
	end
end

function _onReceiveOpCode(params)
	local action = params.action

	if action == "openSelector" then
		Outfit.parseOutfitList(params)

		if params.last then
			_requestCollections(params.focus)
		end
	elseif action == "openCollections" then
		_parseCollections(params.collections, params.focus)
	elseif action == "changeSex" then
		_parseChangeSex(params.gender, params.outfit)
	end
end

function _requestCollections(focus)
	p_pendingFocus = focus or p_pendingFocus

	_showView(e_collectionsLoading)
	e_customizationWindow:raiseActivate()
	g_game.sendExtended(e_opcode, "collections")
end

function _parseCollections(collections, focus)
	p_pendingFocus = focus or p_pendingFocus

	if not e_customizationWindow:isVisible() then
		if focus then
			g_game.sendExtended(e_opcode, "selector")
		end

		return
	end

	e_collectionsListPanel:destroyChildren()
	_createCollectionSelector(_getOutfitsCollection())

	for _, collection in ipairs(collections) do
		_createCollectionSelector(collection)
	end

	if p_pendingFocus then
		_applyFocus()

		return
	end

	_showView(e_collectionsList)
end

function _parseChangeSex(gender, outfit)
	if Outfit.isBaseGender(gender) or not e_customizationWindow:isVisible() then
		return
	end

	Outfit.updateBase(gender, outfit)

	for _, selector in ipairs(e_collectionsListPanel:getChildren()) do
		if selector.collection.type == CollectionType.Skins then
			updateCollectionSelector(selector.collection)
		end
	end

	updateCollectionSelector(_getOutfitsCollection())
end

function _applyFocus()
	local focus = p_pendingFocus

	p_pendingFocus = nil

	local selector = e_collectionsListPanel:getChildById(focus.categoryId)

	if not selector then
		_showView(e_collectionsList)

		return
	end

	openCollection(selector.collection, focus)
end

function _createCollectionSelector(collection)
	local selector = e_styler:createWidget("CollectionSelector", e_collectionsListPanel, collection.categoryId)

	selector:getChildById("name"):setText(collection.name)
	selector:setTooltip(_formatDescription(collection.description))
	updateCollectionSelector(collection)
end

function _showView(view, collection)
	for _, child in ipairs(e_windowBody:getChildren()) do
		child:setVisible(child == view)
	end

	e_windowHeader:setText(collection and collection.name or e_windowHeader.baseText)
end

function _formatDescription(description)
	local lines = {}

	for _, line in ipairs(description or {}) do
		table.insert(lines, line:striphtml())
	end

	return table.concat(lines, "\n")
end

function _hasEquippedGroupSkin(groups)
	for _, group in ipairs(groups) do
		for _, skin in ipairs(group.skins) do
			if skin.equipped and not skin.isDefault then
				return true
			end
		end
	end

	return false
end

function _isOutfitsOpen()
	return e_openedCollection:hasCustomState("outfits")
end

function _getOutfitsCollection()
	return Outfit.getCollection(OUTFITS_CATEGORY_ID, e_collectionsList.outfitsName)
end

function _isShopAvailable(shopInfo)
	return shopInfo ~= nil and shopInfo.available == true
end

function _refreshPageNav(navPanel, page, lastPage)
	local pageLabel = navPanel:getChildById("page")

	pageLabel:setText(string.format(pageLabel.baseText, page + 1, lastPage + 1))
	navPanel:getChildById("firstPage"):setEnabled(page > 0)
	navPanel:getChildById("prevPage"):setEnabled(page > 0)
	navPanel:getChildById("nextPage"):setEnabled(page < lastPage)
	navPanel:getChildById("lastPage"):setEnabled(page < lastPage)
end

function _resolvePageNav(changeTo, page, lastPage)
	if changeTo == "first" then
		return 0
	elseif changeTo == "last" then
		return lastPage
	elseif changeTo == "prev" then
		return math.max(page - 1, 0)
	end

	return math.min(page + 1, lastPage)
end

function _loadGridPage(grid, page)
	grid.radioGroup:removeWidgets()
	grid:destroyChildren()

	local lastPage = _getLastGridPage(grid)

	grid.page = math.min(page, lastPage)

	local entries = grid.shownEntries
	local firstIndex = grid.page * grid.pageSize + 1

	for index = firstIndex, math.min(firstIndex + grid.pageSize - 1, #entries) do
		local entry = entries[index]
		local card = _createGridCard(grid, entry)

		card.entry = entry

		grid.radioGroup:addWidget(card)

		if entry == grid.selectedEntry then
			grid.radioGroup:selectWidget(card)
		end
	end

	_refreshPageNav(grid.pageNav, grid.page, lastPage)
end

function _getEntryPage(grid, entry)
	local index = entry and table.find(grid.shownEntries, entry)

	return index and math.floor((index - 1) / grid.pageSize) or 0
end

function _getLastGridPage(grid)
	return math.max(math.floor((#grid.shownEntries - 1) / grid.pageSize), 0)
end

function _createGridCard(grid, entry)
	if grid == e_outfitsGrid then
		return Outfit.createCard(grid, entry)
	end

	return Collections.createCard(grid, entry)
end

function _getShownGridEntries(grid)
	if grid == e_outfitsGrid then
		return Outfit.getShownOutfits()
	end

	return Collections.getShownSkins(grid)
end

function _onSelectGridEntry(grid, entry)
	if grid == e_outfitsGrid then
		Outfit.onChangeSelectedOutfit(entry)
	else
		Collections.onChangeSelectedSkin(entry)
	end
end

function _onChangeSelectedCard(radioGroup, card)
	if not card then
		return
	end

	local grid = card:getParent()

	if card.entry == grid.selectedEntry then
		return
	end

	grid.selectedEntry = card.entry

	_onSelectGridEntry(grid, card.entry)
end
