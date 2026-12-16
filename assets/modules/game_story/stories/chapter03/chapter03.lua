-- chunkname: @/assets/modules/game_story/stories/chapter03/chapter03.klua

modules.game_story.installStory("mewtwo_ch03", {
	{
		time = 8000,
		image = "chapter03/image01",
		text = tr("Immediately thereafter, Giovanni spoke with Mewtwo and convinced him that they could be valuable partners with mutual benefits."),
		imageClipI = {
			width = 800,
			y = 0,
			x = 0,
			height = 432
		},
		imageClipF = {
			width = 800,
			y = 144,
			x = 224,
			height = 432
		}
	},
	{
		time = 8000,
		image = "chapter03/image02",
		text = tr("Mewtwo received a robotic armor that focus his powers, but he would have to battle for Giovanni in the Viridian Gym and help Team Rocket's plans."),
		imageClipI = {
			width = 800,
			y = 0,
			x = 0,
			height = 576
		},
		imageClipF = {
			width = 800,
			y = 0,
			x = 224,
			height = 576
		}
	},
	{
		time = 8000,
		image = "chapter03/image03",
		text = tr("After Mewtwo fully perceived his powers, he realized Giovanni was only using him. He developed a strong hatred for humans that only used and betrayed him."),
		imageClipI = {
			width = 200,
			y = 260,
			x = 440,
			height = 200
		},
		imageClipF = {
			width = 1024,
			y = 0,
			x = 0,
			height = 576
		}
	},
	{
		time = 8000,
		image = "chapter03/image04",
		text = tr("Mewtwo decided to escape from Giovanni and destroyed the Team Rocket headquarters. From that moment, he stand alone."),
		imageClipI = {
			width = 800,
			y = 0,
			x = 0,
			height = 432
		},
		imageClipF = {
			width = 800,
			y = 144,
			x = 224,
			height = 432
		}
	},
	fadeIn = 500,
	music = "music/mewtwo",
	fadeOut = 500
})
