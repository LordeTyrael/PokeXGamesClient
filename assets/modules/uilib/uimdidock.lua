-- chunkname: @/assets/modules/uilib/uimdidock.klua

UIMDIDock = extends(UIScrollArea, "UIMDIDock")

local function isMDIWindow(widget)
	return widget and widget.isMDIWindow and widget:isMDIWindow()
end

local function isMDIDock(widget)
	return widget and widget.isMDIDock and widget:isMDIDock()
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

function UIMDIDock.create()
	local mdiDock = UIMDIDock.internalCreate()

	mdiDock:setPhantom(true)

	return mdiDock
end

function UIMDIDock:isMDIDock()
	return true
end

function UIMDIDock:getDockFamily()
	return self.dockFamily
end

function UIMDIDock:setDockFamily(dockFamily)
	self.dockFamily = dockFamily
end

function UIMDIDock:canDock(widget)
	if not isMDIWindow(widget) or widget:isDestroyed() then
		return false
	end

	if self.dockFamily and widget:getDockParent() ~= self.dockFamily then
		return false
	end

	return not hasAncestor(self, widget)
end

function UIMDIDock:getHostWindow()
	local parent = self:getParent()

	while parent do
		if isMDIWindow(parent) then
			return parent
		end

		parent = parent:getParent()
	end
end

function UIMDIDock:getUndockedParent(widget)
	local dock = self
	local fallbackParent = self:getParent()
	local visited = {}

	while dock and not visited[dock] do
		visited[dock] = true

		local hostWindow = dock:getHostWindow()

		if not hostWindow then
			local parent = dock:getParent() or fallbackParent

			if parent and not hasAncestor(parent, widget) then
				return parent
			end

			break
		end

		local hostParent = hostWindow:getParent()

		if not isMDIDock(hostParent) then
			if hostParent and not hasAncestor(hostParent, widget) then
				return hostParent
			end

			break
		end

		fallbackParent = hostParent:getParent() or fallbackParent
		dock = hostParent
	end

	if fallbackParent and not hasAncestor(fallbackParent, widget) then
		return fallbackParent
	end

	if g_rootWidget and g_rootWidget ~= widget and not hasAncestor(g_rootWidget, widget) then
		return g_rootWidget
	end
end

function UIMDIDock:getMovableStartIndex()
	local index = 1

	for i, child in ipairs(self:getChildren()) do
		if not isMDIWindow(child) then
			index = i + 1
		end
	end

	return index
end

function UIMDIDock:getDropPosition(mousePos)
	local children = self:getChildren()
	local startIndex = self:getMovableStartIndex()
	local vertical = self:getLayoutType() == "verticalBox"
	local lastMovableChild

	for i = startIndex, #children do
		local child = children[i]

		if isMDIWindow(child) and child:isVisible() then
			lastMovableChild = child

			local center, mousePosition

			if vertical then
				center = child:getY() + child:getHeight() / 2
				mousePosition = mousePos.y
			else
				center = child:getX() + child:getWidth() / 2
				mousePosition = mousePos.x
			end

			if mousePosition < center then
				return i, child, true
			end
		end
	end

	if lastMovableChild then
		return self:getChildIndex(lastMovableChild) + 1, lastMovableChild, false
	end

	return startIndex, nil, false
end

function UIMDIDock:hasScrollBarForLayout(layoutType)
	if layoutType == "verticalBox" then
		return self:hasVerticalScrollBar()
	elseif layoutType == "horizontalBox" then
		return self:hasHorizontalScrollBar()
	end

	return false
end

function UIMDIDock:isScrollableLayout()
	return self:hasScrollBarForLayout(self:getLayoutType())
end

function UIMDIDock:fitScrollableChildren(layoutType)
	local paddingRect = self:getPaddingRect()
	local children = self:getChildren()

	for i = 1, #children do
		local child = children[i]

		if child:isExplicitlyVisible() and isMDIWindow(child) then
			if layoutType == "verticalBox" then
				local width = paddingRect.width - child:getMarginLeft() - child:getMarginRight()

				child:setWidth(math.max(width, 0))
			elseif layoutType == "horizontalBox" then
				local height = paddingRect.height - child:getMarginTop() - child:getMarginBottom()

				child:setHeight(math.max(height, 0), true)
			end
		end
	end
