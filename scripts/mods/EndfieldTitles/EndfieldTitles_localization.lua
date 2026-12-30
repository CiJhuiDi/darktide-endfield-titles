return {
	mod_name = {
		en = "Endfield Titles",
		["zh-cn"] = "终末地大字",
	},
	mod_description = {
		en = "Big Endfield-style white title cards during story cutscenes: the mission name when a mission starts, and the boss's own name when a boss walks in.",
		["zh-cn"] = "在暗潮的过场动画上盖一行终末地式的白色大字：任务开场报任务名，首领登场报首领自己的名字。卡片表在 mod 目录的 EndfieldTitles_cards.lua。",
	},

	enable = {
		en = "Enable Endfield Titles",
		["zh-cn"] = "启用终末地大字",
	},
	enable_description = {
		en = "Master switch. Off = nothing is drawn in any cutscene.",
		["zh-cn"] = "总开关。关掉后任何过场都不出字。",
	},

	mission_intro = {
		en = "Mission opening: mission name",
		["zh-cn"] = "任务开场：报任务名",
	},
	mission_intro_description = {
		en = "During a mission's opening cutscene, show the current mission's localized name in big white type.",
		["zh-cn"] = "任务开场过场（intro_abc）里，用白色大字报出当前任务的名字（自动取当前任务，不用逐关写）。",
	},

	boss_intro = {
		en = "Boss entrance: boss name",
		["zh-cn"] = "首领登场：报首领名",
	},
	boss_intro_description = {
		en = "During a boss entrance cutscene, show the name that boss uses on its health bar. If the boss cannot be found, the cutscene is skipped instead of guessing.",
		["zh-cn"] = "首领登场过场里，报首领自己的名字（Boss 血条上的那个）。找不到首领时这场跳过，不乱编名字。",
	},

	show_subtitle = {
		en = "Show subtitle line",
		["zh-cn"] = "显示副标题小字",
	},
	show_subtitle_description = {
		en = "Small line under the big title. Mission cards use the English mission name; a card can set its own 'sub' text.",
		["zh-cn"] = "大字下面的小字副标题。任务卡自动用任务英文名；卡片表里用 sub 可以写自己的副标题。",
	},

	title_size = {
		en = "Big title size (px at 1080p)",
		["zh-cn"] = "大字号（1080p 像素）",
	},
	title_size_description = {
		en = "Font size of the big white title at 1080p. Long names are scaled down to fit the screen width.",
		["zh-cn"] = "大字的字号，按 1080p UI 像素算。名字太长会自动缩到屏幕宽度以内。",
	},

	position_y = {
		en = "Title height (0-100 from top)",
		["zh-cn"] = "标题高度（屏幕百分比）",
	},
	position_y_description = {
		en = "Vertical center of the big title, as a percentage of screen height from the top. 42 = slightly above the middle.",
		["zh-cn"] = "大字中心的竖直位置，屏幕高度的百分比（从上往下算）。42 = 略高于正中。",
	},

	delay = {
		en = "Delay before appearing (s)",
		["zh-cn"] = "出场延迟（秒）",
	},
	delay_description = {
		en = "How long after the cutscene starts the title appears. A card can override this per cutscene.",
		["zh-cn"] = "过场开始后等多少秒出字。卡片表里每张卡可以用 delay 单独覆盖。",
	},

	hold = {
		en = "Hold time (s)",
		["zh-cn"] = "停留时间（秒）",
	},
	hold_description = {
		en = "How long the title stays at full opacity before fading out.",
		["zh-cn"] = "大字亮着不动的时间，之后开始淡出。",
	},

	fade_out = {
		en = "Fade-out time (s)",
		["zh-cn"] = "淡出时长（秒）",
	},
	fade_out_description = {
		en = "How long the fade-out takes.",
		["zh-cn"] = "淡出持续多少秒。",
	},

	debug_log = {
		en = "Log every card to the console",
		["zh-cn"] = "在日志里记录每张卡",
	},
	debug_log_description = {
		en = "Print the triggered cutscene, resolved title and subtitle to the console log. Use this if a card does not appear where expected.",
		["zh-cn"] = "把触发的过场、取到的标题和副标题打进游戏日志。哪张卡没出字时打开它查原因。",
	},
}
