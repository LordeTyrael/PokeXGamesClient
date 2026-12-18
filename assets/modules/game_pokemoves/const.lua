-- chunkname: @/assets/modules/game_pokemoves/const.klua

MOVE_SLOT_SIZE = math.round(dpunittopixels("32sp")) + math.round(dpunittopixels("1sp")) * 2 + math.round(dpunittopixels("1sp")) * 2
DetailsDisplay = {
	CtrlOnly = 1,
	Disabled = 0,
	Instant = 5,
	Fast = 4,
	Default = 3,
	Slow = 2
}
LabelDisplay = {
	Number = 2,
	Disabled = 0,
	Hotkey = 1
}
CooldownDisplay = {
	Disabled = 0,
	Always = 2,
	Pokeview = 1
}
FightModeIcons = {
	[FightModes.FightOffensive] = "/assets/images_ui/game/combatmodes/fightoffensive",
	[FightModes.FightDefensive] = "/assets/images_ui/game/combatmodes/fightdefensive"
}
DetailsDelay = {}
DetailsDelay[DetailsDisplay.Slow] = 4000
DetailsDelay[DetailsDisplay.Default] = 2000
DetailsDelay[DetailsDisplay.Fast] = 500
e_settings = {
	{
		type = "combobox",
		key = "moves-details-display",
		text = tr("Details display"),
		tooltip = tr("Delay to display the moves details"),
		default = DetailsDisplay.Default,
		values = {
			{
				text = tr("Disabled"),
				data = DetailsDisplay.Disabled
			},
			{
				text = tr("Only by holding Ctrl"),
				data = DetailsDisplay.CtrlOnly
			},
			{
				text = tr("slow"):capitalize(),
				data = DetailsDisplay.Slow
			},
			{
				text = tr("Default"),
				data = DetailsDisplay.Default
			},
			{
				text = tr("Fast"),
				data = DetailsDisplay.Fast
			},
			{
				text = tr("Instant"),
				data = DetailsDisplay.Instant
			}
		},
		callback = function(v)
			onDetailsDisplayChange(v)
		end
	},
	{
		key = "moves-label-type",
		type = "combobox",
		text = tr("Labels' display"),
		default = LabelDisplay.Hotkey,
		values = {
			{
				text = tr("Disabled"),
				data = LabelDisplay.Disabled
			},
			{
				text = tr("Numbers"),
				data = LabelDisplay.Number
			},
			{
				text = tr("Hotkeys"),
				data = LabelDisplay.Hotkey
			}
		},
		callback = function(v)
			setMovesLabelType(v)
		end
	},
	{
		type = "checkbox",
		default = true,
		key = "moves-tooltips",
		text = tr("Show moves name"),
		tooltip = tr("Shows the name of the moves while hovering"),
		callback = function(v)
			onToggleTooltips(v)
		end
	},
	{
		type = "combobox",
		key = "moves-notification",
		text = tr("Show when cooldown ready"),
		tooltip = tr("Shows on the center of the screen when move cooldowns are recovered."),
		default = CooldownDisplay.Disabled,
		values = {
			{
				text = tr("Disabled"),
				data = CooldownDisplay.Disabled
			},
			{
				text = tr("During PokéView"),
				data = CooldownDisplay.Pokeview
			},
			{
				text = tr("Always"),
				data = CooldownDisplay.Always
			}
		},
		callback = function(v)
			s_movesCooldownNotificationType = v
		end
	},
	{
		type = "combobox",
		key = "fight-mode-notification",
		text = tr("Show when battle mode changes"),
		tooltip = tr("Shows on the center of the screen when the battle mode changes."),
		default = CooldownDisplay.Disabled,
		values = {
			{
				text = tr("Disabled"),
				data = CooldownDisplay.Disabled
			},
			{
				text = tr("During PokéView"),
				data = CooldownDisplay.Pokeview
			},
			{
				text = tr("Always"),
				data = CooldownDisplay.Always
			}
		},
		callback = function(v)
			s_fightModeNotificationType = v
		end
	}
}