end

function UIMDIDock:fitAllHorizontal(noRemoveChild)
	local sumWidth = 0
	local children = self:getChildren()

	for i = 1, #children do
		if children[i]:isVisible() then
			sumWidth = sumWidth + children[i]:getWidth()
		end
	end

	local selfWidth = self:getWidth() - (self:getPaddingLeft() + self:getPaddingRight())

	if sumWidth <= selfWidth then
		return
	end

	local widgetsToBeResized = {}
	local neededSpace = sumWidth - selfWidth
	local canResize = false

	for i = #children, 1, -1 do
		local child = children[i]

		if child ~= noRemoveChild and isMDIWindow(child) and child:isVisible() and child:isResizeable() then
			local childWidth = child:getWidth()
			local availableSpace = childWidth - child:getResizeMinimumWidth()

			if availableSpace > 0 then
				local removedSpace = math.min(neededSpace, availableSpace)

				neededSpace = neededSpace - removedSpace

				table.insert(widgetsToBeResized, {
					widget = child,
					newWidth = childWidth - removedSpace
				})

				if neededSpace <= 0 then
					canResize = true

					break
				end
			end
		end
	end

	if canResize then
		for _, child in ipairs(widgetsToBeResized) do
			child.widget:setWidth(child.newWidth, true)
		end

		sumWidth = selfWidth
	else
		local maximumWidth = selfWidth - (sumWidth - noRemoveChild:getWidth())

		if isMDIWindow(noRemoveChild) and noRemoveChild:isResizeable() and maximumWidth >= noRemoveChild:getResizeMinimumWidth() then
			sumWidth = sumWidth - noRemoveChild:getWidth() + maximumWidth

			local guarder = self:createOrGetGuarder()

			guarder:addEvent(function()
				noRemoveChild:setWidth(maximumWidth)
			end)
		end
	end

	local removeChildren = {}

	for i = #children, 1, -1 do
		if sumWidth <= selfWidth then
			break
		end

		local child = children[i]

		if child ~= noRemoveChild and child:isVisible() and not child.save then
			local childWidth = child:getWidth()

			sumWidth = sumWidth - childWidth

			table.insert(removeChildren, child)
		end
	end

	for i = #children, 1, -1 do
		if sumWidth <= selfWidth then
			break
		end

		local child = children[i]

		if child ~= noRemoveChild and child:isVisible() and child.save then
			local childWidth = child:getWidth()

			sumWidth = sumWidth - childWidth

			table.insert(removeChildren, child)
		end
	end

	return removeChildren
end

function UIMDIDock:fitAllVertical(noRemoveChild)
	local sumHeight = 0
	local children = self:getChildren()

	for i = 1, #children do
		if children[i]:isVisible() then
			sumHeight = sumHeight + children[i]:getHeight()
		end
	end

	local selfHeight = self:getHeight() - (self:getPaddingTop() + self:getPaddingBottom())

	if sumHeight <= selfHeight then
		return
	end

	local widgetsToBeResized = {}
	local neededSpace = sumHeight - selfHeight
	local canResize = false

	for i = #children, 1, -1 do
		local child = children[i]

		if child ~= noRemoveChild and isMDIWindow(child) and child:isVisible() and child:isResizeable() then
			local childHeight = child:getHeight()
			local availableSpace = childHeight - child:getResizeMinimumHeight()

			if availableSpace > 0 then
				local removedSpace = math.min(neededSpace, availableSpace)

				neededSpace = neededSpace - removedSpace

				table.insert(widgetsToBeResized, {
					widget = child,
					newHeight = childHeight - removedSpace
				})

				if neededSpace <= 0 then
					canResize = true

					break
				end
			end
		end
	end

	if canResize then
		for _, child in ipairs(widgetsToBeResized) do
			child.widget:setHeight(child.newHeight, true)
		end

		sumHeight = selfHeight
	else
		local maximumHeight = selfHeight - (sumHeight - noRemoveChild:getHeight())

		if isMDIWindow(noRemoveChild) and noRemoveChild:isResizeable() and maximumHeight >= noRemoveChild:getResizeMinimumHeight() then
			sumHeight = sumHeight - noRemoveChild:getHeight() + maximumHeight

			local guarder = self:createOrGetGuarder()

			guarder:addEvent(function()
				noRemoveChild:setHeight(maximumHeight)
			end)
		end
	end

	local removeChildren = {}

	for i = #children, 1, -1 do
		if sumHeight <= selfHeight then
			break
		end

		local child = children[i]

		if child ~= noRemoveChild and child:isVisible() and not child.save then
			local childHeight = child:getHeight()

			sumHeight = sumHeight - childHeight

			table.insert(removeChildren, child)
		end
	end

	for i = #children, 1, -1 do
		if sumHeight <= selfHeight then
			break
		end

		local child = children[i]

		if child ~= noRemoveChild and child:isVisible() and child.save then
			local childHeight = child:getHeight()

			sumHeight = sumHeight - childHeight

			table.insert(removeChildren, child)
		end
	end

	return removeChildren
