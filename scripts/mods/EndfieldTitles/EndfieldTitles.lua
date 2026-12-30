--[[
	EndfieldTitles — 过场白字

	终末地式的「终末地大字」：剧情过场里，镜头还在动的时候，突然压上来一行
	白色大字。任务开场报任务名；首领登场报首领自己的名字（就血条上那个）。

	做法只有两件事：
	  CutsceneView.on_enter  往这个 view 的控件表里追加两个文字控件
	  CutsceneView.update    自己数秒，改 alpha / 字号 / 位置

	不拦输入、不改游戏逻辑、不加贴图资源。没在显示的时候两个控件 visible = false。
	哪些过场出什么字在 EndfieldTitles_cards.lua 里改，下一场过场就生效。
]]

local mod = get_mod("EndfieldTitles")

local UIWidget = mod:original_require("scripts/managers/ui/ui_widget")
local Breed = mod:original_require("scripts/utilities/breed")

-- 设计分辨率：cutscene_view 的 scenegraph 用的是 UIWorkspaceSettings.screen（1920x1080, fit）
local SCREEN_W = 1920
local SCREEN_H = 1080
local TITLE_BOX_W = 1680
local TITLE_BOX_X = (SCREEN_W - TITLE_BOX_W) * 0.5
local FADE_IN = 0.12
-- character_spacing 的单位是 em 的倍数（游戏自己的按钮字用 0.1），不是像素。
local TITLE_TRACKING = 0.04
local SUB_TRACKING = 0.22

local CARDS_PATH = "EndfieldTitles/scripts/mods/EndfieldTitles/EndfieldTitles_cards"

-- 中文任务名下面那行英文小字。取的是官方英文名（全大写排版）。
-- 没有的任务就不出副标题，不影响大字。
local MISSION_SUBTITLE_EN = {
	loc_mission_name_cm_archives = "ARCHIVUM SYCORAX",
	loc_mission_name_cm_habs = "HAB DREYKO",
	loc_mission_name_cm_raid = "WARREN 6-19",
	loc_mission_name_core_research = "CLANDESTIUM GLORIANA",
	loc_mission_name_dm_forge = "SMELTER COMPLEX HL-17-36",
	loc_mission_name_dm_propaganda = "RELAY STATION TRS-150",
	loc_mission_name_dm_rise = "ASCENSION RISER 31",
	loc_mission_name_dm_stockpile = "SILO CLUSTER 18-66/A",
	loc_mission_name_exp_wastes = "DEADSIDE RUN",
	loc_mission_name_fm_armoury = "MERCANTILE HL-70-04",
	loc_mission_name_fm_cargo = "CONSIGNMENT YARD HL-17-36",
	loc_mission_name_fm_resurgence = "ENCLAVUM BAROSS",
	loc_mission_name_hm_cartel = "VIGIL STATION OBLIVIUM",
	loc_mission_name_hm_complex = "COMMS-PLEX 154/2F",
	loc_mission_name_hm_strain = "REFINERY DELTA-17",
	loc_mission_name_hub_ship = "THE MOURNINGSTAR",
	loc_mission_name_km_enforcer = "MAGISTRATI OUBLIETTE TM8-707",
	loc_mission_name_km_heresy = "DARK COMMUNION",
	loc_mission_name_km_station = "CHASM STATION HL-16-11",
	loc_mission_name_lm_cooling = "POWER MATRIX HL-17-36",
	loc_mission_name_lm_rails = "CHASM LOGISTRATUM",
	loc_mission_name_lm_scavenge = "EXCISE VAULT SPIRESIDE-13",
	loc_mission_name_op_no_mans_land = "NO MAN'S LAND",
	loc_mission_name_op_train = "ROLLING STEEL",
	loc_mission_name_prologue = "PROLOGUE",
}

local function log(fmt, ...)
	if mod:get("debug_log") then
		mod:info(fmt, ...)
	end
end

local function is_placeholder(text, key)
	return type(text) ~= "string" or text == "" or text == key or (text:sub(1, 1) == "<" and text:sub(-1) == ">")
end

local function localized_game_string(key)
	if type(key) ~= "string" or key == "" then
		return nil
	end

	local ok, text = pcall(Localize, key)

	if not ok or is_placeholder(text, key) then
		return nil
	end

	return text
end

