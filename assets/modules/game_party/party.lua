-- chunkname: @/assets/modules/game_party/party.klua

e_opCode = AdditionalExtendedIds.Party

local p_isTrackingMouse, p_isTrackingMember
local p_localPlayerIsLeader = false
local p_members = {}
local p_membersMinimapWidgets = {}
local p_invites = {}

TASK_SOLO = 1
TASK_RANDOM = 2
TASK_SEQUENCE = 3
TASK_BALANCE = 4
LOOT_SOLO = 1
LOOT_SHARED = 2
LOOT_RANDOM = 3
EXP_SOLO = 1
EXP_SHARED = 2

function init()
	e_styler = g_styler:fork("widgets/styles")

	e_styler:import("widgets/addMemberDialog")
	e_styler:import("widgets/createParty")
	e_styler:import("widgets/generalTab")
	e_styler:import("widgets/manageParty")

	e_createWindow = e_styler:createWidget("CreatePartyWindow", g_gameRootPanel)
	e_inviteList = e_createWindow:rchild("inviteList")
	e_manageWindow = e_styler:createWidget("ManagePartyWindow", g_gameRootPanel)
	e_addMemberDialog = e_styler:createWidget("AddMemberDialogWindow", e_manageWindow)
	e_inputAddMemberName = e_addMemberDialog:rchild("memberName")
	e_generalPanel = e_manageWindow:rchild("generalPanel")
	e_membersList = e_generalPanel:rchild("memberList")
	e_leaveOrDisbandButton = e_generalPanel:rchild("leaveOrDisbandButton")
	e_addMemberButton = e_generalPanel:rchild("addMemberButton")
	e_lockExpButton = e_generalPanel:rchild("lockExpButton")
	e_lockLootButton = e_generalPanel:rchild("lockLootButton")
	e_lockTaskButton = e_generalPanel:rchild("lockTaskButton")
	e_currentPartyOption = e_manageWindow:rchild("currentParty")
	e_comboBoxExp = e_manageWindow:rchild("optionsExp")

	e_comboBoxExp:addOption(tr("Individual"), EXP_SOLO)
	e_comboBoxExp:addOption(tr("Shared"), EXP_SHARED)

	e_comboBoxLoot = e_manageWindow:rchild("optionsLoot")

	e_comboBoxLoot:addOption(tr("Individual"), LOOT_SOLO)
	e_comboBoxLoot:addOption(tr("Shared"), LOOT_SHARED)
	e_comboBoxLoot:addOption(tr("Random"), LOOT_RANDOM)

	e_comboBoxTask = e_manageWindow:rchild("optionsTask")

	e_comboBoxTask:addOption(tr("Individual"), TASK_SOLO)
	e_comboBoxTask:addOption(tr("Random"), TASK_RANDOM)
	e_comboBoxTask:addOption(tr("Sequence"), TASK_SEQUENCE)
	e_comboBoxTask:addOption(tr("Balance"), TASK_BALANCE)
	g_game.handleExtended(e_opCode, onReceiveOpCode)

	e_memberPopup = e_styler:createWidget("MemberPopup", g_gameRootPanel)

	e_memberPopup:hide()

	e_guarderTrack = guarder.new()
	e_guarder = guarder.new(e_createWindow, e_manageWindow, e_memberPopup, e_guarderTrack)

	e_guarder:connect(g_game, "onGameEnd", offline)
	e_guarder:connect(LocalPlayer, "onPositionChange", _onWalk)
	e_guarder:connect(e_currentPartyOption, "onOptionEdit", onChangeActiveParty)
	e_guarder:connect(e_comboBoxLoot, "onOptionEdit", onEditLootType)
	e_guarder:connect(e_comboBoxExp, "onOptionEdit", onEditExpType)
	e_guarder:connect(e_comboBoxTask, "onOptionEdit", onEditTaskType)
	e_guarder:connect(e_memberPopup, "onVisibilityChange", function(self, visible)
		if not visible and p_isTrackingMouse then
			p_isTrackingMouse = nil

			e_guarderTrack:releaseAll()
		end
	end)
	e_guarder:connect(e_createWindow, "onVisibilityChange", function(self, visible)
		onChangeNewPartyWindowVisibility(visible)
	end)

	if modules.game_minimap then
		e_guarder:connect(modules.game_minimap.getMinimapWidget(), "onCameraFloorChange", onCameraFloorChange)
	end

	if modules.game_analyzer then
		e_guarder:connect(modules.game_analyzer, "onChangeAnalyzerWindowVisibility", onChangeAnalyzerWindowVisibility)
		onChangeAnalyzerWindowVisibility(modules.game_analyzer.getAnalyzerWindow():isOpen())
	end

	if modules.game_groupcooldown then
		e_guarder:connect(modules.game_groupcooldown, "onChangeCooldownWindowVisibility", onChangeCooldownWindowVisibility)
		onChangeCooldownWindowVisibility(modules.game_groupcooldown.getCooldownWindow():isOpen())
	end

	TeamFinder.init()
	hide()
