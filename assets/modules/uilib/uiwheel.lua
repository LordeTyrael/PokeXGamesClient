-- chunkname: @/assets/modules/uilib/uiwheel.klua

UIWheel = extends(UIWidget, "UIWheel")

local function isAngleInRange(angle, range)
	if range.min > range.max then
		return angle <= range.max or angle >= range.min
	end

	return angle >= range.min and angle <= range.max
end

function UIWheel.create()
	local wheel = UIWheel.internalCreate()

	wheel.options = {}
	wheel.currentIndex = -1

	return wheel
end

function UIWheel:onStyleApply(styleName, styleNode)
	UIWidget.onStyleApply(self, styleName, styleNode)

	for node in values(styleNode:children()) do
		local parsed = true

		if node:tag() == "options" then
			for cId, cNode in pairs(node:children()) do
				local tag = cNode:tag()

				cNode:justParsed()

				if tag and tag ~= "" then
					local angles = string.explode(cNode:valueString(), " ")

					self:addOption(tag, {
						min = tonumber(angles[1]),
						max = tonumber(angles[2])
					})
				else
					self:addOption(cNode:valueString())
				end
			end
		elseif node:tag() == "data" then
			for cId, cNode in pairs(node:children()) do
				local option = self.options[cId]

				if option then
					option.data = cNode:valueString()
				end
			end
		elseif node:tag() == "inner-radius" then
			local radius = node:valueNumber()

			self.innerRadius = radius > 0 and radius or nil
		elseif node:tag() == "outer-radius" then
			local radius = node:valueNumber()

			self.outerRadius = radius > 0 and radius or nil
		else
			parsed = false
		end

		if parsed then
			node:justParsed()
		end
	end
end

function UIWheel:addOption(data, angle)
	for i = 1, #self.options + 1 do
		if not self.options[i] then
			table.insert(self.options, i, {
				data = data,
				angle = angle
			})

			if i == 1 then
				self:setCurrentIndex(i)
			end

			return i
		end
	end
end

function UIWheel:setCurrentIndex(index, userEdit)
	if index >= 1 and index <= #self.options then
		local v = self.options[index]
		local lastIndex = self.currentIndex

		self.currentIndex = index

		emit(self, "onOptionChange", v.data, lastIndex)

		if userEdit then
			emit(self, "onOptionEdit", v.data, lastIndex)
		end
	end
end

function UIWheel:setHoveredOption(option)
	local previousOption = self.hoveredOption

	if option == previousOption then
		return
	end

	self.hoveredOption = option

	if option then
		option:focus()
	else
		self:focusChild(nil)
	end

	emit(self, "onHoveredOptionChange", option, previousOption)
end

function UIWheel:updateHoveredOption(mousePos)
	local option = self:getOptionAt(mousePos)

	self:setHoveredOption(option)

	return option
end

function UIWheel:selectNextOption(rotate)
	if #self.options > 1 then
		if rotate and self.currentIndex == #self.options then
			self:setCurrentIndex(1, false)

			return
		end

		self:setCurrentIndex(self.currentIndex + 1, false)
	end
end

function UIWheel:selectPreviousOption(rotate)
	if #self.options > 1 then
		if rotate and self.currentIndex == 1 then
			self:setCurrentIndex(#self.options, false)

			return
		end

		self:setCurrentIndex(self.currentIndex - 1, false)
	end
end

function UIWheel:getOptionCount()
	if #self.options > 0 then
		return #self.options
	end

	return #self:getChildren()
end

function UIWheel:getOption(index)
	if #self.options > 0 then
		return self.options[index] and self.options[index].data
	end

	return self:getChildren()[index]
end

function UIWheel:getOptionIndex(data)
	if #self.options == 0 then
		return table.find(self:getChildren(), data)
	end

	for i, option in ipairs(self.options) do
		if option.data == data then
			return i
		end
	end
end

function UIWheel:getOptionIndexAt(mousePos)
	local count = self:getOptionCount()

	if not mousePos or count == 0 then
		return
	end

	local rect = self:getRect()
	local radius = rect.width / 2
	local centerPos = {
		x = rect.x + radius,
		y = rect.y + rect.height / 2
	}
	local dx = mousePos.x - centerPos.x
	local dy = mousePos.y - centerPos.y
	local distance = math.sqrt(dx * dx + dy * dy)

	if self.innerRadius and distance < radius * self.innerRadius or self.outerRadius and distance > radius * self.outerRadius then
		return
	end

	local hasAngles = false
	local angle = math.round(math.getAngleBetweenPoints(mousePos.x, mousePos.y, centerPos.x, centerPos.y))

	for i, option in ipairs(self.options) do
		if option.angle then
			hasAngles = true

			if isAngleInRange(angle, option.angle) then
				return i
			end
		end
	end

	if hasAngles then
		return
	end

	local optionAngle = 360 / count
	local mouseAngle = (math.deg(math.atan2(dy, dx)) + 90) % 360

	return math.floor((mouseAngle + optionAngle / 2) / optionAngle) % count + 1
end

function UIWheel:getOptionAt(mousePos)
	local index = self:getOptionIndexAt(mousePos)

	return index and self:getOption(index)
end

function UIWheel:getHoveredOption()
	return self.hoveredOption
end

function UIWheel:onMouseDown(mousePos)
	local index = self:getOptionIndexAt(mousePos)

	if index then
		self:setCurrentIndex(index, true)
	end

	return true
end
