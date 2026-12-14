<p align="center">
  <img src="icon.png" alt="XefuSpoof" width="160">   
</p>

# Xefu Spoof

**Version 1.0** · by **FreshLabs** · an Aurora utility script for modded Xbox 360 consoles

Original Xbox games on the Xbox 360 run through an emulator, and that emulator comes in several versions (`xefu.xex` through `xefu7b.xex`, the Xbox One builds `xefu2019` / `xefu2021a-c`, and `xefu7` with the Config Loader). Each game runs best on a particular version, but the console uses one setting for all of them.

Xefu Spoof asks which game you're about to play and recommends the best emulator version for it. It sets that version for you. It can also restart the console without Dashlaunch plugins, which some consoles need to run original Xbox games without crashing.

## Features

- **Game picker:** lists the original Xbox games installed on your console by name.
- **Recommended version:** puts the best xefu for the chosen game at the top of the list, with the reason. The recommendations cover 567 games, based on the ConsoleMods compatibility list.
- **Full control:** every xefu version on your console stays in the list, so you can pick any of them instead.
- **Plugin switch:** restarts the console with Dashlaunch plugins off for original Xbox games, then turns them back on when you're done. Your `launch.ini` is backed up first and restored exactly.
- **Safe switching:** your original xefu files are backed up on the first run, and **reset to default** puts them back at any time.

## Requirements

