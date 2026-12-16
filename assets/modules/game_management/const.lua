-- chunkname: @/assets/modules/game_management/const.klua

e_settings = {
	{
		default = true,
		text = "(TS) Show server information",
		key = "server-information",
		type = "checkbox",
		onlyTestServer = true,
		callback = function(v)
			local value = toboolean(v)

			modules.menu_game.updateServerInfoVisibility(value)
		end
	}
}
