-- Xefu Spoof 1.0 by FreshLabs.
-- Based on Xefu Spoofer v5 by Derf (XboxUnity AuroraScripts). The xefu switching code
-- is Derf's, unchanged. See README.md for credits.
scriptTitle = "Xefu Spoof"
scriptAuthor = "FreshLabs"
scriptVersion = "1.0"
scriptDescription = "Asks which game you're playing, suggests the best xefu for it, and can restart without Dashlaunch plugins. Compatibility list: ConsoleMods.org/fusion"
scriptIcon = "icon.png"
scriptPermissions = { "filesystem" }
require("MenuSystem");

compatibility_folder = "Hddx:\\Compatibility\\";
xefubackup_folder = "Hddx:\\Compatibility\\XefuBackup\\";

-- Main entry point to script
function main()
	print("-- " .. scriptTitle .. " Started...");

	if ParentalControlIsSet() == true then
		Script.ShowMessageBox("WARNING","Parental Controls are enabled on your console.\n\nThis will likely prevent original Xbox games from booting!\n\nTo remove Parental Controls, visit:\nhttps://consolemods.org/wiki/Parental_Lock","OK");
	end

	if init() == false then
		goto scriptend;
	end

	-- Plugins turned off by an earlier run? Offer to turn them back on first.
	local plugins = Plugins();
	if plugins ~= nil and plugins.off then
		if OfferPluginsBackOn(plugins) == false then
			goto scriptend;
		end
	end

	-- Which game is about to be played? Its best xefu goes at the top of the menu.
	local game = AskWhichGame();
	if game == false then
		goto scriptend;
	end

	MakeMainMenu(game);
	if DoShowMenu(nil, game) == true and plugins ~= nil and plugins.any then
		OfferRestartWithoutPlugins(plugins, game);
	end
	
	::scriptend::
end

-- Thanks jrobiche for this function!
function ParentalControlIsSet()
  -- Required Script Permissions: filesystem
  -- Params: None
  -- Returns:
  --   true  - if PC is set
  --   false - if PC is not set
  --   nil   - if there was an issue loading the data containing PC information
  local file=io.open("System:\\MobileB.dat", "rb")
  if file == nil then return nil end
  local data=file:read(67)
  file:close()
  if data ~= nil then
    return (string.byte(string.sub(data, 66, 67)) & 0x80) >> 7 == 1
  end
  return nil
end