end

function terminate()
	g_game.unhandleExtended(e_opCode)
	TeamFinder.terminate()
	e_guarder:destroy()
	_destroyMinimapMemberWidgets()
end

function openCreateWindow()
	e_createWindow:raiseActivate()
	getTopMenuButton():setOn(true)
end

function openPartyWindow()
	hideCreateWindow()
	e_manageWindow:raiseActivate()
	getTopMenuButton():setOn(true)
end

function offline()
	p_members = {}

	_remAlertIcon()
	hide()
	_destroyMinimapMemberWidgets()
end

function show()
	if not e_createWindow:isVisible() and not e_manageWindow:isVisible() then
		_requestPartyWindow()
	end
end

function hide()
	hidePartyWindow()
	hideCreateWindow()
	hideTeamFinderWindow()
end

function hidePartyWindow()
	e_manageWindow:hide()
	getTopMenuButton():setOn(false)
end

function hideCreateWindow()
	e_createWindow:hide()
	getTopMenuButton():setOn(false)
end

function toggle()
	if e_createWindow:isVisible() or e_manageWindow:isVisible() then
		hide()
	else
		_requestPartyWindow()
	end
end

function onReceiveOpCode(params)
	if TeamFinder.onReceiveOpCode(params) then
		return
	end

	local action = params.action

	if action == "open-create" then
		if params.invites then
			_parseInvites(params.invites, true)
		end

		e_createWindow:rchild("createButton"):setVisible(params.canCreatePrivate)
		e_createWindow:rchild("publicButton"):setOn(not params.canCreatePrivate)
		openCreateWindow()
		_remAlertIcon()
	elseif action == "show-topbutton" then
		-- block empty
	elseif action == "add-invites" then
		_parseInvites(params.invites)

		if #params.invites > 0 then
			_addAlertIcon()
		end
	elseif action == "add-invite" then
		_addInvite(params.id, params.leaderName, params.leaderClan, true)
	elseif action == "rem-invite" then
		_remInvite(params.id)
	elseif action == "open-party" then
		local config = params.config
		local members = params.members

		_parseConfig(config)
		_parseMembers(members, config.isLeader)
		openPartyWindow()
		_remAlertIcon()
	elseif action == "update-members" then
		local members = params.members

		_parseMembers(members, params.isLeader)
	elseif action == "update-config" then
		local config = params.config

		_parseConfig(config)
	elseif action == "hide-all" then
		hide()
		_destroyMinimapMemberWidgets()
	elseif action == "update-member-data" then
		_parseUpdateMemberData(params.memberId, params.pos, params.name, params.outfit, params.dir, params.isInRange)
	elseif action == "update-member-pos" then
		local memberId = params[1]
		local x = params[2]
		local y = params[3]
		local z = params[4]
		local dir = params[5]
		local isInRange = params[6]

		_parseUpdateMemberPos(memberId, {
			x = x,
			y = y,
			z = z
		}, dir, isInRange)
	elseif action == "update-popup-memberinfo" then
		_parseUpdatePopupMemberInfo(params.memberId, params.infos)
	elseif action == "show-alert-icon" then
		_addAlertIcon()
	else
		lWarning("unhandled opcode " .. action)
	end
end

function localPlayerIsLeader()
	return p_localPlayerIsLeader
end

function localPlayerIsInvitedByPlayer(name)
	for _, invite in pairs(p_invites) do
		if invite.leaderName == name then
			return true
		end
	end

	return false
