--[[
	终末地大字 · 过场卡片表（EndfieldTitles_cards.lua）

	键 = 过场的内部名。全在游戏源码的
	     scripts/settings/cinematic_scene/cinematic_scene_settings.lua（CINEMATIC_NAMES）里。

	每个条目可以写：
	  text     固定大字。不写就用 source。
	  source   "mission" = 当前任务名；"boss" = 当前首领名（血条上的那个）。
	  fallback source 取不到名字时的兜底文字；不写就这场跳过。
	  sub      可选的小字副标题。mission 卡不写 sub 时自动用英文任务名；写 "" 或 false 可关掉。
	  delay   出场延迟（秒），覆盖设置里的默认值
	  hold    停留时间（秒），覆盖设置里的默认值
	  fade_out 淡出时长（秒），覆盖设置里的默认值
	  size    字号（1080p 像素），覆盖设置里的默认值
	  y       标题中心的高度（屏幕高度百分比，42 = 略高于正中）

	写成 false 或者删掉，这个过场就不出字。

	默认只开两类：
	  任务开场（报任务名）——所有任务共用一个过场名 intro_abc
	  首领登场（报首领名）——traitor_captain_intro / spillway_wizard_intro

	想给某段剧情过场加字，在下面照这个格式加一行就行，比如：
	  ["cutscene_1"] = { text = "哀星号", sub = "THE MOURNINGSTAR", delay = 2.0, hold = 2.5 },

	改完这张表保存即可生效，不用重启游戏（下一场过场读新表）。
]]

return {
	-- 任务开场：镜头拉进去的时候，报当前任务的名字
	["intro_abc"] = { source = "mission" },

	-- 首领登场：报首领自己的名字（血条上的那个）
	["traitor_captain_intro"] = { source = "boss" },
	["spillway_wizard_intro"] = { source = "boss" },

	-- 下面这些过场默认不出字，想加就取消注释：
	-- ["outro_win"] = { text = "任务完成", sub = "MISSION COMPLETE" },
	-- ["cutscene_1"] = { text = "哀星号", sub = "THE MOURNINGSTAR", delay = 2.0, hold = 2.5 },
	-- ["path_of_trust_01"] = { text = "信任之路" },
	-- ["hub_location_intro_barber"] = { text = "理发店" },
}