function xefu_files_all_present(path)
	if not (FileSystem.FileExists( path .. "xefu.xex" )
	and FileSystem.FileExists( path .. "xefu2.xex" )
	and FileSystem.FileExists( path .. "xefu3.xex" )
	and FileSystem.FileExists( path .. "xefu5.xex" )
	and FileSystem.FileExists( path .. "xefu1_1.xex" )
	and FileSystem.FileExists( path .. "xefu6.xex" )
	and FileSystem.FileExists( path .. "xefu7.xex" )
	and FileSystem.FileExists( path .. "xefu7b.xex" ) ) then
		if path == compatibility_folder then
			Script.ShowMessageBox("ERROR","Missing xefu .xex files in\nHddx:\\Compatibility!\n\nYou will need to obtain these files before running this script.","OK");
		end
		return false;
	end
	
	if not ( FileSystem.FileExists( path .. "xefutitle5.xex" )
	and FileSystem.FileExists( path .. "xefutitle6.xex" )
	and FileSystem.FileExists( path .. "xefutitle7.xex" )
	and FileSystem.FileExists( path .. "xefutitle7b.xex" ) ) then
		if path == compatibility_folder then
			if FileSystem.FileExists( compatibility_folder .. "xefu_spoofer.txt" ) then
				-- The titlexefu files may not be present if using an early xefu
				return true;
			end
			Script.ShowMessageBox("ERROR","Missing xefutitle .xex files in\nHddx:\\Compatibility!\n\nYou will need to obtain these files before running this script.","OK");
		end
		return false;
	end

	-- Optional new xefu files; copy now in case they were not in previous xefu backup
	if FileSystem.FileExists( compatibility_folder .. "xefu2019.xex" ) and not FileSystem.FileExists( xefubackup_folder .. "xefu2019.xex" ) then
		FileSystem.CopyFile( compatibility_folder .. "xefu2019.xex", xefubackup_folder .. "xefu2019.xex", false );
	end

	if FileSystem.FileExists( compatibility_folder .. "xefu2021a.xex" ) and not FileSystem.FileExists( xefubackup_folder .. "xefu2021a.xex" ) then
		FileSystem.CopyFile( compatibility_folder .. "xefu2021a.xex", xefubackup_folder .. "xefu2021a.xex", false );
	end

	if FileSystem.FileExists( compatibility_folder .. "xefu2021b.xex" ) and not FileSystem.FileExists( xefubackup_folder .. "xefu2021b.xex" ) then
		FileSystem.CopyFile( compatibility_folder .. "xefu2021b.xex", xefubackup_folder .. "xefu2021b.xex", false );
	end

	if FileSystem.FileExists( compatibility_folder .. "xefu2021c.xex" ) and not FileSystem.FileExists( xefubackup_folder .. "xefu2021c.xex" ) then
		FileSystem.CopyFile( compatibility_folder .. "xefu2021c.xex", xefubackup_folder .. "xefu2021c.xex", false );
	end

	if FileSystem.FileExists( compatibility_folder .. "config_loader_xefu7.xex" ) and not FileSystem.FileExists( xefubackup_folder .. "config_loader_xefu7.xex" ) then
		FileSystem.CopyFile( compatibility_folder .. "config_loader_xefu7.xex", xefubackup_folder .. "config_loader_xefu7.xex", false );
	end

	-- Permanently rename legacy name "xefu2021" to "xefu2021c"
	if FileSystem.FileExists( compatibility_folder .. "xefu2021.xex" ) and not FileSystem.FileExists( xefubackup_folder .. "xefu2021c.xex" ) then
		FileSystem.CopyFile( compatibility_folder .. "xefu2021.xex", xefubackup_folder .. "xefu2021c.xex", false );
	end

	-- Optional new xefutitle files
	if FileSystem.FileExists( compatibility_folder .. "xefutitle2019.xex" ) and not FileSystem.FileExists( xefubackup_folder .. "xefutitle2019.xex" ) then
		FileSystem.CopyFile( compatibility_folder .. "xefutitle2019.xex", xefubackup_folder .. "xefutitle2019.xex", false );
	end

	if FileSystem.FileExists( compatibility_folder .. "xefutitle2021.xex" ) and not FileSystem.FileExists( xefubackup_folder .. "xefutitle2021.xex" ) then
		FileSystem.CopyFile( compatibility_folder .. "xefutitle2021.xex", xefubackup_folder .. "xefutitle2021.xex", false );
	end

	return true;
end

function copy_xefu_files(source_folder, target_folder)
	FileSystem.CopyFile( source_folder .. "xefu.xex", target_folder .. "xefu.xex", false );
	FileSystem.CopyFile( source_folder .. "xefu2.xex", target_folder .. "xefu2.xex", false );
	FileSystem.CopyFile( source_folder .. "xefu3.xex", target_folder .. "xefu3.xex", false );
	FileSystem.CopyFile( source_folder .. "xefu5.xex", target_folder .. "xefu5.xex", false );
	FileSystem.CopyFile( source_folder .. "xefu1_1.xex", target_folder .. "xefu1_1.xex", false );
	FileSystem.CopyFile( source_folder .. "xefu6.xex", target_folder .. "xefu6.xex", false );
	FileSystem.CopyFile( source_folder .. "xefu7.xex", target_folder .. "xefu7.xex", false );
	FileSystem.CopyFile( source_folder .. "xefu7b.xex", target_folder .. "xefu7b.xex", false );

	if FileSystem.FileExists( source_folder .. "xefu2019.xex" ) then
		FileSystem.CopyFile( source_folder .. "xefu2019.xex", target_folder .. "xefu2019.xex", false );
	end

	if FileSystem.FileExists( source_folder .. "xefu2021a.xex" ) then
		FileSystem.CopyFile( source_folder .. "xefu2021a.xex", target_folder .. "xefu2021a.xex", false );
	end

	if FileSystem.FileExists( source_folder .. "xefu2021b.xex" ) then
		FileSystem.CopyFile( source_folder .. "xefu2021b.xex", target_folder .. "xefu2021b.xex", false );
	end

	if FileSystem.FileExists( source_folder .. "xefu2021c.xex" ) then
		FileSystem.CopyFile( source_folder .. "xefu2021c.xex", target_folder .. "xefu2021c.xex", false );
	end

	if FileSystem.FileExists( source_folder .. "config_loader_xefu7.xex" ) then
		FileSystem.CopyFile( source_folder .. "config_loader_xefu7.xex", target_folder .. "config_loader_xefu7.xex", false );
	end

	FileSystem.CopyFile( source_folder .. "xefutitle5.xex", target_folder .. "xefutitle5.xex", false );
	FileSystem.CopyFile( source_folder .. "xefutitle6.xex", target_folder .. "xefutitle6.xex", false );
	FileSystem.CopyFile( source_folder .. "xefutitle7.xex", target_folder .. "xefutitle7.xex", false );
	FileSystem.CopyFile( source_folder .. "xefutitle7b.xex", target_folder .. "xefutitle7b.xex", false );

	if FileSystem.FileExists( source_folder .. "xefutitle2019.xex" ) then
		FileSystem.CopyFile( source_folder .. "xefutitle2019.xex", target_folder .. "xefutitle2019.xex", false );
	end

	if FileSystem.FileExists( source_folder .. "xefutitle2021.xex" ) then
		FileSystem.CopyFile( source_folder .. "xefutitle2021.xex", target_folder .. "xefutitle2021.xex", false );
	end