end

function localPlayerIsInParty()
	return not table.empty(p_members)
end

function invitePlayerByName(name)
	_sendInvite(name)
end

function revokeInviteByName(name)
	_sendRevokeInvite(name)
end

function kickMember(name)
	_sendKickMember(name)
end

function isPlayerInvited(name)
	for _, member in ipairs(p_members) do
		if member.name == name and member.isInvited then
			return true
		end
	end

	return false
end

function isPlayerMember(name)
	for _, member in ipairs(p_members) do
		if member.name == name and not member.isInvited then
			return true
		end
	end

	return false
end

function onClickRefuseInvitedMember(self)
	local id = self.invitedId

	self:destroy()
	_sendRefuseInvite(id)
end

function onClickCreateButton(self)
	e_createWindow:hide()
	_createGroup()
end

function onClickAddMemberButton(self)
	e_addMemberDialog:show()
	e_addMemberDialog:raise()
	e_addMemberDialog:focus()
	e_addMemberDialog:lock()
end

function closeAddMemberDialog()
	e_addMemberDialog:unlock()
	e_addMemberDialog:hide()
	e_manageWindow:raise()
	e_manageWindow:focus()
	e_inputAddMemberName:setText("")
end

function trackMinimapMemberPos(member)
	if p_isTrackingMember then
		untrackMinimapMembers()
	end

	if type(member) == "userdata" then
		member = member.memberData.id
	end

	local widget = p_membersMinimapWidgets[member]

	if widget then
		p_isTrackingMember = true
		widget.isTrackingPos = true

		if widget.lastPosition then
			modules.game_minimap.getMinimapWidget():moveToPosition(widget.lastPosition, true)
		end
	end
end

function untrackMinimapMembers(resetPosition)
	for widget in ivalues(e_membersList:getChildren()) do
		local trackPositionAction = widget:rchild("trackPositionAction")

		if trackPositionAction then
			widget:rchild("trackPositionAction"):uncheck()
		end

		if widget.memberData then
			local minimapWidget = p_membersMinimapWidgets[widget.memberData.id]

			if minimapWidget then
				minimapWidget.isTrackingPos = nil
			end
		end
	end

	if p_isTrackingMember then
		p_isTrackingMember = nil

		if resetPosition then
			modules.game_minimap.getMinimapWidget():reset(true)
		end
	end
end

function onCameraFloorChange()
	for widget in values(p_membersMinimapWidgets) do
		if not widget:isDestroyed() then
			_updateMinimapMemberVisibility(widget)
		end
	end
end

function onClickInviteMember()
	local name = e_inputAddMemberName:getText()

	_sendInvite(name)
	closeAddMemberDialog()
end

function acceptPlayerInvite(name)
	for id, invite in pairs(p_invites) do
		if invite.leaderName == name then
			_sendAcceptInvitation(id)

			return
		end
	end
end

function onAcceptInvite(self)
	local partyId = tonumber(self.partyId)

	hide()
	_sendAcceptInvitation(partyId)
end

function onRejectInvite(self)
	local partyId = tonumber(self.partyId)

	_sendRejectInvitation(partyId)
end

function onChangeActiveParty(self, text, data)
	local partyId = data

	_sendChangeCurrentParty(partyId)
end

function onEditExpType(self, text, data)
	_sendEditExpType(data)
end

function onEditLootType(self, text, data)
	_sendEditLootType(data)
end

function onEditTaskType(self, text, data)
	_sendEditTaskType(data)
end

function _onRightClickMember(widget, mousePos, button)
	if button == MouseButton.Right then
		local memberName = widget.memberData and widget.memberData.name

		if memberName and memberName ~= g_game.getCharacterName() then
			local menu = e_styler:createWidget("PopupMenu")

			menu:addOption(tr("Add %s to friends list", memberName), function()
				g_game.addVip(memberName)
			end)
			menu:addOption(tr("Message to %s", memberName), function()
				g_game.openPrivateChannel(memberName)
			end)
			menu:display(mousePos)
		end
	end
end

function getTopMenuButton()
	return modules.game_topmenu.getButton("partyButton")
end

function onChangeAnalyzerWindowVisibility(open)
	local analyzerButton = e_generalPanel:rchild("analyzerButton")

	analyzerButton:setChecked(open)
