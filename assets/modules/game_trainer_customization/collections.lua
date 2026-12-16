-- chunkname: @/assets/modules/game_trainer_customization/collections.klua

Collections = {}

local _confirmSkin, _hasPendingSkin, _fillGrid, _selectInUseSkin, _getFavoriteSkins, _isFavoriteSkin, _loadFavorites, _saveFavorites, _onChangeFavorites, _showBall, _fillBalls, _updatePreview, _updateStage, _updateUnlockBonuses, _updateConfirmButton, _updatePreviewFavorite, _findInUseSkin, _formatSkinDescription, _formatLockedText, _onChangeSelectedBall, p_ballRadioGroup
local p_favoriteSkins = {}

function Collections.init()
	e_collectionsSearch = e_collectionsToolbar:getChildById("search")

	initGrid(e_collectionsGrid, e_collectionsPageNav, e_collectionsFavorites, e_collectionsFavoritesHint)

	p_ballRadioGroup = UIRadioGroup.create()

	e_guarder:connect(p_ballRadioGroup, "onSelectionChange", _onChangeSelectedBall)
	e_guarder:connect(g_game, "onGameStart", _loadFavorites)

	if g_game.isOnline() then
		_loadFavorites()
	end
end

function Collections.open(collection)
	e_collectionsSearch:clearText()
	e_collectionsFavorites:setOn(false)
	e_ballPanel:setVisible(collection.groups ~= nil)
	e_collectionsFilters:setVisible(collection.groups == nil)
	e_skinFavoriteButton:setVisible(collection.groups == nil)

	if collection.groups then
		_fillBalls(collection)
	else
		_fillGrid(e_collectionsGrid, collection, collection.skins)
	end
end

function Collections.focusSkin(focus)
	local ball = focus.itemId and e_ballSelectionPanel:getChildById(tostring(focus.itemId))

	if ball then
		_showBall(ball)
	end

	local skin = table.findbyfield(e_collectionsGrid.skins, "id", focus.skinId)

	if skin then
		selectGridEntry(e_collectionsGrid, skin)
	end
end

function Collections.confirmSkin()
	_confirmSkin(e_collectionsGrid, e_collectionsGrid.selectedEntry)
	_updateConfirmButton()
end

function Collections.onSearchTextChange()
	if not e_collectionSection:isVisible() then
		return
	end

	reloadGrid(e_collectionsGrid)
end

function Collections.toggleFavorites(button)
	button:setOn(not button:isOn())
	reloadGrid(e_collectionsGrid)
end

function Collections.toggleFavoriteSkin()
	local grid = e_collectionsGrid
	local skin = grid.selectedEntry
	local favorites = _getFavoriteSkins(grid.collection)

	if table.contains(favorites, skin.id) then
		table.removevalue(favorites, skin.id)
	else
		table.insert(favorites, skin.id)

		p_favoriteSkins[grid.collection.categoryId] = favorites
	end

	_onChangeFavorites()
end

function Collections.removeFavorite(card)
	local function removeFavorite()
		table.removevalue(_getFavoriteSkins(e_collectionsGrid.collection), card.entry.id)
		_onChangeFavorites()
	end

	local msgBox = UIMessageBox.displayYesNoBox("MessageBox", "xf128", card.removeFavoriteText, removeFavorite)

	msgBox:setDestroyOnLoseFocus(true)
end

function Collections.hasPendingSkin()
	return _hasPendingSkin(e_collectionsGrid)
end

function Collections.selectPreviousBall()
	p_ballRadioGroup:selectPreviousWidget()
end

function Collections.selectNextBall()
	p_ballRadioGroup:selectNextWidget()
end

function Collections.onChangeCheckedEffect(card, checked)
	local widget = card:rchild("effect")

	setEffect(widget, card.entry)

	if checked then
		widget:getEffect():unlockAnimationFrame()
	end
end