end

function spoof_xefu_files(xefu_name)
	FileSystem.CopyFile( xefubackup_folder .. xefu_name, compatibility_folder .. "xefu.xex", false );
	FileSystem.CopyFile( xefubackup_folder .. xefu_name, compatibility_folder .. "xefu2.xex", false );
	FileSystem.CopyFile( xefubackup_folder .. xefu_name, compatibility_folder .. "xefu3.xex", false );
	FileSystem.CopyFile( xefubackup_folder .. xefu_name, compatibility_folder .. "xefu5.xex", false );
	FileSystem.CopyFile( xefubackup_folder .. xefu_name, compatibility_folder .. "xefu1_1.xex", false );
	FileSystem.CopyFile( xefubackup_folder .. xefu_name, compatibility_folder .. "xefu6.xex", false );
	FileSystem.CopyFile( xefubackup_folder .. xefu_name, compatibility_folder .. "xefu7.xex", false );
	FileSystem.CopyFile( xefubackup_folder .. xefu_name, compatibility_folder .. "xefu7b.xex", false );

	local xefutitle_name = "";
	if xefu_name == "xefu5.xex" then
		xefutitle_name = "xefutitle5.xex";
	elseif xefu_name == "xefu6.xex" then
		xefutitle_name = "xefutitle6.xex";
	elseif xefu_name == "xefu7.xex" or xefu_name == "config_loader_xefu7.xex" then
		xefutitle_name = "xefutitle7.xex";
	elseif xefu_name == "xefu7b.xex" then
		xefutitle_name = "xefutitle7b.xex";
	elseif xefu_name == "xefu2019.xex" then
		xefutitle_name = "xefutitle2019.xex";
	elseif xefu_name == "xefu2021a.xex" or xefu_name == "xefu2021b.xex" or xefu_name == "xefu2021c.xex" then
		xefutitle_name = "xefutitle2021.xex";
	end

	if xefutitle_name ~= "" then
		FileSystem.CopyFile( xefubackup_folder .. xefutitle_name, compatibility_folder .. "xefutitle.xex", false );
		FileSystem.CopyFile( xefubackup_folder .. xefutitle_name, compatibility_folder .. "xefutitle5.xex", false );
		FileSystem.CopyFile( xefubackup_folder .. xefutitle_name, compatibility_folder .. "xefutitle6.xex", false );
		FileSystem.CopyFile( xefubackup_folder .. xefutitle_name, compatibility_folder .. "xefutitle7.xex", false );
		FileSystem.CopyFile( xefubackup_folder .. xefutitle_name, compatibility_folder .. "xefutitle7b.xex", false );
	end
end

