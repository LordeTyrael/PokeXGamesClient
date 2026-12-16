-- chunkname: @/assets/modules/gameui/uimdiwindow.klua

local function getActivePanel()
	local gameRightPanel = g_gameRootPanel:child("gameRightPanel")
	local gameLeftPanel = g_gameRootPanel:child("gameLeftPanel")

	if gameRightPanel:isExplicitlyVisible() then
		return gameRightPanel
	elseif gameLeftPanel:isExplicitlyVisible() then
		return gameLeftPanel
	else
		return g_gameRootPanel
	end
end

function UIMDIWindow:setup(baseParent, opened)
	self:setBaseParent(baseParent)
	self:loadSettings(self.baseParent, opened)
end

function UIMDIWindow:setBaseParent(baseParent)
	if not baseParent or not baseParent:isExplicitlyVisible() then
		self.baseParent = getActivePanel()
	else
		self.baseParent = baseParent
	end

	self:setParent(self.baseParent)
end

function UIMDIWindow:onGeometryChange()
	self:fitOnParent()
	self:adjustTitle()
end

function UIMDIWindow:setTitle(title)
	self.title = title

	self:adjustTitle()
end

function UIMDIWindow:getTitle()
	return self.title or self.headerWidget:getText()
end

function UIMDIWindow:adjustTitle()
	if not self.title then
		self.title = self.headerWidget:getText()
	end

	local guarder = self:createOrGetGuarder()

	guarder:rescheduleEvent("adjust-title", function()
		gameutil.formatWidgetTextWithDots(self.headerWidget, self.title, self.headerWidget:getWidth() - self.headerWidget:getTextPaddingLeft() - self.headerWidget:getTextPaddingRight())

		if self.title ~= self.headerWidget:getText() then
			self:setTooltip(self.title)
		else
			self:setTooltip("")
		end
	end)
end