function Collections.createCard(grid, skin)
	local card

	if grid.collection.type == CollectionType.Skins then
		card = e_styler:createWidget("SkinSelector", grid, skin.id)

		card:rchild("outfit"):setOutfit(Outfit.getAppliedOutfit(skin.lookTypes))
	else
		card = e_styler:createWidget("EffectSelector", grid, skin.id)

		setEffect(card:rchild("effect"), skin)
		card:setCustomState("clean", skin.isDefault == true and skin.effectId == 0)
	end

	card:setTooltip(skin.name)
	card:setOn(not skin.unlocked)
	updateCardLock(card, skin.shopInfo, skin.hasSkin and _formatLockedText(skin))
	card:setCustomState("owned", skin.hasSkin == true)

	if _isFavoriteSkin(grid.collection, skin) then
		card:change()
	end

	return card
end

function Collections.getShownSkins(grid)
	local searchText = e_collectionsSearch:getText():utf8lower()
	local favorites = e_collectionsFavorites:isOn() and _getFavoriteSkins(grid.collection)

	if searchText == "" and not favorites then
		return grid.skins
	end

	local skins = {}

	for _, skin in ipairs(grid.skins) do
		local isShown = skin.name:utf8lower():find(searchText, 1, true)

		if favorites then
			isShown = isShown and skin.unlocked and table.contains(favorites, skin.id)
		end

		if isShown then
			table.insert(skins, skin)
		end
	end

	return skins
end

function Collections.onChangeSelectedSkin(skin)
	_updatePreview(skin)
	_updateConfirmButton()
end

function _confirmSkin(grid, skin)
	for _, gridSkin in ipairs(grid.skins) do
		gridSkin.equipped = gridSkin == skin
	end

	local collection = grid.collection

	if collection.type == CollectionType.Skins then
		g_game.sendExtended(e_opcode, "changeSkin", {
			[collection.categoryId] = skin.id
		})
	else
		g_game.sendExtended(e_opcode, "changePokeballSkin", {
			itemId = grid.itemId,
			skinId = skin.id
		})
	end

	if not collection.groups then
		if skin.isDefault then
			collection.icon.equipped = false
		else
			collection.icon = skin
		end
	end

	updateCollectionSelector(collection)
end

function _hasPendingSkin(grid)
	local skin = grid.selectedEntry

	return skin ~= nil and skin.unlocked == true and skin ~= _findInUseSkin(grid.skins)
end

function _fillGrid(grid, collection, skins, itemId)
	grid.collection = collection
	grid.skins = skins
	grid.itemId = itemId

	_selectInUseSkin(grid)
end

function _selectInUseSkin(grid)
	selectGridEntry(grid, _findInUseSkin(grid.skins) or grid.skins[1])
end

function _getFavoriteSkins(collection)
	return p_favoriteSkins[collection.categoryId] or {}
end

function _isFavoriteSkin(collection, skin)
	return table.contains(_getFavoriteSkins(collection), skin.id)
end

function _loadFavorites()
	if not g_account then
		return
	end

	p_favoriteSkins = g_settings.getTable(FAVORITE_SKINS_SETTING .. g_account:getSettingsHash()) or {}
end

function _saveFavorites()
	g_settings.set(FAVORITE_SKINS_SETTING .. g_account:getSettingsHash(), p_favoriteSkins)
end

function _onChangeFavorites()
	local grid = e_collectionsGrid

	_saveFavorites()
	reloadGrid(grid, grid.page)
	_updatePreviewFavorite(grid.selectedEntry)
end

function _showBall(ball)
	_fillGrid(e_collectionsGrid, e_ballSelectionPanel.collection, ball.group.skins, ball.group.itemId)
	p_ballRadioGroup:selectWidget(ball)
	e_ballSelectionPanel:ensureChildVisible(ball)
end

function _fillBalls(collection)
	e_ballSelectionPanel:destroyChildren()
	p_ballRadioGroup:removeWidgets()

	e_ballSelectionPanel.collection = collection

	for _, group in ipairs(collection.groups) do
		local ball = e_styler:createWidget("EffectBallSelector", e_ballSelectionPanel, tostring(group.itemId))

		ball.group = group

		ball:rchild("ball"):setItemId(group.itemId)
		ball:setTooltip(group.name)
		p_ballRadioGroup:addWidget(ball)
	end

	_showBall(p_ballRadioGroup:getFirstWidget())