local function current_cinematic_name()
	local state = Managers.state
	local extension_manager = state and state.extension

	if not extension_manager then
		return nil
	end

	local ok, name = pcall(function ()
		if not extension_manager:has_system("cinematic_scene_system") then
			return nil
		end

		return extension_manager:system("cinematic_scene_system"):current_cinematic_name()
	end)

	if ok and type(name) == "string" and name ~= "" and name ~= "none" then
		return name
	end

	return nil
end

local function current_mission()
	local state = Managers.state
	local mission_manager = state and state.mission

	if not mission_manager then
		return nil
	end

	local ok, mission = pcall(function ()
		return mission_manager:mission()
	end)

	if ok and type(mission) == "table" then
		return mission
	end

	return nil
end

-- 当前这段过场还剩多少秒（storyteller 的 length - time）。
-- 拿到的话就能让大字在过场结束前淡干净，而不是被 view 的关闭硬切掉。
-- 这是游戏内部字段，取不到就按原本的时长走，不影响显示。
local function remaining_cutscene_time()
	local ok, remaining = pcall(function ()
		local cinematic = Managers.state and Managers.state.cinematic
		local story = cinematic and cinematic._active_story
		local storyteller = cinematic and cinematic._storyteller
		local story_id = story and story.story_id

		if not storyteller or not story_id then
			return nil
		end

		local length = storyteller:length(story_id)
		local time = storyteller:time(story_id)

		if type(length) == "number" and type(time) == "number" then
			return length - time
		end
	end)

	if ok and type(remaining) == "number" and remaining > 0 then
		return remaining
	end

	return nil
end

local function boss_matches_cinematic(cinematic_name, breed_name)
	if cinematic_name == "traitor_captain_intro" then
		return breed_name:find("captain", 1, true) ~= nil
	end

	if cinematic_name == "spillway_wizard_intro" then
		return breed_name:find("wizard", 1, true) ~= nil
	end

	return true
end