end

function onChangeCooldownWindowVisibility(open)
	local cooldownsButton = e_generalPanel:rchild("cooldownsButton")

	cooldownsButton:setChecked(open)
end

function onChangeNewPartyWindowVisibility(open)
	local newPartyButton = e_generalPanel:rchild("newPartyButton")

	newPartyButton:setChecked(open)
end

function _onWalk(creature, newPos, oldPos)
	if p_isTrackingMember then
		untrackMinimapMembers(true)
	end

	local minimap = modules.game_minimap.getMinimapWidget()
	local fromPos = g_localPlayer:getPosition()

	for memberId, minimapWidget in pairs(p_membersMinimapWidgets) do
		local toPos = minimap:getTilePosition(minimapWidget:getPosition())
		local color = Color.fromAlias("pallet-orange-idle")

		if math.floor(g_localPlayer:getDistance(toPos)) <= 14 then
			color = Color.fromAlias("pallet-green-idle")
		end

		local memberWidget = _getMemberWidgetById(memberId)

		if memberWidget then
			memberWidget:setColor(color)
			memberWidget:setIconColor(color)
		end
	end
end

function _getMemberInfoByName(name)
	for member in values(p_members) do
		if member.name:lower() == name:lower() then
			return member
		end
	end

	return nil
end

function _getMemberWidgetById(memberId)
	local members = e_membersList:getChildren()

	for _, widget in ipairs(members) do
		if widget.memberData and widget.memberData.id == memberId then
			return widget
		end
	end
end

function _destroyMinimapMemberWidgets()
	untrackMinimapMembers()
	modules.game_minimap.removeMembers()

	for widget in values(p_membersMinimapWidgets) do
		if not widget:isDestroyed() then
			widget:destroy()
		end
	end

	p_membersMinimapWidgets = {}
end

function _destroyMinimapMemberWidget(memberId)
	local widget = p_membersMinimapWidgets[memberId]

	if widget and not widget:isDestroyed() then
		if widget.isTrackingPos then
			untrackMinimapMembers()
		end

		widget:destroy()

		p_membersMinimapWidgets[memberId] = nil
	end

	modules.game_minimap.removeMember(memberId)
end

function _updateMinimapMemberData(memberId, pos, name, outfit, dir)
	local widget = p_membersMinimapWidgets[memberId]
	local minimap = modules.game_minimap.getMinimapWidget()

	if not widget then
		widget = e_styler:createWidget("MinimapMember", minimap:child("minimapMembers"))
		p_membersMinimapWidgets[memberId] = widget

		widget:setTooltip(name)
	end

	local memberWidget = _getMemberWidgetById(memberId)

	if memberWidget and not memberWidget:rchild("trackPositionAction") then
		_addAction(memberWidget, "trackPosition")
	end

	widget:setOutfit(outfit)
	modules.game_minimap.updateMember(memberId, name, pos, outfit)
	_updateMinimapMemberPos(memberId, pos, dir)
end

function _updateMinimapMemberPos(memberId, pos, dir)
	local widget = p_membersMinimapWidgets[memberId]

	if not widget then
		return
	end

	local minimap = modules.game_minimap.getMinimapWidget()

	widget:setDirection(dir)

	widget.lastPosition = pos

	minimap:child("minimapMembers"):sort(SortOrder.Ascending, function(a, b)
		local aPos, bPos = a.lastPosition, b.lastPosition

		return aPos.z > bPos.z or aPos.z == bPos.z and aPos.y < bPos.y or aPos.z == bPos.z and aPos.y == bPos.y and aPos.x < bPos.x
	end)
	_updateMinimapMemberVisibility(widget)

	if widget.isTrackingPos then
		minimap:moveToPosition(pos)
	end

	modules.game_minimap.updateMemberPos(memberId, pos)
end

function _updateMinimapMemberVisibility(widget)
	local minimap = modules.game_minimap.getMinimapWidget()
	local cameraPos = minimap:getCameraPosition()
	local pos = widget.lastPosition
	local floorDistance = pos.z - cameraPos.z
	local arrow = widget:child("arrow")

	if floorDistance == 0 then
		arrow:hide()
		widget:setOpacity(1)
	else
		arrow:setChanged(floorDistance > 0)
		arrow:show()

		floorDistance = math.abs(floorDistance)

		widget:setOpacity(math.clamp(0.9 - floorDistance / 10, 0.4, 0.8))
	end

	minimap:centerInPosition(widget, {
		x = pos.x,
		y = pos.y,
		z = cameraPos.z
	})
