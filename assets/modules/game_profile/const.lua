-- chunkname: @/assets/modules/game_profile/const.klua

ClansColors = {
	"#45b828",
	"#b05a33",
	"#630580",
	"#919191",
	"#d4d015",
	"#b330ac",
	"#4f4c4f",
	"#427efa",
	"#bf1f1f",
	"#427efa",
	"#427efa",
	"#666666"
}
AVATARS_PER_PAGE = 16
BACKGROUNDS_PER_PAGE = 6
TITLES_PER_PAGE = 8
ACHIEVEMENT_POINT_ITEM_ID = 61633
TITLE_ITEM_ID = 61299
MAX_LEVEL_ITEM_ID = 61300
TALENT_POINT_ITEM_ID = 61301
OrangeOtml = OTMLNode.fromTable({
	effect = "sparkles_orange_effect"
})
AchievementsCategories = {
	{
		image = "images/achievements/general",
		category = "general",
		title = tr("General")
	},
	{
		image = "images/achievements/progress",
		category = "progress",
		title = tr("Progress")
	},
	{
		image = "images/achievements/bosses",
		category = "bosses",
		title = tr("Bosses")
	},
	{
		image = "images/achievements/brotherhood",
		category = "brotherhood",
		title = tr("Brotherhood")
	},
	{
		image = "images/achievements/capture",
		category = "capture",
		title = tr("Capture")
	},
	{
		image = "images/achievements/duel",
		category = "duel",
		title = tr("Duel")
	},
	{
		image = "images/achievements/dungeon",
		category = "dungeon",
		title = tr("Dungeon")
	},
	{
		image = "images/achievements/exploration",
		category = "exploration",
		title = tr("Exploration")
	},
	{
		image = "images/achievements/profession",
		category = "profession",
		title = tr("Profession")
	},
	{
		image = "images/achievements/quests",
		category = "quests",
		title = tr("Quests")
	}
}
AchievementNotificationTime = 10000
Opcode = AdditionalExtendedIds.Profile
ProfileInformation = {
	OfficialWins = 2,
	Losses = 1,
	Wins = 0,
	Fishing = 6,
	PvpScore = 5,
	OfficialLosses = 3
}
WeeklyImprovedExperienceTooltip = tr("Improved experience gained when over level %s. Rewards are given automatically when you gain a determined amount of experience every week.")
WeeklyImprovedExperienceRewardReceived = tr("You already received the reward for this week.")
WeeklyImprovedExperienceRewardPending = tr("You still need %s improved experience this week to receive rewards.")
ProfileInformationReverse = {}

for k, v in pairs(ProfileInformation) do
	ProfileInformationReverse[v] = k
end

ProfileProgressInfo = {
	{
		info = "level",
		imageSource = "profile_up",
		progressName = tr("Level")
	},
	{
		info = "catches",
		imageSource = "profile_catches",
		progressName = tr("Catches")
	},
	{
		info = "nwLevel",
		isMinorProgress = true,
		imageSource = "profile_nightmare",
		progressName = tr("Nightmare Level")
	},
	{
		info = "johtoLevel",
		isMinorProgress = true,
		imageSource = "profile_johto",
		progressName = tr("Johto Level")
	},
	{
		info = "achievements",
		isMinorProgress = true,
		imageSource = "profile_achievements",
		progressName = tr("Achievements")
	},
	{
		info = "avatars",
		isMinorProgress = true,
		imageSource = "profile_avatars",
		progressName = tr("Avatars")
	},
	{
		info = "backgrounds",
		isMinorProgress = true,
		imageSource = "profile_backgrounds",
		progressName = tr("Backgrounds")
	},
	{
		info = "rainbowOrbs",
		isMinorProgress = true,
		imageSource = "profile_rainbow_orbs",
		progressName = tr("Rainbow Orbs")
	},
	{
		info = "pokelogPoints",
		isMinorProgress = true,
		imageSource = "profile_pokelog",
		progressName = tr("Pokélog Points")
	},
	{
		info = "fishing",
		isMinorProgress = true,
		imageSource = "profile_fishing",
		progressName = tr("Fishing")
	},
	{
		info = "tournaments",
		isMinorProgress = true,
		imageSource = "profile_tournaments",
		progressName = tr("Tournaments")
	},
	{
		info = "officialWins",
		isMinorProgress = true,
		imageSource = "profile_official_wins",
		progressName = tr("Official Wins")
	},
	{
		info = "adventurer",
		isMinorProgress = true,
		imageSource = "profile_adventurer",
		progressName = tr("Adventurer")
	},
	{
		info = "engineer",
		isMinorProgress = true,
		imageSource = "profile_engineer",
		progressName = tr("Engineer")
	},
	{
		info = "professor",
		isMinorProgress = true,
		imageSource = "profile_professor",
		progressName = tr("Professor")
	},
	{
		info = "stylist",
		isMinorProgress = true,
		imageSource = "profile_stylist",
		progressName = tr("Stylist")
	}
}
BadgesTooltipByRegion = {
	kanto = {
		tr("Boulder Badge"),
		tr("Cascade Badge"),
		tr("Thunder Badge"),
		tr("Rainbow Badge"),
		tr("Marsh Badge"),
		tr("Soul Badge"),
		tr("Volcano Badge"),
		tr("Earth Badge")
	},
	johto = {
		tr("Zephyr Badge"),
		tr("Hive Badge"),
		tr("Plain Badge"),
		tr("Fog Badge"),
		tr("Storm Badge"),
		tr("Mineral Badge"),
		tr("Glacier Badge"),
		tr("Rising Badge")
	}
}
RegionNameByExpName = {
	kantoExp = "Kanto",
	johtoExp = "Johto"
}
PokelogSortPriorityException = {
	unownx = 2,
	unownw = 1
}
ConfigByBonusType = {
	exp = {
		color = "pallet-red-idle",
		text = tr("Coming soon.")
	},
	loot = {
		color = "pallet-green-idle",
		text = tr("Coming soon.")
	},
	catch = {
		color = "pallet-blue-idle",
		text = tr("Coming soon.")
	},
	charm = {
		color = "pallet-pink-idle",
		text = tr("<highlight>&currentBonus&</highlight> rare attraction that results in <highlight>+&currentBonusPercentage&%</highlight> rare Pokémon chance."),
		noBonusText = tr("You have no bonus.")
	}
}
