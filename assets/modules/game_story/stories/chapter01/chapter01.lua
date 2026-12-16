-- chunkname: @/assets/modules/game_story/stories/chapter01/chapter01.klua

modules.game_story.installStory("mewtwo_ch01", {
	{
		image = "chapter01/image01",
		time = 8000,
		text = tr("Dr. Fuji devoted his life trying to bring his daughter Amber back to life through clonning."),
		imageClipI = {
			height = 450,
			width = 800,
			y = 0,
			x = 0
		},
		imageClipF = {
			height = 450,
			width = 800,
			y = 144,
			x = 224
		}
	},
	{
		image = "chapter01/image02",
		time = 8000,
		text = tr("Eventually, his studies gained the attention of Giovanni, who said he would fund Fuji's project if he also cloned the legendary Pokémon, Mew."),
		imageClipI = {
			height = 450,
			width = 800,
			y = 0,
			x = 0
		},
		imageClipF = {
			height = 450,
			width = 800,
			y = 0,
			x = 224
		}
	},
	{
		image = "chapter01/image03",
		time = 8000,
		text = tr("An expedition of Team Rocket scientists traveled to Guyana to search for its DNA.\nThey succeeded in finding an eyelash belonging to Mew."),
		imageClipI = {
			height = 200,
			width = 200,
			y = 260,
			x = 440
		},
		imageClipF = {
			height = 576,
			width = 1024,
			y = 0,
			x = 0
		}
	},
	{
		image = "chapter01/image04",
		time = 8000,
		text = tr("One month after, Mewtwo was successfully created and stored at New Island.\nAt this point, it was still not fully grown and lived in a large test tube."),
		imageClipI = {
			height = 300,
			width = 300,
			y = 100,
			x = 0
		},
		imageClipF = {
			height = 300,
			width = 300,
			y = 100,
			x = 700
		}
	},
	fadeOut = 500,
	fadeIn = 500,
	music = "music/mewtwo"
})