end

function UIMDIDock:fitAll(noRemoveChild)
	if not self:isVisible() then
		return
	end

	if not noRemoveChild then
		local children = self:getChildren()

		if #children > 0 then
			noRemoveChild = children[#children]
		else
			return
		end
	end

	local removeChildren
	local layoutType = self:getLayoutType()

	if self:hasScrollBarForLayout(layoutType) then
		self:fitScrollableChildren(layoutType)
		self:updateScrollBars()

		return
	end

	if layoutType == "verticalBox" then
		removeChildren = self:fitAllVertical(noRemoveChild)
	elseif layoutType == "horizontalBox" then
		removeChildren = self:fitAllHorizontal(noRemoveChild)
	end

	if removeChildren then
		for i = 1, #removeChildren do
			if isMDIWindow(removeChildren[i]) then
				removeChildren[i]:close(true)
			end
		end
	end
end

function UIMDIDock:onDrop(widget, mousePos)
	if not self:canDock(widget) then
		return false
	end

	local index = self:getChildCount() + 1

	if widget.movedDock == self and widget.movedIndex then
		index = widget.movedIndex
	end

	local minimumIndex = self:getMovableStartIndex()

	widget:setParent(self)

	index = math.clamp(index, minimumIndex, self:getChildCount())

	widget:clearDockPreview()
	self:moveChildToIndex(widget, index)
	self:fitAll(widget)

	return true
end

function UIMDIDock:scheduleOrder()
	if self.orderScheduled then
		return
	end

	self.orderScheduled = true

	local guarder = self:createOrGetGuarder()

	guarder:addEvent(function()
		self.orderScheduled = false

		self:order()
	end)
end

function UIMDIDock:order()
	local indexedChildren = {}

	for _, child in ipairs(self:getChildren()) do
		if child.isMDIWindow and child:isMDIWindow() then
			if not child.loaded then
				return false
			end

			if child.mdiDockIndex then
				table.insert(indexedChildren, child)
			end
		end
	end

	table.sort(indexedChildren, function(first, second)
		return first.mdiDockIndex < second.mdiDockIndex
	end)

	local childCount = self:getChildCount()

	for _, child in ipairs(indexedChildren) do
		local index = math.clamp(child.mdiDockIndex, 1, childCount)

		self:moveChildToIndex(child, index)

		child.mdiDockIndex = nil
	end

	return true
end

function UIMDIDock:saveChildren()
	local children = self:getChildren()
	local ignoreIndex = 0

	for i = 1, #children do
		if children[i].save then
			children[i]:saveParentIndex(self:getId(), i - ignoreIndex)
		else
			ignoreIndex = ignoreIndex + 1
		end
	end
end

function UIMDIDock:onGeometryChange(oldRect, newRect)
	self:fitAll()
end

function UIMDIDock:onStyleApply(styleName, styleNode)
	UIScrollArea.onStyleApply(self, styleName, styleNode)

	for id, node in pairs(styleNode:children()) do
		local parsed = true

		if node:tag() == "dock-family" then
			self:setDockFamily(node:valueString())
		else
			parsed = false
		end

		if parsed then
			node:justParsed()
		end
	end
end
