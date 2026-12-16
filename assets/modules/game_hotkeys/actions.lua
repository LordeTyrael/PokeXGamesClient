-- chunkname: @/assets/modules/game_hotkeys/actions.klua

DefaultHotkeys = {
	{
		id = "gameplay",
		name = tr("Gameplay"),
		actions = {
			{
				id = "moves",
				name = tr("Moves"),
				actions = {
					{
						hotkey1 = "1",
						press = true,
						action = "spell01",
						hotkey2 = "F1",
						text = tr("Cast %d", 1)
					},
					{
						hotkey1 = "2",
						press = true,
						action = "spell02",
						hotkey2 = "F2",
						text = tr("Cast %d", 2)
					},
					{
						hotkey1 = "3",
						press = true,
						action = "spell03",
						hotkey2 = "F3",
						text = tr("Cast %d", 3)
					},
					{
						hotkey1 = "4",
						press = true,
						action = "spell04",
						hotkey2 = "F4",
						text = tr("Cast %d", 4)
					},
					{
						hotkey1 = "5",
						press = true,
						action = "spell05",
						hotkey2 = "F5",
						text = tr("Cast %d", 5)
					},
					{
						hotkey1 = "6",
						press = true,
						action = "spell06",
						hotkey2 = "F6",
						text = tr("Cast %d", 6)
					},
					{
						hotkey1 = "7",
						press = true,
						action = "spell07",
						hotkey2 = "F7",
						text = tr("Cast %d", 7)
					},
					{
						hotkey1 = "8",
						press = true,
						action = "spell08",
						hotkey2 = "F8",
						text = tr("Cast %d", 8)
					},
					{
						hotkey1 = "9",
						press = true,
						action = "spell09",
						hotkey2 = "F9",
						text = tr("Cast %d", 9)
					},
					{
						hotkey1 = "0",
						press = true,
						action = "spell10",
						hotkey2 = "F10",
						text = tr("Cast %d", 10)
					},
					{
						hotkey1 = "-",
						press = true,
						action = "spell11",
						hotkey2 = "F11",
						text = tr("Cast %d", 11)
					},
					{
						hotkey1 = "=",
						press = true,
						action = "spell12",
						hotkey2 = "F12",
						text = tr("Cast %d", 12)
					},
					{
						action = "spell13",
						press = true,
						text = tr("Cast %d", 13)
					}
				}
			},
			{
				id = "actionbar",
				name = tr("Action Bar"),
				actions = {
					{
						hotkey1 = "Shift+D",
						action = "usepokedex",
						text = tr("Use Pokedex")
					},
					{
						hotkey1 = "Ctrl+Shift+D",
						action = "openpokedex",
						text = tr("Toggle Pokedex")
					},
					{
						hotkey1 = "Shift+Z",
						action = "startfishing",
						hotkey2 = "Ctrl+F",
						text = tr("Start Fishing")
					},
					{
						hotkey1 = "Shift+R",
						action = "usemobility",
						text = tr("Use Mobility")
					},
					{
						action = "collectresource",
						text = tr("Collect Resource")
					},
					{
						action = "nextprofile",
						text = tr("Next profile")
					},
					{
						action = "prevprofile",
						text = tr("Previous profile")
					},
					{
						action = "nextpage",
						text = tr("Next page")
					},
					{
						action = "prevpage",
						text = tr("Previous page")
					},
					{
						hotkey1 = "Shift+1",
						press = true,
						action = "action01",
						hotkey2 = "Shift+F1",
						text = tr("Use slot %d", 1)
					},
					{
						hotkey1 = "Shift+2",
						press = true,
						action = "action02",
						hotkey2 = "Shift+F2",
						text = tr("Use slot %d", 2)
					},
					{
						hotkey1 = "Shift+3",
						press = true,
						action = "action03",
						hotkey2 = "Shift+F3",
						text = tr("Use slot %d", 3)
					},
					{
						hotkey1 = "Shift+4",
						press = true,
						action = "action04",
						hotkey2 = "Shift+F4",
						text = tr("Use slot %d", 4)
					},
					{
						hotkey1 = "Shift+5",
						press = true,
						action = "action05",
						hotkey2 = "Shift+F5",
						text = tr("Use slot %d", 5)
					},
					{
						hotkey1 = "Shift+6",
						press = true,
						action = "action06",
						hotkey2 = "Shift+F6",
						text = tr("Use slot %d", 6)
					},
					{
						hotkey1 = "Shift+7",
						press = true,
						action = "action07",
						hotkey2 = "Shift+F7",
						text = tr("Use slot %d", 7)
					},
					{
						hotkey1 = "Shift+8",
						press = true,
						action = "action08",
						hotkey2 = "Shift+F8",
						text = tr("Use slot %d", 8)
					},
					{
						hotkey1 = "Shift+9",
						press = true,
						action = "action09",
						hotkey2 = "Shift+F9",
						text = tr("Use slot %d", 9)
					},
					{
						hotkey1 = "Shift+0",
						press = true,
						action = "action10",
						hotkey2 = "Shift+F10",
						text = tr("Use slot %d", 10)
					},
					{
						hotkey1 = "Shift+-",
						press = true,
						action = "action11",
						hotkey2 = "Shift+F11",
						text = tr("Use slot %d", 11)
					},
					{
						hotkey1 = "Shift+=",
						press = true,
						action = "action12",
						hotkey2 = "Shift+F12",
						text = tr("Use slot %d", 12)
					},
					{
						hotkey1 = "Ctrl+Shift+1",
						action = "action13",
						press = true,
						text = tr("Use slot %d", 13)
					},
					{
						hotkey1 = "Ctrl+Shift+2",
						action = "action14",
						press = true,
						text = tr("Use slot %d", 14)
					},
					{
						hotkey1 = "Ctrl+Shift+3",
						action = "action15",
						press = true,
						text = tr("Use slot %d", 15)
					},
					{
						hotkey1 = "Ctrl+Shift+4",
						action = "action16",
						press = true,
						text = tr("Use slot %d", 16)
					},
					{
						hotkey1 = "Ctrl+Shift+5",
						action = "action17",
						press = true,
						text = tr("Use slot %d", 17)
					},
					{
						hotkey1 = "Ctrl+Shift+6",
						action = "action18",
						press = true,
						text = tr("Use slot %d", 18)
					}
				}
			},
			{
				id = "pokemon",
				name = tr("Pokémon"),
				actions = {
					{
						hotkey1 = "Ctrl+1",
						action = "call01",
						hotkey2 = "Ctrl+F1",
						text = tr("Call %d", 1)
					},
					{
						hotkey1 = "Ctrl+2",
						action = "call02",
						hotkey2 = "Ctrl+F2",
						text = tr("Call %d", 2)
					},
					{
						hotkey1 = "Ctrl+3",
						action = "call03",
						hotkey2 = "Ctrl+F3",
						text = tr("Call %d", 3)
					},
					{
						hotkey1 = "Ctrl+4",
						action = "call04",
						hotkey2 = "Ctrl+F4",
						text = tr("Call %d", 4)
					},
					{
						hotkey1 = "Ctrl+5",
						action = "call05",
						hotkey2 = "Ctrl+F5",
						text = tr("Call %d", 5)
					},
					{
						hotkey1 = "Ctrl+6",
						action = "call06",
						hotkey2 = "Ctrl+F6",
						text = tr("Call %d", 6)
					},
					{
						hotkey1 = "Shift+S",
						action = "pokestop",
						text = tr("Stand Still")
					},
					{
						hotkey1 = "MouseMid",
						action = "useorder",
						text = tr("Order Pokémon")
					},
					{
						action = "useorderonself",
						text = tr("Order Pokémon on yourself")
					}
				}
			},
			{
				id = "movement",
				name = tr("Movement"),
				actions = {
					{
						hotkey3 = "Numpad8",
						hotkey1 = "Up",
						press = true,
						checkPressDelay = true,
						action = "walknorth",
						hotkey2 = "W",
						text = tr("Walk North")
					},
					{
						hotkey3 = "Numpad7",
						action = "walknorthwest",
						press = true,
						text = tr("Walk Northwest")
					},
					{
						hotkey3 = "Numpad4",
						hotkey1 = "Left",
						press = true,
						checkPressDelay = true,
						action = "walkwest",
						hotkey2 = "A",
						text = tr("Walk West")
					},
					{
						hotkey3 = "Numpad1",
						action = "walksouthwest",
						press = true,
						text = tr("Walk Southwest")
					},
					{
						hotkey3 = "Numpad2",
						hotkey1 = "Down",
						press = true,
						checkPressDelay = true,
						action = "walksouth",
						hotkey2 = "S",
						text = tr("Walk South")
					},
					{
						hotkey3 = "Numpad3",
						action = "walksoutheast",
						press = true,
						text = tr("Walk Southeast")
					},
					{
						hotkey3 = "Numpad6",
						hotkey1 = "Right",
						press = true,
						checkPressDelay = true,
						action = "walkeast",
						hotkey2 = "D",
						text = tr("Walk East")
					},
					{
						hotkey3 = "Numpad9",
						action = "walknortheast",
						press = true,
						text = tr("Walk Northeast")
					},
					{
						action = "autowalk",
						text = tr("Toggle Auto Walk")
					}
				}
			},
			{
				id = "turn",
				name = tr("Turn"),
				actions = {
					{
						hotkey3 = "Ctrl+Numpad8",
						hotkey1 = "Ctrl+Up",
						press = true,
						action = "turnnorth",
						hotkey2 = "Ctrl+W",
						text = tr("North")
					},
					{
						hotkey3 = "Ctrl+Numpad2",
						hotkey1 = "Ctrl+Down",
						press = true,
						action = "turnsouth",
						hotkey2 = "Ctrl+S",
						text = tr("South")
					},
					{
						hotkey3 = "Ctrl+Numpad6",
						hotkey1 = "Ctrl+Right",
						press = true,
						action = "turneast",
						hotkey2 = "Ctrl+D",
						text = tr("East")
					},
					{
						hotkey3 = "Ctrl+Numpad4",
						hotkey1 = "Ctrl+Left",
						press = true,
						action = "turnwest",
						hotkey2 = "Ctrl+A",
						text = tr("West")
					},
					{
						action = "turnpokemonnorth",
						press = true,
						text = tr("Pokémon - North")
					},
					{
						action = "turnpokemonsouth",
						press = true,
						text = tr("Pokémon - South")
					},
					{
						action = "turnpokemoneast",
						press = true,
						text = tr("Pokémon - East")
					},
					{
						action = "turnpokemonwest",
						press = true,
						text = tr("Pokémon - West")
					}
				}
			},
			{
				id = "battlemodes",
				name = tr("Battle Modes"),
				actions = {
					{
						hotkey1 = "Alt+1",
						action = "fightoffensive",
						hotkey2 = "Alt+F1",
						text = tr("Offensive")
					},
					{
						hotkey1 = "Alt+3",
						action = "fightdefensive",
						hotkey2 = "Alt+F3",
						text = tr("Defensive")
					},
					{
						hotkey1 = "Alt+4",
						action = "togglefightmode",
						hotkey2 = "Alt+F4",
						text = tr("Toggle Offensive to Defensive")
					}
				}
			},
			{
				id = "flycontrols",
				name = tr("Fly Controls"),
				actions = {
					{
						hotkey1 = "PageUp",
						action = "flyhigher",
						press = true,
						text = tr("Higher")
					},
					{
						hotkey1 = "PageDown",
						action = "flylower",
						press = true,
						text = tr("Lower")
					}
				}
			},
			{
				id = "gameactions",
				name = tr("Game Actions"),
				actions = {
					{
						hotkey1 = "E",
						action = "collectloot",
						hotkey2 = "Ctrl+E",
						text = tr("Collect Loot")
					},
					{
						hotkey1 = "T",
						action = "talknpc",
						text = tr("Talk to Closest NPC"),
						hotkey2 = not g_app.hasStartupOption("-terminal") and "Ctrl+T"
					},
					{
						hotkey1 = "Tab",
						action = "targetnext",
						text = tr("Target next enemy")
					},
					{
						hotkey1 = "Shift+Tab",
						action = "targetprev",
						text = tr("Target previous enemy")
					},
					{
						hotkey1 = "Ctrl+R",
						action = "report",
						text = tr("Report")
					},
					{
						hotkey1 = "Ctrl+Q",
						action = "logout",
						hotkey2 = "Ctrl+L",
						text = tr("Logout"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						action = "stop",
						text = tr("Stop attack and movement")
					},
					{
						action = "togglepokemonlegacy",
						text = tr("Pokémon Legacy")
					}
				}
			},
			{
				id = "minigames",
				name = tr("Minigames"),
				actions = {
					{
						id = "music",
						name = tr("Music"),
						actions = {}
					}
				}
			}
		}
	},
	{
		id = "interface",
		name = tr("Interface"),
		actions = {
			{
				id = "windows",
				name = tr("Toggle Visibility"),
				actions = {
					{
						hotkey1 = "L",
						action = "toggleshop",
						text = tr("Diamond Shop")
					},
					{
						hotkey1 = "M",
						action = "toggleminimap",
						hotkey2 = "Ctrl+Shift+M",
						text = tr("Minimap"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						hotkey1 = "I",
						action = "toggleinventory",
						hotkey2 = "Ctrl+Shift+I",
						text = tr("Inventory")
					},
					{
						hotkey1 = "X",
						action = "togglelootbag",
						hotkey2 = "Ctrl+Shift+X",
						text = tr("PokéCase")
					},
					{
						hotkey1 = "F",
						action = "toggleviplist",
						hotkey2 = "Ctrl+Shift+F",
						text = tr("Friends"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						hotkey1 = "B",
						action = "togglebattle",
						hotkey2 = "Ctrl+Shift+B",
						text = tr("Battle"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						hotkey1 = "H",
						action = "toggleanalyzer",
						hotkey2 = "Ctrl+Shift+H",
						text = tr("Analyzer"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						hotkey1 = "P",
						action = "toggleprofile",
						hotkey2 = "Ctrl+Shift+P",
						text = tr("Profile")
					},
					{
						hotkey1 = "Z",
						action = "toggledungeon",
						text = tr("Dungeons")
					},
					{
						hotkey1 = "G",
						action = "toggleparty",
						hotkey2 = "Ctrl+Shift+G",
						text = tr("Party")
					},
					{
						hotkey1 = "U",
						action = "toggleusedpokeballs",
						hotkey2 = "Ctrl+Shift+U",
						text = tr("Used Poké Balls")
					},
					{
						action = "togglecommunity",
						hotkey1 = "Shift+C",
						text = tr("Community"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						hotkey1 = "N",
						action = "togglenotifications",
						text = tr("Notifications")
					},
					{
						hotkey1 = "C",
						action = "togglecalendar",
						text = tr("Calendar")
					},
					{
						hotkey1 = "Q",
						action = "togglequestlog",
						text = tr("Quest Log")
					},
					{
						hotkey1 = "Y",
						action = "togglemail",
						hotkey2 = "Ctrl+Shift+Y",
						text = tr("Mail")
					},
					{
						hotkey1 = "R",
						action = "togglepvpmanagement",
						hotkey2 = "Ctrl+Shift+R",
						text = tr("PvP Management")
					},
					{
						action = "togglearena",
						text = tr("Global Servers")
					},
					{
						hotkey1 = "J",
						action = "toggletalents",
						hotkey2 = "Ctrl+Shift+H",
						text = tr("Star Signs")
					},
					{
						hotkey1 = "O",
						action = "toggleoptions",
						hotkey2 = "Ctrl+Shift+O",
						text = tr("Options"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						hotkey1 = "K",
						action = "togglehotkeys",
						hotkey2 = "Ctrl+Shift+K",
						text = tr("Hotkeys"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						action = "togglecharacters",
						hotkey1 = "Ctrl+G",
						text = tr("Characters"),
						bindWidgets = {
							g_gameRootPanel,
							g_rootWidget
						}
					},
					{
						action = "togglepokemon",
						text = tr("Pokémon")
					},
					{
						action = "toggleactionbar",
						text = tr("Action Bar")
					},
					{
						action = "togglehouse",
						text = tr("House")
					},
					{
						action = "toggleinterface",
						text = tr("Everything"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					}
				}
			},
			{
				id = "chat",
				name = tr("Chat"),
				actions = {
					{
						id = "channels",
						name = tr("Channels"),
						actions = {
							{
								action = "channelopen",
								hotkey1 = "Ctrl+O",
								text = tr("Open"),
								bits = HOTKEY_BIT_CONSOLE + HOTKEY_BIT_GAME,
								bindWidgets = {
									g_gameRootPanel,
									g_gameWatchRootPanel
								}
							},
							{
								action = "channelhelp",
								hotkey1 = "Ctrl+H",
								text = tr("Open Help"),
								bits = HOTKEY_BIT_CONSOLE + HOTKEY_BIT_GAME,
								bindWidgets = {
									g_gameRootPanel,
									g_gameWatchRootPanel
								}
							},
							{
								action = "closechannel",
								text = tr("Close Current Channel"),
								bits = HOTKEY_BIT_CONSOLE + HOTKEY_BIT_GAME,
								bindWidgets = {
									g_gameRootPanel,
									g_gameWatchRootPanel
								}
							},
							{
								action = "nextchannel",
								text = tr("Next Channel"),
								bits = HOTKEY_BIT_CONSOLE + HOTKEY_BIT_GAME,
								bindWidgets = {
									g_gameRootPanel,
									g_gameWatchRootPanel
								}
							},
							{
								action = "prevchannel",
								text = tr("Previous Channel"),
								bits = HOTKEY_BIT_CONSOLE + HOTKEY_BIT_GAME,
								bindWidgets = {
									g_gameRootPanel,
									g_gameWatchRootPanel
								}
							}
						}
					},
					{
						id = "messages",
						name = tr("Messages"),
						actions = {
							{
								action = "messagesend",
								hotkey1 = "Shift+Enter",
								text = tr("Send"),
								bits = HOTKEY_BIT_CONSOLE + HOTKEY_BIT_GAME,
								bindWidgets = {
									g_gameRootPanel,
									g_gameWatchRootPanel
								}
							},
							{
								action = "messagesendandtoggle",
								hotkey1 = "Enter",
								text = tr("Send and Hide"),
								bits = HOTKEY_BIT_CONSOLE + HOTKEY_BIT_GAME,
								bindWidgets = {
									g_gameRootPanel,
									g_gameWatchRootPanel
								}
							},
							{
								hotkey1 = "Shift+Up",
								press = true,
								action = "messagenext",
								text = tr("Next in History"),
								bits = HOTKEY_BIT_CONSOLE,
								bindWidgets = {
									g_gameRootPanel,
									g_gameWatchRootPanel
								}
							},
							{
								hotkey1 = "Shift+Down",
								press = true,
								action = "messageprev",
								text = tr("Previous in History"),
								bits = HOTKEY_BIT_CONSOLE,
								bindWidgets = {
									g_gameRootPanel,
									g_gameWatchRootPanel
								}
							},
							{
								action = "ignorelist",
								hotkey1 = "Ctrl+I",
								text = tr("Open Ignore List"),
								bits = HOTKEY_BIT_CONSOLE + HOTKEY_BIT_GAME,
								bindWidgets = {
									g_gameRootPanel,
									g_gameWatchRootPanel
								}
							},
							{
								action = "togglechatalwaysactive",
								text = tr("Toggle Chat Always Active"),
								bits = HOTKEY_BIT_CONSOLE + HOTKEY_BIT_GAME,
								bindWidgets = {
									g_gameRootPanel,
									g_gameWatchRootPanel
								}
							}
						}
					}
				}
			},
			{
				id = "minimap",
				name = tr("Minimap"),
				actions = {
					{
						action = "maximizeminimap",
						hotkey1 = "Ctrl+Tab",
						text = tr("Maximize"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						hotkey1 = "Alt+Left",
						press = true,
						action = "moveminimapleft",
						text = tr("Move Left"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						hotkey1 = "Alt+Right",
						press = true,
						action = "moveminimapright",
						text = tr("Move Right"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						hotkey1 = "Alt+Up",
						press = true,
						action = "moveminimapup",
						text = tr("Move Up"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						hotkey1 = "Alt+Down",
						press = true,
						action = "moveminimapdown",
						text = tr("Move Down"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					}
				}
			},
			{
				id = "interfaceactions",
				name = tr("Interface Actions"),
				actions = {
					{
						hotkey1 = "Shift+W",
						press = true,
						action = "clearmessages",
						text = tr("Clear Messages"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						action = "toggledisplays",
						hotkey1 = "Ctrl+N",
						text = tr("Toggle Health Display"),
						bindWidgets = {
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						action = "togglesidepanelsphantom",
						text = tr("Toggle Side Panels Phantom")
					},
					{
						hotkey1 = "Ctrl+.",
						action = "togglelegacyinterface",
						text = tr("Toggle Legacy Interface")
					},
					{
						action = "togglefullscreen",
						hotkey1 = "Alt+Enter",
						text = tr("Toggle Fullscreen"),
						bindWidgets = {
							g_rootWidget,
							g_gameRootPanel,
							g_gameWatchRootPanel
						}
					},
					{
						hotkey1 = "Ctrl+=",
						action = "zoomin",
						press = true,
						text = tr("Zoom In")
					},
					{
						hotkey1 = "Ctrl+-",
						action = "zoomout",
						press = true,
						text = tr("Zoom Out")
					}
				}
			}
		}
	},
	{
		id = "test",
		testServer = true,
		name = tr("Test"),
		actions = {
			{
				action = "previousshader",
				press = true,
				text = tr("Previous Shader"),
				bindWidgets = {
					g_gameRootPanel,
					g_gameWatchRootPanel
				}
			},
			{
				action = "nextshader",
				press = true,
				text = tr("Next Shader"),
				bindWidgets = {
					g_gameRootPanel,
					g_gameWatchRootPanel
				}
			}
		}
	},
	{
		id = "custom",
		name = tr("Messages"),
		actions = {}
	}
}
DefaultHotkeysLegacy = {
	{
		hotkey1 = "Up",
		action = "walknorth",
		hotkey2 = "Numpad8",
		press = true
	},
	{
		hotkey2 = "Numpad9",
		action = "walknortheast",
		press = true
	},
	{
		hotkey1 = "Right",
		action = "walkeast",
		hotkey2 = "Numpad6",
		press = true
	},
	{
		hotkey2 = "Numpad3",
		action = "walksoutheast",
		press = true
	},
	{
		hotkey1 = "Down",
		action = "walksouth",
		hotkey2 = "Numpad2",
		press = true
	},
	{
		hotkey2 = "Numpad1",
		action = "walksouthwest",
		press = true
	},
	{
		hotkey1 = "Left",
		action = "walkwest",
		hotkey2 = "Numpad4",
		press = true
	},
	{
		hotkey2 = "Numpad7",
		action = "walknorthwest",
		press = true
	},
	{
		hotkey1 = "Ctrl+Up",
		action = "turnnorth",
		hotkey2 = "Ctrl+Numpad8",
		press = true
	},
	{
		hotkey1 = "Ctrl+Down",
		action = "turnsouth",
		hotkey2 = "Ctrl+Numpad2",
		press = true
	},
	{
		hotkey1 = "Ctrl+Right",
		action = "turneast",
		hotkey2 = "Ctrl+Numpad6",
		press = true
	},
	{
		hotkey1 = "Ctrl+Left",
		action = "turnwest",
		hotkey2 = "Ctrl+Numpad4",
		press = true
	},
	{
		hotkey1 = "Ctrl+D",
		action = "usepokedex"
	},
	{
		hotkey1 = "Ctrl+P",
		action = "startfishing"
	},
	{
		hotkey1 = "Shift+R",
		action = "usemobility"
	},
	{
		hotkey1 = "Ctrl+X",
		action = "togglelootbag"
	},
	{
		hotkey1 = "Ctrl+I",
		action = "toggleinventory"
	},
	{
		action = "toggleviplist",
		hotkey1 = "Ctrl+F",
		bindWidgets = {
			g_gameRootPanel,
			g_gameWatchRootPanel
		}
	},
	{
		hotkey1 = "Ctrl+B",
		action = "togglebattle"
	},
	{
		hotkey1 = "Ctrl+H",
		action = "toggleanalyzer"
	},
	{
		hotkey1 = "Ctrl+S",
		action = "toggleprofile"
	},
	{
		action = "toggleminimap",
		hotkey1 = "Ctrl+M",
		bindWidgets = {
			g_gameRootPanel,
			g_gameWatchRootPanel
		}
	},
	{
		hotkey1 = "Ctrl+U",
		action = "toggleparty"
	},
	{
		action = "togglehotkeys",
		hotkey1 = "Ctrl+K",
		bindWidgets = {
			g_gameRootPanel,
			g_gameWatchRootPanel
		}
	},
	{
		action = "ignorelist",
		hotkey1 = "Ctrl+Shift+I",
		text = tr("Open Ignore List"),
		bits = HOTKEY_BIT_CONSOLE + HOTKEY_BIT_GAME,
		bindWidgets = {
			g_gameRootPanel,
			g_gameWatchRootPanel
		}
	}
}

for i = 1, 12 do
	local hotkey = {
		press = true,
		action = string.format("spell%.2d", i),
		text = tr("Cast %d", i),
		hotkey1 = string.format("F%d", i)
	}

	_.push(DefaultHotkeysLegacy, hotkey)
end

for i = 1, 18 do
	local hotkey = {
		press = true,
		action = string.format("action%.2d", i),
		hotkey1 = i <= 12 and string.format("Ctrl+F%d", i) or string.format("Ctrl+Shift+F%d", i - 12)
	}

	_.push(DefaultHotkeysLegacy, hotkey)
end

local function turnPokemon(direction)
	g_game.talk("t" .. direction + 1)
end

DefaultActions = {
	zoomin = function()
		g_gameMapPanel:zoomIn()

		return true
	end,
	zoomout = function()
		g_gameMapPanel:zoomOut()

		return true
	end,
	logout = function()
		modules.menu_game.tryLogout()

		return true
	end,
	report = function()
		modules.game_report.showAlertWindow()

		return true
	end,
	toggleinventory = function()
		modules.game_containers.toggle()
	end,
	togglelootbag = function()
		modules.game_containers.toggleLootbag()
	end,
	toggleviplist = function()
		modules.game_viplist.toggle()
	end,
	togglebattle = function()
		modules.game_battle.toggle()
	end,
	toggleanalyzer = function()
		modules.game_analyzer.toggle()
	end,
	toggleprofile = function()
		modules.game_profile.toggle()
	end,
	togglehotkeys = toggle,
	toggleoptions = function()
		modules.menu_options.toggle()
	end,
	toggleusedpokeballs = function()
		modules.game_usedballs.toggle()
	end,
	toggleparty = function()
		modules.game_party.toggle()
	end,
	togglenightmare = function()
		modules.game_nightmare.NightmareStats.toggle()
	end,
	togglecharacters = function()
		modules.menu_characters.toggle()
	end,
	toggledungeon = function()
		modules.game_join_dungeon.DungeonInfos.show()
	end,
	toggleshop = function()
		modules.game_shop.toggle()
	end,
	togglecommunity = function()
		modules.game_community.toggle()
	end,
	togglenotifications = function()
		modules.game_notification.toggleNotificationHistory()
	end,
	togglecalendar = function()
		modules.game_calendar.toggleCalendar()
	end,
	togglequestlog = function()
		modules.game_questlog.toggle()
	end,
	toggleinterface = function()
		modules.menu_game.toggleInterfaceVisibility()
	end,
	togglepokemon = function()
		modules.game_pokemon.toggleVisibility()
	end,
	togglepokemonlegacy = function()
		modules.game_pokemon.togglePokemonLegacy()
	end,
	toggleactionbar = function()
		modules.game_actionbar.toggleActions()
	end,
	togglehouse = function()
		modules.game_house.toggle()
	end,
	togglemail = function()
		modules.game_mail.toggle()
	end,
	togglepvpmanagement = function()
		modules.game_duel.toggleManagement()
	end,
	togglearena = function()
		modules.game_arena.requestArena()
	end,
	toggletalents = function()
		modules.game_talents.toggle()
	end,
	useorder = function()
		modules.game_pokemon.orderPokemon()
	end,
	useorderonself = function()
		modules.game_pokemon.orderPokemonOnSelf()
	end,
	usepokedex = function()
		modules.game_actionbar.useGameAction(1)
	end,
	startfishing = function()
		modules.game_actionbar.useGameAction(2)
	end,
	collectresource = function()
		modules.game_actionbar.useGameAction(3)
	end,
	usemobility = function()
		modules.game_actionbar.useGameAction(4)
	end,
	openpokedex = function()
		modules.game_pokedex.toggle()
	end,
	toggleminimap = function()
		modules.game_minimap.toggle()
	end,
	maximizeminimap = function()
		modules.game_minimap.toggleFullMap()
	end,
	moveminimapleft = function()
		modules.game_minimap.minimapMoveLeft()
	end,
	moveminimapright = function()
		modules.game_minimap.minimapMoveRight()
	end,
	moveminimapup = function()
		modules.game_minimap.minimapMoveUp()
	end,
	moveminimapdown = function()
		modules.game_minimap.minimapMoveDown()
	end,
	collectloot = function()
		modules.game_autoloot.sendCollectLoot()

		return true
	end,
	talknpc = function()
		modules.game_npcchat.doTalkAction()
	end,
	targetnext = function()
		modules.game_battle.changeTarget(1)
	end,
	targetprev = function()
		modules.game_battle.changeTarget(-1)
	end,
	previousshader = function()
		modules.game_shaders.previousMapShader()
	end,
	nextshader = function()
		modules.game_shaders.nextMapShader()
	end,
	stop = function()
		g_game.cancelAttackAndFollow()

		return true
	end,
	walknorth = function(w, k, d)
		g_game.scheduleWalk(Directions.North, k, d)

		return true
	end,
	walksouth = function(w, k, d)
		g_game.scheduleWalk(Directions.South, k, d)

		return true
	end,
	walkeast = function(w, k, d)
		g_game.scheduleWalk(Directions.East, k, d)

		return true
	end,
	walkwest = function(w, k, d)
		g_game.scheduleWalk(Directions.West, k, d)

		return true
	end,
	walknortheast = function(w, k, d)
		g_game.scheduleWalk(Directions.NorthEast, k, d)

		return true
	end,
	walksoutheast = function(w, k, d)
		g_game.scheduleWalk(Directions.SouthEast, k, d)

		return true
	end,
	walknorthwest = function(w, k, d)
		g_game.scheduleWalk(Directions.NorthWest, k, d)

		return true
	end,
	walksouthwest = function(w, k, d)
		g_game.scheduleWalk(Directions.SouthWest, k, d)

		return true
	end,
	turnnorth = function()
		g_game.turn(Directions.North)

		if g_settings.get("turnPokemon") then
			turnPokemon(Directions.North)
		end

		return true
	end,
	turnsouth = function()
		g_game.turn(Directions.South)

		if g_settings.get("turnPokemon") then
			turnPokemon(Directions.South)
		end

		return true
	end,
	turneast = function()
		g_game.turn(Directions.East)

		if g_settings.get("turnPokemon") then
			turnPokemon(Directions.East)
		end

		return true
	end,
	turnwest = function()
		g_game.turn(Directions.West)

		if g_settings.get("turnPokemon") then
			turnPokemon(Directions.West)
		end

		return true
	end,
	turnpokemonnorth = function()
		turnPokemon(Directions.North)

		return true
	end,
	turnpokemonsouth = function()
		turnPokemon(Directions.South)

		return true
	end,
	turnpokemoneast = function()
		turnPokemon(Directions.East)

		return true
	end,
	turnpokemonwest = function()
		turnPokemon(Directions.West)

		return true
	end,
	fightoffensive = function()
		modules.game_pokemon.changeFightMode(FightModes.FightOffensive)

		return true
	end,
	fightdefensive = function()
		modules.game_pokemon.changeFightMode(FightModes.FightDefensive)

		return true
	end,
	togglefightmode = function()
		modules.game_pokemon.toggleFightMode()

		return true
	end,
	flyhigher = function()
		g_game.talk("h1")

		return true
	end,
	flylower = function()
		g_game.talk("h2")

		return true
	end,
	pokestop = function()
		modules.game_pokemon.pokeStop()

		return true
	end,
	autowalk = function()
		g_game.talk("!walk")

		return true
	end,
	channelopen = g_game.requestChannels,
	channelhelp = g_game.openHelp,
	closechannel = function()
		modules.game_console.removeCurrentTab()
	end,
	nextchannel = function()
		modules.game_console.navigateTab(1)
	end,
	prevchannel = function()
		modules.game_console.navigateTab(-1)
	end,
	messagesend = function()
		modules.game_console.sendCurrentMessage()
	end,
	messagesendandtoggle = function()
		modules.game_console.sendCurrentMessageAndToggle()
	end,
	messagenext = function()
		modules.game_console.navigateMessageHistory(1)
	end,
	messageprev = function()
		modules.game_console.navigateMessageHistory(-1)
	end,
	ignorelist = modules.game_console.onClickIgnoreButton,
	togglechatalwaysactive = modules.game_console.toggleChatAlwaysActive,
	clearmessages = function()
		g_map.cleanTexts()
		modules.game_textmessage.clearMessages()
		modules.game_console.clearPreviewMessages()
	end,
	toggledisplays = function()
		modules.menu_game.toggleDisplays()
	end,
	togglesidepanelsphantom = function()
		modules.menu_game.toggleInterfacePhantom()
	end,
	togglelegacyinterface = modules.menu_game.toggleLegacyInterface,
	togglefullscreen = function()
		modules.menu_options.toggleFullscreen()
	end,
	nextprofile = function()
		modules.game_actionbar.nextProfile()
	end,
	prevprofile = function()
		modules.game_actionbar.prevProfile()
	end,
	nextpage = function()
		modules.game_actionbar.nextPage()
	end,
	prevpage = function()
		modules.game_actionbar.prevPage()
	end
}
DefaultAssignCallbacks = {
	fightoffensive = function(key)
		modules.game_pokemon.onFightModeAssignKey(FightModes.FightOffensive, key)
	end,
	fightdefensive = function(key)
		modules.game_pokemon.onFightModeAssignKey(FightModes.FightDefensive, key)
	end,
	startfishing = function(key, index)
		modules.game_actionbar.onGameActionAssignKey("fishing", key, index)
	end,
	usepokedex = function(key, index)
		modules.game_actionbar.onGameActionAssignKey("pokedex", key, index)
	end,
	usemobility = function(key, index)
		modules.game_actionbar.onGameActionAssignKey("mobility", key, index)
	end,
	collectresource = function(key, index)
		modules.game_actionbar.onGameActionAssignKey("profession", key, index)
	end,
	useorder = function(key)
		modules.game_pokemoves.onOrderAssignKey(key)
		modules.game_pokemon.onMoreActionsAssignKey("dittoTransform", key)
	end,
	pokestop = function(key)
		modules.game_pokemon.onMoreActionsAssignKey("pokestop", key)
	end,
	useorderonself = function(key)
		modules.game_pokemon.onMoreActionsAssignKey("mount", key)
	end,
	nextprofile = function(key)
		modules.game_actionbar.onProfileNavAssignKey("next", key)
	end,
	prevprofile = function(key)
		modules.game_actionbar.onProfileNavAssignKey("prev", key)
	end,
	nextpage = function(key)
		modules.game_actionbar.onPageNavAssignKey("next", key)
	end,
	prevpage = function(key)
		modules.game_actionbar.onPageNavAssignKey("prev", key)
	end,
	logout = function(key)
		modules.game_topmenu.onAssignKey("logout", key)
	end,
	toggleminimap = function(key)
		modules.game_topmenu.onAssignKey("minimap", key)
	end,
	toggleinventory = function(key)
		modules.game_topmenu.onAssignKey("inventory", key)
	end,
	togglelootbag = function(key)
		modules.game_topmenu.onAssignKey("lootbag", key)
	end,
	toggleviplist = function(key)
		modules.game_topmenu.onAssignKey("viplist", key)
	end,
	togglebattle = function(key)
		modules.game_topmenu.onAssignKey("battle", key)
	end,
	toggleanalyzer = function(key)
		modules.game_topmenu.onAssignKey("analyzer", key)
	end,
	toggleprofile = function(key)
		modules.game_topmenu.onAssignKey("profile", key)
	end,
	toggleoptions = function(key)
		modules.game_topmenu.onAssignKey("options", key)
	end,
	toggleusedpokeballs = function(key)
		modules.game_topmenu.onAssignKey("usedballs", key)
	end,
	toggleparty = function(key)
		modules.game_topmenu.onAssignKey("party", key)
	end,
	toggledungeon = function(key)
		modules.game_topmenu.onAssignKey("dungeon", key)
	end,
	toggleshop = function(key)
		modules.game_topmenu.onAssignKey("shop", key)
	end,
	togglecommunity = function(key)
		modules.game_topmenu.onAssignKey("community", key)
	end,
	togglenotifications = function(key)
		modules.game_topmenu.onAssignKey("notification", key)
	end,
	togglecalendar = function(key)
		modules.game_topmenu.onAssignKey("calendar", key)
	end,
	togglequestlog = function(key)
		modules.game_topmenu.onAssignKey("questLog", key)
	end,
	togglepokemon = function(key)
		modules.game_topmenu.onAssignKey("pokemon", key)
	end,
	toggleactionbar = function(key)
		modules.game_actionbar.onToggleActionsAssignKey(key)
		modules.game_pokemoves.onToggleActionsAssignKey(key)
	end,
	togglehouse = function(key)
		modules.game_topmenu.onAssignKey("house", key)
	end,
	togglemail = function(key)
		modules.game_topmenu.onAssignKey("mail", key)
	end,
	togglepvpmanagement = function(key)
		modules.game_topmenu.onAssignKey("duelArena", key)
	end,
	togglearena = function(key)
		modules.game_topmenu.onAssignKey("arena", key)
	end,
	toggletalents = function(key)
		modules.game_topmenu.onAssignKey("talents", key)
	end
}

for i = 1, 13 do
	DefaultActions[string.format("spell%.2d", i)] = function()
		modules.game_pokemoves.castMove(i)

		return true
	end
	DefaultAssignCallbacks[string.format("spell%.2d", i)] = function(key)
		modules.game_pokemoves.onAssignKey(i, key)

		return true
	end
end

for i = 1, 18 do
	DefaultActions[string.format("action%.2d", i)] = function()
		modules.game_actionbar.useAction(i)

		return true
	end
	DefaultAssignCallbacks[string.format("action%.2d", i)] = function(key, index)
		modules.game_actionbar.onAssignKey(i, key, index)

		return true
	end
end

for i = 1, 6 do
	DefaultActions[string.format("call%.2d", i)] = function()
		modules.game_pokemon.callPokemonByIndex(i)

		return true
	end
	DefaultAssignCallbacks[string.format("call%.2d", i)] = function(key)
		modules.game_pokemon.onPokemonCallAssignKey(i, key)

		return true
	end
end
