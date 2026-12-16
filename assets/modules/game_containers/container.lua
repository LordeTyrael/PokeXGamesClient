-- chunkname: @/assets/modules/game_containers/container.klua

function Container:createWindow(containerWindow, previousContainer, shouldLoad)
	local doSetup = false

	if not containerWindow then
		containerWindow = e_styler:createWidget("ContainerWindow")
		doSetup = true
	end

	containerWindow.containerObj = self
	self.window = containerWindow
	self.currentPage = 1
	self.totalPages = 1

	containerWindow:setId("container" .. self:getId() .. "." .. g_game.getCharacterName())

	local containerPanel = containerWindow:getChildById("contentsPanel")
	local containerItemWidget = containerWindow:recursiveGetChildById("containerItemWidget")
	local headerWidget = containerWindow:getChildById("header")

	containerWindow:open()
	connect(containerWindow, "onClose", function()
		self:close()
	end)

	local upButton = containerWindow:recursiveGetChildById("up")

	if upButton then
		disconnect(upButton, "onClick")
		connect(upButton, "onClick", function()
			g_game.openParent(self)
		end)
		upButton:setVisible(self:hasParent())
	end

	local name = self:getName()

	if self:isInventoryBag() then
		containerItemWidget:clearItem()
		containerItemWidget:setImageSource("/assets/images_ui/game/topmenu/inventory")

		containerWindow.isInventory = true
		name = tr("Inventory")
	else
		containerItemWidget:setImageSource("")
		containerItemWidget:setItem(self:getContainerItem())
	end

	if self:hasParent() then
		headerWidget:setTextPaddingRight(dpunittopixels("72sp"))
	end

	containerWindow:setTitle(name)

	local scrollBar = containerWindow:getChildById("contentsScrollBar")

	scrollBar:mergeStyle(OTMLNode.fromTable({
		["$!on"] = {
			width = "10sp",
			opacity = 1
		}
	}))
	scrollBar:setValue(0)

	local layout = containerPanel:getLayout()

	disconnect(layout, "onNumRowsChange")
	containerPanel:destroyChildren()

	for slot = 0, self:getCapacity() - 1 do
		local itemWidget = e_styler:createWidget("ContainerItem", containerPanel, "item" .. slot)

		itemWidget:setItem(self:getItem(slot))
		itemWidget:setMargin(0)

		itemWidget.position = self:getSlotPosition(slot)
		itemWidget.parentContainerWindow = containerWindow
	end

	connect(layout, "onNumRowsChange", function(layout, numRows)
		self:onNumRowsChange(layout, numRows)
	end)

	local gamePanel = g_gameRootPanel:child("gameRightPanel")

	if shouldLoad then
		containerWindow:setup(gamePanel, true)
	elseif doSetup then
		containerWindow:setBaseParent(gamePanel)

		containerWindow.loaded = true
	end

	if not previousContainer and not shouldLoad then
		local itemsPerRow = math.ceil(self:getCapacity() / layout:getNumRows())
		local lastItemRow = math.ceil(math.min(self:getItemsCount(), self:getCapacity()) / itemsPerRow)
		local contentHeight = math.max(lastItemRow, 1) * dpunittopixels("36sp") + dpunittopixels("18sp")
		local parent = containerWindow:getParent()

		if parent:getClassName() == "UIMDIDock" then
			contentHeight = math.min(contentHeight, parent:getHeight() - parent:getChildrenRect(true).height)
		end

		containerWindow:setContentHeight(contentHeight)

		containerWindow.initialContentHeight = contentHeight
	end

	containerWindow:setSavable(true)

	if self:isInventoryBag() then
		emit(g_game, "onCreateInventoryBag", self)
	elseif self:isLootbag() then
		emit(g_game, "onCreateLootbag", self)

		containerWindow.isLootbag = true
	end

	local isContainerLootbag = self:isLootbag()

	containerWindow:setCustomState("lootbag", isContainerLootbag)
	containerWindow:rchild("options"):setVisible(isContainerLootbag)

	if isContainerLootbag then
		self:setupAutoLootButtons()
	end

	self:setupPagination()

	return containerWindow
end

function Container:destroyWindow()
	if not self.window then
		return
	end

	if self.window.isInventory then
		emit(g_game, "onDestroyInventoryBag", self)
	elseif self.window.isLootbag then
		emit(g_game, "onDestroyLootbag", self)
	end

	self.window:destroy()

	self.window = nil