function delete_xefu_files(target_folder)
	FileSystem.DeleteFile( target_folder .. "xefu.xex" );
	FileSystem.DeleteFile( target_folder .. "xefu2.xex" );
	FileSystem.DeleteFile( target_folder .. "xefu3.xex" );
	FileSystem.DeleteFile( target_folder .. "xefu5.xex" );
	FileSystem.DeleteFile( target_folder .. "xefu1_1.xex" );
	FileSystem.DeleteFile( target_folder .. "xefu6.xex" );
	FileSystem.DeleteFile( target_folder .. "xefu7.xex" );
	FileSystem.DeleteFile( target_folder .. "xefu7b.xex" );

	if FileSystem.FileExists( target_folder .. "xefu2019.xex" ) then
		FileSystem.DeleteFile( target_folder .. "xefu2019.xex" );
	end

	if FileSystem.FileExists( target_folder .. "xefu2021a.xex" ) then
		FileSystem.DeleteFile( target_folder .. "xefu2021a.xex" );
	end

	if FileSystem.FileExists( target_folder .. "xefu2021b.xex" ) then
		FileSystem.DeleteFile( target_folder .. "xefu2021b.xex" );
	end

	if FileSystem.FileExists( target_folder .. "xefu2021c.xex" ) then
		FileSystem.DeleteFile( target_folder .. "xefu2021c.xex" );
	end

	if FileSystem.FileExists( target_folder .. "config_loader_xefu7.xex" ) then
		FileSystem.DeleteFile( target_folder .. "config_loader_xefu7.xex" );
	end

	-- Legacy name for xefu2021c.xex
	if FileSystem.FileExists( target_folder .. "xefu2021.xex" ) then
		FileSystem.DeleteFile( target_folder .. "xefu2021.xex" );
	end

	FileSystem.DeleteFile( target_folder .. "xefutitle5.xex" );
	FileSystem.DeleteFile( target_folder .. "xefutitle6.xex" );
	FileSystem.DeleteFile( target_folder .. "xefutitle7.xex" );
	FileSystem.DeleteFile( target_folder .. "xefutitle7b.xex" );

	if FileSystem.FileExists( target_folder .. "xefutitle.xex" ) then
		FileSystem.DeleteFile( target_folder .. "xefutitle.xex" );
	end
end

function set_xefuspoofer_txt(xefu_name)
	local text = xefu_name .. "\n\nThe " .. scriptTitle .. " script has currently set all xefu files to point to " .. xefu_name .. " instead of their original file. If you wish to change this, run the " .. scriptTitle .. " script again and reset it to default OR delete the xefu files in this directory and move the ones from XefuBackup to this directory or source a fresh copy of the xefu files."
	FileSystem.WriteFile( compatibility_folder .. "xefu_spoofer.txt", text );
end

function init()
	-- Update default ConsoleMods repo
	Script.SetStatus("Checking Xefu files...");
	Script.SetProgress(25);

	-- Check for Compatibility folder
	if not FileSystem.FileExists(compatibility_folder) then
		Script.ShowMessageBox("ERROR","Hddx:\\Compatibility folder not found!\n\nYou will need to install the backwards compatibility pack.","OK");
		-- Missing Compatibility folder, stop execution
		return false;
	end

	-- Check if user has all xefu files
	if not xefu_files_all_present(compatibility_folder) then
		-- Missing files, stop execution
		return false;
	end

	-- Look in Compatibility folder for XefuBackup
	if not FileSystem.FileExists(xefubackup_folder) then
		FileSystem.CreateDirectory(xefubackup_folder);
	end
	
	-- Backup xefu files if needed
	if xefu_files_all_present(xefubackup_folder) then
		-- All checks OK, proceed
		return true;
	else
		-- Backup xefu files to XefuBackup folder
		Script.SetStatus("Backing up Xefu files...");
		Script.SetProgress(50);
		copy_xefu_files(compatibility_folder, xefubackup_folder);
		Script.SetProgress(100);
		return true;
	end
end

-- ---------------------------------------------------------------------------
-- Which game is being played, and which xefu suits it
--
-- XefuList.lua holds the best xefu for 567 original Xbox games by Title ID. It comes
-- from NetDisc360 (MIT license, see XefuList-LICENSE.txt), built from the ConsoleMods
-- compatibility list: a game gets a version only where it rates at least in-game and
-- better than the console's default. Games that aren't listed are best left on default.
-- ---------------------------------------------------------------------------

local xefuList = nil;
function XefuList()
	if xefuList == nil then
		local ok, list = pcall(require, "XefuList");
		if ok and type(list) == "table" then
			xefuList = list;
		else
			print("-- Couldn't load XefuList.lua: " .. tostring(list));
			xefuList = {};
		end
	end
	return xefuList;
