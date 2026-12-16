-- chunkname: @/assets/modules/game_minimap/mapconfs.klua

CAMERA_UPDATE_LOCK_TIME = 3000
DZ_OFFSET_X = 49000
HOUSE_FLAG_MIN_LEVEL = 30
MAP_SAVE_INTERVAL = 3600
MAX_MEMBER_DISTANCE = 10000
MOVE_TRANSITION_TIME = 500
FLY_TILES = {
	415,
	1024
}
FLY_MIN_FLOORS_ABOVE_GROUND = 3
REGION_GROUND_FLOOR = {
	Kanto = 7,
	Nightmare = 5,
	Johto = 6
}
GameTimeClockIcons = {
	{
		from = 0,
		color = "white",
		icon = "@FontAwesome-flat-17sp-xf186",
		to = 360
	},
	{
		from = 360,
		color = "pallet-yellow-idle",
		icon = "@FontAwesome-flat-17sp-xe28f",
		to = 1080
	},
	{
		from = 1080,
		color = "white",
		icon = "@FontAwesome-flat-17sp-xf186",
		to = 1440
	}
}
RADAR_OPCODE = AdditionalExtendedIds.Radar
RADAR_SOUND = "items/radar1"
RADAR_WIDGETS_TAG = "radar"
RADAR_RESULT_VISIBLE_TIME = 60000
RADAR_MIN_DRAG_DISTANCE = "10sp"
RADAR_COLOR_ALIAS = "pallet-blue-focus"
RADAR_BLOCKED_COLOR_ALIAS = "pallet-red-idle"
RADAR_HIDENAME_OPTION_KEY = "radarHideName"
RADAR_HIDDEN_LABEL = tr("Unidentified Trainer")
RadarHideNameTexts = {
	description = tr("When enabled, other players won't see your name when using the radar, but in return you won't see theirs either."),
	idleDelay = tr("This change is not immediate: it only takes effect %s after you confirm it."),
	pendingHide = tr("You have already confirmed this change: your name will be hidden from the radar in %s."),
	pendingShow = tr("You have already confirmed this change: your name will be visible in the radar again in %s."),
	pendingLocked = tr("Until then, this setting cannot be changed.")
}
RadarPreview = {
	fillAlpha = 102,
	borderAlpha = 204,
	filled = true
}
RadarWave = {
	tickInterval = 50,
	duration = 2500,
	filled = false,
	fillMaxAlpha = 85,
	maxAlpha = 255,
	ringSpacing = 8,
	ringThickness = 2,
	ringCount = 4
}
e_settings = {
	{
		key = "showMinimapFlags",
		type = "checkbox",
		default = true,
		text = tr("Show flags and marks"),
		callback = function(v)
			e_minimapWidget:toggleFlags(v)
			e_minimapWidget:updateMarks(g_game.isOnline())
		end
	},
	{
		key = "showMinimapPosition",
		type = "checkbox",
		default = false,
		text = tr("Show coordinates"),
		callback = function(v)
			e_mapCoordinates:setVisible(v)
		end
	},
	{
		key = "showButtons",
		type = "checkbox",
		default = false,
		hiddenOnMobile = true,
		text = tr("Always show buttons"),
		callback = function(v)
			setLegacy(toboolean(v))
		end
	},
	{
		key = "minimapHouseFlagsDisplay",
		type = "combobox",
		default = "default",
		hiddenOnMobile = true,
		text = tr("Available houses display"),
		tooltip = tr("In which circumstance flags from available houses should be shown.\nBy default, they are only shown when you have a character in your account with enough level to buy one."),
		values = {
			{
				data = "disabled",
				text = tr("Disabled___houses")
			},
			{
				data = "default",
				text = tr("Default")
			},
			{
				data = "always",
				text = tr("Always enabled")
			}
		},
		callback = function(v)
			onHouseFlagsDisplayChange(v)
		end
	},
	{
		key = "showGameTime2",
		type = "checkbox",
		default = true,
		hiddenOnMobile = true,
		text = tr("Show game time"),
		callback = function(v)
			e_minimapTimeWidget:setVisible(v)
			e_mapCoordinates:setCustomState("ignoreGameTime", not v)
		end
	},
	{
		key = "radarHideName",
		serverOwned = true,
		type = "checkbox",
		default = false,
		text = tr("Hide name from Trainer Radar"),
		callback = function(v)
			onRadarHideNameOptionToggled(v)
		end
	}
}
MapLocations = {
	Kanto = {
		{
			text = "Pallet Town",
			teleport = "pallet",
			pos = {
				z = 7,
				y = 3816,
				x = 3710
			}
		},
		{
			text = "Viridian City",
			teleport = "viridian",
			pos = {
				z = 7,
				y = 3717,
				x = 3735
			}
		},
		{
			text = "Pewter City",
			teleport = "pewter",
			pos = {
				z = 7,
				y = 3503,
				x = 3702
			}
		},
		{
			text = "Coliseum",
			teleport = true,
			pos = {
				z = 7,
				y = 3717,
				x = 3575
			}
		},
		{
			text = "Cerulean City",
			teleport = "cerulean",
			pos = {
				z = 7,
				y = 3491,
				x = 4061
			}
		},
		{
			text = "Lavender Town",
			teleport = "lavender",
			pos = {
				z = 7,
				y = 3652,
				x = 4252
			}
		},
		{
			text = "Saffron City",
			teleport = "saffron",
			pos = {
				z = 7,
				y = 3648,
				x = 4090
			}
		},
		{
			text = "Vermilion City",
			teleport = "vermilion",
			pos = {
				z = 7,
				y = 3793,
				x = 4084
			}
		},
		{
			text = "Celadon City",
			teleport = "celadon",
			pos = {
				z = 7,
				y = 3622,
				x = 3965
			}
		},
		{
			text = "Cinnabar Island",
			teleport = "cinnabar",
			pos = {
				z = 7,
				y = 3963,
				x = 3715
			}
		},
		{
			text = "Fuchsia City",
			teleport = "fuchsia",
			pos = {
				z = 7,
				y = 3950,
				x = 4151
			}
		},
		{
			text = "Viridian Forest",
			pos = {
				z = 7,
				y = 3625,
				x = 3700
			}
		},
		{
			text = "Mt. Moon",
			pos = {
				z = 7,
				y = 3478,
				x = 3827
			}
		},
		{
			text = "Cerulean Swamp",
			pos = {
				z = 7,
				y = 3523,
				x = 3941
			}
		},
		{
			text = "Bill's Lighthouse",
			pos = {
				z = 7,
				y = 3410,
				x = 4086
			}
		},
		{
			text = "Cubone's Lair",
			pos = {
				z = 7,
				y = 3449,
				x = 4168
			}
		},
		{
			text = "Power Plant",
			pos = {
				z = 7,
				y = 3532,
				x = 4333
			}
		},
		{
			text = "Rock Tunnel",
			pos = {
				z = 7,
				y = 3500,
				x = 4260
			}
		},
		{
			text = "Diving Spot",
			pos = {
				z = 7,
				y = 3779,
				x = 4301
			}
		},
		{
			text = "Safari Zone",
			pos = {
				z = 7,
				y = 3925,
				x = 4044
			}
		},
		{
			text = "Ranch",
			pos = {
				z = 7,
				y = 3871,
				x = 4144
			}
		},
		{
			text = "Tropical Island",
			pos = {
				z = 7,
				y = 3856,
				x = 4395
			}
		},
		{
			text = "Jungle Island",
			pos = {
				z = 7,
				y = 3801,
				x = 3870
			}
		},
		{
			text = "Green Island",
			pos = {
				z = 7,
				y = 3322,
				x = 3815
			}
		},
		{
			text = "Wildwind Island",
			pos = {
				z = 7,
				y = 3283,
				x = 3999
			}
		},
		{
			text = "Hurricane Island",
			pos = {
				z = 7,
				y = 3287,
				x = 4136
			}
		},
		{
			text = "Lightstorm Island",
			pos = {
				z = 7,
				y = 3299,
				x = 4595
			}
		},
		{
			text = "Charicific Valley",
			pos = {
				z = 7,
				y = 3200,
				x = 3578
			}
		},
		{
			text = "Lost Island",
			pos = {
				z = 7,
				y = 4013,
				x = 4583
			}
		},
		{
			text = "Desert Island",
			pos = {
				z = 7,
				y = 3708,
				x = 4611
			}
		},
		{
			text = "Seafoam Islands",
			pos = {
				z = 7,
				y = 4142,
				x = 4017
			}
		},
		{
			text = "Dark Light Island",
			pos = {
				z = 7,
				y = 3490,
				x = 4684
			}
		},
		{
			text = "Christmas Island",
			teleport = "christmas",
			pos = {
				z = 7,
				y = 4279,
				x = 3985
			}
		},
		{
			text = "Shell Island",
			pos = {
				z = 7,
				y = 3354,
				x = 4314
			}
		},
		{
			text = "New Island",
			pos = {
				z = 7,
				y = 4315,
				x = 3509
			}
		},
		{
			text = "Leaf Island",
			pos = {
				z = 7,
				y = 4236,
				x = 3695
			}
		}
	},
	["Orange Archipelago"] = {
		{
			text = "Ascorbia Island",
			teleport = "ascorbia",
			pos = {
				z = 7,
				y = 4373,
				x = 4414
			}
		},
		{
			text = "Hamlin Island",
			teleport = "hamlin",
			pos = {
				z = 7,
				y = 4515,
				x = 3649
			}
		},
		{
			text = "Shamouti Island",
			teleport = "shamouti",
			pos = {
				z = 7,
				y = 5027,
				x = 3640
			}
		},
		{
			text = "Mandarin Island",
			teleport = "mandarin",
			pos = {
				z = 7,
				y = 6147,
				x = 3774
			}
		},
		{
			text = "Magma Island",
			teleport = "magma",
			pos = {
				z = 7,
				y = 4724,
				x = 3647
			}
		},
		{
			text = "Butwal Island",
			teleport = "butwal",
			pos = {
				z = 7,
				y = 4529,
				x = 4078
			}
		},
		{
			text = "Tarroco Island",
			teleport = "tarroco",
			pos = {
				z = 7,
				y = 4663,
				x = 3367
			}
		},
		{
			text = "Cleopatra Island",
			teleport = "cleopatra",
			pos = {
				z = 7,
				y = 4837,
				x = 4045
			}
		},
		{
			text = "Moro Island",
			teleport = "moro",
			pos = {
				z = 7,
				y = 5605,
				x = 4462
			}
		},
		{
			text = "Murcott Island",
			teleport = "murcott",
			pos = {
				z = 7,
				y = 6119,
				x = 4610
			}
		},
		{
			text = "Golden Island",
			teleport = "golden",
			pos = {
				z = 7,
				y = 6263,
				x = 4225
			}
		},
		{
			text = "Valencia Island",
			teleport = "valencia",
			pos = {
				z = 7,
				y = 6124,
				x = 3393
			}
		},
		{
			text = "Tangelo Island",
			teleport = "tangelo",
			pos = {
				z = 7,
				y = 5930,
				x = 3028
			}
		},
		{
			text = "Rocket Hideout",
			pos = {
				z = 7,
				y = 4301,
				x = 4405
			}
		},
		{
			text = "Abandoned City",
			pos = {
				z = 7,
				y = 4453,
				x = 3714
			}
		},
		{
			text = "Abandoned City_2",
			pos = {
				z = 7,
				y = 4542,
				x = 3540
			}
		},
		{
			text = "Mysterious Shrine",
			pos = {
				z = 7,
				y = 5157,
				x = 3660
			}
		},
		{
			text = "Pinkan Island",
			pos = {
				z = 7,
				y = 5052,
				x = 3204
			}
		},
		{
			text = "Main Police Station",
			pos = {
				z = 7,
				y = 4608,
				x = 3369
			}
		},
		{
			text = "Lakeshore Island",
			pos = {
				z = 7,
				y = 4853,
				x = 3372
			}
		},
		{
			text = "Lightning Island",
			pos = {
				z = 7,
				y = 5485,
				x = 3456
			}
		},
		{
			text = "Ice Island",
			pos = {
				z = 7,
				y = 5465,
				x = 3746
			}
		},
		{
			text = "Fire Island",
			pos = {
				z = 7,
				y = 5339,
				x = 4000
			}
		},
		{
			text = "Seven Grapefruit Islands",
			pos = {
				z = 7,
				y = 5270,
				x = 4450
			}
		},
		{
			text = "Kabuto Fossil Island",
			pos = {
				z = 7,
				y = 5783,
				x = 3409
			}
		},
		{
			text = "Trovitopolis City",
			pos = {
				z = 7,
				y = 5956,
				x = 3781
			}
		},
		{
			text = "Old Village",
			pos = {
				z = 7,
				y = 6373,
				x = 3750
			}
		},
		{
			text = "Kinnow Islands",
			pos = {
				z = 7,
				y = 5836,
				x = 4181
			}
		},
		{
			text = "Fight Club",
			pos = {
				z = 7,
				y = 4927,
				x = 3576
			}
		},
		{
			text = "Excavation Site",
			pos = {
				z = 7,
				y = 5838,
				x = 3460
			}
		},
		{
			text = "Camping Site",
			pos = {
				z = 7,
				y = 4221,
				x = 4026
			}
		},
		{
			text = "Metal Ship",
			pos = {
				z = 7,
				y = 5729,
				x = 4417
			}
		},
		{
			text = "Easter Island",
			teleport = "easter",
			pos = {
				z = 7,
				y = 4155,
				x = 4492
			}
		},
		{
			text = "Dark Moon Island",
			pos = {
				z = 7,
				y = 4705,
				x = 4153
			}
		},
		{
			text = "Sphinx Island",
			pos = {
				z = 7,
				y = 5462,
				x = 4068
			}
		},
		{
			text = "Ghost Ship",
			pos = {
				z = 7,
				y = 5595,
				x = 4660
			}
		},
		{
			text = "Fairchild Island",
			pos = {
				z = 7,
				y = 5747,
				x = 3774
			}
		},
		{
			text = "Leek Island",
			pos = {
				z = 7,
				y = 6122,
				x = 4128
			}
		},
		{
			text = "Petalgroove Island",
			pos = {
				z = 7,
				y = 4639,
				x = 4540
			}
		}
	},
	Orre = {
		{
			text = "Phenac City",
			teleport = "phenac",
			pos = {
				z = 7,
				y = 5696,
				x = 5482
			}
		},
		{
			text = "Agate Village",
			teleport = "agate",
			pos = {
				z = 7,
				y = 5931,
				x = 5487
			}
		},
		{
			text = "Artificial Safari",
			pos = {
				z = 7,
				y = 5603,
				x = 5829
			}
		},
		{
			text = "Embedded Tower",
			teleport = "embedded",
			pos = {
				z = 7,
				y = 5773,
				x = 5602
			}
		},
		{
			text = "HQ Lab",
			pos = {
				z = 7,
				y = 5961,
				x = 5398
			}
		},
		{
			text = "Outskirt Stands",
			pos = {
				z = 7,
				y = 5608,
				x = 5545
			}
		},
		{
			text = "Gateon Port",
			teleport = "gateon",
			pos = {
				z = 7,
				y = 6083,
				x = 5672
			}
		}
	},
	Outland = {
		{
			text = "Outland North",
			teleport = true,
			pos = {
				z = 7,
				y = 2917,
				x = 2709
			}
		},
		{
			text = "Outland East",
			teleport = true,
			pos = {
				z = 7,
				y = 3050,
				x = 2927
			}
		},
		{
			text = "Outland South",
			teleport = true,
			pos = {
				z = 7,
				y = 3180,
				x = 2713
			}
		}
	},
	Nightmare = {
		{
			text = "Cerulean Resistance",
			pos = {
				z = 5,
				y = 20301,
				x = 30637
			}
		},
		{
			text = "Lavender Resistance",
			pos = {
				z = 5,
				y = 20464,
				x = 30824
			}
		},
		{
			text = "Fuchsia Resistance",
			pos = {
				z = 5,
				y = 20792,
				x = 30691
			}
		},
		{
			text = "Cinnabar Resistance",
			pos = {
				z = 5,
				y = 20721,
				x = 30338
			}
		},
		{
			text = "Pallet Resistance",
			pos = {
				z = 5,
				y = 20622,
				x = 30285
			}
		},
		{
			text = "Pewter Resistance",
			pos = {
				z = 5,
				y = 20344,
				x = 30346
			}
		},
		{
			text = "Cerulean Swamp_2",
			pos = {
				z = 5,
				y = 20316,
				x = 30512
			}
		},
		{
			text = "Fire Island_2",
			pos = {
				z = 5,
				y = 20620,
				x = 30454
			}
		},
		{
			text = "Frozen Lands",
			pos = {
				z = 5,
				y = 20373,
				x = 30934
			}
		},
		{
			text = "Dried Diving Spot",
			pos = {
				z = 5,
				y = 20621,
				x = 30864
			}
		},
		{
			text = "Tropical Island",
			pos = {
				z = 5,
				y = 20590,
				x = 31088
			}
		},
		{
			text = "Cosmic Island",
			pos = {
				z = 5,
				y = 20111,
				x = 30898
			}
		},
		{
			text = "Mt. Moon_2",
			pos = {
				z = 5,
				y = 20288,
				x = 30406
			}
		},
		{
			text = "Dragon Tunnel",
			pos = {
				z = 5,
				y = 20345,
				x = 30843
			}
		},
		{
			text = "Peaky Mountains",
			pos = {
				z = 5,
				y = 20428,
				x = 30400
			}
		},
		{
			text = "Sarkies' Fortress",
			pos = {
				z = 5,
				y = 20298,
				x = 30260
			}
		},
		{
			text = "Sarkies' Factory",
			pos = {
				z = 5,
				y = 20097,
				x = 30032
			}
		},
		{
			text = "Alakazam Lair",
			pos = {
				z = 5,
				y = 20245,
				x = 30743
			}
		},
		{
			text = "Power Plant_2",
			pos = {
				z = 5,
				y = 20606,
				x = 30634
			}
		},
		{
			text = "Seafoam Island",
			pos = {
				z = 5,
				y = 20906,
				x = 30584
			}
		},
		{
			text = "Cinnabar Island",
			pos = {
				z = 5,
				y = 20817,
				x = 30286
			}
		},
		{
			text = "Shadow Crypt",
			pos = {
				z = 5,
				y = 20547,
				x = 30202
			}
		},
		{
			text = "Fighting Dojo",
			pos = {
				z = 5,
				y = 20539,
				x = 30753
			}
		},
		{
			text = "Safari Zone_2",
			pos = {
				z = 5,
				y = 20735,
				x = 30605
			}
		},
		{
			text = "New Island_2",
			pos = {
				z = 5,
				y = 21117,
				x = 30005
			}
		},
		{
			text = "Wastelands",
			pos = {
				z = 5,
				y = 20369,
				x = 30671
			}
		},
		{
			text = "Dark Manor",
			pos = {
				z = 5,
				y = 20393,
				x = 30223
			}
		},
		{
			text = "Butterfree Island",
			pos = {
				z = 5,
				y = 20774,
				x = 30452
			}
		},
		{
			text = "Wildwind Island_2",
			pos = {
				z = 5,
				y = 20066,
				x = 30521
			}
		},
		{
			text = "Isolated Sands",
			pos = {
				z = 5,
				y = 20962,
				x = 30436
			}
		},
		{
			text = "Hurricane Island_2",
			pos = {
				z = 5,
				y = 20087,
				x = 30685
			}
		},
		{
			text = "Lightstorm Island_2",
			pos = {
				z = 5,
				y = 20037,
				x = 31169
			}
		},
		{
			text = "Lost Island_2",
			pos = {
				z = 5,
				y = 20739,
				x = 31041
			}
		},
		{
			text = "Green Island_2",
			pos = {
				z = 5,
				y = 20131,
				x = 30370
			}
		},
		{
			text = "Desert Island_2",
			pos = {
				z = 7,
				y = 27419,
				x = 33269
			}
		}
	},
	Johto = {
		{
			text = "New Bark Town",
			teleport = "new bark",
			pos = {
				z = 6,
				y = 30484,
				x = 3561
			}
		},
		{
			text = "Cherrygrove City",
			teleport = "cherrygrove",
			pos = {
				z = 6,
				y = 30503,
				x = 3325
			}
		},
		{
			text = "Violet City",
			teleport = "violet",
			pos = {
				z = 6,
				y = 30346,
				x = 3189
			}
		},
		{
			text = "Azalea Town",
			teleport = "azalea",
			pos = {
				z = 6,
				y = 30825,
				x = 2983
			}
		},
		{
			text = "Goldenrod City",
			teleport = "goldenrod",
			pos = {
				z = 6,
				y = 30602,
				x = 2843
			}
		},
		{
			text = "Ecruteak City",
			teleport = "ecruteak",
			pos = {
				z = 6,
				y = 30193,
				x = 3038
			}
		},
		{
			text = "Olivine City",
			teleport = "olivine",
			pos = {
				z = 6,
				y = 30398,
				x = 2655
			}
		},
		{
			text = "Cianwood City",
			teleport = "cianwood",
			pos = {
				z = 6,
				y = 30735,
				x = 2304
			}
		},
		{
			text = "Mahogany Town",
			teleport = "mahogany",
			pos = {
				z = 6,
				y = 30209,
				x = 3317
			}
		},
		{
			text = "Blackthorn City",
			teleport = "blackthorn",
			pos = {
				z = 6,
				y = 30227,
				x = 3558
			}
		},
		{
			text = "Alto Mare City",
			teleport = "alto mare",
			pos = {
				z = 6,
				y = 31312,
				x = 3138
			}
		},
		{
			text = "Lake of Rage",
			pos = {
				z = 6,
				y = 29997,
				x = 3313
			}
		},
		{
			text = "Arborville Town",
			teleport = "arborville",
			pos = {
				z = 6,
				y = 30094,
				x = 2702
			}
		},
		{
			text = "Whirl Islands",
			pos = {
				z = 6,
				y = 30684,
				x = 2568
			}
		},
		{
			text = "Silver Town",
			teleport = "silver",
			pos = {
				z = 6,
				y = 30272,
				x = 3735
			}
		},
		{
			text = "Indigo Plateau",
			pos = {
				z = 6,
				y = 30205,
				x = 3848
			}
		},
		{
			text = "Safari Zone",
			pos = {
				z = 6,
				y = 30537,
				x = 2256
			}
		},
		{
			text = "Ilex Forest",
			pos = {
				z = 6,
				y = 30830,
				x = 2816
			}
		},
		{
			text = "Slowpoke Well",
			pos = {
				z = 6,
				y = 30798,
				x = 3067
			}
		},
		{
			text = "Victory Road",
			pos = {
				z = 6,
				y = 30274,
				x = 3859
			}
		},
		{
			text = "Lake of Life",
			pos = {
				z = 6,
				y = 29978,
				x = 2689
			}
		},
		{
			text = "Secret Garden",
			pos = {
				z = 6,
				y = 31148,
				x = 3138
			}
		},
		{
			text = "Ruins of Alph",
			pos = {
				z = 6,
				y = 30426,
				x = 3019
			}
		},
		{
			text = "National Park",
			pos = {
				z = 6,
				y = 30318,
				x = 2861
			}
		},
		{
			text = "Mt. Mortar",
			pos = {
				z = 6,
				y = 30136,
				x = 3213
			}
		},
		{
			text = "Moomoo Farm",
			pos = {
				z = 6,
				y = 30220,
				x = 2672
			}
		},
		{
			text = "Battle Frontier",
			pos = {
				z = 6,
				y = 30336,
				x = 2490
			}
		},
		{
			text = "Dragon's Den",
			pos = {
				z = 6,
				y = 30152,
				x = 3561
			}
		},
		{
			text = "Ice Path",
			pos = {
				z = 6,
				y = 30190,
				x = 3527
			}
		},
		{
			text = "Burned Tower",
			pos = {
				z = 6,
				y = 30138,
				x = 3022
			}
		},
		{
			text = "Sprout Tower",
			pos = {
				z = 6,
				y = 30269,
				x = 3191
			}
		},
		{
			text = "Cliff Cave",
			pos = {
				z = 6,
				y = 30787,
				x = 2232
			}
		},
		{
			text = "Dark Cave",
			pos = {
				z = 6,
				y = 30376,
				x = 3432
			}
		},
		{
			text = "Mt. Silver",
			pos = {
				z = 6,
				y = 30252,
				x = 3681
			}
		},
		{
			text = "Bell Tower",
			pos = {
				z = 6,
				y = 30110,
				x = 3072
			}
		},
		{
			text = "Union Cave",
			pos = {
				z = 6,
				y = 30756,
				x = 2968
			}
		},
		{
			text = "Fishing Spot",
			pos = {
				z = 6,
				y = 30641,
				x = 3066
			}
		},
		{
			text = "Mt. Ember",
			teleport = "mt. ember",
			pos = {
				z = 6,
				y = 31233,
				x = 3662
			}
		},
		{
			text = "Tangle Island",
			pos = {
				z = 6,
				y = 30032,
				x = 2310
			}
		},
		{
			text = "Dust Island",
			pos = {
				z = 6,
				y = 29976,
				x = 4015
			}
		},
		{
			text = "Spark Island",
			pos = {
				z = 6,
				y = 30753,
				x = 3545
			}
		},
		{
			text = "Dunes of Silence",
			pos = {
				z = 6,
				y = 31227,
				x = 2289
			}
		},
		{
			text = "Blaze Island",
			pos = {
				z = 6,
				y = 29958,
				x = 3789
			}
		},
		{
			text = "Blossom Island",
			pos = {
				z = 6,
				y = 30889,
				x = 3946
			}
		},
		{
			text = "Palm Island",
			pos = {
				z = 6,
				y = 31172,
				x = 2635
			}
		},
		{
			text = "Forgotten Island",
			pos = {
				z = 6,
				y = 31348,
				x = 2625
			}
		},
		{
			text = "Dragonstone Island",
			pos = {
				z = 6,
				y = 30020,
				x = 3546
			}
		},
		{
			text = "Palm Hills",
			pos = {
				z = 6,
				y = 30582,
				x = 3434
			}
		},
		{
			text = "Sunny Islands",
			pos = {
				z = 6,
				y = 30640,
				x = 3203
			}
		},
		{
			text = "Astral Ruins",
			pos = {
				z = 6,
				y = 30965,
				x = 3391
			}
		},
		{
			text = "Star Islands",
			pos = {
				z = 6,
				y = 30691,
				x = 4005
			}
		},
		{
			text = "Quiet Island",
			pos = {
				z = 6,
				y = 31369,
				x = 3988
			}
		},
		{
			text = "Coconut Island",
			pos = {
				z = 6,
				y = 31428,
				x = 2826
			}
		},
		{
			text = "Savanna Island",
			pos = {
				z = 6,
				y = 31105,
				x = 2863
			}
		},
		{
			text = "Lost Ruins",
			pos = {
				z = 6,
				y = 29969,
				x = 1774
			}
		},
		{
			text = "Wildfire Island",
			pos = {
				z = 6,
				y = 30981,
				x = 2560
			}
		},
		{
			text = "Wetland Island",
			pos = {
				z = 6,
				y = 30240,
				x = 2157
			}
		},
		{
			text = "Razor Island",
			pos = {
				z = 6,
				y = 30948,
				x = 3679
			}
		},
		{
			text = "Wildroot Island",
			pos = {
				z = 6,
				y = 59562,
				x = 431
			}
		},
		{
			text = "Mystflare Island",
			pos = {
				z = 6,
				y = 59500,
				x = 3869
			}
		},
		{
			text = "Shinobi Island",
			pos = {
				z = 6,
				y = 59502,
				x = 2148
			}
		},
		{
			text = "Mt. Quena",
			pos = {
				z = 6,
				y = 31012,
				x = 1898
			}
		}
	}
}
MapImages = {
	{
		image = "/assets/images/minimap/mainmap",
		refPos = {
			z = 7,
			y = 3722,
			x = 3690
		},
		pixelPos = {
			y = 592,
			x = 861
		}
	},
	{
		image = "/assets/images/minimap/outland",
		refPos = {
			z = 7,
			y = 3197,
			x = 2714
		},
		pixelPos = {
			y = 417,
			x = 222
		}
	},
	{
		image = "/assets/images/minimap/nightmare",
		refPos = {
			z = 5,
			y = 20245,
			x = 30630
		},
		pixelPos = {
			y = 268,
			x = 681
		}
	},
	{
		image = "/assets/images/minimap/orre",
		refPos = {
			z = 7,
			y = 5699,
			x = 5474
		},
		pixelPos = {
			y = 187,
			x = 227
		}
	},
	{
		image = "/assets/images/minimap/johto",
		refPos = {
			z = 6,
			y = 30636,
			x = 2812
		},
		pixelPos = {
			y = 767,
			x = 1073
		}
	},
	{
		image = "/assets/images/minimap/hoenn_nw",
		refPos = {
			z = 5,
			y = 20881,
			x = 33298
		},
		pixelPos = {
			y = 355,
			x = 277
		}
	},
	{
		image = "/assets/images/minimap/trade_center",
		refPos = {
			z = 7,
			y = 347,
			x = 269
		},
		pixelPos = {
			y = 52,
			x = 56
		}
	}
}
MapIcons = {
	{
		source = "mewtwo",
		name = "Mewtwo",
		maxZoom = -1,
		pos = {
			z = 7,
			y = 4300,
			x = 3511
		}
	},
	{
		source = "zapdos",
		name = "Zapdos",
		maxZoom = -2,
		pos = {
			z = 7,
			y = 5400,
			x = 3458
		}
	},
	{
		source = "moltres",
		name = "Moltres",
		maxZoom = -2,
		pos = {
			z = 7,
			y = 5289,
			x = 3982
		}
	},
	{
		source = "articuno",
		name = "Articuno",
		maxZoom = -2,
		pos = {
			z = 7,
			y = 5383,
			x = 3737
		}
	},
	{
		source = "entei",
		name = "Entei",
		maxZoom = 0,
		pos = {
			z = 7,
			y = 3142,
			x = 2748
		}
	},
	{
		source = "raikou",
		name = "Raikou",
		maxZoom = 0,
		pos = {
			z = 7,
			y = 3054,
			x = 2479
		}
	},
	{
		source = "suicune",
		name = "Suicune",
		maxZoom = 0,
		pos = {
			z = 7,
			y = 2834,
			x = 2892
		}
	},
	{
		source = "conix",
		name = "Crystal Onix",
		maxZoom = 0,
		pos = {
			z = 7,
			y = 3621,
			x = 4316
		}
	},
	{
		source = "aerodactyl",
		name = "Aerodactyl",
		maxZoom = 0,
		pos = {
			z = 7,
			y = 3415,
			x = 4459
		}
	},
	{
		source = "snorlax",
		name = "Big Snorlax",
		maxZoom = 0,
		pos = {
			z = 7,
			y = 5155,
			x = 4419
		}
	}
}
MapFlagsColor = {
	"#CCC",
	"#4CFF4C",
	"#FFFF18",
	"#ff4000",
	"#FF38B6",
	"#CD57FF",
	"#389BFF",
	"#c0835c",
	"#888"
}
TEMPLATE_MAP_FLAG = {
	source = "@FontAwesome-blackrounded-11sp-xf128",
	defaultColor = MapFlagsColor[7]
}
MapFlags = {
	{
		source = "@FontAwesome-blackrounded-12sp-xf00c",
		id = "checkmark",
		defaultColor = MapFlagsColor[2]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf128",
		id = "questionmark",
		defaultColor = MapFlagsColor[7]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf12a",
		id = "exclamationmark",
		defaultColor = MapFlagsColor[4]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf005",
		id = "star",
		defaultColor = MapFlagsColor[3]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf062",
		id = "pointup",
		defaultColor = MapFlagsColor[4]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf061",
		id = "pointright",
		defaultColor = MapFlagsColor[4]
	},
	{
		source = "@FontAwesome-blackrounded-16sp-xf0d8",
		id = "arrowup",
		defaultColor = MapFlagsColor[2]
	},
	{
		source = "@FontAwesome-blackrounded-13sp-xf00d",
		id = "times",
		defaultColor = MapFlagsColor[4]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf654",
		id = "cross",
		defaultColor = MapFlagsColor[8]
	},
	{
		source = "/assets/modules/game_minimap/images/food",
		id = "food"
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf024",
		id = "flag",
		defaultColor = MapFlagsColor[7]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf023",
		id = "lock",
		defaultColor = MapFlagsColor[3]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf063",
		id = "pointdown",
		defaultColor = MapFlagsColor[4]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf060",
		id = "pointleft",
		defaultColor = MapFlagsColor[4]
	},
	{
		source = "@FontAwesome-blackrounded-16sp-xf0d7",
		id = "arrowdown",
		defaultColor = MapFlagsColor[2]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf290",
		id = "shoppingbag",
		defaultColor = MapFlagsColor[2]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf155",
		id = "dollar",
		defaultColor = MapFlagsColor[2]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf015",
		id = "house",
		defaultColor = MapFlagsColor[2]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf54c",
		id = "skull",
		defaultColor = MapFlagsColor[9]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf071",
		id = "warning",
		defaultColor = MapFlagsColor[3]
	},
	{
		source = "/assets/modules/game_minimap/images/magikarp",
		id = "magikarp"
	},
	{
		source = "/assets/images_ui/pokeball_icon",
		id = "pokeball",
		defaultColor = MapFlagsColor[7]
	},
	{
		source = "/assets/modules/game_minimap/images/chansey",
		id = "chansey"
	},
	{
		source = "/assets/modules/game_minimap/images/snorlax",
		id = "snorlax"
	},
	{
		source = "/assets/modules/game_minimap/images/lapras",
		id = "lapras"
	},
	{
		source = "/assets/modules/game_minimap/images/pikachu",
		id = "pikachu"
	},
	{
		source = "/assets/modules/game_minimap/images/noctowl",
		id = "noctowl"
	},
	{
		source = "/assets/modules/game_minimap/images/rhyhorn",
		id = "rhyhorn"
	},
	{
		source = "/assets/modules/game_minimap/images/chest",
		id = "chest2"
	},
	{
		source = "/assets/modules/game_minimap/images/orb",
		id = "orb"
	},
	{
		source = "/assets/images/clans/gardestrike",
		id = "gardestrike"
	},
	{
		source = "/assets/images/clans/ironhard",
		id = "ironhard"
	},
	{
		source = "/assets/images/clans/malefic",
		id = "malefic"
	},
	{
		source = "/assets/images/clans/naturia",
		id = "naturia"
	},
	{
		source = "/assets/images/clans/orebound",
		id = "orebound"
	},
	{
		source = "/assets/images/clans/psycraft",
		id = "psycraft"
	},
	{
		source = "/assets/images/clans/raibolt",
		id = "raibolt"
	},
	{
		source = "/assets/images/clans/seavell",
		id = "seavell"
	},
	{
		source = "/assets/images/clans/volcanic",
		id = "volcanic"
	},
	{
		source = "/assets/images/clans/wingeon",
		id = "wingeon"
	}
}
MapFlagsOld = {
	{
		source = "@FontAwesome-blackrounded-11sp-xf005",
		id = "3",
		defaultColor = MapFlagsColor[3]
	},
	{
		source = "@FontAwesome-blackrounded-13sp-xf00d",
		id = "4",
		defaultColor = MapFlagsColor[4]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf024",
		id = "12",
		defaultColor = MapFlagsColor[7]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf12a",
		id = "exclamation_gray",
		defaultColor = MapFlagsColor[9]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf12a",
		id = "exclamation_yellow",
		defaultColor = MapFlagsColor[3]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf6d7",
		id = "f",
		defaultColor = MapFlagsColor[8]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf578",
		id = "g",
		defaultColor = MapFlagsColor[7]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf015",
		id = "house",
		resizeToFit = {
			count = 50,
			size = math.max(7, dpunittopixels("7sp"))
		},
		defaultColor = MapFlagsColor[2]
	},
	{
		defaultColor = "#ff5f5f",
		source = "@FontAwesome-blackrounded-11sp-xf055",
		id = "j"
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf12a",
		id = "q",
		defaultColor = MapFlagsColor[3]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf128",
		id = "question_gray",
		defaultColor = MapFlagsColor[9]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf128",
		id = "question_yellow",
		defaultColor = MapFlagsColor[3]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf155",
		id = "s",
		defaultColor = MapFlagsColor[2]
	},
	{
		source = "/assets/images_ui/game/minimap/flagstone",
		id = "stone"
	},
	{
		source = "/assets/images_ui/pokeball",
		id = "poke"
	},
	{
		source = "/assets/images_ui/game/chest",
		id = "chest",
		defaultColor = MapFlagsColor[8],
		size = {
			width = dpunittopixels("16sp"),
			height = dpunittopixels("16sp")
		}
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf6d7",
		id = "meat",
		defaultColor = MapFlagsColor[8]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf578",
		id = "fish",
		defaultColor = MapFlagsColor[7]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf0e0",
		id = "bhcontract",
		defaultColor = MapFlagsColor[5]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf30e",
		id = "halloween",
		defaultColor = MapFlagsColor[4]
	},
	{
		source = "@FontAwesome-blackrounded-11sp-xf7dc",
		id = "christmas",
		defaultColor = MapFlagsColor[2]
	},
	{
		source = "@FontAwesome-blackrounded-13sp-xe38d",
		id = "sleeping",
		defaultColor = MapFlagsColor[2]
	},
	{
		source = "@FontAwesome-blackrounded-13sp-xf25d",
		id = "team_rocket",
		defaultColor = MapFlagsColor[4]
	},
	{
		source = "@FontAwesome-blackrounded-13sp-xe0b8",
		id = "out_of_energy",
		defaultColor = MapFlagsColor[3]
	},
	{
		source = "/assets/modules/game_minimap/images/brick",
		id = "brick"
	},
	{
		source = "/assets/modules/game_minimap/images/heather",
		id = "heather"
	},
	{
		source = "/assets/modules/game_minimap/images/gym_icon",
		id = "gym_icon"
	}
}