end

function Container:getWindow()
	return self.window
end

function Container:onOpen(previousContainer)
	local previousWindow

	if previousContainer then
		previousWindow = previousContainer.window
		previousContainer.window = nil
	end

	if previousWindow and previousWindow.isInventory then
		emit(g_game, "onDestroyInventoryBag", self)

		previousWindow.isInventory = nil
	end

	if previousWindow and previousWindow.isLootbag then
		emit(g_game, "onDestroyInventoryBag", self)

		previousWindow.isLootbag = nil
	end

	local shouldLoad = g_localPlayer.loadingContainers

	if not previousContainer and not shouldLoad then
		if not self.guarder then
			self.guarder = guarder.new()
		end

		self.guarder:readdEvent("create-window", function()
			self:createWindow(previousWindow, previousContainer, shouldLoad)
		end)
	else
		self:createWindow(previousWindow, previousContainer, shouldLoad)
	end
end

function Container:onClose()
	if self.guarder then
		self.guarder:destroy()

		self.guarder = nil
	end

	self:destroyWindow()
end

function Container:close()
	self:onClose()
	g_game.close(self)
end

function Container:updateContainerItems()
	if not self.window then
		return
	end

	self:setupPagination()

	local limitVisibleSlots = 2999
	local capacity = self:getCapacity()
	local firstItem = (self.currentPage - 1) * capacity
	local contentPanel = self.window:child("contentsPanel")

	for slot = 0, capacity - 1 do
		local itemWidget = contentPanel:getChildById("item" .. slot)
		local parsedSlot = firstItem + slot

		if parsedSlot <= limitVisibleSlots then
			local item = self:getItem(parsedSlot)

			itemWidget:setItem(item)

			itemWidget.position = self:getSlotPosition(parsedSlot)

			itemWidget:show()
		else
			itemWidget:clearItem()

			itemWidget.position = nil

			itemWidget:hide()
		end

		itemWidget.currentDragThing = nil
	end
end

function Container:onAddItem(slot, item)
	self:updateContainerItems()
end

function Container:onUpdateItem(slot, item, oldItem)
	if not self.window then
		return
	end

	slot = slot % self:getCapacity()

	local itemWidget = self.window:child("contentsPanel"):getChildById("item" .. slot)

	if not itemWidget then
		return
	end

	if itemWidget:getItem() ~= oldItem then
		return
	end

	itemWidget:setItem(item)

	itemWidget.currentDragThing = nil
end

function Container:onRemoveItem(slot, item)
	if not self.window then
		return
	end

	self:updateContainerItems()
end

function Container:isInventoryBag()
	return self:getContainerItem():getId() == g_localPlayer:getInventoryItem(Slots.Bag):getId()
end

function Container:isLootbag()
	return self:getContainerItem():getId() == g_localPlayer:getInventoryItem(Slots.Lootbag):getId()
end

function Container:onChange()
	if self:isInventoryBag() then
		emit(g_game, "onBagInventoryChange")
	end
end

function Container:setupPagination()
	local containerWindow = self.window

	if containerWindow.isMinimized then
		return
	end

	local pageNavPanel = containerWindow:rchild("pageNavPanel")
	local contentMaximumHeight = containerWindow.contentMaximumHeight
	local limitVisibleSlots = 3000
	local capacity = self:getCapacity()
	local maxPages = math.floor(limitVisibleSlots / capacity)
	local itemsCount = math.min(self:getItemsCount(), limitVisibleSlots)
	local currentPaginationState = containerWindow:hasCustomState("pagination")

	pageNavPanel.containerObj = self

	if capacity < itemsCount then
		containerWindow:setCustomState("pagination", true)

		self.totalPages = math.clamp(math.ceil(itemsCount / capacity), 1, maxPages)
		self.currentPage = math.min(self.currentPage, self.totalPages)

		pageNavPanel:child("firstPage"):setEnabled(self.currentPage > 1)
		pageNavPanel:child("prevPage"):setEnabled(self.currentPage > 1)
		pageNavPanel:child("nextPage"):setEnabled(self.totalPages > 1 and self.currentPage < self.totalPages)
		pageNavPanel:child("lastPage"):setEnabled(self.totalPages > 1 and self.currentPage < self.totalPages)

		local pageLabel = pageNavPanel:rchild("page")

		pageLabel:setText(string.format(pageLabel.baseText, self.currentPage, self.totalPages))

		local pageWarning = containerWindow:rchild("pageWarning")

		pageWarning:setVisible(limitVisibleSlots < self:getItemsCount())
	else
		containerWindow:setCustomState("pagination", false)

		self.currentPage = 1
		self.totalPages = 1
	end

	self:setupContentMaximumHeight(nil, currentPaginationState ~= containerWindow:hasCustomState("pagination"))
	self:setupContentMinimumHeight()
