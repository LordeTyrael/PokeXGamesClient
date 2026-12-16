-- chunkname: @/assets/modules/game_talents/const.klua

WIDGET_STATES = {
	Locked = 0,
	Unlocked = 2,
	CanUnlock = 1
}
LINE_CONFIG = {
	[WIDGET_STATES.Locked] = {
		image = "images/line_locked",
		opacity = 0.4
	},
	[WIDGET_STATES.CanUnlock] = {
		image = "images/line_locked",
		opacity = 0.8
	},
	[WIDGET_STATES.Unlocked] = {
		image = "images/line_unlocked",
		opacity = 1
	}
}
WIDGET_SIZES = {
	small = {
		[WIDGET_STATES.Locked] = {
			pointImage = "images/point_locked",
			opacity = 0.4,
			talentImage = "images/talent_after",
			firstTalentImage = "images/talent_special_small"
		},
		[WIDGET_STATES.CanUnlock] = {
			pointImage = "images/point_locked",
			opacity = 0.8,
			talentImage = "images/talent_after",
			firstTalentImage = "images/talent_special_small"
		},
		[WIDGET_STATES.Unlocked] = {
			pointImage = "images/point_default",
			opacity = 1,
			talentImage = "images/talent_default_unlocked"
		}
	},
	special = {
		[WIDGET_STATES.Locked] = {
			iconColor = "white",
			talentImage = "images/talent_special",
			opacity = 0.6
		},
		[WIDGET_STATES.CanUnlock] = {
			iconColor = "white",
			talentImage = "images/talent_special",
			opacity = 0.8
		},
		[WIDGET_STATES.Unlocked] = {
			iconColor = "pallet-yellow-idle",
			talentImage = "images/talent_special_unlocked",
			opacity = 1
		}
	}
}
TRANSITIONS = {
	fakeLegendaryFinalSize = "1920sp 1080sp",
	fakeLegendarySize = "650sp 432sp",
	fakeLegendaryImageSize = "768sp 432sp"
}
DEFAULT_TITLE_COLOR = "#7ef9ff"
PRESET_NAME_MAX_LENGTH = 20
TALENT_OTML_NODE = OTMLNode.fromTable({
	"1",
	"0.5"
})
VALID_ALTERNATE_TIMES = {
	"750ms,750ms -1 alternate",
	"850ms,850ms -1 alternate",
	"950ms,950ms -1 alternate"
}
