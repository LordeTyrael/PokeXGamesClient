-- chunkname: @/assets/modules/uilib/uimdiwindow.klua

UIMDIWindow = extends(UIWindow, "UIMDIWindow")

local function isMDIDock(widget)
	return widget and widget.isMDIDock and widget:isMDIDock()
end

local function getScrollableDockAxis(window, parent)
	if not isMDIDock(parent) or not parent.isScrollableLayout or not parent:isScrollableLayout() then
		return
	end

	local layoutType = parent:getLayoutType()
	local orientation = window.contentsScrollBar and window.contentsScrollBar:getOrientation()

	if layoutType == "verticalBox" and orientation == "vertical" then
		return "vertical"
	elseif layoutType == "horizontalBox" and orientation == "horizontal" then
		return "horizontal"
	end
end

local function hasAncestor(widget, ancestor)
	local current = widget

	while current do
		if current == ancestor then
			return true
		end

		current = current:getParent()
	end

	return false
end

local function findDockAt(window, mousePos)
	local widgets = g_rootWidget:recursiveGetChildrenByMarginPos(mousePos)

	for i = 1, #widgets do
		local widget = widgets[i]

		if isMDIDock(widget) and widget:canDock(window) then
			return widget
		end
	end
end

function UIMDIWindow.create()
	local mdiWindow = UIMDIWindow.internalCreate()

	mdiWindow.savable = false
	mdiWindow.isClosed = false
	mdiWindow.isMinimized = false
	mdiWindow.isLocked = false
	mdiWindow.closeLocked = true
	mdiWindow.resizeEnabled = true

	return mdiWindow
end

function UIMDIWindow:open()
	self:setVisible(true)

	local parent = self:getParent()
	local restoreParent = not parent

	if parent and not self:isDocked() and not parent:isVisible() and self.baseParent and self.baseParent ~= parent then
		restoreParent = self.baseParent:isVisible()
	end

	if restoreParent and self.baseParent then
		self.headerWidget:setVisible(true)
		self:setParent(self.baseParent)
		self:raise()
	end

	self.isClosed = false

	emit(self, "onOpen")
end

function UIMDIWindow:close(force)
	if not force and self.isLocked and not self.closeLocked then
		self:animateLockWidget()

		return
	end

	self:setVisible(false)

	self.isClosed = true

	emit(self, "onClose")
end

function UIMDIWindow:toggle()
	if self.isClosed or not self:getParent() or not self:getParent():isVisible() then
		self:open()
	else
		self:close()
	end
end

function UIMDIWindow:minimize(skipTransition)
	if not self.minimizeWidget then
		return
	end

	if self.maximizeTransition then
		self.maximizeTransition:forward()
	end

	self.isMinimized = true

	self.minimizeWidget:setOn(true)
	self:updateResizeBorders()

	if not self.maximizedHeight then
		self.maximizedHeight = self:getHeight()
	end

	local minimizedHeight = self:getHeaderHeight()

	if skipTransition then
		self:setHeight(minimizedHeight)
	else
		self:applyTransition("height", minimizedHeight, MDIWINDOW_MINIMIZE_TIME .. "ms")
	end

	emit(self, "onMinimize")
end

function UIMDIWindow:maximize(skipTransition)
	if not self.minimizeWidget then
		return
	end

	self.isMinimized = false

	self.minimizeWidget:setOn(false)

	local toHeight = math.min(self.maximizedHeight or self:getHeight(), self:getResizeMaximumHeight())

	if skipTransition then
		self:setHeight(toHeight)
		self:updateResizeBorders()
	else
		self.maximizeTransition = self:applyTransition("height", toHeight, MDIWINDOW_MINIMIZE_TIME .. "ms")

		self.maximizeTransition:setFinishedCallback(self.updateResizeBorders)
	end

	self.maximizedHeight = nil

	emit(self, "onMaximize")
end