end

function _updatePopupMemberInfo(data)
	local popup = e_memberPopup

	e_memberPopup:rchild("clanIcon"):setImageSource(gameutil.getClanImage(data.cla))
	e_memberPopup:rchild("clanName"):setText(data.cla:capitalize())

	local level = e_memberPopup:rchild("level")

	level:setText(string.format(level.baseText, data.level))
	e_memberPopup:rchild("invite"):setVisible(data.isInvited or data.isIntent)

	local pokesContainer = e_memberPopup:child("pokemons")

	pokesContainer:destroyChildren()

	for i = 1, 6 do
		local poke = data.pokes[i]
		local panel = e_styler:createWidget("PokePanel", pokesContainer)
		local image = panel:child("pokeImage")

		panel:setChecked(not poke)

		if poke then
			image:setImageSource(gameutil.getPokeImage(poke.pokemonId, poke.shinyId))
			image:setImageColor("white")
		else
			image:setImageSource("/assets/images_ui/pokeball_empty")
		end
	end

	e_memberPopup:show()
end

function _createMemberPopup(widget)
	_updatePopupMemberInfo(widget.memberData)
end

function _onHoverChange(self, hovered)
	local parent = self:getParent()

	parent:setOn(hovered)

	if hovered then
		if not parent.memberData or not parent.memberData.cla then
			return true
		end

		if not p_isTrackingMouse then
			p_isTrackingMouse = true

			e_guarderTrack:connect(g_mouse, "onMouseMove", _onWindowMouseMove)
		end

		_updatePopupMemberInfo(parent.memberData)

		local mousePos = g_mouse.getCursorPosition()

		e_memberPopup:move(mousePos.x + 2, mousePos.y + 2)
		e_memberPopup:show()
		e_memberPopup:raise()
		_requestUpdateMemberInfo(parent.memberData.id)
	else
		e_memberPopup:hide()
	end

	return true
end

function _onWindowMouseMove(mousePos)
	e_memberPopup:move(mousePos.x + 2, mousePos.y + 2)
end

function _remAlertIcon()
	modules.game_topmenu.deactivateIcon(getTopMenuButton())
end

function _addAlertIcon(partyLeader)
	modules.game_topmenu.activateIcon(getTopMenuButton())

	if partyLeader and not modules.game_notification.isNotificationIgnored("party-invite") then
		local params = {
			temporary = true,
			type = "party-invite",
			title = tr("Party"),
			description = tr("%s invited you.", partyLeader)
		}

		if modules.game_notification.getNotification(params.type) then
			return
		end

		local notification = modules.game_notification.addNotificationId(params.type, params.title, params.description, "xf0c0", 5000, show, "notification_05")

		notification.params = params
	end
end

function _isInList(partyId)
	local children = e_inviteList:getChildren()

	for _, child in pairs(children) do
		if child.partyId == partyId then
			return true
		end
	end

	return false
end

function _remInvite(partyId)
	p_invites[partyId] = nil

	local children = e_inviteList:getChildren()

	for index, child in pairs(children) do
		if child.partyId == partyId then
			child:destroy()

			break
		end
	end
end

function _addInvite(partyId, leader, leaderClan, showNotification)
	if _isInList(partyId) then
		return
	end

	local widget = e_styler:createWidget("InvitePartyWidget", e_inviteList)

	widget:setText(leader)

	widget.partyId = partyId

	if leaderClan then
		widget:setIconSource(gameutil.getClanImage(leaderClan))
	end

	p_invites[partyId] = {
		leaderName = leader,
		leaderClan = leaderClan
	}

	if not getTopMenuButton():isOn() then
		_addAlertIcon(showNotification and leader)
	else
		g_game.playInterfaceSound("notification_05")
	end
end