- An RGH or JTAG Xbox 360 with the **Aurora** dashboard and **Dashlaunch**.
- The xefu emulator files in `Hddx:\Compatibility`, normally from the **Hacked Xefu Pack**. Games recommended "xefu7 with Config Loader" also need the pack's game configs, installed as the pack describes.
- Original Xbox games installed as game packages (GOD), in `Content\0000000000000000\<TitleID>\00005000\` on any drive. Games installed another way aren't in the game list, but you can still choose a xefu version for them by hand.
- Parental controls turned off. Xefu Spoof warns you if they're on, because they stop original Xbox games from starting.

## Installing

1. Copy the `XefuSpoof` folder to `Hdd1:\Aurora\User\Scripts\Utility\XefuSpoof\` (over FTP, or with Aurora's file manager from a USB drive).
2. The folder should contain:

   | File | What it is |
   |---|---|
   | `Main.lua` | The script |
   | `MenuSystem.lua` | Menu helper |
   | `XefuList.lua` | The recommended xefu version for each game |
   | `PluginSwitch.lua` | Turns Dashlaunch plugins off and on |
   | `icon.png` | Script icon |
   | `README.md`, `XefuList-LICENSE.txt` | This file and the list's license |

3. In Aurora, press **Back → Scripts**. **Xefu Spoof** appears under Utility.

**If you already use Xefu Spoofer:** Xefu Spoof uses the same backup folder and status file (`XefuBackup`, `xefu_spoofer.txt`), so the two get along. You can remove Xefu Spoofer to avoid having two scripts that do the same job.

## Using it

1. Run **Xefu Spoof** (Back → Scripts → Xefu Spoof). On the first run it backs up your xefu files to `Hddx:\Compatibility\XefuBackup`.
2. **Which game are you playing?** Pick the game. If it isn't installed as a package, choose **<not listed: just show the xefu list>**.
3. The xefu list appears with the **recommended version for that game at the top**, along with the reason. Press A to take it, or pick any other version. The recommended version is also marked "(recommended for this game)" further down the list.
4. If your `launch.ini` loads plugins, Xefu Spoof asks **Restart without plugins?** (see below).
5. Start the game from Aurora as usual.

The setting stays until you change it. Run Xefu Spoof whenever you switch to a different original Xbox game.

### The title bar

The title bar shows the version that's currently set ("Currently set to default" or "Currently set to xefu7.xex") and the game you picked.

## Dashlaunch plugins and "fatal crash intercepted"

On some consoles, original Xbox games stop with **"fatal crash intercepted"** while any Dashlaunch plugin is loaded. Plugins only load when the console starts, so the fix is to start the console without them. Xefu Spoof does that for you:

1. **Turning plugins off.** After you pick a xefu, if `launch.ini` lists plugins, Xefu Spoof names them and offers **Restart without plugins**. It then:
   - saves your `launch.ini` as `launch_with_plugins.ini` in the same place,
   - blanks the `pluginN =` lines (nothing else in the file changes),
   - restarts the console.

   When Aurora is back, start the game.
2. **While plugins are off.** Xefu Spoof opens with **Plugins are off**. Choose **Pick a game** to set up another original Xbox game; no restart is needed.
3. **Turning plugins back on.** Run Xefu Spoof and choose:
   - **Plugins on + restart** to have them back now, or
   - **Plugins on at next start** to have them back the next time you turn the console on.

   The plugin lines are copied back from `launch_with_plugins.ini`, which is then deleted. Any other setting you changed in Dashlaunch meanwhile is kept.

Choose **Keep plugins on** if your games run fine with plugins loaded.

Xefu Spoof edits the `launch.ini` Dashlaunch uses: on a USB drive if there is one, otherwise the hard drive. Every change is read back to check it. If anything can't be saved, Xefu Spoof says "Nothing was changed" and your `launch.ini` is left as it was.

## What it changes on your console

| Location | Change |
|---|---|
| `Hddx:\Compatibility\xefu*.xex`, `xefutitle*.xex` | Replaced with the version you chose (reset to default restores them) |
| `Hddx:\Compatibility\XefuBackup\` | Your original xefu files, made on the first run |
| `Hddx:\Compatibility\xefu_spoofer.txt` | Notes which version is currently set (removed when you reset to default) |
| `launch.ini` | Plugin lines blanked while plugins are off, restored afterwards |
| `launch_with_plugins.ini` | Full copy of your `launch.ini`, only while plugins are off |

## Undoing everything

1. Run Xefu Spoof, pick any game, and choose **<reset to default>**.
2. If plugins are off, choose **Plugins on + restart** when the script opens.
3. Delete `Hdd1:\Aurora\User\Scripts\Utility\XefuSpoof\`.

**If something goes wrong with `launch.ini`:** your complete original is `launch_with_plugins.ini` in the root of the drive that holds `launch.ini` (usually the hard drive). Rename it to `launch.ini` over FTP and everything is back as it was.

## Troubleshooting

| Problem | Fix |
|---|---|
| "Hddx:\Compatibility folder not found" | The Xbox 360's backwards compatibility files aren't installed. Install them first, then add the Hacked Xefu Pack. |
| "Missing xefu .xex files" | Some xefu files are missing from `Hddx:\Compatibility`. Reinstall the Hacked Xefu Pack. |
| My game isn't in the game list | It isn't installed as a game package (GOD). Choose **<not listed>** and pick a xefu version by hand. |
| A game shows as "Title 4D530064" | Its package name couldn't be read. Everything else works normally. |
| "Recommended ... but it isn't on this console; use default" | The recommended xefu version is missing from your xefu files. Add it from the Hacked Xefu Pack, or use the default. |
| "fatal crash intercepted" when starting a game | A Dashlaunch plugin is loaded. Choose **Restart without plugins** after picking the xefu. |
| The console didn't restart by itself | Hold the Guide button and choose Restart Console. The plugin change is already saved. |
| A game still doesn't run on the recommended version | Try other versions from the list. The recommendations come from community testing and can't cover every console or game version. |

## About the recommendations

`XefuList.lua` lists 567 original Xbox games by Title ID, each with a recommended xefu version and the reason. It is built from the ConsoleMods **Original Xbox Games Compatibility List** (October 2026). A game is given a version only when that version runs it at least "in-game" and better than the console's default. Games with a fix in the Hacked Xefu Pack get xefu7 with the Config Loader. Games not on the list are recommended the default.

## Credits

- **Derf:** Xefu Spoof is based on **Xefu Spoofer v5** from the XboxUnity AuroraScripts collection. The xefu backup and switching code and the menu helper are Derf's work, unchanged.
- **jrobiche:** the parental-controls check.
- **Marcus Isdahl / NetDisc360:** the recommendation list in `XefuList.lua`, used under the MIT License (see `XefuList-LICENSE.txt`).
- **ConsoleMods.org contributors:** the Original Xbox compatibility testing the list is built from.
- The **Hacked Xefu Pack** authors, for the xefu builds and game configs.

## Changelog

### 1.0
- First release, based on Xefu Spoofer v5.
- Asks which game you're playing and lists installed original Xbox games by name.
- Recommends the best xefu version for the chosen game, with the reason.
- Restarts without Dashlaunch plugins for original Xbox games and restores them afterwards.
- The parental-controls check no longer stops the script if it can't read its file.