function UIMDIWindow:lock()
	self.lockWidget:setOn(true)
	self:setDraggable(false)

	self.isLocked = true

	self:updateResizeBorders()
	emit(self, "onLock")
end

function UIMDIWindow:unlock()
	self.lockWidget:setOn(false)
	self:setDraggable(true)

	self.isLocked = false

	self:updateResizeBorders()
	emit(self, "onUnlock")
end

function UIMDIWindow:toggleMinimize()
	if self.isMinimized then
		self:maximize()
	else
		self:minimize()
	end
end

function UIMDIWindow:toggleLock()
	if self.isLocked then
		self:unlock()
	else
		self:lock()
	end
end

function UIMDIWindow:onDestroy()
	self:clearDockPreview()

	if self.baseParent then
		self.baseParent = nil
	end
end

function UIMDIWindow:onSetup()
	self.headerWidget = self:getChildById("header")
	self.closeWidget = self.headerWidget:getChildById("close")
	self.minimizeWidget = self.headerWidget:getChildById("minimize")
	self.lockWidget = self.headerWidget:getChildById("lock")
	self.contentsPanel = self:getChildById("contentsPanel")
	self.contentsScrollBar = self:getChildById("contentsScrollBar")
	self.bottomResizeBorder = self:getChildById("bottomResizeBorder")
	self.rightResizeBorder = self:getChildById("rightResizeBorder")
	self.topResizeBorder = self:getChildById("topResizeBorder")
	self.leftResizeBorder = self:getChildById("leftResizeBorder")
	self.bottomRightResizeBorder = self:getChildById("bottomRightResizeBorder")
	self.topRightResizeBorder = self:getChildById("topRightResizeBorder")
	self.bottomLeftResizeBorder = self:getChildById("bottomLeftResizeBorder")
	self.topLeftResizeBorder = self:getChildById("topLeftResizeBorder")
	self.contentsPanel.defaultLayoutType = self.contentsPanel:getLayoutType()
	self.contentsPanelBaseOnLayoutUpdate = self.contentsPanel.onLayoutUpdate

	function self.contentsPanel.onLayoutUpdate(panel)
		if self.contentsPanelBaseOnLayoutUpdate then
			self.contentsPanelBaseOnLayoutUpdate(panel)
		end

		self:scheduleDockContentSizeUpdate()
	end

	connect(self.closeWidget, "onClick", function()
		self:close()
	end)

	if self.minimizeWidget then
		connect(self.minimizeWidget, "onClick", function()
			self:toggleMinimize()
		end)
	end

	connect(self.lockWidget, "onClick", function()
		self:toggleLock()
	end)

	local baseParent = self.baseParent or self:getParent()

	self:setup(baseParent, true)
end

function UIMDIWindow:setup(baseParent, opened)
	self.baseParent = baseParent or g_rootWidget

	self:loadSettings(self.baseParent, opened)
end

