-- chunkname: @/assets/modules/game_textmessage/const.klua

TextColors = {
	orange = "#f36500",
	lightblue = "#5ff7f7",
	red = "#f26d6d",
	blue = "#9f9dfd",
	green = "#00EB00",
	white = "#ffffff",
	yellow = "#ffff00"
}
MessageSettings = {
	none = {},
	consoleRed = {
		consoleTab = "Default___channel",
		color = TextColors.red
	},
	consoleOrange = {
		consoleTab = "Default___channel",
		color = TextColors.orange
	},
	consoleBlue = {
		consoleTab = "Default___channel",
		color = TextColors.blue
	},
	consoleGreen = {
		consoleTab = "Server Log",
		consoleOption = "showInfoMessagesInChat",
		hidePreview = true,
		color = TextColors.green
	},
	centerRed = {
		consoleTab = "Server Log",
		screenTarget = "lowCenterLabel",
		color = TextColors.red
	},
	centerGreen = {
		consoleTab = "Server Log",
		screenTarget = "highCenterLabel",
		consoleOption = "showInfoMessagesInChat",
		color = TextColors.green
	},
	centerWhite = {
		consoleTab = "Server Log",
		screenTarget = "middleCenterLabel",
		consoleOption = "showEventMessagesInChat",
		color = TextColors.white
	},
	bottomWhite = {
		consoleTab = "Server Log",
		screenTarget = "statusLabel",
		consoleOption = "showEventMessagesInChat",
		color = TextColors.white
	},
	status = {
		consoleTab = "Server Log",
		screenTarget = "statusLabel",
		consoleOption = "showStatusMessagesInChat",
		color = TextColors.white
	},
	statusSmall = {
		screenTarget = "statusLabel",
		color = TextColors.white
	},
	private = {
		screenTarget = "privateLabel",
		color = TextColors.lightblue
	}
}
MessageTypes = {
	[MessageModes.MonsterSay] = MessageSettings.consoleOrange,
	[MessageModes.MonsterYell] = MessageSettings.consoleOrange,
	[MessageModes.BarkLow] = MessageSettings.consoleOrange,
	[MessageModes.BarkLoud] = MessageSettings.consoleOrange,
	[MessageModes.Failure] = MessageSettings.statusSmall,
	[MessageModes.Login] = MessageSettings.bottomWhite,
	[MessageModes.Game] = MessageSettings.centerWhite,
	[MessageModes.Status] = MessageSettings.status,
	[MessageModes.Warning] = MessageSettings.centerRed,
	[MessageModes.Look] = MessageSettings.centerGreen,
	[MessageModes.Loot] = MessageSettings.centerGreen,
	[MessageModes.Red] = MessageSettings.consoleRed,
	[MessageModes.Blue] = MessageSettings.consoleBlue,
	[MessageModes.PrivateFrom] = MessageSettings.consoleBlue,
	[MessageModes.DamageDealed] = MessageSettings.status,
	[MessageModes.DamageReceived] = MessageSettings.status,
	[MessageModes.Heal] = MessageSettings.status,
	[MessageModes.Exp] = MessageSettings.status,
	[MessageModes.DamageOthers] = MessageSettings.none,
	[MessageModes.HealOthers] = MessageSettings.none,
	[MessageModes.ExpOthers] = MessageSettings.none,
	[MessageModes.TradeNpc] = MessageSettings.centerWhite,
	[MessageModes.Guild] = MessageSettings.centerWhite,
	[MessageModes.PartyManagement] = MessageSettings.centerWhite,
	[MessageModes.TutorialHint] = MessageSettings.centerWhite,
	[MessageModes.Market] = MessageSettings.centerWhite,
	[MessageModes.BeyondLast] = MessageSettings.centerWhite,
	[MessageModes.Report] = MessageSettings.consoleRed,
	[MessageModes.HotkeyUse] = MessageSettings.centerGreen,
	[MessageModes.Private] = MessageSettings.private,
	[MessageModes.ItemDescription] = MessageSettings.consoleGreen
}
TitleDefaultDuration = 3000
