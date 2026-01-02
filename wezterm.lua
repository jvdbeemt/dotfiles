-- Pull in the wezterm API
local wezterm = require("wezterm")
local act = wezterm.action

-- This will hold the configuration.
local config = wezterm.config_builder()

-- For example, changing the color scheme:
config.color_scheme = "Catppuccin Mocha"
config.window_background_opacity = 1

-- Accelerator
config.front_end = "WebGpu"

--gconfig.window_background_image = wezterm.home_dir .. "/dev/neovim_cheatsheet.jpeg"
--gconfig.window_background_image_hsb = {
--g	-- Darken the background image by reducing it to 1/3rd
--g	brightness = 0.1,
--g
--g	-- You can adjust the hue by scaling its value.
--g	-- a multiplier of 1.0 leaves the value unchanged.
--g	hue = 1.0,
--g
--g	-- You can adjust the saturation also.
--g	saturation = 1.0,
--g}

-- Custom changes
config.font_size = 14
config.audible_bell = "Disabled"
-- config.hide_tab_bar_if_only_one_tab = true

config.leader = { key = "b", mods = "CTRL", timeout_milliseconds = 1000 }
--config.keys = {
--	-- Send "CTRL-A" to the terminal when pressing CTRL-A, CTRL-A
--	{
--		key = "LeftArrow",
--		mods = "SHIFT",
--		action = act.ActivatePaneDirection("Left"),
--	},
--	{
--		key = "RightArrow",
--		mods = "SHIFT",
--		action = act.ActivatePaneDirection("Right"),
--	},
--	{
--		key = "UpArrow",
--		mods = "SHIFT",
--		action = act.ActivatePaneDirection("Up"),
--	},
--	{
--		key = "DownArrow",
--		mods = "SHIFT",
--		action = act.ActivatePaneDirection("Down"),
--	},
--	{
--		key = "LeftArrow",
--		mods = "OPT",
--		action = act.SwitchWorkspaceRelative(-1),
--	},
--	{
--		key = "RightArrow",
--		mods = "OPT",
--		action = act.SwitchWorkspaceRelative(1),
--	},
--	{ key = "c", mods = "LEADER", action = act.SwitchToWorkspace },
--}

--local mux = wezterm.mux
--wezterm.on("gui-startup", function(cmd)
--	local tab, pane, window = mux.spawn_window(cmd or {})
--	-- Create a split occupying the right 1/3 of the screen
--	pane:split({ direction = "Right", size = 0.7 })
--	pane:split({ direction = "Bottom", size = 0.5 })
--	-- Create another split in the right of the remaining 2/3
--	-- of the space; the resultant split is in the middle
--	-- 1/3 of the display and has the focus.
--end)

local launch_menu = {}
if wezterm.target_triple == "x86_64-pc-windows-msvc" then
	config.hide_tab_bar_if_only_one_tab = false
	config.font_size = 10
	-- This is where you actually apply your config choices
	config.prefer_egl = true
	config.ssh_backend = "Ssh2"

	config.ssh_domains = {
		{
			name = "dbabh",
			remote_address = "sscc-dbabh-l01p.int.ssc-campus.nl",
			username = "adm-vdbeemtm",
			remote_wezterm_path = "/home/adm-vdbeemtm/.nix-profile/bin/wezterm",
		},
	}
	-- We are running on Windows; maybe we emit different
	config.default_prog = { "powershell.exe", "-nol" }
	table.insert(launch_menu, {
		label = "PowerShell",
		args = { "powershell.exe", "-nol" },
	})
	table.insert(launch_menu, {
		label = "MSYS UCRT64",
		args = { "cmd.exe ", "/k", "C:\\msys64\\msys2_shell.cmd -defterm -here -no-start -ucrt64 -shell bash" },
	})
	config.default_prog = { "powershell.exe", "-nol" }
end

--wezterm.on("update-right-status", function(window, pane)
--	-- Each element holds the text for a cell in a "powerline" style << fade
--	local cells = {}
--
--	-- Figure out the cwd and host of the current pane.
--	-- This will pick up the hostname for the remote host if your
--	-- shell is using OSC 7 on the remote host.
--	local cwd_uri = pane:get_current_working_dir()
--	if cwd_uri then
--		local cwd = ""
--		local hostname = ""
--
--		if type(cwd_uri) == "userdata" then
--			-- Running on a newer version of wezterm and we have
--			-- a URL object here, making this simple!
--
--			cwd = cwd_uri.file_path
--			hostname = cwd_uri.host or wezterm.hostname()
--		else
--			-- an older version of wezterm, 20230712-072601-f4abf8fd or earlier,
--			-- which doesn't have the Url object
--			cwd_uri = cwd_uri:sub(8)
--			local slash = cwd_uri:find("/")
--			if slash then
--				hostname = cwd_uri:sub(1, slash - 1)
--				-- and extract the cwd from the uri, decoding %-encoding
--				cwd = cwd_uri:sub(slash):gsub("%%(%x%x)", function(hex)
--					return string.char(tonumber(hex, 16))
--				end)
--			end
--		end
--
--		-- Remove the domain name portion of the hostname
--		local dot = hostname:find("[.]")
--		if dot then
--			hostname = hostname:sub(1, dot - 1)
--		end
--		if hostname == "" then
--			hostname = wezterm.hostname()
--		end
--
--		table.insert(cells, cwd)
--		table.insert(cells, hostname)
--	end
--
--	-- The powerline < symbol
--	local LEFT_ARROW = utf8.char(0xe0b3)
--	-- The filled in variant of the < symbol
--	local SOLID_LEFT_ARROW = utf8.char(0xe0b2)
--
--	-- Color palette for the backgrounds of each cell
--	local colors = {
--		"#333333",
--		"#52307c",
--		"#663a82",
--		"#7c5295",
--		"#b491c8",
--	}
--
--	-- Foreground color for the text across the fade
--	local text_fg = "#c0c0c0"
--
--	-- The elements to be formatted
--	local elements = {}
--	-- How many cells have been formatted
--	local num_cells = 0
--
--	-- Translate a cell into elements
--	function push(text, is_last)
--		local cell_no = num_cells + 1
--		table.insert(elements, { Foreground = { Color = text_fg } })
--		table.insert(elements, { Background = { Color = colors[cell_no] } })
--		table.insert(elements, { Text = " " .. text .. " " })
--		if not is_last then
--			table.insert(elements, { Foreground = { Color = colors[cell_no + 1] } })
--			table.insert(elements, { Text = SOLID_LEFT_ARROW })
--		end
--		num_cells = num_cells + 1
--	end
--
--	while #cells > 0 do
--		local cell = table.remove(cells, 1)
--		push(cell, #cells == 0)
--	end
--
--	window:set_right_status(wezterm.format(elements))
--end)

-- and finally, return the configuration to wezterm
return config
