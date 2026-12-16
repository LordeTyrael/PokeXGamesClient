-- chunkname: @/assets/modules/uilib/uibutton.klua

UIButton = extends(UIWidget, "UIButton")

function UIButton.create()
	local button = UIButton.internalCreate()

	button.mouseButton = MouseButton.Left

	button:setFocusable(false)

	return button
end

function UIButton:onClick(pos, button)
	if not self.mouseButton then
		return
	end

	if type(self.mouseButton) == "table" then
		return not table.contains(self.mouseButton, button)
	end

	return button ~= self.mouseButton
end

function UIButton:onStyleApply(styleName, styleNode)
	UIWidget.onStyleApply(self, styleName, styleNode)

	for id, node in pairs(styleNode:children()) do
		local parsed = true

		if node:tag() == "mouse-buttons" then
			self.mouseButton = {}

			for cId, cNode in pairs(node:children()) do
				cNode:justParsed()

				local button = cNode:valueString()

				if MouseButton[button] then
					table.insert(self.mouseButton, MouseButton[button])
				else
					lError("unknown mouse button \"%s\" in style \"%s\"", button, styleName)
				end
			end
		else
			parsed = false
		end

		if parsed then
			node:justParsed()
		end
	end
end

function UIButton:onMouseUp(pos, button)
	return self:isPressed(button)
end

function UIButton:setMouseButton(mouseButton)
	self.mouseButton = mouseButton
end