-- 过场那一刻场上活着的首领名（BossExtension 的 display_name，和血条同源）。
-- 首领会随机起名，所以不能写死；取不到就返回空表，由卡片决定是兜底还是跳过。
local function boss_display_names(cinematic_name)
	local names = {}
	local state = Managers.state
	local extension_manager = state and state.extension

	if not extension_manager then
		return names
	end

	local ok, map = pcall(function ()
		if not extension_manager:has_system("boss_system") then
			return nil
		end

		return extension_manager:system("boss_system"):unit_to_extension_map()
	end)

	if not ok or type(map) ~= "table" then
		return names
	end

	for unit, extension in pairs(map) do
		local ok_name, raw = pcall(function ()
			return extension:display_name()
		end)

		if ok_name and type(raw) == "string" and raw ~= "" then
			local ok_breed, breed = pcall(Breed.unit_breed_or_nil, unit)
			local breed_name = ok_breed and type(breed) == "table" and type(breed.name) == "string" and breed.name or ""

			if boss_matches_cinematic(cinematic_name, breed_name) then
				local text

				if raw:sub(1, 4) == "loc_" then
					text = localized_game_string(raw)
				else
					text = raw
				end

				if text and not names[text] then
					names[#names + 1] = text
				end
			end
		end
	end

	return names
end

local function resolve_text(card, cinematic_name)
	local sub = card.sub

	if card.text then
		return card.text, sub
	end

	if card.source == "mission" then
		local mission = current_mission()
		local key = mission and mission.mission_name
		local title = localized_game_string(key)

		if not title then
			return nil
		end

		if sub == nil then
			local localization = Managers.localization
			local language = localization and localization:language()

			if language ~= "en" then
				sub = MISSION_SUBTITLE_EN[key]
			end
		end

		return title, sub
	end

	if card.source == "boss" then
		local names = boss_display_names(cinematic_name)

		if #names > 0 then
			return names[1], sub
		end

		if card.fallback then
			return card.fallback, sub
		end

		return nil
	end

	return nil
end

local function load_card(cinematic_name)
	local ok, cards = pcall(mod.io_dofile, mod, CARDS_PATH)

	if not ok then
		mod:error("EndfieldTitles: failed to load EndfieldTitles_cards.lua: %s", tostring(cards))
		return nil
	end

	if type(cards) ~= "table" then
		return nil
	end

	local card = cards[cinematic_name]

	if type(card) ~= "table" then
		return nil
	end

	if card.source == "mission" and not mod:get("mission_intro") then
		return nil
	end

	if card.source == "boss" and not mod:get("boss_intro") then
		return nil
	end

	return card
end

local function make_text_widget(view, name, content_id, style)
	local passes = {
		{
			pass_type = "text",
			value_id = content_id,
			style_id = content_id,
			style = style,
		},
	}

	local definition = UIWidget.create_definition(passes, "screen", {
		[content_id] = "",
	}, {
		TITLE_BOX_W,
		100,
	}, nil, {
		offset = {
			TITLE_BOX_X,
			0,
			100,
		},
	})

	local widget = view:_create_widget(name, definition)

	-- _create_widget 只登记到 _widgets_by_name；BaseView 画的是 _widgets 数组，得自己塞进去。
	view._widgets[#view._widgets + 1] = widget
	widget.visible = false

	return widget
end

local function base_text_style()
	return {
		font_type = "machine_medium", -- 中文客户端里就是 noto_sans_sc_black（思源黑体 Black）
		font_size = 148,
		text_color = {
			255,
			255,
			255,
			255,
		},
		text_horizontal_alignment = "center",
		text_vertical_alignment = "center",
		drop_shadow = true,
		line_spacing = 1.0,
		character_spacing = 0,
		offset = {
			0,
			0,
			0,
		},
	}
end

local function setup_view(view)
	local title_style = base_text_style()
	title_style.text_fit_with = true

	local sub_style = base_text_style()
	sub_style.text_color[1] = 185
	sub_style.text_fit_with = true

	local state = {
		phase = "waiting", -- waiting -> resolving -> playing -> done
		t = 0,
		title_widget = make_text_widget(view, "endfield_titles_main", "title", title_style),
		sub_widget = make_text_widget(view, "endfield_titles_sub", "sub", sub_style),
		last_alpha = -1,
	}

	view._endfield_titles = state

	return state
end

local function apply_alpha(state, alpha)
	if alpha < 0 then
		alpha = 0
	elseif alpha > 1 then
		alpha = 1
	end

	if state.last_alpha == alpha then
		return
	end

	state.last_alpha = alpha

	local a = math.floor(alpha * 255 + 0.5)
	local title_widget = state.title_widget

	title_widget.visible = a > 0
	title_widget.style.title.text_color[1] = a

	local sub_widget = state.sub_widget
	local has_sub = state.sub ~= nil and state.sub ~= ""

	sub_widget.visible = has_sub and a > 0

	if has_sub then
		sub_widget.style.sub.text_color[1] = math.floor(a * 0.74 + 0.5)
	end
end

-- text_fit_with 量宽度时不带字距，字距是画的时候才加上去的。
-- 所以把文本框先按「字距会占掉多少」收窄一点，再交给 text_fit_with 缩字号，
-- 免得加上字距后比框宽，被引擎折到第二行去。
local function fitted_box_width(box_width, text, font_size, tracking)
	local num_chars = type(text) == "string" and #text or 0
	local tracking_width = math.max(0, num_chars - 1) * tracking * font_size
	local width = math.floor(box_width - tracking_width)

	return math.max(320, width)
end

local function apply_card_settings(state)
	local card = state.card

	state.delay = tonumber(card.delay) or tonumber(mod:get("delay")) or 0.8
	state.hold = tonumber(card.hold) or tonumber(mod:get("hold")) or 2.0
	state.fade_out = tonumber(card.fade_out) or tonumber(mod:get("fade_out")) or 0.5

	local remaining = remaining_cutscene_time()

	if remaining then
		local budget = remaining - 0.25

		if budget < 0.5 then
			-- 这段过场已经快放完了，来不及出字了
			return false
		end

		state.delay = math.min(state.delay, budget * 0.25)

		local left = budget - state.delay
		local body = state.hold + state.fade_out

		if body > 0 and FADE_IN + body > left then
			local k = (left - FADE_IN) / body

			if k <= 0.2 then
				return false
			end

			state.hold = state.hold * k
			state.fade_out = state.fade_out * k
		end
	end

	local size = tonumber(card.size) or tonumber(mod:get("title_size")) or 148
	local y = tonumber(card.y) or tonumber(mod:get("position_y")) or 42

	state.size = size

	local title_h = math.floor(size * 1.42 + 0.5)
	local title_top = math.floor(SCREEN_H * y / 100 - title_h / 2 + 0.5)
	local title_widget = state.title_widget
	local title_w = fitted_box_width(TITLE_BOX_W, state.title, size, TITLE_TRACKING)

	title_widget.offset[1] = (SCREEN_W - title_w) * 0.5
	title_widget.offset[2] = title_top
	title_widget.content.size = {
		title_w,
		title_h,
	}
	title_widget.style.title.font_size = size
	title_widget.style.title.character_spacing = TITLE_TRACKING
	title_widget.content.title = state.title

	local has_sub = state.sub ~= nil and state.sub ~= ""
	local sub_widget = state.sub_widget

	if has_sub then
		local sub_size = math.max(16, math.floor(size * 0.20 + 0.5))
		local sub_h = math.floor(sub_size * 1.7 + 0.5)
		local gap = math.floor(size * 0.05)
		local sub_w = fitted_box_width(TITLE_BOX_W, state.sub, sub_size, SUB_TRACKING)

		sub_widget.offset[1] = (SCREEN_W - sub_w) * 0.5
		sub_widget.offset[2] = title_top + title_h + gap
		sub_widget.content.size = {
			sub_w,
			sub_h,
		}
		sub_widget.style.sub.font_size = sub_size
		sub_widget.style.sub.character_spacing = SUB_TRACKING
		sub_widget.content.sub = state.sub
	end

	return true
end

local function on_view_enter(view)
	local ok, err = pcall(function ()
		local state = view._endfield_titles

		if state then
			-- view 被复用时重置，不重复建控件
			state.phase = "waiting"
			state.t = 0
			state.resolved = nil
			state.title = nil
			state.sub = nil
			state.last_alpha = -1
			apply_alpha(state, 0)

			return
		end

		setup_view(view)
	end)

	if not ok then
		mod:error("EndfieldTitles: on_enter failed: %s", tostring(err))
	end
end

local function on_view_update(view, dt)
	local state = view._endfield_titles

	if not state then
		return
	end

	local ok, err = pcall(function ()
		if state.phase == "waiting" then
			local cinematic_name = current_cinematic_name()

			if not cinematic_name then
				return
			end

			local card = load_card(cinematic_name)

			if not card then
				state.phase = "done"

				return
			end

			state.card = card
			state.cinematic = cinematic_name
			state.t = 0
			state.phase = "resolving"
		end

		if state.phase == "resolving" then
			state.t = state.t + dt

			local title, sub = resolve_text(state.card, state.cinematic)

			if title then
				if sub == false then
					sub = nil
				end

				if type(title) ~= "string" then
					title = tostring(title)
				end

				if type(sub) ~= "string" then
					sub = nil
				end

				if mod:get("show_subtitle") then
					state.sub = sub ~= "" and sub or nil
				else
					state.sub = nil
				end

				state.title = title
				state.resolved = true

				if not apply_card_settings(state) then
					state.phase = "done"

					return
				end

				state.phase = "playing"
				state.t = 0
				state.last_alpha = -1

				log("EndfieldTitles: %s -> %s | %s | delay %.2f hold %.2f fade %.2f", state.cinematic, state.title, state.sub or "-", state.delay, state.hold, state.fade_out)

				return
			end

			if state.t > 1.5 then
				-- 等了一秒半还是取不到名字（比如首领不在场上）：这场就算了
				state.phase = "done"

				return
			end

			return
		end

		if state.phase == "playing" then
			state.t = state.t + dt

			local show_t = state.t - state.delay

			if show_t < 0 then
				return
			end

			local hold_end = FADE_IN + state.hold
			local fade_end = hold_end + state.fade_out

			if show_t < FADE_IN then
				apply_alpha(state, show_t / FADE_IN)
			elseif show_t < hold_end then
				apply_alpha(state, 1)
			elseif show_t < fade_end then
				apply_alpha(state, 1 - (show_t - hold_end) / state.fade_out)
			else
				apply_alpha(state, 0)
				state.phase = "done"
			end
		end
	end)

	if not ok then
		mod:error("EndfieldTitles: update failed: %s", tostring(err))
		state.phase = "done"
		state.title_widget.visible = false
		state.sub_widget.visible = false
	end
end

local registered, register_error = pcall(function ()
	mod:hook_safe("CutsceneView", "on_enter", on_view_enter)
	mod:hook_safe("CutsceneView", "update", on_view_update)
end)

if not registered then
	mod:error("EndfieldTitles: failed to hook CutsceneView: %s", tostring(register_error))
end