function UIMDIWindow:loadSettings(baseParent, opened)
	local oldParent = self:getParent()
	local hasSettings = false
	local settings = g_settings.getTable("MDIWindows")

	if settings then
		local selfSettings = settings[self:getId()]

		if selfSettings and selfSettings.parentId ~= g_rootWidget:getId() then
			hasSettings = true

			local size = selfSettings.size

			if size then
				size.height = math.clamp(size.height, self:getResizeMinimumHeight(), self:getResizeMaximumHeight())
			end

			local position = selfSettings.position

			if selfSettings.parentId then
				local parent

				if selfSettings.parentId == baseParent:getId() then
					parent = baseParent
				else
					parent = baseParent:recursiveGetChildById(selfSettings.parentId)
					parent = parent or baseParent:backwardsGetWidgetById(selfSettings.parentId)
				end

				if parent and isMDIDock(parent) and not parent:canDock(self) then
					parent = nil
				end

				if parent then
					if isMDIDock(parent) then
						if self.autoHideHeader then
							self.headerWidget:setVisible(false)
						end

						if size then
							self:setSize(size)
						end

						self.mdiDockIndex = selfSettings.mdiDockIndex

						self:setParent(parent)
						self:updateResizeBorders()
					else
						self:setParent(parent)

						if position then
							self:setPosition(position)
						end

						if size then
							self:setSize(size)
						end
					end
				end
			end

			if selfSettings.isLocked then
				self:lock()
			else
				self:unlock()
			end

			if selfSettings.isClosed then
				self:close()
			else
				self:open()
			end

			self.maximizedHeight = selfSettings.maximizedHeight

			if selfSettings.isMinimized then
				self:minimize(true)
			else
				self:maximize(true)
			end
		end
	end

	if not hasSettings then
		self:setParent(baseParent)

		if not opened then
			self:close()
		end
	end

	self.loaded = true

	local newParent = self:getParent()

	if isMDIDock(oldParent) then
		oldParent:scheduleOrder()
	end

	if isMDIDock(newParent) and newParent ~= oldParent then
		newParent:scheduleOrder()
	end

	self:fitOnParent()
end

function UIMDIWindow:saveSettings()
	if not self.savable then
		return
	end

	local parent = self:getParent()

	if not parent then
		return
	end

	local settings = g_settings.getTable("MDIWindows")

	settings = settings or {}

	local selfSettings = {}

	selfSettings.size = self.sizeBeforeScrollableDock or self:getSize()
	selfSettings.isLocked = self.isLocked
	selfSettings.isMinimized = self.isMinimized
	selfSettings.maximizedHeight = self.maximizedHeight
	selfSettings.isClosed = self.isClosed
	selfSettings.parentId = parent:getId()

	if isMDIDock(parent) then
		selfSettings.mdiDockIndex = parent:getChildIndex(self)
	end

	selfSettings.position = self:getPosition()
	settings[self:getId()] = selfSettings

	g_settings.set("MDIWindows", settings)
end

function UIMDIWindow:onStyleApply(styleName, styleNode)
	UIWidget.onStyleApply(self, styleName, styleNode)

	for id, node in pairs(styleNode:children()) do
		local parsed = true

		if node:tag() == "savable" then
			self:setSavable(node:valueBoolean())
		elseif node:tag() == "autohide-header" then
			self:setAutoHideHeader(node:valueBoolean())
		elseif node:tag() == "content-minimum-height" then
			local guarder = self:createOrGetGuarder()

			guarder:addEvent(function()
				self:setContentMinimumHeight(node:valueDPUnit())
			end)
		elseif node:tag() == "content-maximum-height" then
			local guarder = self:createOrGetGuarder()

			guarder:addEvent(function()
				self:setContentMaximumHeight(node:valueDPUnit())
			end)
		elseif node:tag() == "content-minimum-width" then
			local guarder = self:createOrGetGuarder()

			guarder:addEvent(function()
				self:setContentMinimumWidth(node:valueDPUnit())
			end)
		elseif node:tag() == "content-maximum-width" then
			local guarder = self:createOrGetGuarder()

			guarder:addEvent(function()
				self:setContentMaximumWidth(node:valueDPUnit())
			end)
		elseif node:tag() == "close-locked" then
			self.closeLocked = node:valueBoolean()
		elseif node:tag() == "dock-parent" then
			self.dockParent = node:valueString()
		else
			parsed = false
		end

		if parsed then
			node:justParsed()
		end
	end
end

function UIMDIWindow:onGeometryChange(oldRect, newRect)
	self:fitOnParent()
	self:scheduleDockContentSizeUpdate()
end

function UIMDIWindow:onVisibilityChange(visible)
	self:fitOnParent()

	if visible and not self:isDocked() then
		self:raise()
	end
end

