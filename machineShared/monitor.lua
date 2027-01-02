-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

local gu = require("luaScripts.general_utils")
------------------
---- MACHINE -----
------------------
local mach = require("luaScripts.get_machine")
-- This require doesn't do any hyprland stuff, it just gets us the current machine
Machine = mach.Machine
local machine = mach.machine

-- gu.send_notification(machine)

-- Locations is updated by reading a file (current_location.csv)
-- The file is updated at boot by user systemd.
-- $HOME/.config/systemd/user/hypr-location.service
-- $HOME/.config/hypr/scripts/get_locations/quick_ethernet_check.py (currently the file that's being runned to check/get my location.)
-- I could just use the lua version:
-- require("luaScripts.get_location_ethernet_check") -- This line must be commented out.
local location_getter = require("luaScripts.get_location")

Locations = location_getter.Locations

Location = location_getter.Location

-- gu.send_notification(Location)

-- local function is_plugged()

local plugged_monitors = {}

gu.print_custom("\n\n")

for _, monitor in ipairs(hl.get_monitors()) do
	-- gu.print_custom("\nMonitor: " .. tostring(monitor))
	--
	-- gu.print_custom("name" .. " | " .. type(monitor.name) .. " | " .. tostring(monitor.name))
	-- gu.print_custom("description" .. " | " .. type(monitor.description) .. " | " .. tostring(monitor.description))
	-- gu.print_custom("enabled" .. " | " .. type(monitor.enabled) .. " | " .. tostring(monitor.enabled))
	-- gu.print_custom("x" .. " | " .. type(monitor.x) .. " | " .. tostring(monitor.x))
	-- gu.print_custom("y" .. " | " .. type(monitor.y) .. " | " .. tostring(monitor.y))
	-- gu.print_custom("physical_height" .. " | " .. type(monitor.physical_height) .. " | " .. tostring(monitor.physical_height))
	-- gu.print_custom("physical_width" .. " | " .. type(monitor.physical_width) .. " | " .. tostring(monitor.physical_width))
	-- gu.print_custom("height" .. " | " .. type(monitor.height) .. " | " .. tostring(monitor.height))
	-- gu.print_custom("width" .. " | " .. type(monitor.width) .. " | " .. tostring(monitor.width))
	-- gu.print_custom("scale" .. " | " .. type(monitor.scale) .. " | " .. tostring(monitor.scale))
	-- gu.print_custom("transform" .. " | " .. type(monitor.transform) .. " | " .. tostring(monitor.transform))
	-- -- These values are tables. So output a memory address
	-- gu.print_custom("position" .. " | " .. type(monitor.position) .. " | " .. tostring(monitor.position))
	-- gu.print_custom("size" .. " | " .. type(monitor.size) .. " | " .. tostring(monitor.size))

	table.insert(plugged_monitors, monitor.name)
end

local function is_plugged(name)
	for _, plugged in ipairs(plugged_monitors) do
		if plugged == name then
			return true
		end
	end

	return false
end

---------------------------------------- DAD'S HOUSE POSSIBILITY -----------------------------------------------------
local Config = {
	-- HDMI-A-1 is the GPU HDMI.
	-- HDMI-A-2 is the Motherboard one
	TV_NO_LEFT = "TV_No_Left", --       (skipped)   	  , (main = DP-1), (right = HDMI-A-1)  , (TV = HDMI-A-2)
	TV_NO_RIGHT = "TV_Left", --         (left = HDMI-A-2) , (main = DP-1), (skipped),          , (TV = HDMI-A-1)
	ALL = "All", -- 			        (left = DP-2)     , (main = DP-1), (right = HDMI-A-1)  , (TV = HDMI-A-2)
	FANCIEST_TV = "Fanciest_Tv", --     (left = DP-2)     , (main = DP-1), (right = HDMI-A-2)  , (TV = HDMI-A-1)
	FANCY_TV = "Fancy_Tv", --           (left = DP-2)     , (main = DP-1), (skipped)           , (TV = HDMI-A-1)
	RICH_AF_TV = "Rich_Af_Tv", --       (left = DP-2)     , (main = DP-1), (right = DP-3)      , (TV = HDMI-A-1)
	-- Fancy TV is if I want to use the tv to game (plugged in GPU), but i Also have a good left monitor that takes Display Port.
	-- Idk if there exist tvs that take display port. This might cause a Fanciest TV case where I put it in

	-- Fanciest possibility: All monitors use the 3 DP, and the TV is HDMI-A-1. All plugged in gpu.

	-- A thing maybe worth doing. I could put the TV in the GPU. And the regular right screen in the motherboard
	-- TV_NO_LEFT and FANCIEST_TV better
}

local current_config = Config.TV_NO_LEFT
-----------------------------------------------------------------------------------------------------------------------

if machine == Machine.Desktop then
	local monitor_info = require("luaScripts.check_plugged_monitors")
	local monitors = monitor_info.monitors
	-- This obtain monitor info from the once at boot. Sucks for unplug replug while hyprland is plugged

	if Location == Locations.DAD then
		local left_monitor
		local tv_monitor
		local right_monitor

		if current_config == Config.TV_NO_LEFT then
			left_monitor = "disabled"
			right_monitor = "HDMI-A-1"
			tv_monitor = "HDMI-A-2"
		elseif current_config == Config.TV_NO_RIGHT then
			left_monitor = "HDMI-A-2"
			right_monitor = "disabled"
			tv_monitor = "HDMI-A-1"
		elseif current_config == Config.ALL then
			left_monitor = "DP-2"
			right_monitor = "HDMI-A-1"
			tv_monitor = "HDMI-A-2"
		elseif current_config == Config.FANCY_TV then
			left_monitor = "DP-2"
			right_monitor = "disabled"
			tv_monitor = "HDMI-A-1"
		end

		local check_inconsistency = function(monitor, monitor_logical_name)
			if monitor ~= "disabled" and not is_plugged(monitor) then
				gu.send_notification(monitor .. " (" .. monitor_logical_name .. ") Is part of config but not plugged in!")
				return true
			end
		end

		check_inconsistency(left_monitor, "left_monitor")
		check_inconsistency(right_monitor, "right_monitor")
		check_inconsistency(tv_monitor, "tv_monitor")

		if not is_plugged(left_monitor) then
			left_monitor = "disabled"
		end

		if not is_plugged(right_monitor) then
			right_monitor = "disabled"
		end

		if not is_plugged(tv_monitor) then
			tv_monitor = "disabled"
		end

		Monitor = {
			LEFT = left_monitor,
			MAIN = "DP-1",
			RIGHT = right_monitor,
			TV = tv_monitor,
		}
	elseif Location == Locations.MOM then
		Monitor = {
			LEFT = "DP-2",
			MAIN = "DP-1",
			RIGHT = "HDMI-A-1",
		}
	else
		Monitor = {
			LEFT = "DP-2",
			MAIN = "DP-1",
			RIGHT = "HDMI-A-1",
		}
	end
elseif machine == Machine.Laptop then
	-- gu.send_notification("laptop. eDP-1")
	Monitor = {
		LEFT = "DP-1",
		MAIN = "eDP-1",
		RIGHT = "HDMI-A-1",
	}
elseif machine == Machine.Mac then
	Monitor = {
		-- LEFT = "DP-1",
		MAIN = "DP-3",
		-- RIGHT = "HDMI-A-1",
	}
end

hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = "auto",
})