function _addCondition(memberWidget, condition)
	local widget = e_styler:createWidget("Condition", memberWidget:child("conditions"))

	if condition == "pz" then
		widget:setIconSource("@FontAwesome-blackrounded-15sp-xf4ba")
		widget:setTooltip(tr("This member is inside a protection zone"))
	else
		widget:destroy()
	end
end

function _addAction(memberWidget, action)
	local name = memberWidget:getText()

	if action == "kickMember" then
		local widget = e_styler:createWidget("RemoveAction", memberWidget:child("actions"))

		widget:setTooltip(tr("Kick member"))

		function widget.onClick()
			UIMessageBox.displayYesNoBox("MessageBox", "xf128", tr("Are you sure you want to kick this member?"), function()
				_sendKickMember(name)
			end)
		end
	elseif action == "passLeadership" then
		local widget = e_styler:createWidget("PassLeaderAction", memberWidget:child("actions"))

		memberWidget:child("actions"):moveChildToIndex(widget, 1)
		widget:setTooltip(tr("Pass leadership"))

		function widget.onClick()
			UIMessageBox.displayYesNoBox("MessageBox", "xf128", tr("Are you sure you want to pass leadership to this member?"), function()
				_sendPassLeadership(name)
			end)
		end
	elseif action == "refuseInvite" then
		local widget = e_styler:createWidget("RemoveAction", memberWidget:child("actions"))

		widget:setTooltip(tr("Revoke invitation"))

		function widget.onClick()
			_sendRevokeInvite(name)
		end
	elseif action == "trackPosition" then
		local widget = e_styler:createWidget("TrackPositionAction", memberWidget:child("actions"))

		memberWidget:child("actions"):moveChildToIndex(widget, 1)
		widget:setTooltip(tr("Track position on minimap"))

		function widget:onClick()
			local shouldTrack = not self:isChecked()

			if p_isTrackingMember then
				untrackMinimapMembers(true)
			end

			if shouldTrack then
				self:check()
				trackMinimapMemberPos(memberWidget)
			else
				self:uncheck()
			end
		end
	elseif action == "refuseIntent" then
		local widget = e_styler:createWidget("RefuseIntentAction", memberWidget:child("actions"))

		widget:setTooltip(tr("Refuse request"))

		function widget:onClick()
			_sendRejectIntent(name)
		end
	elseif action == "acceptIntent" then
		local widget = e_styler:createWidget("AcceptIntentAction", memberWidget:child("actions"))

		memberWidget:child("actions"):moveChildToIndex(widget, 1)
		widget:setTooltip(tr("Accept request"))

		function widget:onClick()
			_sendAcceptIntent(name)
		end
	elseif action == "setAutoLootReceiver" then
		local widget = e_styler:createWidget("SetAutoLootReceiver", memberWidget:child("actions"))

		memberWidget:child("actions"):moveChildToIndex(widget, 1)
		widget:setTooltip(tr("Set as auto loot receiver"))

		function widget:onClick()
			_sendAutoLootReceiver(memberWidget.memberGuid)
		end
	end
end

function _addMember(member, localPlayerIsLeader)
	local widget = e_styler:createWidget("MemberWidget", e_membersList)

	widget.memberGuid = member.id

	local color = Color.fromAlias("pallet-red-idle")
	local icon = "offline"

	if member.online then
		if member.isInRange then
			color = Color.fromAlias("pallet-green-idle")
		else
			color = Color.fromAlias("pallet-orange-idle")
		end

		icon = member.id
		widget.memberData = member

		local minimapWidget = p_membersMinimapWidgets[member.id]

		if minimapWidget then
			local guarder = widget:createOrGetGuarder()

			guarder:addEvent(function()
				if not widget:rchild("trackPositionAction") then
					_addAction(widget, "trackPosition")
				end
			end)
		end
	elseif member.isIntent then
		color = Color.fromAlias("pallet-disabled")

		if member.cla then
			widget.memberData = member
		end
	elseif member.isInvited then
		color = Color.fromAlias("pallet-disabled")

		widget:child("informationHoverArea"):setTooltip(tr("This invite is pending"))

		if member.name then
			widget.memberData = {
				name = member.name
			}
		end
	else
		_destroyMinimapMemberWidget(member.id)
	end

	widget:setText(member.name)
	widget:setColor(color)
	widget:setIconColor(color)
	widget:setChanged(not member.isInvited)
	widget:setChecked(member.isLeader)
	widget:setCustomState("autoLootReceiver", member.isAutoLootReceiver)
	connect(widget, "onDestroy", function(self)
		if self:child("informationHoverArea"):isHovered() then
			e_memberPopup:hide()
		end
	end)
	connect(widget, "onMouseUp", _onRightClickMember)
	connect(widget:child("informationHoverArea"), "onHoverChange", _onHoverChange)

	for _, action in ipairs(member.actions) do
		_addAction(widget, action)
	end

	for _, condition in pairs(member.conditions) do
		_addCondition(widget, condition)
	end
