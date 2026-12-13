-- Turns Dashlaunch plugins off for original Xbox games and back on afterwards.
--
-- Original Xbox games crash ("fatal crash intercepted") on some consoles while any
-- Dashlaunch plugin is loaded. Plugins load once, when the console starts, so the only
-- way to play without them is to start the console with no plugin lines in launch.ini.
--
-- Turning off: launch.ini is copied to launch_with_plugins.ini next to it, then the
--   plugin lines in launch.ini are blanked ("plugin1 = "). Nothing else is changed.
-- Turning on: the plugin lines are copied back from launch_with_plugins.ini, and that
--   file is deleted. Its existence is how the script knows plugins are off.

local PluginSwitch = {};

PluginSwitch.backupName = "launch_with_plugins.ini";

-- Where Dashlaunch looks for launch.ini: USB first, then the hard drive.
local roots = { "Usb0:\\", "Usb1:\\", "Usb2:\\", "Hdd1:\\" };

local function readAll(path)
	local data = nil;
	pcall(function()
		local f = io.open(path, "rb");
		if f ~= nil then data = f:read("*a"); f:close(); end
	end);
	return data;
end

local function writeAll(path, data)
	local ok = pcall(function()
		local f = assert(io.open(path, "wb"));
		f:write(data);
		f:close();
	end);
	if not ok then
		ok = pcall(FileSystem.WriteFile, path, data);
	end
	-- Only trust what reads back.
	return readAll(path) == data;
end

-- Splits text into lines, each keeping its own ending, so nothing else changes on rewrite.
local function lines(text)
	local out, pos = {}, 1;
	while pos <= #text do
		local nl = string.find(text, "\n", pos, true);
		if nl == nil then
			table.insert(out, string.sub(text, pos));
			break;
		end
		table.insert(out, string.sub(text, pos, nl));
		pos = nl + 1;
	end
	return out;
end

-- Calls fn(index, number, value, line) for each pluginN line in the [Plugins] section.
local function eachPluginLine(list, fn)
	local inPlugins = false;
	for i, line in ipairs(list) do
		local section = string.match(line, "^%s*%[([^%]]*)%]");
		if section ~= nil then
			inPlugins = string.lower(section) == "plugins";
		elseif inPlugins and not string.match(line, "^%s*;") then
			local n, value = string.match(line, "^%s*[Pp][Ll][Uu][Gg][Ii][Nn](%d+)%s*=%s*(.-)%s*$");
			if n ~= nil then fn(i, tonumber(n), value, line); end
		end
	end
end

local function setValue(line, value)
	local key, ending = string.match(line, "^(%s*[Pp][Ll][Uu][Gg][Ii][Nn]%d+%s*=)[^\r\n]*(\r?\n?)$");
	return key .. " " .. value .. ending;
end

-- { [number] = path } for every plugin line that has a path.
function PluginSwitch.ActivePlugins(text)
	local found = {};
	eachPluginLine(lines(text), function(_, n, value)
		if value ~= "" then found[n] = value; end
	end);
	return found;
end

-- "xbdm, xLumePlugin, Xtune360, JRPC2"
function PluginSwitch.Names(plugins)
	local numbers, names = {}, {};
	for n in pairs(plugins) do table.insert(numbers, n); end
	table.sort(numbers);
	for _, n in ipairs(numbers) do
		local file = string.match(plugins[n], "([^\\/:]+)$") or plugins[n];
		table.insert(names, (string.gsub(file, "%.[Xx][Ee][Xx]$", "")));
	end
	return table.concat(names, ", ");
end

function PluginSwitch.WithoutPlugins(text)
	local list = lines(text);
	eachPluginLine(list, function(i, _, _, line) list[i] = setValue(line, ""); end);
	return table.concat(list);
end

-- Puts the backup's plugin paths back into the current launch.ini, keeping any other
-- change made since (for example settings saved from Dashlaunch). Falls back to the
-- whole backup if a plugin line can't be found.
function PluginSwitch.WithPluginsFrom(current, backup)
	local wanted = PluginSwitch.ActivePlugins(backup);
	local list, restored = lines(current), {};
	eachPluginLine(list, function(i, n, _, line)
		if wanted[n] ~= nil then
			list[i] = setValue(line, wanted[n]);
			restored[n] = true;
		end
	end);
	for n in pairs(wanted) do
		if not restored[n] then return backup; end
	end
	return table.concat(list);
end

-- What the script needs to know: { root, ini, backup, off, any, active, names }, or nil if
-- no launch.ini was found.
function PluginSwitch.Status()
	for _, root in ipairs(roots) do
		local ini, backup = root .. "launch.ini", root .. PluginSwitch.backupName;
		local text = readAll(ini);
		if text ~= nil then
			local active = PluginSwitch.ActivePlugins(text);
			local any = next(active) ~= nil;
			return {
				root = root, ini = ini, backup = backup, active = active, any = any,
				names = PluginSwitch.Names(active),
				-- Off means this script turned them off. If plugin lines are back (set by
				-- hand or from Dashlaunch), they count as on.
				off = (not any) and readAll(backup) ~= nil,
			};
		end
	end
	return nil;
end

-- Returns true, or false and a reason. launch.ini is left as it was on failure.
function PluginSwitch.TurnOff(status)
	local text = readAll(status.ini);
	if text == nil then return false, "couldn't read " .. status.ini; end
	if not writeAll(status.backup, text) then
		FileSystem.DeleteFile(status.backup);
		return false, "couldn't save a copy to " .. status.backup;
	end
	if not writeAll(status.ini, PluginSwitch.WithoutPlugins(text)) then
		writeAll(status.ini, text);
		FileSystem.DeleteFile(status.backup);
		return false, "couldn't write " .. status.ini;
	end
	return true;
end

function PluginSwitch.TurnOn(status)
	local current, backup = readAll(status.ini), readAll(status.backup);
	if backup == nil then return false, "couldn't read " .. status.backup; end
	local merged = (current ~= nil) and PluginSwitch.WithPluginsFrom(current, backup) or backup;
	if not writeAll(status.ini, merged) then
		if current ~= nil then writeAll(status.ini, current); end
		return false, "couldn't write " .. status.ini;
	end
	FileSystem.DeleteFile(status.backup);
	return true;
end

return PluginSwitch;