if machine == Machine.Desktop then
	if Location == Locations.DAD then
		hl.monitor({
			output = Monitor.MAIN,
			mode = "1920x1080@144",
			position = "0x0",
			scale = 1,
			transform = 0,
		})

		hl.monitor({
			output = Monitor.LEFT,
			mode = "1920x1080@60",
			position = "-1920x10",
			scale = 1,
			transform = 0,
		})

		local right_position = "1920x-250"
		local right_most_position = "3840x-250"
		local tv_position
		if current_config == Config.TV_NO_LEFT then
			tv_position = right_most_position
		elseif current_config == Config.TV_NO_RIGHT then
			tv_position = right_position
		end

		hl.monitor({
			output = Monitor.RIGHT,
			mode = "1920x1080@60", -- And if there's no right monitor, then it's fine
			position = "1920x0", -- The position overlap with TV but no issue
			scale = 1,
			transform = 0,
		})

		hl.monitor({
			output = Monitor.TV,
			mode = "1920x1080@60",
			position = tv_position,
			scale = 1,
			transform = 0,
		})
	elseif Location == Locations.MOM then
		-- gu.send_notification("mom location")
		hl.monitor({
			output = Monitor.MAIN,
			mode = "2560x1440@180",
			-- mode = "2560x1440@60", -- framerate limit for some games
			position = "0x0",
			scale = 1,
			transform = 0,
			bitdepth = 10,
			cm = "hdr",
			sdrbrightness = 1.2,
			sdrsaturation = 0.95,
		})

		hl.monitor({
			output = Monitor.LEFT,
			mode = "1920x1080@144",
			position = "-1920x180",
			scale = 1,
			transform = 0,
		})

		hl.monitor({
			output = Monitor.RIGHT,
			mode = "1920x1080@75",
			position = "2560x124",
			scale = 1,
			transform = 0,
		})
	elseif Location == Locations.OTHER then
		-- nothing to do here
	end