end

-- The game's name from its package header: UTF-16 text at offset 0x411, 0x100 bytes.
-- Read with io.open in binary mode: FileSystem.ReadFile returns text that stops at the
-- first zero byte, and the header has zero bytes long before the name.
function GodDisplayName(headerPath)
	local data = nil;
	pcall(function()
		local f = io.open(headerPath, "rb");
		if f ~= nil then
			if f:seek("set", 0x411) then data = f:read(0x100); end
			f:close();
		end
	end);
	if type(data) ~= "string" or #data < 2 then return nil; end
	local chars = {};
	for i = 1, #data - 1, 2 do
		local hi, lo = string.byte(data, i, i + 1);
		if hi == nil or (hi == 0 and lo == 0) then break; end
		if hi == 0 and lo >= 32 and lo < 127 then table.insert(chars, string.char(lo)); else table.insert(chars, "?"); end
	end
	local name = table.concat(chars):match("^%s*(.-)%s*$");
	if name == "" then return nil; end
	return name;
end

-- Original Xbox games installed as packages: <drive>\Content\0000000000000000\<TitleID>\00005000\
function FindOriginalXboxGames()
	local games, seen = {}, {};
	local okDrives, drives = pcall(FileSystem.GetDrives, true);
	if not okDrives or type(drives) ~= "table" then drives = { { MountPoint = "Hdd1:" } }; end
	for _, d in ipairs(drives) do
		local root = (d.MountPoint or ""):gsub("\\+$", "") .. "\\Content\\0000000000000000\\";
		local okDirs, dirs = pcall(FileSystem.GetDirectories, root .. "*");
		if okDirs and type(dirs) == "table" then
			for _, dir in pairs(dirs) do
				local tid = string.upper(dir.Name or "");
				local folder = root .. tid .. "\\00005000\\";
				if tid:match("^%x%x%x%x%x%x%x%x$") and not seen[tid] and FileSystem.FileExists(folder) then
					local name = nil;
					local okFiles, files = pcall(FileSystem.GetFiles, folder .. "*");
					if okFiles and type(files) == "table" then
						for _, f in pairs(files) do
							name = name or GodDisplayName(folder .. f.Name);
						end
					end
					if name == nil and XefuList()[tid] then name = XefuList()[tid][2]; end
					seen[tid] = true;
					table.insert(games, { titleId = tid, name = name or ("Title " .. tid) });
				end
			end
		end
	end
	table.sort(games, function(a, b) return a.name:lower() < b.name:lower(); end);
	return games;
end

-- Returns the chosen game, nil to just show the xefu list, or false if B was pressed.
function AskWhichGame()
	Script.SetStatus("Looking for original Xbox games...");
	local games = FindOriginalXboxGames();
	if #games == 0 then
		return nil; -- nothing installed as a package: straight to the xefu list
	end
	local items = {};
	for i, g in ipairs(games) do items[i] = g.name; end
	table.insert(items, "<not listed: just show the xefu list>");
	local ret = Script.ShowPopupList(scriptTitle .. " - Which game are you playing?", "", items);
	if ret == nil or ret.Canceled or ret.Selected == nil then
		return false;
	end
	return games[ret.Selected.Key]; -- nil for the "not listed" entry
end

-- The menu value (xefu file name, or "RESET") recommended for a game, and why.
function RecommendedFor(game)
	local known = XefuList()[game.titleId];
	if known == nil then
		return "RESET", "no better version is known for this game";
	end
	return known[1] .. ".xex", known[3];
end

