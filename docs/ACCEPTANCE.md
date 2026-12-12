# Milestone 01: integration results and acceptance checklist

## Phase E integration results (2026-12-08, development machine)

Targeted tests only; earlier phases' passing tests were not repeated.

| Check | Result | How it was tested |
|---|---|---|
| Module independence | Pass | Static scan of every module for bangs aimed at another config: the only module-to-module call is Weather → Notification Panel (failure notices). With the panel hidden, Rainmeter logs a warning and nothing else happens. All other cross-references open the Control Panel. |
| Configuration persistence | Pass | Changed a setting and moved a module, then fully quit and restarted Rainmeter: both persisted. Weather provider, key and cache persisted across skin refreshes. |
| Launcher and icon selection | Pass | Bar 1 slot 1: "Next icon" picked a library icon; "From target" extracted a 1.5 KB PNG from explorer.exe into `Icons\`. The shortcut file was restored byte-for-byte afterwards. |
| Scaling | Pass | Global scale 100 % → 125 %: Weather went from 250×194 to 312×242 px at the same position, and back. |
| Monitor positioning | Partly | Only one monitor here (Rainmeter reports 4 identical devices; they are de-duplicated). Multi-monitor placement is a manual test. |
| Layout save and restore | Pass | Saved a layout, moved Clock, restarted Rainmeter, applied the layout: Clock returned to its saved position (1651,43). Test layout deleted. |
| Game Mode compatibility | Pass (equivalent test) | Rainmeter 4.5.28 has no Game Mode bang. Its mechanism (unload skins, restore a Rainmeter layout on exit) was reproduced: all Realmforge configs unloaded, then `!LoadLayout` of a snapshot. All 13 configs returned with no errors, the wizard did not reopen, and weather came back from its cache. Toggling the real Game Mode is a manual test. |
| Setup wizard, all 7 pages | Pass after fixes | Each page opened and inspected. Fixed: step 3 rebuilt for provider choice; clock/date preview showed "04:21 PM" / "December 08" (Windows `#` format flag ignored by Lua). |
| Module counts | Reconciled | Registry 19 = 16 desktop modules + Theme Manager (a Control Panel page) + launcher bars 2 and 3 (shown from the App Launcher page). Modules page lists 17 (all but bars 2–3). Wizard lists 16 (desktop modules). README and docs updated. |
| Packaging | Pass | `tools/build-rmskin.ps1` → `dist\Realmforge_0.1.0.rmskin` (104 files, 148 KB). Footer checked; all 104 files byte-identical to Git; UTF-16 files kept their encoding; no user data inside. The real installer (SkinInstaller) was **not** run here, because it would replace the development junction. |
| First-run activation | Pass (controlled) | With the developer's user folder and `Rainmeter.ini` backed up and set aside, the install's load target (`Setup\Step1.ini`) was loaded on a clean state: user folder and files were created, the wizard opened (now centred), Weather showed "Choose a weather provider" with no request and no cache, "No weather" turned it off and "Skip setup"/"Show all" kept it off, Finish set `RF_FirstRunDone=1`. Everything was restored afterwards (Rainmeter.ini hash identical). |
| Weather providers | Pass (Open-Meteo); error path only (WeatherAPI.com) | Open-Meteo fetch, cache, offline and 1 h / 24 h limits (simulated clock). WeatherAPI.com: no key, invalid key (live 401 → code 2006 message), key test from the Control Panel; key absent from the log. |
| Unicode paths | Limitation kept, now detected | See ARCHITECTURE.md (Text encoding). The Control Panel reports an unsupported folder name instead of failing silently. |

## User acceptance testing (project owner)

### Round 1 (2026-12-08)

Passed on the real machine: uninstalling the development copy, installing `dist\Realmforge_0.1.0.rmskin` with Rainmeter's own installer, and completing the first-run setup wizard. The installer replaced the development junction with a normal skin folder; it matched the repository file for file afterwards.

Three defects were reported and fixed in Hotfix 01:

| Defect | Root cause | Fix | Verified |
|---|---|---|---|
| Clock & Date narrower than the panels it docks with | Default width 200 px; Weather and Task Manager are 250 px | Width 250 px (everything in the skin is laid out relative to `W`, so scaling is unchanged); default position moved to the Weather/Task Manager column (`PosX` 0.835) | Clock, Weather and Task Manager share both edges on the desktop |
| Task Manager empty-state text | The message meter had no width limit and was wider than the 250 px panel, so an empty list widened the window and broke edge snapping | Message removed (generator and skin); `+ Add` and its tooltip kept; panel size no longer depends on content | Empty panel is 250 px and docks flush |
| Battle.net shortcut saved as `C` | `Helper.ps1` returned the picked files as an array; PowerShell unrolls a one-item array into a string, so `$r[0]` was the first character. Every single-file picker was affected: application/file target, custom icon image, avatar, layout import. Icon extraction then failed on `C`, and the launch action was `["C"]` | Return the array intact (`,$d.FileNames`). Editor workflow separated: save first, then validate (missing file/folder reported, never blocks saving), then icon extraction (failure keeps the generic icon with a notice); a new target always starts from the generic icon; Test checks the target before launching; a chosen icon file is checked | Real dialog flow: full path saved and icon extracted. `.lnk` target with icon; missing file and folder messages; icon failure notice; Test refuses a missing target; a `.lnk` in a folder with spaces and parentheses launched with an argument (Notepad opened the file). Protected existing folders (Program Files) are not reported missing |

Follow-up: System Controls widened from 232 to 250 px (button row centred on the width, default column 0.835), so the whole right-hand column shares both edges.

Your existing broken slot (bar 1, slot 5, `Target=C`) was left as it is: choose Battle.net again with **Application...** to repair it.

## Desktop Work Area (2026-12-08, development machine)

One 1920 × 1080 monitor, taskbar auto-hidden (reserves nothing). Work area read with `SystemParametersInfo(SPI_GETWORKAREA)`; window frames with DWM.

| Check | Result |
|---|---|
| Fit to modules on the real layout | left 220 (CPU … Storage), right 250 (Weather, Clock, Task Manager, System Controls), bottom 57 (launcher bar). Pass |
| Apply | work area 220,0 – 1670,1023; only `DesktopWorkAreaType` and `DesktopWorkArea@1` written. Pass |
| Maximized File Explorer | frame 220,0 – 1670,1023, and 0,0 – 1920,1080 after Restore. Pass |
| Single edges | top only 40 → 0,40 – 1920,1080; bottom only 57 → 0,0 – 1920,1023. Pass |
| Size guard | left 600 + right 700 refused ("only 620 px … minimum 768"); nothing changed. Pass |
| Restore (Control Panel and System Controls toggle) | full screen; margins kept; keys cleared. Pass |
| Rainmeter exit / restart | exit gives the full screen back; start re-applies; toggle shows "Reserve: On". Pass |
| All Realmforge skins unloaded | reservation stays (Rainmeter setting); reloading the skins changes nothing. Pass, by design |
| Earlier user work area (`DesktopWorkArea@1=0,0,0,30`) | saved on Apply, written back on Restore (bottom 30 again). Pass after a fix (BOM in Rainmeter.ini) |
| Layout with work area / without | restores 220,0,250,57 / leaves it unchanged. Pass |
| Layout saved at 3840 × 2160 with 700 px margins | monitor skipped with the reason; current reservation kept. Pass after a fix |
| Idle | no helper process left running; the System Controls script has no update loop. Pass |

State left on the machine: reservation **off**, fitted margins (220, 0, 250, 57) saved for monitor 1.

Not tested here (in the checklist below): maximized Chrome, a visible (not auto-hidden) taskbar, Game Mode, resolution or monitor changes, a second monitor.

### Work area stability hotfix (2026-12-08)

| Check | Result |
|---|---|
| Cause: borderless fullscreen window opens / closes | Explorer resets the work area at both. Reproduced |
| Cause: another program announces a work area change | Explorer resets it. Reproduced |
| Not a cause: auto-hide taskbar sliding out, tray icon added, `Environment` broadcast | no reset |
| Keeper after an announced reset | restored in 2.6 s. Pass |
| Keeper, fullscreen window open â†’ closed | restored 3.1 s after each reset; the fullscreen window stayed 1920 Ã— 1080. Pass |
| Borderless *maximized* fullscreen window during a re-apply | unchanged (1920 Ã— 1080). Pass |
| Maximized Chrome (separate test profile) | grows to full screen on the reset, shrinks back to 220,0 â€“ 1670,1023 after the keeper; same after fullscreen in/out. Pass after a fix (quiet re-apply alone did not re-fit windows) |
| Loop guard (forced resets every 4 s) | paused with "Paused 1 min, keeps being reset". Pass |
| Idle | no helper process between resets. Pass |
## Release candidate 1.0.0-RC1 package checks (2026-12-09)

