-- chunkname: @/assets/modules/game_autoloot/const.klua

e_settings = {
	{
		default = true,
		type = "checkbox",
		key = "autoLoot",
		text = tr("Enable quick looting"),
		tooltip = tr("Loot will be retrieved from corpses upon trying to open them"),
		callback = function(v)
			if g_game.isOnline() and modules.game_autoloot then
				modules.game_autoloot.sendAutoLootSettings(v)
			end
		end
	}
}
ItemPreviewTimes = {
	groupItemsDelay = 300,
	differenceBetweenNextItem = 165,
	fadeDuration = 2,
	timeToSendFirstFadePositionItem = 300,
	differenceBetweenFades = 800,
	display = 2000,
	fade = 500
}
SpecialLootState = {
	Waiting = 2,
	Opening = 1,
	None = 0,
	Closing = 3
}
LootCategoriesImages = {
	megaStone = {
		image = "images/loot_orange",
		priority = 12
	},
	hyperRare = {
		image = "images/loot_orange",
		priority = 11
	},
	ultraRare = {
		image = "images/loot_yellow",
		priority = 10
	},
	veryRare = {
		image = "images/loot_pink",
		priority = 8
	},
	nwItem = {
		image = "images/loot_purple",
		priority = 6
	},
	rare = {
		image = "images/loot_blue",
		priority = 4
	},
	stone = {
		image = "images/loot_green",
		priority = 2
	},
	default = {
		image = "images/loot_white",
		priority = 1
	}
}
SPECIAL_LOOT_POINT_SIZE = math.round(dpunittopixels("128sp"))
SPECIAL_LOOT_POKEBALL_SIZE = math.round(dpunittopixels("512sp"))
SPECIAL_LOOT_BACKGROUND_ITEM_WIDTH = math.round(dpunittopixels("86sp"))
SPECIAL_LOOT_BACKGROUND_ITEM_HEIGHT = math.round(dpunittopixels("99sp"))
SPECIAL_LOOT_DELAY_TO_NEXT_ITEMS = 0
SPECIAL_LOOT_MAX_PANEL_REWARDS = 6