function MakeMainMenu(game)
	-- Display currently spoofed xefu file in title of window
	if FileSystem.FileExists( compatibility_folder .. "xefu_spoofer.txt" ) then
		local text = FileSystem.ReadFile( compatibility_folder .. "xefu_spoofer.txt" );
		Menu_Title = scriptTitle .. " - Currently set to " .. text:match("^(.-)\n");
	else
		Menu_Title = scriptTitle .. " - Currently set to default";
	end
	Menu.SetTitle(Menu_Title);

	Menu.SetGoBackText("");

	-- The recommended choice for the game goes first, so pressing A takes it.
	local recommended, why = nil, nil;
	local available = { RESET = true };
	if game ~= nil then
		recommended, why = RecommendedFor(game);
		local function have(file, titleFile)
			return FileSystem.FileExists( xefubackup_folder .. file ) and (titleFile == nil or FileSystem.FileExists( xefubackup_folder .. titleFile ));
		end
		available["config_loader_xefu7.xex"] = have("config_loader_xefu7.xex", "xefutitle7.xex");
		available["xefu2021c.xex"] = have("xefu2021c.xex", "xefutitle2021.xex");
		available["xefu2021b.xex"] = have("xefu2021b.xex", "xefutitle2021.xex");
		available["xefu2021a.xex"] = have("xefu2021a.xex", "xefutitle2021.xex");
		available["xefu2019.xex"] = have("xefu2019.xex", "xefutitle2019.xex");
		for _, f in ipairs({ "xefu7b.xex", "xefu7.xex", "xefu6.xex", "xefu1_1.xex", "xefu5.xex", "xefu3.xex", "xefu2.xex", "xefu.xex" }) do
			available[f] = true;
		end

		local label = (recommended == "RESET") and "default" or (recommended == "config_loader_xefu7.xex") and "xefu7.xex with Config Loader" or recommended;
		Menu.SetTitle(Menu_Title .. " - " .. game.name);
		if available[recommended] then
			Menu.AddMainMenuItem(Menu.MakeMenuItem("Recommended for " .. game.name .. ": " .. label .. " (" .. why .. ")", recommended));
		else
			Menu.AddMainMenuItem(Menu.MakeMenuItem("Recommended for " .. game.name .. ": " .. label .. ", but it isn't on this console; use default", "RESET"));
			recommended = "RESET";
		end
	end
	local function item(text, value)
		if value == recommended then text = text .. " (recommended for this game)"; end
		Menu.AddMainMenuItem(Menu.MakeMenuItem(text, value));
	end

	-- Populate menu
	item("<reset to default>", "RESET");

	if FileSystem.FileExists( xefubackup_folder .. "config_loader_xefu7.xex" ) and FileSystem.FileExists( xefubackup_folder .. "xefutitle7.xex" ) then
		item(game == nil and "xefu7.xex with Config Loader (recommended)" or "xefu7.xex with Config Loader", "config_loader_xefu7.xex");
	end

	if FileSystem.FileExists( xefubackup_folder .. "xefu2021c.xex" ) and FileSystem.FileExists( xefubackup_folder .. "xefutitle2021.xex" ) then
		item("xefu2021c.xex", "xefu2021c.xex");
	end

	if FileSystem.FileExists( xefubackup_folder .. "xefu2021b.xex" ) and FileSystem.FileExists( xefubackup_folder .. "xefutitle2021.xex" ) then
		item("xefu2021b.xex", "xefu2021b.xex");
	end

	if FileSystem.FileExists( xefubackup_folder .. "xefu2021a.xex" ) and FileSystem.FileExists( xefubackup_folder .. "xefutitle2021.xex" ) then
		item("xefu2021a.xex", "xefu2021a.xex");
	end

	if FileSystem.FileExists( xefubackup_folder .. "xefu2019.xex" ) and FileSystem.FileExists( xefubackup_folder .. "xefutitle2019.xex" ) then
		item("xefu2019.xex", "xefu2019.xex");
	end

	item("xefu7b.xex", "xefu7b.xex");
	item("xefu7.xex", "xefu7.xex");
	item("xefu6.xex", "xefu6.xex");
	item("xefu1_1.xex", "xefu1_1.xex");
	item("xefu5.xex", "xefu5.xex");
	item("xefu3.xex", "xefu3.xex");
	item("xefu2.xex", "xefu2.xex");
	item("xefu.xex", "xefu.xex");
end