| Check | Result |
|---|---|
| Package | `dist\Realmforge_1.0.0-RC1.rmskin`, 110 entries (109 skin files + RMSKIN.ini), 167 KB; footer valid. Pass |
| Integrity | every file byte-identical to Git; nothing extra, nothing missing. Pass |
| Exclusions | no user data, credentials, weather cache, backups, layouts, logs, probes or wallpapers; only images are the theme icons; no personal names or machine paths (UTF-16 files decoded). Pass |
| RMSKIN.ini | Version 1.0.0-RC1, Rainmeter 4.5.0+, loads Setup\Step1.ini. Pass |
| Fresh-install defaults | RF_FirstRunDone=0, Weather_Provider empty (no requests), WA_On=0, Layout_WorkArea=0, theme Neutral. Pass |
| Settings preservation | all user data is in %APPDATA%\Rainmeter\Realmforge, which the package cannot contain. Pass (static) |
| Upgrade: wizard on an already set-up install | Step 1 shows "Realmforge is already set up and your settings were kept." No log errors. Pass |
| Real installer upgrade over an existing install | not run here (manual item below) |
### WeatherAPI.com disclaimer (W-1), 2026-12-09

Not yet in a rebuilt package: `dist\Realmforge_1.0.0-RC1.rmskin` predates this change and is rebuilt in the final release pass.

| Check | Result |
|---|---|
| Module with WeatherAPI.com selected (no key, so no request) | footer shows "Powered by WeatherAPI.com" and "Informational only - not for safety decisions", both fully visible. Pass |
| Notice click action | `[!ActivateConfig Realmforge\ControlPanel Weather3.ini]`; opens Control Panel → Weather → Disclaimer. Pass |
| Disclaimer tab | full End-User Disclaimer text from WeatherAPI.com's terms (fetched 2026-12-09), data sources, links to both providers' terms; tabs Provider / Display / Disclaimer. Pass |
| Open-Meteo unchanged | module back on Open-Meteo with live data and its CC BY 4.0 footer. Pass |

### Open-Meteo removal, 2026-12-09

Not yet in a rebuilt package. Checked on the development machine, whose saved provider was Open-Meteo (a real upgrade case).

| Check | Result |
|---|---|
| Module after the update | "Open-Meteo is no longer offered; no weather is requested. Choose WeatherAPI.com or turn weather off. Click here." `MeasureWeather` stays disabled (`URL=about:blank`, `Disabled=1`; the script returns before setting a URL). Pass |
| Control Panel → Weather | Provider "Open-Meteo (retired)" with an explanation; choices WeatherAPI.com and Turn off; saved location kept. Pass |
| Setup step 3 | Choices WeatherAPI.com and No weather; same explanation. Pass |
| Disclaimer tab | WeatherAPI.com disclaimer, single data source, one terms button. Pass |
| Source scan | No Open-Meteo request code left in `Skins/` (only the `WX.retired` entry and comments). Pass |

### Final weather configuration, 2026-12-09

Checked on the development machine with a made-up key (removed afterwards; no real key was used).

