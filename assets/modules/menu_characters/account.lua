-- chunkname: @/assets/modules/menu_characters/account.klua

AccountOptions = {}

local _createInputBox, _isLogged, _updateVisibility, _updateEmailRows, _updatePasswordRow, _reloadAccount, _requestReloadAccount, _requestChangeEmail, _requestCancelEmailChange, _requestResendConfirmation, _requestChangePassword, _onAccountLogin, _onAccountLogout, _onAccountFocus, p_optionsConfig

function AccountOptions.init()
	if g_app.isMobile() then
		return
	end

	p_optionsConfig = {
		onFocus = _onAccountFocus
	}

	modules.menu_options.registerOptions(tr("Security"), tr("Account"), e_settingsAccount, p_optionsConfig)
	e_moduleGuard:connect(Account, "onAccountLogin", _onAccountLogin)
	e_moduleGuard:connect(Account, "onAccountLogout", _onAccountLogout)
	e_moduleGuard:connect(g_game, "onGameStart", AccountOptions.refresh)
	e_moduleGuard:connect(g_game, "onGameEnd", AccountOptions.refresh)
	_updateVisibility()
end

function AccountOptions.terminate()
	if g_app.isMobile() then
		return
	end

	e_moduleGuard:release("account-inputbox")
	modules.menu_options.unregisterOptions(tr("Security"), tr("Account"), e_settingsAccount, p_optionsConfig)
end

function AccountOptions.refresh()
	if not _isLogged() then
		return
	end

	_updateEmailRows()
	_updatePasswordRow()
end

function AccountOptions.changeEmail()
	local inputBox = _createInputBox(tr("Change e-mail"))

	inputBox:setCallbacks(function(password, email, confirmEmail)
		if email ~= confirmEmail then
			UIMessageBox.displayOkBox("ErrorMessageBox", "xf071", tr("The e-mail confirmation does not match."))

			return
		end

		_requestChangeEmail(email, confirmEmail, password)
	end)
	inputBox:addPasswordEdit(tr("Current password"), nil, 50)
	inputBox:addLineEdit(tr("New e-mail"), nil, 100)
	inputBox:addLineEdit(tr("Confirm new e-mail"), nil, 100)
	inputBox:display()
end

function AccountOptions.cancelEmailChange()
	local messageBox = UIMessageBox.displayYesNoBox("MessageBox", "xf128", tr("Are you sure you want to cancel the e-mail change?"), _requestCancelEmailChange)

	messageBox:setDestroyOnLoseFocus(true)
end

function AccountOptions.resendConfirmation()
	_requestResendConfirmation()
end

function AccountOptions.changePassword()
	local inputBox = _createInputBox(tr("Change password"))

	inputBox:setCallbacks(function(currentPassword, newPassword, confirmPassword)
		if newPassword ~= confirmPassword then
			UIMessageBox.displayOkBox("ErrorMessageBox", "xf071", tr("The password confirmation does not match."))

			return
		end

		_requestChangePassword(currentPassword, newPassword, confirmPassword)
	end)
	inputBox:addPasswordEdit(tr("Current password"), nil, 50)
	inputBox:addPasswordEdit(tr("New password"), nil, 50)
	inputBox:addPasswordEdit(tr("Confirm new password"), nil, 50)
	inputBox:display()
end

function _createInputBox(title)
	local inputBox = e_styler:createRootWidget("InputBox")

	inputBox:setText(title)
	e_moduleGuard:reacquire("account-inputbox", function()
		if not inputBox:isDestroyed() then
			inputBox:destroy()
		end
	end)

	return inputBox
end

function _isLogged()
	return g_account ~= nil and g_account:isLogged()
end

function _updateVisibility()
	local logged = _isLogged()

	modules.menu_options.setCategoryVisible(tr("Account"), logged)

	if logged then
		AccountOptions.refresh()
	else
		e_moduleGuard:release("account-inputbox")
	end
end

function _updateEmailRows()
	local emailChanging = g_account:getEmailChanging()
	local isChanging = emailChanging ~= nil and emailChanging ~= ""
	local emailTooltip = ""

	if isChanging then
		emailTooltip = tr("An e-mail change is already in progress.")
	elseif e_moduleGuard:isAcquired("account-change-email-cooldown") then
		emailTooltip = tr("Please wait a minute before requesting another e-mail change.")
	end

	modules.menu_options.updateOption("accountEmail", {
		text = tr("E-mail: %s", gameutil.censorEmail(g_account:getEmail() or "")),
		tooltip = emailTooltip,
		enabled = emailTooltip == ""
	})

	local changeText = ""
	local changeTooltip = ""

	if isChanging then
		local changingAt = g_account:getEmailChangingAt()

		if changingAt > 0 then
			local secondsLeft = math.max(changingAt / 1000 - os.time(), 0)

			changeText = tr("Your e-mail will be changed to %s in %s", gameutil.censorEmail(emailChanging), gameutil.convertTime(secondsLeft))
		else
			changeText = tr("Confirmation sent to %s", gameutil.censorEmail(emailChanging))
			changeTooltip = tr("The change must be confirmed through the link sent to the new e-mail address.\nAfter confirming, it may take a few minutes for this information to be updated.")
		end
	end

	modules.menu_options.updateOption("accountEmailChange", {
		text = changeText,
		tooltip = changeTooltip,
		visible = isChanging
	})
	modules.menu_options.updateOption("accountResendConfirmation", {
		visible = not g_account:isEmailConfirmed()
	})