function UIMDIWindow:onDragEnter(mousePos)
	local parent = self:getParent()

	if not parent then
		return false
	end

	self:clearDockPreview()

	if isMDIDock(parent) then
		local undockedParent = parent:getUndockedParent(self)

		if not undockedParent and self.baseParent and not isMDIDock(self.baseParent) and not hasAncestor(self.baseParent, self) then
			undockedParent = self.baseParent
		end

		if not undockedParent or hasAncestor(undockedParent, self) then
			return false
		end

		self:setParent(undockedParent)

		if self:getParent() ~= undockedParent then
			return false
		end

		self:raise()
	end

	return UIWindow.onDragEnter(self, mousePos)
end

function UIMDIWindow:onDragMove(mousePos, mouseMoved)
	self:clearDockPreview()

	local dock = findDockAt(self, mousePos)

	if dock then
		local index, child, before = dock:getDropPosition(mousePos)

		self.movedDock = dock
		self.movedIndex = index

		if child then
			self.movedWidget = child

			if dock:getLayoutType() == "verticalBox" then
				if before then
					self.movedOldMargin = child:getMarginTop()

					function self.setMovedChildMargin(value)
						child:setMarginTop(value)
					end
				else
					self.movedOldMargin = child:getMarginBottom()

					function self.setMovedChildMargin(value)
						child:setMarginBottom(value)
					end
				end

				self.setMovedChildMargin(self.movedOldMargin + self:getHeight())
			else
				if before then
					self.movedOldMargin = child:getMarginLeft()

					function self.setMovedChildMargin(value)
						child:setMarginLeft(value)
					end
				else
					self.movedOldMargin = child:getMarginRight()

					function self.setMovedChildMargin(value)
						child:setMarginRight(value)
					end
				end

				self.setMovedChildMargin(self.movedOldMargin + self:getWidth())
			end
		end
	end

	return UIWindow.onDragMove(self, mousePos, mouseMoved)
end

function UIMDIWindow:onDragLeave(droppedWidget, mousePos)
	self:clearDockPreview()
	self:updateDockState()

	if self:isDocked() then
		self:fitOnParent()
	else
		UIWindow.onDragLeave(self, droppedWidget, mousePos)
	end
end

function UIMDIWindow:clearDockPreview()
	if self.movedWidget and self.setMovedChildMargin and not self.movedWidget:isDestroyed() then
		self.setMovedChildMargin(self.movedOldMargin or 0)
	end

	self.movedWidget = nil
	self.movedDock = nil
	self.setMovedChildMargin = nil
	self.movedOldMargin = nil
	self.movedIndex = nil
end

function UIMDIWindow:setContentsScrollSuppressed(suppressed)
	local scrollbar = self.contentsScrollBar
	local contentsPanel = self.contentsPanel

	if not scrollbar or not contentsPanel then
		return
	end

	if suppressed then
		if self.contentsScrollState then
			return
		end

		self.contentsScrollState = {
			enabled = scrollbar:isEnabled(),
			visible = scrollbar:isExplicitlyVisible(),
			mouseScroll = scrollbar:getMouseScroll(),
			onWhenEnabled = scrollbar.onWhenEnabled,
			value = scrollbar:getValue(),
			virtualOffset = {
				x = contentsPanel:getVirtualOffset().x,
				y = contentsPanel:getVirtualOffset().y
			},
			scrollDisabled = contentsPanel:isScrollDisabled(),
			autoEnsureChildVisible = contentsPanel.autoEnsureChildVisible
		}

		scrollbar:setValue(0, false, true)
		contentsPanel:setVirtualOffset({
			y = 0,
			x = 0
		})
		scrollbar:setMouseScroll(false)
		scrollbar:setEnabled(false)
		scrollbar:setVisible(false)
		scrollbar:setOnWhenEnabled(false)
		scrollbar:setOn(false)
		contentsPanel:setScrollDisabled(true)

		contentsPanel.autoEnsureChildVisible = false
	elseif self.contentsScrollState then
		local state = self.contentsScrollState

		self.contentsScrollState = nil
		contentsPanel.autoEnsureChildVisible = state.autoEnsureChildVisible

		contentsPanel:setScrollDisabled(state.scrollDisabled)
		scrollbar:setMouseScroll(state.mouseScroll)
		scrollbar:setEnabled(state.enabled)
		scrollbar:setVisible(state.visible)
		scrollbar:setOnWhenEnabled(state.onWhenEnabled)

		if state.onWhenEnabled then
			scrollbar:setOn(scrollbar.maximum ~= scrollbar.minimum)
		end

		scrollbar:setValue(state.value, false, true)
		contentsPanel:setVirtualOffset(state.virtualOffset)
	end