end

function Container:onChangeWindowPage(changeTo)
	if changeTo == "first" then
		self.currentPage = 1
	elseif changeTo == "last" then
		self.currentPage = self.totalPages
	elseif changeTo == "prev" then
		self.currentPage = self.currentPage - 1
	elseif changeTo == "next" then
		self.currentPage = self.currentPage + 1
	end

	self:updateContainerItems()
	emit(self, "onChange")
end

function Container:changePageToIndex(index)
	local page = math.floor(index / self:getCapacity()) + 1

	if page > self.totalPages then
		return false
	end

	if page == self.currentPage then
		return true
	end

	self.currentPage = page

	self:updateContainerItems()
	emit(self, "onChange")

	return true
end

function Container:getSlotByIndex(index)
	return (index - 1) % self:getCapacity()
end

function Container:onNumRowsChange(layout, numRows)
	self:setupContentMaximumHeight(numRows)
end

function Container:setupContentMaximumHeight(numRows, changedLayoutStates)
	local containerWindow = self.window

	numRows = numRows or containerWindow:getChildById("contentsPanel"):getLayout():getNumRows()

	local contentMaximumHeight = numRows * dpunittopixels("36sp")

	if containerWindow:hasCustomState("pagination") then
		local pageNavPanel = containerWindow:rchild("pageNavPanel")

		contentMaximumHeight = contentMaximumHeight + pageNavPanel:getHeight() + pageNavPanel:getMarginBottom()
	end

	if containerWindow:hasCustomState("lootbag") and containerWindow.lootbagOptionsVisible then
		contentMaximumHeight = contentMaximumHeight + dpunittopixels("35sp")
	end

	if contentMaximumHeight < containerWindow:getHeight() and changedLayoutStates then
		containerWindow:setContentHeight(contentMaximumHeight)
	end

	containerWindow:setContentMaximumHeight(contentMaximumHeight)
end

function Container:setupContentMinimumHeight()
	local containerWindow = self.window
	local contentMinimumHeight = dpunittopixels("33sp")

	if containerWindow:hasCustomState("pagination") then
		local pageNavPanel = containerWindow:rchild("pageNavPanel")

		contentMinimumHeight = contentMinimumHeight + pageNavPanel:getHeight() + dpunittopixels("6sp")
	end

	if containerWindow:hasCustomState("lootbag") and containerWindow.lootbagOptionsVisible then
		contentMinimumHeight = contentMinimumHeight + dpunittopixels("35sp")
	end

	containerWindow:setContentMinimumHeight(contentMinimumHeight)
end

function Container:setupAutoLootButtons()
	local containerWindow = self.window
	local autoLootButton = containerWindow:rchild("activateAutoLoot")

	autoLootButton:setChecked(modules.game_autoloot.isNewAutoLootEnabled())
	autoLootButton:recursiveForwardTransitions()
	containerWindow:rchild("lootDestination"):setChecked(modules.game_autoloot.isLootbagEnabled())

	local optionsButton = containerWindow:rchild("options")
	local lootbagOptions = containerWindow:rchild("lootbagOptions")
	local isOptionsVisible = g_settings.getBoolean("lootbag-options-visible", true)

	lootbagOptions:setVisible(isOptionsVisible)

	containerWindow.lootbagOptionsVisible = isOptionsVisible

	local initialHeight = containerWindow.initialContentHeight

	if isOptionsVisible and initialHeight then
		containerWindow:setContentHeight(initialHeight + dpunittopixels("35sp"))
	end

	disconnect(optionsButton, "onClick")
	connect(optionsButton, "onClick", function()
		local newState = not lootbagOptions:isVisible()

		lootbagOptions:setVisible(newState)

		containerWindow.lootbagOptionsVisible = newState

		g_settings.setBoolean("lootbag-options-visible", newState)
		self:setupContentMaximumHeight(nil, true)
		self:setupContentMinimumHeight()
	end)
end