elseif machine == Machine.Laptop then
	hl.monitor({
		output = Monitor.MAIN,
		mode = "1920x1200@60",
		position = "0x0",
		scale = 1,
		transform = 0,
	})

	hl.monitor({
		output = Monitor.RIGHT,
		mode = "1920x1080@60",
		position = "1920x60",
		scale = 1,
		transform = 0,
	})

	hl.monitor({
		output = Monitor.LEFT,
		mode = "1920x1080@60",
		position = "-1920x60",
		scale = 1,
		transform = 0,
	})
elseif machine == Machine.Mac then
elseif machine == Machine.Unknown then
	-- nothing to do here
	hl.monitor({
		output = Monitor.MAIN,
		mode = "1920x1080@60",
		position = "0x0",
		scale = 1,
		transform = 0,
	})
end

--------------------------------------------- ASSIGNINING WORKSPACES TO MONITORS --------------------------------

for i = 1, 10 do
	hl.workspace_rule({
		workspace = tostring(i),
		monitor = Monitor.MAIN,
	})
end

local _10s_monitor = Monitor.RIGHT
local _20s_monitor = nil
local _30s_monitor = nil

local function have(monitor)
	--
	-- monitors
	return monitor ~= nil and monitor ~= "disabled"
end

if have(Monitor.RIGHT) then
	if have(Monitor.LEFT) and have(Monitor.TV) then
		_20s_monitor = Monitor.LEFT
		_30s_monitor = Monitor.TV
	elseif have(Monitor.TV) then
		_20s_monitor = Monitor.TV
	elseif have(Monitor.LEFT) then
		_20s_monitor = Monitor.LEFT
	else
		-- No right, no left
		gu.send_notification("You don't have a left or TV monitor! (No 20s)")
		_20s_monitor = Monitor.MAIN
	end
else
	if have(Monitor.TV) then
		_10s_monitor = Monitor.TV
	else
		gu.send_notification("You don't have a right or TV monitor! (No 10s)!!!!!")
		_10s_monitor = Monitor.MAIN
	end

	if have(Monitor.LEFT) then
		_20s_monitor = Monitor.LEFT
	else
		_20s_monitor = Monitor.MAIN
	end
end

for i = 11, 20 do
	hl.workspace_rule({
		workspace = tostring(i),
		monitor = _10s_monitor,
	})
end

for i = 21, 30 do
	hl.workspace_rule({
		workspace = tostring(i),
		monitor = _20s_monitor,
	})
end

if _30s_monitor ~= nil then
	for i = 31, 40 do
		hl.workspace_rule({
			workspace = tostring(i),
			monitor = _30s_monitor,
		})
	end
end