end

function UIMDIWindow:getContentsNaturalSize()
	local panel = self.contentsPanel
	local naturalSize = {
		width = 0,
		height = 0
	}
	local layout = panel:getLayout()

	if layout then
		local isBoxLayout = layout.isUIVerticalLayout and layout:isUIVerticalLayout() or layout.isUIHorizontalLayout and layout:isUIHorizontalLayout()

		if isBoxLayout then
			local preferredSize = layout:getPreferredSize()

			naturalSize.width = preferredSize.width
			naturalSize.height = preferredSize.height
		end
	end

	local childrenRect = panel:getChildrenRect(true)

	if naturalSize.width <= 0 then
		naturalSize.width = childrenRect.width + panel:getPaddingLeft() + panel:getPaddingRight()
	end

	if naturalSize.height <= 0 then
		naturalSize.height = childrenRect.height + panel:getPaddingTop() + panel:getPaddingBottom()
	end

	return naturalSize
end

function UIMDIWindow:updateDockContentSize()
	if self.updatingDockContentSize or self.isMinimized or not self.headerWidget or not self.contentsPanel then
		return
	end

	local parent = self:getParent()
	local axis = getScrollableDockAxis(self, parent)

	if not axis then
		return
	end

	self.updatingDockContentSize = true

	local naturalSize = self:getContentsNaturalSize()
	local changed = false

	if axis == "vertical" and naturalSize.height > 0 then
		local chromeHeight = math.max(self:getHeight() - self.contentsPanel:getHeight(), 0)
		local targetHeight = math.max(chromeHeight + naturalSize.height, self:getResizeMinimumHeight())

		if targetHeight ~= self:getHeight() then
			self:setHeight(targetHeight, true)

			changed = true
		end
	elseif axis == "horizontal" and naturalSize.width > 0 then
		local chromeWidth = math.max(self:getWidth() - self.contentsPanel:getWidth(), 0)
		local targetWidth = math.max(chromeWidth + naturalSize.width, self:getResizeMinimumWidth())

		if targetWidth ~= self:getWidth() then
			self:setWidth(targetWidth)

			changed = true
		end
	end

	self.updatingDockContentSize = nil

	if changed and isMDIDock(parent) then
		parent:fitAll(self)
	end
end

function UIMDIWindow:scheduleDockContentSizeUpdate()
	if self.dockContentSizeUpdateScheduled or not getScrollableDockAxis(self, self:getParent()) then
		return
	end

	self.dockContentSizeUpdateScheduled = true

	local guarder = self:createOrGetGuarder()

	guarder:addEvent(function()
		self.dockContentSizeUpdateScheduled = nil

		self:updateDockContentSize()
	end)
end