end

function _updatePreview(skin)
	e_collectiblePreview:setVisible(skin ~= nil)

	if not skin then
		return
	end

	local stage = e_collectiblePreview:getChildById("stage")

	_updateStage(stage, skin)
	_updatePreviewFavorite(skin)

	local info = e_collectiblePreview:getChildById("info")
	local unlockItem = skin.unlockItem
	local description = _formatSkinDescription(skin)

	info:setCustomState("hasUnlockItem", unlockItem ~= nil)
	info:setCustomState("hasUnlockBonus", skin.unlockBonuses ~= nil)
	info:setCustomState("hasDescription", description ~= nil)

	if unlockItem then
		local row = info:getChildById("unlockItemRow")

		row:getChildById("item"):setItemId(unlockItem.itemId)
		row:getChildById("name"):setText(gameutil.formatItemName(unlockItem.name))
		row:getChildById("obtained"):setVisible(skin.hasSkin)
	end

	_updateUnlockBonuses(info:getChildById("unlockBonusList"), skin.unlockBonuses)
	info:getChildById("description"):setText(description or "")
	e_collectiblePreview:getChildById("infoScrollBar"):setValue(0)

	local shopInfo = not skin.hasSkin and skin.shopInfo or nil

	updateShopLink(e_collectiblePreview:getChildById("shopLink"), shopInfo)
end

function _updateStage(stage, skin)
	stage:getChildById("name"):setText(skin.name)

	local isEffect = e_collectionsGrid.collection.type == CollectionType.Effects

	stage:setCustomState("effect", isEffect)

	if not isEffect then
		local appliedOutfit = Outfit.getAppliedOutfit(skin.lookTypes)

		stage:getChildById("outfit"):setOutfit(appliedOutfit)

		return
	end

	local effect = stage:rchild("effect")

	setEffect(effect, skin)
	effect:getEffect():unlockAnimationFrame()
end

function _updateUnlockBonuses(list, bonuses)
	list:destroyChildren()

	for _, bonus in ipairs(bonuses or {}) do
		local row = e_styler:createWidget("UnlockBonusRow", list)
		local iconCode = UNLOCK_BONUS_ICONS[bonus.type]

		row:setText(bonus.text)
		row:setOn(iconCode ~= nil)

		if iconCode then
			row:setIconSource(gameutil.formatIcon({
				style = row.iconStyle,
				size = row.iconSize,
				code = iconCode
			}))
		end
	end
end

function _updateConfirmButton()
	local hasPending = _hasPendingSkin(e_collectionsGrid)

	e_collectiblePreview:getChildById("confirm"):setEnabled(hasPending)
end

function _updatePreviewFavorite(skin)
	updatePreviewFavorite(e_skinFavoriteButton, skin.unlocked, _isFavoriteSkin(e_collectionsGrid.collection, skin))
end

function _findInUseSkin(skins)
	return table.findbyfield(skins, "equipped", true)
end

function _formatSkinDescription(skin)
	if skin.hasSkin and not skin.unlocked then
		return _formatLockedText(skin)
	end

	if skin.howToUnlockMessage then
		return skin.howToUnlockMessage
	end

	if skin.hasSkin or skin.unlockItem or skin.shopInfo then
		return nil
	end

	return e_collectiblePreview.notUnlockedText
end

function _formatLockedText(skin)
	if skin.requirementsMessage then
		return e_collectiblePreview.lockedText .. "\n" .. skin.requirementsMessage
	end

	return e_collectiblePreview.lockedText
end

function _onChangeSelectedBall(radioGroup, ball, previousBall)
	if not ball or ball.group.itemId == e_collectionsGrid.itemId then
		return
	end

	radioGroup:selectWidget(previousBall)
	confirmLeave(function()
		_showBall(ball)
	end)
end
