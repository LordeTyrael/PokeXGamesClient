-- chunkname: @/assets/modules/game_autoloot/loot_animation.klua

local _displayItems, _showNextItem, _removeNextItem, _setupItem, _sendCollectSound
local p_itemsToShow = {}
local p_itemsToRemove = {}

function startLootAnimation(items)
	for index, item in ipairs(items) do
		_setupItem(item.id, item.count, item.categoryConfig)
	end

	_displayItems()
end

function _displayItems()
	if e_guarderEvents:isAcquired("display-loot-items") then
		return
	end

	e_guarderEvents:rescheduleEvent("display-loot-items", function()
		_showNextItem()
		_sendCollectSound()
	end, ItemPreviewTimes.groupItemsDelay)
end

function _showNextItem()
	if table.empty(p_itemsToShow) then
		return
	end

	local item = p_itemsToShow[1]

	table.remove(p_itemsToShow, 1)
	item:applyTransition("opacity", 1, string.format("%ss quartic ease-inout", ItemPreviewTimes.fade / 1000))

	local transition = item:applyTransition("margin-top", 0, string.format("%ss quartic ease-inout", ItemPreviewTimes.fade / 1000))

	transition:setFinishedCallback(function()
		table.insert(p_itemsToRemove, item)
	end)

	local image = item:rchild("image")
	local imageTransition = image:applyTransition("opacity", 0.5, string.format("%ss cubic", ItemPreviewTimes.fade / 1000))

	imageTransition:setFinishedCallback(function()
		image:applyTransition("opacity", 1, string.format("%ss cubic", ItemPreviewTimes.fade / 1000))
	end)
	e_guarderEvents:scheduleEvent(_showNextItem, ItemPreviewTimes.differenceBetweenNextItem)
	e_guarderEvents:rescheduleEvent("fade-out", _removeNextItem, ItemPreviewTimes.display)
end

function _removeNextItem()
	if table.empty(p_itemsToRemove) or e_guarderEvents:isAcquired("fade-out") then
		return
	end

	local item = p_itemsToRemove[1]

	table.remove(p_itemsToRemove, 1)
	item:setId(string.format("widget-fadeout-%s", item:getIndex()))

	if not item:isDestroyed() then
		local transition = item:applyTransition("opacity", 1e-12, string.format("%ss", ItemPreviewTimes.fade / 1000))

		transition:setFinishedCallback(function()
			if not item:isDestroyed() then
				item:destroy()
			end
		end)
	end

	e_guarderEvents:scheduleEvent(_removeNextItem, ItemPreviewTimes.differenceBetweenNextItem)
end

function _setupItem(id, count, categoryConfig)
	local widgetId = "loot-" .. id
	local widget = e_autolootPanel:child(widgetId)
	local item = widget and widget:rchild("item")

	if not widget then
		widget = e_styler:createWidget("AutoLootItem", e_autolootPanel)
		widget.initialMarginTop = widget:getMarginTop()

		widget:setId(widgetId)
		widget:rchild("image"):setImageSource(categoryConfig.image)

		item = widget:rchild("item")

		item:setItemId(id)
		item:setText(count > 1 and count or "")
		table.insert(p_itemsToShow, widget)

		if table.empty(p_itemsToRemove) then
			widget:setOpacity(1e-12)
		end
	else
		local itemCount = tonumber(item:getText()) or 1

		count = count + itemCount

		item:setText(count)

		local sourceFontSize = dpunittopixels(item.fontSize)

		item:applyAnimation("font-size", "100ms 2 alternate", OTMLNode.fromTable({
			sourceFontSize,
			sourceFontSize * 1.2
		}))
		e_guarderEvents:rescheduleEvent("fade-out", _removeNextItem, ItemPreviewTimes.display)
	end

	item:setItemCount(count)
end

function _sendCollectSound()
	if not table.empty(p_itemsToRemove) or e_guarderEvents:isAcquired("collect-sound") then
		return
	end

	g_game.playInterfaceSound("loot_01")
	e_guarderEvents:hold("collect-sound", 2500)
end