function UIMDIWindow:updateDockState()
	if not self.headerWidget or not self.contentsPanel then
		return
	end

	if self.updatingDockState then
		return
	end

	self.updatingDockState = true

	local parent = self:getParent()
	local inScrollableDock = isMDIDock(parent) and parent.isScrollableLayout and parent:isScrollableLayout()
	local dockLayoutType = isMDIDock(parent) and parent:getLayoutType()
	local managedDockAxis = getScrollableDockAxis(self, parent)
	local manageContentsScroll = managedDockAxis ~= nil
	local restoredSize

	if isMDIDock(parent) then
		self.headerWidget:setVisible(not self.autoHideHeader)
	end

	if manageContentsScroll then
		if not self.sizeBeforeScrollableDock then
			local originalSize = self.pendingSizeBeforeScrollableDock or self:getSize()

			self.sizeBeforeScrollableDock = {
				width = originalSize.width,
				height = originalSize.height
			}
		end

		self.pendingSizeBeforeScrollableDock = nil

		self:setContentsScrollSuppressed(true)
	elseif self.sizeBeforeScrollableDock then
		restoredSize = self.sizeBeforeScrollableDock
		self.sizeBeforeScrollableDock = nil
	end

	if isMDIDock(parent) then
		local preferredSize

		if not inScrollableDock and (self.contentsPanel.defaultLayoutType == "horizontalBox" or self.contentsPanel.defaultLayoutType == "verticalBox") then
			if (dockLayoutType == "horizontalBox" or dockLayoutType == "verticalBox") and self.contentsPanel:getLayoutType() ~= dockLayoutType then
				self.contentsPanel:setLayoutType(dockLayoutType)
				self.contentsPanel:updateLayout()
			end

			local layout = self.contentsPanel:getLayout()

			if layout then
				preferredSize = layout:getPreferredSize()

				local horizontalInsets = self:getPaddingLeft() + self:getPaddingRight() + self.contentsPanel:getMarginLeft() + self.contentsPanel:getMarginRight()
				local verticalInsets = self:getPaddingTop() + self:getPaddingBottom() + self.contentsPanel:getMarginTop() + self.contentsPanel:getMarginBottom()
				local headerHeight = self.headerWidget:isVisible() and self:getHeaderHeight() or 0

				if preferredSize.width <= 0 then
					local referenceWidth = restoredSize and restoredSize.width or self:getWidth()

					preferredSize.width = math.max(referenceWidth - horizontalInsets, 0)
				end

				if preferredSize.height <= 0 then
					local referenceHeight = restoredSize and restoredSize.height or self:getHeight()

					preferredSize.height = math.max(referenceHeight - verticalInsets - headerHeight, 0)
				end

				preferredSize.width = preferredSize.width + horizontalInsets
				preferredSize.height = preferredSize.height + verticalInsets

				if self.headerWidget:isVisible() then
					preferredSize.height = preferredSize.height + headerHeight
				end
			end
		end

		if preferredSize and not inScrollableDock then
			preferredSize.height = math.min(preferredSize.height, 214)
		end

		if preferredSize then
			self:setSize(preferredSize)

			restoredSize = nil
		end

		if manageContentsScroll then
			self.contentsPanel:updateLayout()
			self:updateDockContentSize()
		end
	else
		self.headerWidget:setVisible(true)

		if self.contentsPanel:getLayoutType() ~= self.contentsPanel.defaultLayoutType then
			self.contentsPanel:setLayoutType(self.contentsPanel.defaultLayoutType)
			self.contentsPanel:updateLayout()
		end
	end

	if restoredSize then
		self:setSize(restoredSize)
	end

	if not manageContentsScroll then
		self:setContentsScrollSuppressed(false)
	end

	self:updateResizeBorders()

	self.updatingDockState = nil
end

function UIMDIWindow:onMouseDown()
	local parent = self:getParent()

	if not parent then
		return false
	end

	if not isMDIDock(parent) then
		self:raise()
	end
end

function UIMDIWindow:onFocusChange(focused)
	if not focused then
		return
	end

	if not self:isDocked() then
		self:raise()
	end
end

function UIMDIWindow:onHeightChange(height)
	self:fitOnParent()
end

function UIMDIWindow:disableResize()
	self.resizeEnabled = false

	self:updateResizeBorders()
end

function UIMDIWindow:enableResize()
	self.resizeEnabled = true

	self:updateResizeBorders()
end