end

function formatNumber(number)
	number = tonumber(number)

	local str = ""

	while number >= 1000 do
		number = number / 1000
		str = str .. "k"
	end

	if str == "" then
		return tostring(number)
	end

	return string.format("%.1f%s", number, str)
end

function _sortMembers(a, b)
	if a.isLeader then
		return true
	end

	if not a.isInvited and b.isInvited then
		return true
	end

	if a.online and not b.online and not b.isLeader then
		return true
	end

	return false
end

function _toggleNavButtons(pageWidget, currentPage, pages)
	pageWidget:getSiblingWidget("firstPage"):setEnabled(currentPage > 1)
	pageWidget:getSiblingWidget("prevPage"):setEnabled(currentPage > 1)
	pageWidget:getSiblingWidget("nextPage"):setEnabled(pages > 1 and currentPage < pages)
	pageWidget:getSiblingWidget("lastPage"):setEnabled(pages > 1 and currentPage < pages)
end

function _requestPartyWindow(onlyCreate)
	g_game.sendExtended(e_opCode, "request-open", onlyCreate)
end

function _requestUpdateMemberInfo(memberId)
	g_game.sendExtended(e_opCode, "update-popup-memberinfo", memberId)
end

function _sendChangeCurrentParty(partyId)
	g_game.sendExtended(e_opCode, "change-active-group", partyId)
end

function _sendInvite(name)
	g_game.sendExtended(e_opCode, "player-invite", name)
end

function _sendRejectInvitation(partyId)
	g_game.sendExtended(e_opCode, "refuse-invite", partyId)
end

function _sendAcceptInvitation(partyId)
	p_invites = {}

	_remAlertIcon()
	g_game.sendExtended(e_opCode, "accept-invite", partyId)
end

function _sendDisbandParty(partyId)
	p_localPlayerIsLeader = false
	p_members = {}

	g_game.sendExtended(e_opCode, "disband-party")
end

function _sendLeaveParty(partyId)
	p_members = {}

	g_game.sendExtended(e_opCode, "leave-party")
end

function _sendEditLootType(lootType)
	g_game.sendExtended(e_opCode, "change-loot-type", lootType)
end

function _sendEditExpType(expType)
	g_game.sendExtended(e_opCode, "change-exp-type", expType)
end

function _sendEditTaskType(taskType)
	g_game.sendExtended(e_opCode, "change-task-type", taskType)
end

function _sendKickMember(name)
	g_game.sendExtended(e_opCode, "kick-member", name)
end

function _sendPassLeadership(name)
	g_game.sendExtended(e_opCode, "pass-leadership", name)
end

function _sendLockLootConfig()
	g_game.sendExtended(e_opCode, "lock-loot-config")
end

function _sendLockExpConfig()
	g_game.sendExtended(e_opCode, "lock-exp-config")
end

function _sendLockTaskConfig()
	g_game.sendExtended(e_opCode, "lock-task-config")
end

function _sendRevokeInvite(name)
	g_game.sendExtended(e_opCode, "revoke-invite", name)
end

function _sendAutoLootReceiver(guid)
	g_game.sendExtended(e_opCode, "change-auto-loot-receiver", guid)
end

function _createGroup()
	g_game.sendExtended(e_opCode, "create-group")
end

function _parseUpdateMemberPos(memberId, pos, dir, isInRange)
	_updateMinimapMemberPos(memberId, pos, dir)

	if isInRange ~= nil then
		for _, child in ipairs(e_membersList:getChildren()) do
			if child.memberData and child.memberData.id == memberId then
				local color = Color.fromAlias("pallet-orange-idle")

				if isInRange then
					color = Color.fromAlias("pallet-green-idle")
				end

				child:setColor(color)
				child:setIconColor(color)
			end
		end
	end
