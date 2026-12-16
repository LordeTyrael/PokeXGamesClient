-- chunkname: @/assets/modules/menu_characters/const.klua

ACCOUNT_RELOAD_COOLDOWN = 60000
ACCOUNT_RESEND_CONFIRMATION_COOLDOWN = 60000
ACCOUNT_CHANGE_EMAIL_COOLDOWN = 60000
e_settingsAccount = {
	{
		type = "button",
		key = "accountEmail",
		text = tr("E-mail"),
		buttonText = tr("Change"),
		callback = function()
			AccountOptions.changeEmail()
		end
	},
	{
		text = "",
		type = "button",
		key = "accountEmailChange",
		highlight = "info",
		buttonText = tr("Cancel"),
		callback = function()
			AccountOptions.cancelEmailChange()
		end
	},
	{
		type = "button",
		key = "accountResendConfirmation",
		highlight = "warning",
		text = tr("Your e-mail address is not confirmed yet"),
		buttonText = tr("Resend"),
		callback = function()
			AccountOptions.resendConfirmation()
		end
	},
	{
		type = "button",
		key = "accountPassword",
		text = tr("Password"),
		buttonText = tr("Change"),
		callback = function()
			AccountOptions.changePassword()
		end
	}
}