function UIMDIWindow:fitOnParent()
	if self:isDocked() and self:isVisible() then
		self:getParent():fitAll(self)
	end
end

function UIMDIWindow:setParent(parent)
	local oldParent = self:getParent()

	if oldParent == parent then
		return
	end

	if not self.sizeBeforeScrollableDock and getScrollableDockAxis(self, parent) then
		local currentSize = self:getSize()

		self.pendingSizeBeforeScrollableDock = {
			width = currentSize.width,
			height = currentSize.height
		}
	end

	UIWidget.setParent(self, parent)

	if self:getParent() ~= parent then
		self.pendingSizeBeforeScrollableDock = nil

		return
	end

	self:updateDockState()

	if isMDIDock(oldParent) then
		emit(self, "onUndock", oldParent)
	end

	if isMDIDock(parent) then
		emit(self, "onDock", parent)
	end

	self:fitOnParent()
end

function UIMDIWindow:setHeight(height, blockSignal)
	UIWidget.setHeight(self, height)

	if not blockSignal then
		emit(self, "onHeightChange", height)
	end
end

function UIMDIWindow:getHeaderHeight()
	local header = self.headerWidget

	return header:getHeight() + header:getMarginTop() + header:getMarginBottom() + header:getPaddingTop() + header:getPaddingBottom()
end

function UIMDIWindow:getBaseHeight()
	local contentsPanel = self.contentsPanel
	local baseHeight = contentsPanel:getMarginTop() + contentsPanel:getMarginBottom() + contentsPanel:getPaddingTop() + contentsPanel:getPaddingBottom()

	baseHeight = baseHeight + self:getHeaderHeight()

	return baseHeight
end

function UIMDIWindow:setContentHeight(height)
	self.bottomResizeBorder:setBoundWidgetSize(self:getBaseHeight() + height)

	if self.topResizeBorder then
		self.topResizeBorder:setBoundWidgetSize(self:getBaseHeight() + height)
	end
end

function UIMDIWindow:setContentMinimumHeight(height)
	self.bottomResizeBorder:setMinimum(self:getBaseHeight() + height)

	if self.topResizeBorder then
		self.topResizeBorder:setMinimum(self:getBaseHeight() + height)
	end
end

function UIMDIWindow:setContentMaximumHeight(height)
	self.bottomResizeBorder:setMaximum(self:getBaseHeight() + height)

	if self.topResizeBorder then
		self.topResizeBorder:setMaximum(self:getBaseHeight() + height)
	end
end

function UIMDIWindow:setContentWidth(width)
	local contentsPanel = self.contentsPanel
	local minWidth = contentsPanel:getMarginLeft() + contentsPanel:getMarginRight() + contentsPanel:getPaddingLeft() + contentsPanel:getPaddingRight()

	self.rightResizeBorder:setBoundWidgetSize(minWidth + width)

	if self.leftResizeBorder then
		self.leftResizeBorder:setBoundWidgetSize(minWidth + width)
	end
end

function UIMDIWindow:setContentMinimumWidth(width)
	local contentsPanel = self.contentsPanel
	local minWidth = contentsPanel:getMarginLeft() + contentsPanel:getMarginRight() + contentsPanel:getPaddingLeft() + contentsPanel:getPaddingRight()

	self.rightResizeBorder:setMinimum(minWidth + width)

	if self.leftResizeBorder then
		self.leftResizeBorder:setMinimum(minWidth + width)
	end
end

function UIMDIWindow:setContentMaximumWidth(width)
	local contentsPanel = self.contentsPanel
	local minWidth = contentsPanel:getMarginLeft() + contentsPanel:getMarginRight() + contentsPanel:getPaddingLeft() + contentsPanel:getPaddingRight()

	self.rightResizeBorder:setMaximum(minWidth + width)

	if self.leftResizeBorder then
		self.leftResizeBorder:setMaximum(minWidth + width)
	end
end