function DoShowMenu(menu, game)
	local ret = {}
	local canceled = false;
	local menuItem = {}
	if menu == nil then
		ret, menu, canceled, menuItem = Menu.ShowMainMenu();
	else
		ret, menu, canceled, menuItem = Menu.ShowMenu(menu);
	end
	if not canceled then
		if Menu.IsMainMenu(menu) then
			Script.SetStatus("Loading xefu options...");
			Script.SetProgress(25);
			
			if (ret == "RESET") then
				-- Set xefu files to default
				Script.SetStatus("Removing old xefu files...");
				Script.SetProgress(50);
				delete_xefu_files(compatibility_folder);
				Script.SetStatus("Resetting xefu files...");
				Script.SetProgress(75);
				copy_xefu_files(xefubackup_folder, compatibility_folder);
				FileSystem.DeleteFile(compatibility_folder .. "xefu_spoofer.txt");
				if game ~= nil then
					Script.ShowNotification(game.name .. ": xefu files reset to default. Start the game from Aurora.");
				else
					Script.ShowNotification("Xefu files reset to default behavior");
				end
			else
				-- Spoof xefu file to selected option
				Script.SetStatus("Removing old xefu files...");
				Script.SetProgress(50);
				delete_xefu_files(compatibility_folder);
				Script.SetStatus("Spoofing xefu...");
				Script.SetProgress(75);
				spoof_xefu_files(ret);
				set_xefuspoofer_txt(ret);
				if game ~= nil then
					Script.ShowNotification(game.name .. ": xefu files spoofed to " .. ret .. ". Start the game from Aurora.");
				else
					Script.ShowNotification("Xefu files spoofed to " .. ret);
				end
			end
			Script.SetProgress(100);
			return true;
		else
			Script.ShowMessageBox("ERROR", "An unknown error occurred!\n\nExiting...", "OK");
		end
	end
	return false;
end

-- ---------------------------------------------------------------------------
-- Dashlaunch plugins (added): original Xbox games crash ("fatal crash intercepted") on
-- some consoles while any plugin is loaded. See PluginSwitch.lua.
-- ---------------------------------------------------------------------------

function Plugins()
	local ok, PluginSwitch = pcall(require, "PluginSwitch");
	if not ok or type(PluginSwitch) ~= "table" then
		print("-- Couldn't load PluginSwitch.lua: " .. tostring(PluginSwitch));
		return nil;
	end
	local okStatus, status = pcall(PluginSwitch.Status);
	if not okStatus then
		print("-- Couldn't check launch.ini: " .. tostring(status));
		return nil;
	end
	if status ~= nil then status.switch = PluginSwitch; end
	return status;
end

function RebootConsole()
	if Aurora ~= nil and Aurora.Reboot ~= nil and pcall(Aurora.Reboot) then
		return;
	end
	Script.ShowMessageBox(scriptTitle, "Couldn't restart the console from here.\n\nRestart it yourself (hold the Guide button, then Restart Console).", "OK");
end

-- Returns false if B was pressed (end the script).
function OfferPluginsBackOn(plugins)
	local r = Script.ShowMessageBox(scriptTitle .. " - Plugins are off",
		scriptTitle .. " turned your Dashlaunch plugins off so original Xbox games don't crash.\n\n" ..
		"Turn them back on when you're done with original Xbox games.",
		"Pick a game", "Plugins on + restart", "Plugins on at next start");
	if r == nil or r.Canceled then
		return false;
	end
	if r.Button == 1 then
		return true;
	end
	local ok, why = plugins.switch.TurnOn(plugins);
	if not ok then
		Script.ShowMessageBox(scriptTitle, "Couldn't turn the plugins back on: " .. tostring(why) .. ".\n\n" ..
			"Your plugin settings are in " .. plugins.backup .. ".", "OK");
		return false;
	end
	if r.Button == 2 then
		Script.ShowMessageBox(scriptTitle, "Plugins are back on. The console will now restart.", "OK");
		RebootConsole();
	else
		Script.ShowNotification("Plugins are back on from the next time the console starts.");
	end
	return false;
end

function OfferRestartWithoutPlugins(plugins, game)
	local what = (game ~= nil) and game.name or "the game";
	local r = Script.ShowMessageBox(scriptTitle .. " - Restart without plugins?",
		"Original Xbox games crash on your console while Dashlaunch plugins are loaded (" .. plugins.names .. ").\n\n" ..
		"Restart now with plugins off, then start " .. what .. " from Aurora.\n\n" ..
		"Run " .. scriptTitle .. " again when you're done to turn them back on.",
		"Restart without plugins", "Keep plugins on");
	if r == nil or r.Canceled or r.Button ~= 1 then
		return;
	end
	local ok, why = plugins.switch.TurnOff(plugins);
	if not ok then
		Script.ShowMessageBox(scriptTitle, "Couldn't turn the plugins off: " .. tostring(why) .. ".\n\nNothing was changed.", "OK");
		return;
	end
	RebootConsole();
end