end

function _updatePasswordRow()
	local inGame = g_game.isOnline()

	modules.menu_options.updateOption("accountPassword", {
		tooltip = inGame and tr("Your password can't be changed while online.") or "",
		enabled = not inGame
	})
end

function _reloadAccount(web)
	local body = web:asyncGet("/api/loggedin", true)

	g_account:update(cjson.decode(body).account)
end

function _requestReloadAccount()
	local web = g_account.web

	coroutine.try(function()
		_reloadAccount(web)
	end, function(e)
		if not e:isError("HttpError") then
			lError(e:getTracebackMessage())
		end
	end, function()
		AccountOptions.refresh()
	end)
end

function _requestChangeEmail(email, confirmEmail, password)
	local web = g_account.web

	coroutine.try(function()
		web:asyncPost("/api/account/requestchangeemail", cjson.encode({
			email = email,
			confirmEmail = confirmEmail,
			password = password
		}), true)
		e_moduleGuard:rescheduleEvent("account-change-email-cooldown", AccountOptions.refresh, ACCOUNT_CHANGE_EMAIL_COOLDOWN)
		UIMessageBox.displayOkBox("MessageBox", "xf058", tr("A confirmation link has been sent to the new e-mail address. It expires in 24 hours.\nAfter confirming, it may take a few minutes for the change to be shown here."))
		_reloadAccount(web)
	end, function(e)
		modules.menu_background.handleException(e)
	end, function()
		AccountOptions.refresh()
	end)
end

function _requestCancelEmailChange()
	local web = g_account.web

	coroutine.try(function()
		web:asyncPost("/api/account/cancelemailchange", cjson.encode({}), true)
		_reloadAccount(web)
	end, function(e)
		modules.menu_background.handleException(e)
	end, function()
		AccountOptions.refresh()
	end)
end

function _requestResendConfirmation()
	local web = g_account.web

	modules.menu_options.updateOption("accountResendConfirmation", {
		enabled = false
	})
	coroutine.try(function()
		web:asyncPost("/api/account/resendverifyemail", cjson.encode({}), true)
		UIMessageBox.displayOkBox("MessageBox", "xf058", tr("A new confirmation link has been sent to the e-mail address."))
		e_moduleGuard:rescheduleEvent("account-resend-cooldown", function()
			modules.menu_options.updateOption("accountResendConfirmation", {
				enabled = true
			})
		end, ACCOUNT_RESEND_CONFIRMATION_COOLDOWN)
	end, function(e)
		modules.menu_background.handleException(e)
		modules.menu_options.updateOption("accountResendConfirmation", {
			enabled = true
		})
	end)
end

function _requestChangePassword(currentPassword, newPassword, confirmPassword)
	local web = g_account.web

	coroutine.try(function()
		web:asyncPost("/api/account/changepassword", cjson.encode({
			oldPassword = currentPassword,
			password = newPassword,
			confirmPassword = confirmPassword
		}), true)
		UIMessageBox.displayOkBox("MessageBox", "xf058", tr("Your password has been changed. Please log in again."), function()
			modules.menu_options.hide()
			modules.menu_login.resetCredentials()
			resetSelectedCharacter()
			g_states:setState("menu_login")
		end)
	end, function(e)
		modules.menu_background.handleException(e)
	end)
end

function _onAccountLogin()
	e_moduleGuard:hold("account-reload-cooldown", ACCOUNT_RELOAD_COOLDOWN)
	e_moduleGuard:readdEvent("account-options-visibility", _updateVisibility)
end

function _onAccountLogout()
	e_moduleGuard:release("account-reload-cooldown")
	e_moduleGuard:release("account-resend-cooldown")
	e_moduleGuard:release("account-change-email-cooldown")
	modules.menu_options.updateOption("accountResendConfirmation", {
		enabled = true
	})
	_updateVisibility()
end

function _onAccountFocus()
	if not _isLogged() or e_moduleGuard:isAcquired("account-reload-cooldown") then
		return
	end

	e_moduleGuard:hold("account-reload-cooldown", ACCOUNT_RELOAD_COOLDOWN)
	_requestReloadAccount()
end