end

function _parseUpdateMemberData(memberId, pos, name, outfit, dir, isInRange)
	_updateMinimapMemberData(memberId, pos, name, outfit, dir)
	_parseUpdateMemberPos(memberId, pos, dir, isInRange)
end

function _parseUpdatePopupMemberInfo(memberId, infos)
	local widget = _getMemberWidgetById(memberId)

	if widget then
		if widget.memberData and widget.memberData.cla then
			widget.memberData.cla = infos.cla
			widget.memberData.level = infos.level
			widget.memberData.pokes = infos.pokes
		end

		if e_memberPopup:isVisible() then
			_updatePopupMemberInfo(infos)
		end
	end
end

function _parsePartyData(config, members)
	_parseConfig(config)
	_parseMembers(members, config.isLeader)
end

function _parseInvites(invites, isCreate)
	e_inviteList:destroyChildren()

	p_invites = {}

	e_noInvitesPanel:uncheck()
	e_noInvitesPanel:forwardTransitions()

	for _, invite in ipairs(invites) do
		_addInvite(invite.id, invite.leaderName, invite.leaderClan)
	end

	if isCreate then
		e_noInvitesPanel:forwardTransitions()
	end
end

function _parseMembers(members, isLeader)
	e_guarderTrack:releaseAll()
	e_membersList:destroyChildren()

	p_members = members
	p_localPlayerIsLeader = isLeader

	table.sort(members, _sortMembers)

	local parsedIds = {}

	for _, member in ipairs(members) do
		if member.id then
			parsedIds[member.id] = true
		end

		_addMember(member, isLeader)
	end

	for memberId, widget in pairs(p_membersMinimapWidgets) do
		if not parsedIds[memberId] then
			_destroyMinimapMemberWidget(memberId)
		end
	end
end

function _parseConfig(config)
	if config.isLeader then
		function e_leaveOrDisbandButton.onClick()
			UIMessageBox.displayYesNoBox("MessageBox", "xf128", tr("Your party will be disbanded, are you sure?"), function()
				_sendDisbandParty()
			end)
		end

		e_leaveOrDisbandButton:setText(e_leaveOrDisbandButton.disbandText)
	else
		function e_leaveOrDisbandButton.onClick()
			UIMessageBox.displayYesNoBox("MessageBox", "xf128", tr("Are you sure you want to leave?"), function()
				_sendLeaveParty()
			end)
		end

		e_leaveOrDisbandButton:setText(e_leaveOrDisbandButton.leaveText)
	end

	e_comboBoxExp:setCurrentOptionByData(config.expType)
	e_comboBoxLoot:setCurrentOptionByData(config.lootType)
	e_comboBoxTask:setCurrentOptionByData(config.taskType)
	e_comboBoxExp:setEnabled(config.canChangeExpType)
	e_comboBoxLoot:setEnabled(config.canChangeLootType)
	e_comboBoxTask:setEnabled(config.canChangeTaskType)
	e_lockLootButton:setOn(config.isLockedLootConfig)
	e_lockLootButton:setChecked(config.isLeader)
	e_lockExpButton:setOn(config.isLockedExpConfig)
	e_lockExpButton:setChecked(config.isLeader)
	e_lockTaskButton:setOn(config.isLockedTaskConfig)
	e_lockTaskButton:setChecked(config.isLeader)

	if config.canChangeLootType then
		function e_lockLootButton.onClick()
			_sendLockLootConfig()
		end
	end

	if config.canChangeExpType then
		function e_lockExpButton.onClick()
			_sendLockExpConfig()
		end
	end

	if config.canChangeTaskType then
		function e_lockTaskButton.onClick()
			_sendLockTaskConfig()
		end
	end

	e_addMemberButton:setEnabled(config.isLeader)
	e_currentPartyOption:clearOptions()

	if not config.parties then
		e_currentPartyOption:hide()
	else
		e_currentPartyOption:show()

		for _, party in ipairs(config.parties or {}) do
			e_currentPartyOption:addOption(party.description, party.partyId)
		end
	end

	e_currentPartyOption:setCurrentOptionByData(config.partyId)
end
