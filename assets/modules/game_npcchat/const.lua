-- chunkname: @/assets/modules/game_npcchat/const.klua

DialogSpeed = {
	Instant = 3,
	Fast = 2,
	Medium = 1,
	Slow = 0
}
DialogSpeed[DialogSpeed.Slow] = 50
DialogSpeed[DialogSpeed.Medium] = 25
DialogSpeed[DialogSpeed.Fast] = 15
DialogSpeed[DialogSpeed.Instant] = 1
DialogSpeed.slow = DialogSpeed.Slow
DialogSpeed.medium = DialogSpeed.Medium
DialogSpeed.fast = DialogSpeed.Fast
DialogSpeed.veryFast = DialogSpeed.Instant
e_settings = {
	{
		key = "dialogSpeed",
		type = "combobox",
		text = tr("Dialog speed"),
		default = DialogSpeed.Medium,
		values = {
			{
				text = tr("slow"):capitalize(),
				data = DialogSpeed.Slow
			},
			{
				text = tr("Medium"),
				data = DialogSpeed.Medium
			},
			{
				text = tr("Fast"),
				data = DialogSpeed.Fast
			},
			{
				text = tr("Instant"),
				data = DialogSpeed.Instant
			}
		},
		callback = function(v)
			if type(v) == "string" then
				g_settings.set("dialogSpeed", DialogSpeed[v])

				return
			end

			s_dialogSpeed = v
		end
	}
}
SmartphoneTabs = {
	daily = tr("Daily"),
	weekly = tr("Weekly"),
	general = tr("General")
}
