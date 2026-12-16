-- chunkname: @/assets/modules/uilib/uiwindow.klua

UIWindow = extends(UIWidget, "UIWindow")

function UIWindow.create()
	local window = UIWindow.internalCreate()

	window:setTextAlign(AlignmentFlag.Top)
	window:setDraggable(true)
	window:setAutoFocusPolicy(AutoFocusPolicy.First)

	return window
end

function UIWindow:onKeyDown(keyCode)
	if not g_keyboard.isAnyModifierPressed() then
		if keyCode == Key.Enter or keyCode == Key.NumpadEnter or keyCode == Key.ControllerButtonA then
			return emit(self, "onEnter")
		elseif (keyCode == Key.Escape or keyCode == Key.ControllerButtonB) and is_connected(self, "onEscape") then
			emit(self, "onEscape")

			return true
		end
	end
end

function UIWindow:onFocusChange(focused)
	if focused then
		self:raise()
	end
end

function UIWindow:onDragEnter(mousePos)
	self:breakAnchors()

	self.movingReference = {
		x = mousePos.x - self:getX(),
		y = mousePos.y - self:getY()
	}

	return true
end

function UIWindow:onDragLeave(droppedWidget, mousePos)
	local parent = self:getParent()

	if not parent or parent:getLayoutType() ~= "anchor" then
		return
	end

	local parentRect = parent:getPaddingRect()
	local widgetRect = self:getRect()
	local virtualOffset = parent:getVirtualOffset()
	local parentLeft = parentRect.x - virtualOffset.x
	local parentTop = parentRect.y - virtualOffset.y
	local parentRight = parentLeft + parentRect.width - 1
	local parentBottom = parentTop + parentRect.height - 1
	local widgetLeft = widgetRect.x
	local widgetTop = widgetRect.y
	local widgetRight = widgetLeft + widgetRect.width - 1
	local widgetBottom = widgetTop + widgetRect.height - 1
	local anchoredLeft = widgetLeft == parentLeft + self:getMarginLeft()
	local anchoredRight = widgetRight == parentRight - self:getMarginRight()
	local anchoredTop = widgetTop == parentTop + self:getMarginTop()
	local anchoredBottom = widgetBottom == parentBottom - self:getMarginBottom()

	if anchoredLeft then
		self:addAnchor(AnchorEdge.Left, "parent", AnchorEdge.Left)
	end

	if anchoredRight then
		self:addAnchor(AnchorEdge.Right, "parent", AnchorEdge.Right)
	end

	if not anchoredLeft and not anchoredRight then
		local parentCenter = parentLeft * 2 + parentRect.width - 1
		local widgetCenter = widgetLeft * 2 + widgetRect.width - 1
		local centerOffset = 2 * (self:getMarginLeft() - self:getMarginRight())

		if math.abs(widgetCenter - parentCenter - centerOffset) <= 1 then
			self:addAnchor(AnchorEdge.HorizontalCenter, "parent", AnchorEdge.HorizontalCenter)
		end
	end

	if anchoredTop then
		self:addAnchor(AnchorEdge.Top, "parent", AnchorEdge.Top)
	end

	if anchoredBottom then
		self:addAnchor(AnchorEdge.Bottom, "parent", AnchorEdge.Bottom)
	end

	if not anchoredTop and not anchoredBottom then
		local parentCenter = parentTop * 2 + parentRect.height - 1
		local widgetCenter = widgetTop * 2 + widgetRect.height - 1
		local centerOffset = 2 * (self:getMarginTop() - self:getMarginBottom())

		if math.abs(widgetCenter - parentCenter - centerOffset) <= 1 then
			self:addAnchor(AnchorEdge.VerticalCenter, "parent", AnchorEdge.VerticalCenter)
		end
	end
end

function UIWindow:onDragMove(mousePos, mouseMoved)
	local pos = {
		x = mousePos.x - self.movingReference.x,
		y = mousePos.y - self.movingReference.y
	}

	self:setPosition(pos)
	self:bindRectToParent()
end
