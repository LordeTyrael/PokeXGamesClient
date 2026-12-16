-- chunkname: @/assets/modules/game_pokemon/const.klua

InterfacePosition = {
	TopRight = 2,
	TopLeft = 1,
	Default = 1,
	BottomRight = 4,
	BottomLeft = 3
}
PokemonUnfocusData = {
	Slow = 2,
	VerySlow = 1,
	Default = 3,
	Instant = 5,
	Fast = 4
}
PokemonUnfocusDelay = {}
PokemonUnfocusDelay[PokemonUnfocusData.VerySlow] = 10000
PokemonUnfocusDelay[PokemonUnfocusData.Slow] = 5000
PokemonUnfocusDelay[PokemonUnfocusData.Default] = 1500
PokemonUnfocusDelay[PokemonUnfocusData.Fast] = 500
PokemonUnfocusDelay[PokemonUnfocusData.Instant] = 1
e_settings = {
	{
		default = true,
		key = "pokemon-show-focus-first",
		type = "checkbox",
		text = tr("Move the active Pokémon to the top"),
		callback = function(v)
			s_showFocusFirst = v
		end,
		dependencies = {
			["pokemon-legacy"] = false
		}
	},
	{
		default = false,
		key = "pokemon-show-hotkeys",
		type = "checkbox",
		text = tr("Show call hotkeys"),
		callback = function(v)
			s_showHotkeys = v

			toggleHotkeysVisibility(v)
		end,
		dependencies = {
			["pokemon-legacy"] = false
		}
	},
	{
		default = false,
		key = "pokemon-show-heath-percentage",
		type = "checkbox",
		text = tr("Show health in percentage"),
		callback = function(v)
			s_showHealthPercentage = v

			toggleHealthDisplay()
		end,
		dependencies = {
			["pokemon-legacy"] = false
		}
	},
	{
		default = true,
		key = "pokemon-show-in-fight",
		type = "checkbox",
		text = tr("Show red circle when in battle"),
		callback = function(v)
			s_showInFight = v

			toggleShowInFight()
		end,
		dependencies = {
			["pokemon-legacy"] = false
		}
	},
	{
		default = false,
		key = "pokemon-block-default-drag",
		type = "checkbox",
		text = tr("Require to hold Shift to drag a Pokémon"),
		tooltip = tr("You'll not be able to change the order without holding Shift."),
		callback = function(v)
			s_blockDefaultDrag = v
		end,
		dependencies = {
			["pokemon-legacy"] = false
		}
	},
	{
		default = false,
		key = "pokemon-block-left-click",
		type = "checkbox",
		text = tr("Block calls with the left mouse button"),
		tooltip = tr("You'll not be able to call a Pokémon by clicking with the left mouse button. Useful to avoid miss clicks."),
		callback = function(v)
			s_blockLeftClick = v
		end,
		dependencies = {
			["pokemon-legacy"] = false
		}
	},
	{
		default = false,
		key = "pokemon-keep-size-at-maximum",
		type = "checkbox",
		text = tr("Keep the interface size at the maximum"),
		tooltip = tr("Doesn't resize the interface when changing the team size."),
		callback = function(v)
			s_keepSizeAtMaximum = v

			_updateTeamPanelSize()
		end,
		dependencies = {
			["pokemon-legacy"] = false
		}
	},
	{
		key = "pokemon-unfocus-delay",
		type = "combobox",
		text = tr("Delay to reduce the panel after a call"),
		tooltip = tr("Only affects the delay of the animation when calling your Pokémon back. Useful to avoid miss clicks."),
		default = PokemonUnfocusData.Default,
		values = {
			{
				text = tr("Very Slow"),
				data = PokemonUnfocusData.VerySlow
			},
			{
				text = tr("slow"):capitalize(),
				data = PokemonUnfocusData.Slow
			},
			{
				text = tr("Default"),
				data = PokemonUnfocusData.Default
			},
			{
				text = tr("Fast"),
				data = PokemonUnfocusData.Fast
			},
			{
				text = tr("Instant"),
				data = PokemonUnfocusData.Instant
			}
		},
		callback = function(v)
			s_unfocusData = v
		end,
		dependencies = {
			["pokemon-legacy"] = false
		}
	},
	{
		key = "pokemon-interface-position",
		type = "combobox",
		text = tr("Interface Position"),
		default = InterfacePosition.Default,
		values = {
			{
				text = tr("Top Left"),
				data = InterfacePosition.TopLeft
			},
			{
				text = tr("Top Right"),
				data = InterfacePosition.TopRight
			},
			{
				text = tr("Bottom Left"),
				data = InterfacePosition.BottomLeft
			},
			{
				text = tr("Bottom Right"),
				data = InterfacePosition.BottomRight
			}
		},
		callback = function(v)
			changeInterfacePosition(v)
		end,
		dependencies = {
			["pokemon-legacy"] = false
		}
	},
	{
		default = false,
		key = "pokemon-legacy",
		type = "checkbox",
		text = tr("Use legacy Pokémon interface"),
		callback = function(v)
			s_legacy = v

			changePokemonLegacy()
		end
	}
}
e_settingsGame = {
	{
		default = true,
		key = "moves-order-with-crosshairs",
		type = "checkbox",
		text = tr("Order Pokémon with the quick cast"),
		callback = function(v)
			s_orderWithCrosshairs = not v
		end
	}
}
POKEMON_BARS_FONT_SIZE = math.clamp(math.round(dpunittopixels("0.8em")), 11, math.round(dpunittopixels("13sp")))
POKEMON_BARS_WIDTH = math.round(dpunittopixels("64sp"))
POKEMON_BARS_HEIGHT = math.round(dpunittopixels("10sp"))
POKEMON_BARS_WIDTH_FOCUSED = math.round(dpunittopixels("160sp"))
POKEMON_BARS_HEIGHT_FOCUSED = math.round(dpunittopixels("18sp"))
POKEMON_PANEL_HEIGHT = math.round(dpunittopixels("50sp"))
POKEMON_PANEL_HEIGHT_FOCUSED = POKEMON_PANEL_HEIGHT * 2
POKEMON_SIDE_PANEL_WIDTH = math.round(dpunittopixels("122sp"))
POKEMON_SIDE_PANEL_WIDTH_FOCUSED = math.round(dpunittopixels("276sp"))
POKEMON_SIDE_PANEL_HEIGHT = math.round(dpunittopixels("28sp"))
POKEMON_SIDE_PANEL_HEIGHT_FOCUSED = math.round(dpunittopixels("58sp"))
POKEMON_SIDE_PANEL_MARGIN_TOP = math.round(dpunittopixels("7sp"))
POKEMON_SIDE_PANEL_MARGIN_TOP_FOCUSED = math.round(dpunittopixels("16sp"))
POKEMON_SIDE_PANEL_BG_X = math.round(dpunittopixels("36sp"))
POKEMON_SIDE_PANEL_BG_X_FOCUSED = math.round(dpunittopixels("74sp"))
POKEMON_SIDE_PANEL_IMG_WIDTH = math.round(dpunittopixels("13sp"))
POKEMON_SIDE_PANEL_IMG_WIDTH_FOCUSED = math.round(dpunittopixels("28sp"))
POKEMON_CALL_DELAY = 300
POKEMON_REMOVE_DELAY = 500
STATE_FIGHT = 128
POKEMON_MOOD_INFO = {
	{
		color = "#ea0023",
		tooltip = tr("Your Pokémon is angry"),
		icon = {
			code = "xf556",
			style = "blackrounded",
			size = "16sp"
		}
	},
	{
		color = "#d85d53",
		tooltip = tr("Your Pokémon is sad"),
		icon = {
			code = "xf119",
			style = "blackrounded",
			size = "16sp"
		}
	},
	{
		color = "#b47f79",
		tooltip = tr("Your Pokémon is apathetic"),
		icon = {
			code = "xf11a",
			style = "blackrounded",
			size = "16sp"
		}
	},
	{
		color = "#ffb262",
		tooltip = tr("Your Pokémon is happy"),
		icon = {
			code = "xf118",
			style = "blackrounded",
			size = "16sp"
		}
	},
	{
		color = "#ffd13d",
		tooltip = tr("Your Pokémon is very happy"),
		icon = {
			code = "xf59a",
			style = "blackrounded",
			size = "17sp"
		}
	}
}
POKEMON_TRANSITION_STRINGS = {
	string.format("%dms cubic", POKEMON_CALL_DELAY),
	string.format("%dms cubic", POKEMON_CALL_DELAY / 2),
	string.format("%dms,%dms cubic", POKEMON_CALL_DELAY, POKEMON_CALL_DELAY / 2),
	string.format("%dms cubic", POKEMON_CALL_DELAY * 2),
	string.format("%dms,1ms cubic", POKEMON_CALL_DELAY * 1.5),
	string.format("%dms,%dms cubic", POKEMON_CALL_DELAY, POKEMON_CALL_DELAY / 2),
	string.format("%dms cubic", POKEMON_CALL_DELAY * 1.5)
}
HealthColorByPercent = {
	{
		color = "#599d54",
		percent = 92
	},
	{
		color = "#8aba87",
		percent = 60
	},
	{
		color = "#d7e371",
		percent = 30
	},
	{
		color = "#f08a77",
		percent = 8
	},
	{
		color = "#ea583e",
		percent = 3
	},
	{
		color = "#e51e1e"
	}
}
MoreActions = {
	{
		id = "mount",
		name = tr("Mount"),
		condition = function(info)
			return info.canOrderOnPlayer
		end,
		action = function()
			modules.game_pokemon.orderPokemonOnSelf()
		end
	},
	{
		name = tr("Toggle mount"),
		tooltip = tr("You can use this to avoid mounting during a battle by mistake"),
		condition = function(info)
			return info.hasMountary
		end,
		action = function()
			g_game.talk("!mountary toggle")
		end
	},
	{
		name = tr("Toggle auto mega evolve"),
		condition = function(info)
			return info.isMega
		end,
		action = function()
			g_game.talk("!automega toggle")
		end
	},
	{
		name = tr("Toggle auto TM transform"),
		condition = function(info)
			return info.isTm
		end,
		action = function()
			g_game.talk("!autotm toggle")
		end
	},
	{
		separator = true,
		name = tr("Detach device"),
		condition = function(info)
			return info.hasDevice
		end,
		action = function()
			g_game.talk("!deattach")
		end
	},
	{
		separator = true,
		id = "dittoTransform",
		name = tr("Transform Ditto into") .. "...",
		condition = function(info)
			return info.pokedexId == 132 and not info.dittoTransformed
		end,
		action = function()
			g_gameActions.startUseWith(g_localPlayer:getInventoryItem(Slots.Order))
		end
	},
	{
		separator = true,
		name = tr("Revert Ditto transformation"),
		condition = function(info)
			return info.pokedexId == 132 and info.dittoTransformed
		end,
		action = function()
			g_game.talk("!revert")
		end
	},
	{
		name = tr("Open Ditto memory"),
		condition = function(info)
			return info.pokedexId == 132 and info.dittoMemory
		end,
		action = function()
			g_game.talk("!memory")
		end
	}
}