function UIMDIWindow:getContentMinimumHeight()
	return self:getResizeMinimumHeight() - self:getBaseHeight()
end

function UIMDIWindow:getResizeMinimumHeight()
	return self.bottomResizeBorder:getMinimum()
end

function UIMDIWindow:getResizeMaximumHeight()
	return self.bottomResizeBorder:getMaximum()
end

function UIMDIWindow:getResizeMinimumWidth()
	return self.rightResizeBorder:getMinimum()
end

function UIMDIWindow:getResizeMaximumWidth()
	return self.rightResizeBorder:getMaximum()
end

function UIMDIWindow:isResizeable()
	return self.resizeEnabled and not self.isLocked and not self:isInScrollableDock()
end

function UIMDIWindow:isOpen()
	return self:isExplicitlyVisible()
end

function UIMDIWindow:isDocked()
	local parent = self:getParent()

	return isMDIDock(parent)
end

function UIMDIWindow:isInScrollableDock()
	local parent = self:getParent()

	return isMDIDock(parent) and parent.isScrollableLayout and parent:isScrollableLayout()
end

function UIMDIWindow:setSavable(savable)
	self.savable = savable
end

function UIMDIWindow:setAutoHideHeader(autoHideHeader)
	self.autoHideHeader = autoHideHeader

	self:updateDockState()
end

function UIMDIWindow:getTitle()
	return self.headerWidget:getText()
end

function UIMDIWindow:getContentsPanel()
	return self.contentsPanel
end

function UIMDIWindow:isMDIWindow()
	return true
end

function UIMDIWindow:getDockParent()
	return self.dockParent
end

function UIMDIWindow:updateResizeBorders()
	local topEnabled = true
	local bottomEnabled = true
	local leftEnabled = true
	local rightEnabled = true
	local parent = self:getParent()

	if isMDIDock(parent) then
		if parent:getLayoutType() == "horizontalBox" then
			bottomEnabled = false
		elseif parent:getLayoutType() == "verticalBox" then
			rightEnabled = false
		end

		topEnabled = false
		leftEnabled = false
	end

	if self.isMinimized then
		topEnabled = false
		bottomEnabled = false
	end

	if self.isLocked then
		topEnabled = false
		bottomEnabled = false
		leftEnabled = false
		rightEnabled = false
	end

	if self:isInScrollableDock() then
		topEnabled = false
		bottomEnabled = false
		leftEnabled = false
		rightEnabled = false
	end

	if self.bottomResizeBorder then
		self.bottomResizeBorder:setEnabled(self.resizeEnabled and bottomEnabled)
	end

	if self.rightResizeBorder then
		self.rightResizeBorder:setEnabled(self.resizeEnabled and rightEnabled)
	end

	if self.topResizeBorder then
		self.topResizeBorder:setEnabled(self.resizeEnabled and topEnabled)
	end

	if self.leftResizeBorder then
		self.leftResizeBorder:setEnabled(self.resizeEnabled and leftEnabled)
	end

	if self.bottomRightResizeBorder then
		self.bottomRightResizeBorder:setEnabled(self.resizeEnabled and bottomEnabled and rightEnabled)
	end

	if self.topRightResizeBorder then
		self.topRightResizeBorder:setEnabled(self.resizeEnabled and topEnabled and rightEnabled)
	end

	if self.bottomLeftResizeBorder then
		self.bottomLeftResizeBorder:setEnabled(self.resizeEnabled and bottomEnabled and leftEnabled)
	end

	if self.topLeftResizeBorder then
		self.topLeftResizeBorder:setEnabled(self.resizeEnabled and topEnabled and leftEnabled)
	end
end

function UIMDIWindow:animateLockWidget()
	if not self.lockWidget then
		return
	end

	self.lockWidget:check()

	local guarder = self:createOrGetGuarder()

	guarder:scheduleEvent(function()
		self.lockWidget:uncheck()
	end, 600)
end
