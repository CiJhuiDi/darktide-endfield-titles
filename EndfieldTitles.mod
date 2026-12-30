return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`EndfieldTitles` encountered an error loading the Darktide Mod Framework.")

		new_mod("EndfieldTitles", {
			mod_script       = "EndfieldTitles/scripts/mods/EndfieldTitles/EndfieldTitles",
			mod_data         = "EndfieldTitles/scripts/mods/EndfieldTitles/EndfieldTitles_data",
			mod_localization = "EndfieldTitles/scripts/mods/EndfieldTitles/EndfieldTitles_localization",
		})
	end,
	packages = {},
	version = "0.1.0",
	author = "CiJhuiDi",
}