| Check | Result |
|---|---|
| No key | Module: "API key needed", no request. Pass |
| Key saved, not tested | Module: "Key not tested yet", no request; Control Panel shows "Not tested (ends 0000)". Pass |
| Test with an invalid key | "Key test failed: The API key is not valid..."; key stays untested. Pass |
| Key marked tested | Module sends its request and shows WeatherAPI.com's error for the invalid key (so a valid tested key fetches). Pass |
| Remove | Key deleted from `Credentials.ini`, tested flag back to 0, module asks for a key. Pass |
| Wizard step 3 / Disclaimer tab | "Use WeatherAPI.com" / "Skip weather"; Terms, Docs and Attribution links. Pass |
| Real key, live forecast (the project owner's own key, entered and tested by them) | Test passed (`Weather_KeyOK=1`); module showed the saved location, 59°F sunny, feels like 55°F, humidity 54 %, wind 4 mph, 3-day forecast (60/39, 60/41, 55/41), "Updated 14:29", "Powered by WeatherAPI.com" and the short disclaimer. Key presence checked only, never read. Pass |

### Install and upgrade test, 2026-12-09

Rainmeter 4.5.28's real installer (`SkinInstaller.exe`) on the development machine. This was the same Windows account, with Realmforge removed for the clean case, not a separate account or VM. Everything was backed up first (to a folder outside the repository) and restored afterwards: `Rainmeter.ini` identical to the backup, logging off again, the same 11 modules loaded, user data unchanged.

| Check | Result |
|---|---|
| Clean: setup | All Realmforge configs unloaded; skin folder and user data folder moved aside. |
| Clean: installer | Shows Realmforge 1.0.0-RC1, Raven Six Creative, action "Add". Installed; Rainmeter restarted and opened the wizard (step 1, no "already set up" note). Pass |
| Clean: files | All 109 skin files byte-identical to Git, plus `LICENSE.txt` and `LICENSE-ARTWORK.md`. Pass |
| Clean: user data | New folder with an empty `Settings.inc` and default files; no `Credentials.ini`, no weather cache. Pass |
| Clean: log | Only the two documented first-load "Unable to read file" lines (`Settings.inc`, `Appearance.inc`, created a moment later). Pass |
| Clean: weather | Wizard step 3: provider "Not chosen", location "Not set". After "Skip setup", 13 default modules shown, Weather says "Choose a weather provider", no request, work area off, `RF_FirstRunDone=1`. Pass |
| Defect found | After the Rainmeter restart, the Weather module (3-day forecast) sat 125 px left of its place: hidden day-4/5 meters past the right edge made the window 375 px wide and KeepOnScreen pulled it in. Fixed (commit 02dc6ed: unused slots share the last slot's position); window now 250 px at its saved position. The package was rebuilt before the upgrade test. |
| Upgrade: setup | The developer's real previous install restored (skin, settings, key, layout), Rainmeter restarted, logging on. |
| Upgrade: installer | Action "Backup and replace". Previous skin saved to `Skins\@Backup\Realmforge` (Rainmeter's own backup). Pass |
| Upgrade: files | All skin files identical to Git, license files installed. Pass |
| Upgrade: settings kept | All 29 user files (settings, appearance, tasks, launchers, library, notifications, wallpapers, backups, layouts, `Credentials.ini`) byte-identical before and after (weather cache excluded). Pass |
| Upgrade: behaviour | Same modules loaded; wizard opened with "Realmforge is already set up and your settings were kept"; live weather with the owner's key; Weather module at its saved position after the restart (250 px wide). No log errors. Pass |

### RC2 install and upgrade test, 2026-12-11

Same method as for RC1 (Rainmeter 4.5.28, `SkinInstaller.exe`, development account, everything backed up and restored).

| Check | Result |
|---|---|
| Clean install | Action "Add"; skin files identical to the source; wizard opened; only the two documented first-load log lines. After "Skip setup", 13 default modules shown and weather off. Pass |
| Ironbound from the package | Selected and applied through the Theme Manager functions; all shown modules drew correctly, no log errors. Pass |
| Upgrade from the published RC1 files | Action "Backup and replace"; all 31 user files byte-identical (weather cache excluded); same 11 modules at the same positions; neutral theme kept; no log errors. Pass |
| Defect found | The wizard footer text was cut off after the rename to Realmforge Settings. Shortened, package rebuilt, wizard checked again; the installer runs were not repeated for this text change. |

## Manual acceptance checklist (project owner)

Tick each item on the development machine unless it says otherwise.

### Weather
- [ ] Control Panel → Weather → Provider tab: the two choices (WeatherAPI.com, Turn off); "Sign up", "Docs" and "Terms" open WeatherAPI.com's pages.
- [ ] WeatherAPI.com with your own free key: Enter (masked), Test says the key works, location search, the module shows current conditions and 3 days, footer shows "Powered by WeatherAPI.com".
- [ ] After that test: `Credentials.ini` holds the key; `Settings.inc`, a new backup and an exported layout do not; the key is not in `%APPDATA%\Rainmeter\Rainmeter.log` (if logging is on).
- [ ] Remove the key: the module asks for a key again.
- [ ] Upgrade with Open-Meteo saved (set `Weather_Provider=OpenMeteo` in Settings.inc and refresh): the module says Open-Meteo is no longer offered and requests nothing; choosing WeatherAPI.com works with the saved location.
- [ ] Disconnect from the network, click Refresh: "Offline - data from …" with the full reason in the tooltip; data stays.
- [ ] Turn off: the module hides; Modules → "Show all" does not bring it back.
- [ ] Display tab: units, refresh interval, forecast toggle, scale.

### Setup and packaging
- [ ] On a spare Windows account or a VM (not this development setup): install `dist\Realmforge_1.0.0-RC1.rmskin` with Rainmeter's installer. The wizard opens centred; go through all 7 steps; then repeat with "Skip setup". Then install the same package again over it: settings, layout and shortcuts stay, and the wizard says they were kept.
- [ ] Each wizard page reads well and nothing overlaps at your usual scale.

### Everyday use
- [ ] Each module's right-click menu: settings page, lock, hide.
- [ ] App Launcher: add an app, a folder and a website; "From target" and "Next icon"; right-click a slot on the desktop to edit it.
- [ ] Layouts: save, move things, apply; export and import through the file dialogs (not yet clicked through by hand).
- [ ] Profile avatar and Wallpaper Manager picture pickers (dialogs not yet clicked through by hand).
- [ ] Rainmeter tray menu → Game mode (enable, then disable): Realmforge comes back as it was.

### Desktop work area
- [ ] Work Area page → Fit to modules → Apply. Maximize Chrome and File Explorer: both stop at the module columns and the launcher bar.
- [ ] Click **Reserve: On** in System Controls: maximized windows fill the screen again; click again to re-apply.
- [ ] With the reservation on, play World of Warcraft fullscreen for a few minutes, alt-tab out and quit: within a few seconds of leaving, maximized windows stop at the modules again.
- [ ] ChatGPT voice (microphone) in Chrome with the reservation on: if Chrome grows over the modules it shrinks back within a few seconds.
- [ ] Work Area â†’ Keep it in place â†’ Off, then start a fullscreen app: the reservation is lost and stays lost until Apply.
- [ ] With the taskbar **not** auto-hidden (Windows Settings → Taskbar): Apply; maximized windows stop at the taskbar and at the margins; the taskbar still works (Start, pinned apps, tray).
- [ ] Rainmeter tray menu → Game mode on and off with the reservation on: note whether the reservation stays (expected; UNKNOWN until tested).
- [ ] Change the display resolution with the reservation on, then back: if windows ignore the margins afterwards, Apply restores them.
- [ ] Quit Rainmeter from the tray: maximized windows fill the screen; start it again: the reservation returns.
- [ ] With a second monitor, if available: General → Monitor, then Layouts → Apply default layout.
- [ ] Media with something playing (browser or Spotify): title, artist, artwork, play/pause, mute.
- [ ] A day of normal use: CPU and memory stay near the measured figures (about 0.5 % and 95 MB for everything shown).

## Outstanding before a public release

- Software and artwork licensing: done (MIT / CC BY-NC-SA 4.0, 2026-12-09); see [LICENSE](../LICENSE) and [LICENSE-ARTWORK.md](../LICENSE-ARTWORK.md).
- Weather licensing: done (W-1 and W-2 resolved, O-1 closed by removing Open-Meteo, all 2026-12-09); see [ENVIRONMENT.md](ENVIRONMENT.md#weather-provider-terms).
- Install test with Rainmeter's real installer: done 2026-12-09 (clean install and upgrade on the development account; see "Install and upgrade test" above). Optional extra: repeat on a separate Windows account or VM.
- Discrete GPU, multi-monitor and real Game Mode tests.
- Folder names outside Windows-1252 remain unsupported (detected and explained, with a portable-install workaround).

## Not in Milestone 01

Fantasy artwork, decorative animation, additional themes, native Windows notifications, calendar integration, public distribution.
