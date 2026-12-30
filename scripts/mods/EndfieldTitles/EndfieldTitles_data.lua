local mod = get_mod("EndfieldTitles")

-- 每个 widget 的标题键 = setting_id，tooltip = setting_id .. "_description"。
return {
	name = mod:localize("mod_name"),
	description = mod:localize("mod_description"),
	is_togglable = true,
	options = {
		widgets = {
			{
				setting_id = "enable",
				type = "checkbox",
				default_value = true,
			},
			{
				setting_id = "mission_intro",
				type = "checkbox",
				default_value = true,
			},
			{
				setting_id = "boss_intro",
				type = "checkbox",
				default_value = true,
			},
			{
				setting_id = "show_subtitle",
				type = "checkbox",
				default_value = true,
			},
			{
				setting_id = "title_size",
				type = "numeric",
				default_value = 148,
				range = { 72, 240 },
				decimals_number = 0,
				step_size_value = 4,
			},
			{
				setting_id = "position_y",
				type = "numeric",
				default_value = 42,
				range = { 20, 70 },
				decimals_number = 0,
				step_size_value = 1,
			},
			{
				setting_id = "delay",
				type = "numeric",
				default_value = 0.8,
				range = { 0, 5 },
				decimals_number = 1,
				step_size_value = 0.1,
			},
			{
				setting_id = "hold",
				type = "numeric",
				default_value = 2.0,
				range = { 0.5, 6 },
				decimals_number = 1,
				step_size_value = 0.1,
			},
			{
				setting_id = "fade_out",
				type = "numeric",
				default_value = 0.5,
				range = { 0, 2 },
				decimals_number = 2,
				step_size_value = 0.05,
			},
			{
				setting_id = "debug_log",
				type = "checkbox",
				default_value = false,
			},
		},
	},
}
