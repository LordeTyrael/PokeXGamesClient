-- chunkname: @/assets/modules/game_sounds/const.klua

e_settings = {
	{
		key = "effectsVolume",
		showValue = "%d%%",
		type = "slider",
		minimum = 0,
		default = 100,
		maximum = 100,
		text = tr("Effects"),
		callback = function(v)
			g_sounds.setCustomVolume("effects", v / 100)
			setSoundsVolume(v / 100)
		end
	}
}
