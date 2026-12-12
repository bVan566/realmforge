# Realmforge: Architecture (1.0.0-RC1)

## Layers

| Layer | Where | Notes |
|---|---|---|
| Native Rainmeter | measures, meters, bangs, groups, `Rainmeter.ini` | Visibility, position, dragging and locking use Rainmeter's own config state. They are not duplicated. |
| Shared core | `@Resources/Core/`, `@Resources/Scripts/Realmforge.lua` | Defaults, registry, include chain, common context menu, persistence helpers |
| Functional modules | `Skins/Realmforge/<Module>/` | One config per module, so each loads on its own. Modules depend on no other module. Two run Lua: the Notification Panel (`Scripts/Notify.lua`, its history) and Weather (`Scripts/Weather.lua`, provider handling). Weather posts failures to the Notification Panel when it is shown; that is the only module-to-module call (checked in Phase E). |
| Presentation | `@Resources/Themes/<Theme>/` | `Theme.inc` holds tokens (fonts, colors, spacing, image dir). `Styles.inc` holds the meter styles. |

## Include chain (`Core/Core.inc`)

Each layer overrides the ones before it:

1. `Core/Defaults.inc`: shipped defaults
2. `Core/Modules.inc`: module registry
3. `%APPDATA%\Rainmeter\Realmforge\Settings.inc`: user overrides
4. `Themes/<RF_Theme>/Theme.inc`: theme tokens
5. `%APPDATA%\Rainmeter\Realmforge\Appearance.inc`: user overrides of theme tokens
6. `Themes/<RF_Theme>/Styles.inc`: meter styles

## User data and persistence

- User data lives in `#SETTINGSPATH#Realmforge\` (`%APPDATA%\Rainmeter\Realmforge\`), outside the skin folder. Installing or updating the `.rmskin` cannot overwrite it.
- The files are `Settings.inc`, `Appearance.inc`, `Library.inc` (Application Library and Storage folder shortcuts), `Shortcuts\<profile>.inc` (launcher bars), `Tasks.inc` (task lists and notes), `Notifications.inc` (notification history) and `Wallpapers.inc` (wallpaper library). There are also `Backups\`, `Layouts\`, `Icons\` (extracted icons, avatar, media artwork) and `Wallpapers\` (thumbnails). Backups include Tasks and Wallpapers.
- Two private files are read and written only by Lua and are never included by a skin, backed up, put in a layout or packaged: `Credentials.ini` (the user's own weather API key) and `WeatherCache.ini` (last weather data, safe to delete). They are plain UTF-8 text, not UTF-16.
- All user files are written as UTF-16LE with a BOM. That is the encoding Rainmeter's `!WriteKeyValue` uses and reads reliably, and it keeps non-ASCII names and paths intact. The Lua helper decodes both UTF-16 and UTF-8 files.
- Missing files are harmless because the defaults apply. On first open, the Control Panel creates the folder: Lua cannot make directories, so one hidden `cmd /c mkdir` runs through RunCommand, and only when the folder is missing.
- Each override key is written with `!WriteKeyValue`. The affected group then gets `!RefreshGroup`, so changes appear immediately.

### Text encoding and `#` (Phase D findings)

- `Realmforge.lua`, `Notify.lua` and `Weather.lua` must stay **UTF-16LE with a BOM**. The files in `Scripts/Weather/` are ASCII on purpose (read with `io.open` and `loadstring`). `.gitattributes` names each UTF-16 file explicitly. With an ASCII or UTF-8 script file, Rainmeter's Lua bridge exchanges ANSI strings, and non-ASCII text sent through `SKIN:Bang` arrives garbled ("ZoÃ«"). With a UTF-16 script file the bridge uses UTF-8 in both directions. Edit these files with an editor that keeps the encoding.
- Lua's `io.open` always takes ANSI (Windows-1252) paths. `fopen()` converts UTF-8 paths to Windows-1252 first, so paths with accented Latin letters work. Paths with characters outside Windows-1252 cannot be opened from Lua. Rainmeter's Lua has no Unicode file API, and the 8.3 short-path workaround needs an asynchronous helper call and 8.3 names enabled on the volume, so it was not adopted. Instead the Control Panel detects such a user or skin folder and says so (`ansiSafe()` in `Bootstrap`), and the Weather module explains why its scripts could not load. Workaround for users: a portable Rainmeter install in a folder with Latin letters only (see USER_GUIDE.md).
- User text that looks like a variable (`#Name#`) is stored escaped as `#*Name*#` (`esc()` in the script), so it is shown literally and never expands.
- A bang resolves one level of `#*…*#` before it runs. `Set()` and `writeSetting()` therefore double the escape (`bangSafe()`), so escaped text reaches the file unchanged. Files written directly by Lua (shortcuts, tasks, wallpapers) need no doubling.
- Module visibility, position and drag lock stay in `Rainmeter.ini`. The Control Panel reads that file (UTF-16, null bytes stripped) to show module state, so state stays correct when you close a module from Rainmeter's own menu.

## Naming conventions

- The functional core is theme-agnostic. Module IDs, config folders, setting prefixes and the Control Panel use conventional names: Profile, CPU, Memory, GPU, Clock, Weather, Storage, Launcher, Library, Tasks, Media, Network, Performance, SystemControls, Notifications, ThemeManager, Wallpaper. Presentation terms (Minimap, Spellbook and so on) belong only in a theme.
- `Mod_<ID>_Name` is the functional name the Control Panel always shows. `Mod_<ID>_Title` is what the module shows on the desktop. It defaults to the functional name, and a theme can override it in `Theme.inc` without touching IDs, settings or logic.
- Clock and Weather are separate modules with separate settings. A future theme can draw them as one visual component (for example a composite skin that reads both modules' settings), but the identifiers stay separate.

- Global keys have no prefix (`UIScale`, `UIOpacity`, `LockAll`, `Monitor`).
- Module keys are `<Module>_<Key>` (`CPU_Scale`, `CPU_UpdateMs`, `Clock_24h`). Resetting a module removes every override with its prefix.
- Registry keys are `Mod_<Module>_{Name,Title,Config,File,Ready,PosX,PosY}`, plus optional `_Default=0` (not shown by default) and `_Panel=1`.
- A panel module (`_Panel=1`, currently only ThemeManager) lives in the Control Panel instead of on the desktop. Show/hide, defaults and layouts skip it; "showing" it opens its Control Panel page.
- Theme tokens start with `T_`.
- Each module belongs to these groups: `Realmforge`, its category (for example `RF_Monitoring`), and `RF_<Module>`.

## Scaling and positioning

- Each module defines `S=(#UIScale#*#<Module>_Scale#)` and multiplies every coordinate and font size by `#S#`.
- Default positions are fractions of a monitor's work area (`Mod_X_PosX/PosY`). "Apply default layout" moves the shown modules there on the chosen monitor.
- Monitors are counted by distinct screen area. Rainmeter can report inactive or mirrored display devices as extra `@N` indices with identical geometry; on the development machine it reported 4 devices for 1 real screen.

## Control Panel

The on-screen name is **Realmforge Settings** (renamed 2026-12-11; "Control Panel" was mistaken for the Windows one). The code, the config folder `ControlPanel` and these notes keep the internal name Control Panel, so saved window positions and shortcuts still work.

- Each page is a separate `.ini` in `Realmforge\ControlPanel`. Switching pages uses `!ActivateConfig`, so the window keeps its position.
- Shared frame: `@Resources/ControlPanel/Frame.inc` (sidebar, header, footer). Script measures and control styles are in `@Resources/ControlPanel/Controls.inc`, which the setup wizard shares.
- Page files are generated by `tools/gen-controlpanel.ps1`, a dev-only script; the generated files are committed.
- Value labels use inline Lua (`[&MeasureRFScript:Pct('UIScale')]`).
- Changes save as soon as you make them. "Back up now" takes a snapshot. A full reset needs a second click within 5 seconds and always takes a backup first.
- Contextual access: each module's right-click menu opens its settings page (`RF_SettingsPage`), the Control Panel, lock/unlock, or hide.

## Appearance

- Theme selection lists the folders in `@Resources\Themes` that contain a `Theme.inc`. The listing uses an on-demand hidden `dir` through RunCommand, because Lua cannot enumerate folders.
- The Theme Manager page (Themes) lists the same folders. It shows each theme's `T_Name`, `T_Author`, `T_Version` and `T_Description` from its `Theme.inc`, plus `Preview.png` from the theme folder when there is one, and applies the selected theme.
- If the selected theme folder is missing, the Control Panel falls back to `Dev`. Tested by deleting an active theme: modules log missing-file errors for a moment, then the fallback refreshes them and the log is clean.
- Colour overrides (currently the accent colour) are written to `Appearance.inc`, which loads after the theme, so they survive theme changes and updates.
- Dialogs (Control Panel and setup) use the opaque `T_ColDialog` token. Modules use `T_ColPanel`.

## Layouts

- A Realmforge layout records each implemented module's shown/hidden state, position and drag lock, in `<UserDir>\Layouts\<name>.inc` (plain ini).
- Unlike Rainmeter's native layouts, it never unloads your other skins.
- Settings are not part of a layout; backups cover those.
- Layout extras: a saved layout also records the theme and the current wallpaper (with fit) in an `[Extras]` section. They are applied only when "Apply theme and wallpaper with layouts" is on (`Layout_Extras=1`, off by default). A missing theme or wallpaper file is skipped and reported.
- Export… opens a Save dialog and Import… opens an Open dialog, both through the helper (see below). A name collision on import gets a timestamp suffix. "Open folder" opens the Layouts folder.
- Layout entries for modules this version has not built are skipped and reported.
- Optional [WorkArea] section: see Desktop work area.
- Text entry uses one shared InputText measure (`MeasureRFInput`). Lua positions it and records what the text is for.

## First-run setup

- `Realmforge\Setup` has 7 steps (`Step1.ini` to `Step7.ini`) on a shared `@Resources/Setup/Frame.inc`: display, clock, weather, storage, modules, shortcuts, layout.
- Step 3 chooses the weather provider (or no weather), takes the user's own key when the provider needs one, and searches for the location. Step 4 detects drives for the Storage Manager. Step 5 shows or hides each module. Step 6 shows or hides the launcher and opens the shortcut editor.
- "Skip setup" keeps the defaults, shows the available modules and applies the default layout.
- "Finish" sets `RF_FirstRunDone=1`.
- General → "Run setup again" reopens the wizard.
- The `.rmskin` package opens the wizard on install: its `RMSKIN.ini` has `LoadType=Skin` and `Load=Realmforge\Setup\Step1.ini`. `RF_FirstRunDone` is informational; nothing reopens the wizard by itself. Reinstalling or updating opens it again (settings are kept; "Skip setup" closes it).
- A new config opens at 0,0, so the wizard centres itself on the primary work area when it is there (`MeasureSetupCentre` in the frame).
- On a brand-new install the first load logs two "Unable to read file" errors for `Settings.inc` and `Appearance.inc`: the includes run before the script creates the files, then the skin refreshes. Harmless.

## Shortcuts (Application Launcher, Application Library, Storage folders)

One shortcut schema and one editor serve all three. The Launcher bars, the Library categories and the Storage Manager's folder buttons all read the same store and are edited by the same Control Panel rows and Lua functions.

- Each shortcut is a set of keys with a prefix:
  - `Bar<b>_<s>_`: launcher bar b (1 to 3), slot s (1 to 12)
  - `Lib_<c>_<i>_`: library category c (1 to 6), item i (1 to 12)
  - `Fold_1_<i>_`: storage folder button i (1 to 4)
- The fields are `Name`, `Type` (`empty`, `app`, `file`, `folder` or `url`), `Target`, `Args`, `Icon`, `Tip`, `On`, plus a precomputed `Action` bang.
  - Modules only read `Action`, so they need no Lua and no per-type logic.
  - Apps, files and URLs run as `["target" "args"]`. Folders open with `explorer.exe`.
  - An empty slot's action opens the editor on that slot: it writes `UI_Edit=<kind>:<group>:<item>`, which the Control Panel reads once when it opens.
- Load order is set in `Core/Shortcuts.inc`:
  1. `Core/ShortcutDefaults.inc`, the shipped defaults. These are machine-independent: system executables on PATH, `shell:` folders, `ms-settings:` and public URLs. They are generated by `tools/gen-modules.ps1`.
  2. The active launcher profile, `Shortcuts\<Launcher_Profile>.inc`.
  3. `Library.inc`.
- Lua writes shortcut keys straight into the user file (`iniSet`) instead of using `!WriteKeyValue`, so targets and arguments containing quotes never pass through bang parsing.
- Profiles: "Save as…" copies the current bar file under a new name. "Next" switches `Launcher_Profile`.
- Setting a target runs four separate steps, in this order (Hotfix 01):
  1. **Save:** the target is written at once with the type's generic icon (`app`, `file`, `folder`, `web`), so the shortcut works even if later steps fail.
  2. **Validate** (`targetProblem()`): an absolute path that does not exist is reported ("Saved, but the file was not found"); it does not block saving. Bare names (`calc.exe`, `ms-settings:`) and paths Lua cannot open are not checked; Windows resolves them at launch.
  3. **Icon:** extraction through the helper. If it fails, the generic icon stays and the status says so.
  4. **Launch:** modules run the stored `Action`. "Test" in the editor validates first and explains why a target cannot launch.
  - `.exe`, `.lnk`, `.bat`, `.cmd` and `.msc` targets are stored as chosen (`.lnk` files are not dereferenced) and launched by Windows. Changing the icon never touches the target or arguments.
- Icons:
  - Auto: extracts the target's own icon to `Icons\` through the helper.
  - Next: cycles the theme's neutral placeholder icons.
  - Image…: picks a PNG, JPG or ICO file (checked to exist).
- Test: validates the target, then runs the shortcut's action from the Control Panel.
- Helper file pickers must return the selection as an array (`return ,$d.FileNames`). Without the comma PowerShell unrolls a one-item array into a string and `$r[0]` is its first character; this caused the "Battle.net saved as `C`" defect.

## Helper (`@Resources/Helpers/Helper.ps1`)

Rainmeter and its Lua sandbox cannot show file dialogs, extract icons or list drives. A small PowerShell script covers these few on-demand jobs (`-Mode`):

- `open`, `folder`, `save`: file and folder dialogs
- `icon`: icon extraction
- `avatar`: pick a picture and save a 128 px square copy
- `wallpapers`: pick several pictures and write 320×180 thumbnails; `thumb` makes one thumbnail
- `drives`, `gpu`: detection
- `media`: read the current Windows media session (read-only; see Media Player)
- `sleep`
- `workarea`: measure the taskbar and the Realmforge skin windows, and reset the Windows work area (see Desktop work area)

How it works:

- It runs only when you press the button that needs it, through the RunCommand measure (`MeasureRFHelper`) in hidden mode, and exits right away. Nothing stays resident, so idle cost is zero.
- It writes its result to stdout as UTF-8, and Lua's `HelperDone()` handles it. The output is the result, `~cancel`, or `~error <message>`. Empty output means PowerShell did not run at all.
- Arguments are always double-quoted. A trailing backslash is doubled.

Requirements:

- It needs Windows PowerShell 5.1, which ships with Windows 10 and 11, plus .NET's System.Windows.Forms and System.Drawing. Nothing has to be installed or redistributed.
- It runs with `-ExecutionPolicy Bypass` for that process only; no system policy is changed.
- If PowerShell is blocked by policy, a button that needs the helper reports "The helper could not run. PowerShell may be blocked by policy" and changes nothing. Typed values, defaults and everything else still work. The Media Player then shows "Media details are unavailable" for the system player; its play, next and previous keys still work.

## System Controls

Lock and the Settings and Task Manager buttons act immediately. Sleep, Sign out, Restart and Shut down open a confirmation overlay with Yes and Cancel.

- Restart, shutdown and sign out use `shutdown.exe`.
- Sleep uses the helper's `SetSuspendState`, because `rundll32 powrprof` hibernates on systems that have hibernation enabled.

## Desktop work area

Files: `Scripts/WorkArea.lua` (all logic, plain ASCII), `Scripts/WorkAreaSC.lua` (the System Controls header toggle), `ControlPanel/WorkArea.ini` (generated), helper mode `workarea`.

Native behaviour, measured on Rainmeter 4.5.28 (the manual does not state it):

- `[Rainmeter] DesktopWorkAreaType=1` makes `DesktopWorkArea@N` four margins (left, top, right, bottom) from the **screen** edges of monitor N. There is no bang; Rainmeter applies the keys at start and on `!RefreshApp`.
- Rainmeter puts back the work area it found when it **exits**. Clearing the keys and refreshing does **not** undo a reservation, and Rainmeter does not re-assert its area if something else changes it.

How Realmforge uses it:

- **Apply:** the helper (`-Mode workarea -Name restore`) resets every monitor to the Windows default (screen minus taskbar) and reports each monitor's taskbar reservation and the Realmforge windows. Lua validates the margins, writes `DesktopWorkAreaType=1` and `DesktopWorkArea@N=<taskbar + margin>` with `!WriteKeyValue` (no other Rainmeter.ini key is touched), then runs `!RefreshApp`.
- **Restore:** the same helper reset, then the keys are cleared (or set back to the user's earlier values, `WA_Prior`), then `!RefreshApp` so Rainmeter forgets them too.
- **Monitor association:** Rainmeter's `@N` numbering. Helper monitors are matched to `@N` by screen rectangle. Margins are stored per `@N` with the resolution they were applied at.
- **Validation:** at least 40% of each dimension (minimum 640 × 400) must stay free. Checked on Apply, again with the freshly measured taskbar, and on layout load. A refused change writes nothing; a monitor refused during a layout load keeps its current margins.
- **Fit to modules:** from the helper's real window rectangles (scaling included). A visible Realmforge module (not the Control Panel or setup) within 12 px of an edge of the monitor's Windows work area counts for that edge; one touching a side counts for the side unless it spans half the width. The margin is the deepest such module. The result is written to the margin fields, not applied.
- **Layouts:** a `[WorkArea]` section (`On`, `Monitors`, `M<N>`, `M<N>Res`) is written only while `Layout_WorkArea=1`. Loading a layout with the section applies it (validated); a layout without it leaves the work area alone.
- **System Controls:** `MeasureWAScript` runs only at load and on click; `MeasureWAHelper` runs PowerShell only while applying or restoring. With no margins set, or when a change is refused, the toggle opens the Control Panel page instead.

### Keeping the reservation (stability hotfix)

Root cause (measured 2026-12-08, Rainmeter 4.5.28, Windows 11; see rainmeter/rainmeter#192, closed by the maintainers as Windows behaviour): **Windows (Explorer) resets the work area to screen-minus-taskbar** when a fullscreen window opens and again when it closes, and whenever any program sets the work area with `SPIF_SENDCHANGE` (announces it). Rainmeter logs "System: Work area changed" and updates its `#WORKAREAâ€¦@N#` variables but never re-applies `DesktopWorkArea`. Realmforge's own state was intact in every case. Chrome does not ignore a valid reservation: when the reset arrives, Windows re-fits maximized windows to the full screen (a non-maximized Chrome keeps its size until it is maximized again). Two further resets were seen during normal Chrome use with no fullscreen window; their source was not identified (taskbar auto-hide, tray icons and `Environment` broadcasts were tested and ruled out).

Fix: `WorkAreaKeeper\WorkAreaKeeper.ini`, a hidden skin (`Update=1000`, `!Hide` on load), loaded while `WA_On=1` and `WA_Maintainâ‰ 0` and unloaded by Restore / Keep off. `Scripts/WorkAreaKeeper.lua` compares `#WORKAREAâ€¦@N#` with the expected rectangle (monitor âˆ’ stored taskbar âˆ’ applied margins) each second: a string comparison, no process. After 2 seconds lost, it re-reads `WA_On`/`WA_Maintain` from Settings.inc (manual off always wins) and runs `Helper.ps1 -Mode workarea -Name reapply` once. The helper sets the area **without** `SPIF_SENDCHANGE` (announcing it would make Explorer reset it again, measured), sends `WM_SETTINGCHANGE` only to Rainmeter's `RainmeterSystem "System"` window, and re-fits visible maximized windows that have a title bar and were fitted to the replaced area or to the Windows default (borderless/fullscreen windows are never touched). After an Apply, the keeper runs the same pass once (`WA_Refit`) so windows already maximized shrink to the new area.

- Monitors at a resolution other than `WA_<N>_Res` are skipped until it returns (games that change resolution).
- Loop guard: more than 4 re-applies in 30 s or 8 in 5 min pauses the keeper 60 s, doubling to 10 min, with `WA_KeepNote` shown on the page.
- Cost: one Lua string comparison per second while the reservation is on; one PowerShell run (~2 s, mostly C# compile) per actual reset; no persistent process. Measured restore time ~3 s after a reset.

Limitations:

- `!WriteKeyValue` cannot delete keys, so after Restore `DesktopWorkAreaType=` and `DesktopWorkArea@N=` stay as empty lines in Rainmeter.ini (harmless: empty means unset).
- `!RefreshApp` reloads every skin, including non-Realmforge ones, once per Apply or Restore.
- The reservation belongs to Rainmeter, not to the skins: unloading Realmforge skins keeps it; quitting Rainmeter removes it. Uninstalling Realmforge while it is on leaves the keys in Rainmeter.ini (documented in the User Guide).
- Only Windows taskbars (`Shell_TrayWnd`, `Shell_SecondaryTrayWnd`) are measured. Other app bars are not added to the margins.
- Moving the taskbar or changing resolution resets the Windows work area; the keeper restores it once the resolution matches the applied one. Display-change behaviour was not tested on hardware (UNKNOWN).
- While the reservation is lost (about 3 s per reset) maximized windows briefly cover the modules, then shrink back. Rainmeter Game Mode unloads all skins, the keeper included, so nothing is kept during Game Mode; it catches up when Game Mode ends.
- A program that sets the work area quietly (without announcing it) is not noticed: Rainmeter's variables only update on the announcement.
## User Profile

- Shows the display name (falls back to the Windows user name), an avatar (falls back to the theme's `user.png`), the computer name and uptime. Each line can be hidden. The account line is off by default.
- Avatar "Browse…" uses the helper's `avatar` mode, which saves a 128 px square copy to `Icons\`, so moving or deleting the original picture doesn't break it.

## Weather

Provider-neutral since Phase E. Everything specific to a weather service is in `@Resources/Scripts/Weather/`; the module and the theme never see it.

| File | Role |
|---|---|
| `Weather/Weather.ini` | Renders only `Wx_*` variables (temperature, condition, icon key, forecast slots, status, attribution). Holds one WebParser (`MeasureWeather`) that fetches the raw response; its URL is set by the script. |
| `Scripts/Weather.lua` | Provider-neutral logic (UTF-16): reads settings, key and cache, sets the request URL, parses through the provider, renders, caches, applies age limits once a minute. |
| `Scripts/Weather/Core.lua` | Shared by the module and the Control Panel (ASCII): file helpers, a small JSON decoder, `WX.date` (Windows `%#` formats), provider loader, cache limits. |
| `Scripts/Weather/WeatherAPI.lua` | One file per provider, same contract (documented at the top of `Core.lua`). Open-Meteo was removed on 2026-12-09 (licence; see ENVIRONMENT.md). Each provider file holds: URLs, error mapping, forecast and search parsing to normalised fields, attribution, links, `needsKey`, `maxDays`. |

- **Adding a provider:** add `Weather/<Id>.lua` implementing the contract, add `<Id>` to `WX.ids` in `Core.lua`, add a button on the Weather page and setup step 3 in `tools/gen-controlpanel.ps1`. Nothing else changes.
- **Provider choice:** `Weather_Provider` is empty on a new install (`WeatherAPI` or `Off`; a saved `OpenMeteo`, listed in `WX.retired`, makes no request and asks the user to choose again). Until it is set, the module says "Choose a weather provider" and makes no request. `Off` hides the module, and "Skip setup" / "Show all" do not re-show it.
- **API keys:** stored only in `<UserDir>\Credentials.ini` (plain text, `<Provider>_Key=`), written and read by Lua. It is not in the include chain, `Settings.inc`, backups (explicit file list), layouts (positions only) or the package (`tools/build-rmskin.ps1` packages tracked files only). Entry is masked (`Password=1`). The WebParser measure must never get `Debug=`, which would log the URL. Verified: a test key appeared 0 times in the Rainmeter log, including on fetch errors. The Control Panel shows only the last 4 characters.
- **Tested key required:** `Weather_KeyOK` (Settings.inc, not a secret) is set to 1 when Test succeeds and back to 0 when a key is entered or removed. Until it is 1 the module makes no forecast request and says "Key not tested yet".
- **Key test:** the Weather page's "Test" sends one `current.json` request through `MeasureWxTest` and maps the provider's error code to a message (WeatherAPI.com still returns its JSON body on HTTP 401/403, so the code is readable).
- **Cache:** `<UserDir>\WeatherCache.ini` keeps the last successful *normalised* data (not the raw response) with its time, tagged with provider, coordinates and units so a settings change never shows the wrong data. Current conditions are shown up to 60 minutes old and the forecast up to 24 hours (`WX.CURRENT_MAX`, `WX.FORECAST_MAX`, the WeatherAPI.com terms' limits, applied to every provider). Status lines: "Updated 4:12 PM", "Saved data from 4:12 PM. Updating...", "Offline - data from 4:12 PM" (full error in the tooltip), "Not updated since ...". Older data is hidden with an explanation.
- **Errors:** connection errors, unreadable responses and provider errors (invalid key, quota, unknown place) show a plain message, keep cached data within the limits, and post to the Notification Panel. If the panel is hidden, Rainmeter only logs a warning.
- **Attribution:** two footer lines from the provider file. WeatherAPI.com: "Powered by WeatherAPI.com" (link) and the short disclaimer "Informational only - not for safety decisions", which opens the full disclaimer on the Control Panel's Weather > Disclaimer tab (`notePage`; see [ENVIRONMENT.md](ENVIRONMENT.md)). Place search shows the provider's credit.
- **Forecast:** up to 5 days by provider (`maxDays`); WeatherAPI.com free plan 3 days; the slots spread across the width for the number of days available.
- Units: `auto` follows the Windows region setting (`iMeasure`); otherwise Fahrenheit or Celsius. Wind follows the temperature unit (mph or km/h).
- Control Panel: Weather has three tabs, Provider (provider, links, key, location), Display (units, refresh, forecast, scale) and Disclaimer (full weather disclaimer, data source, terms link).
## Media Player

- Player "System" works with any app that reports to the Windows media overlay (browsers, Spotify, Media Player and so on). Play/pause, next and previous are sent with the native MediaKey plugin. Track, artist, album and artwork come from the helper's read-only `media` mode, which runs every `Media_PollSec` seconds (default 60; 0 = only after pressing a button) and right after each button press. Each read is a short-lived PowerShell process.
- The other players (AIMP, CD Art Display, iTunes, Winamp, Windows Media Player) use Rainmeter's NowPlaying plugin and need no helper.
- Status messages make clear why nothing shows: no supported player running, no app playing, details unavailable (the read failed or PowerShell is blocked), or still looking.
- System volume and mute use Win7AudioPlugin: click or scroll the bar, click the speaker to mute.

## Task Manager (tasks and notes)

- Up to 3 task lists of up to 12 tasks, plus up to 6 notes, all in `Tasks.inc`. No account and no cloud.
- On the module: tick a task to complete it (written straight to the file, no refresh), right-click a row to edit it in the Control Panel. Overdue tasks show their date in the warning colour; completed tasks are dimmed.
- The Control Panel creates, edits, reorders and deletes tasks and notes, renames and adds lists, and clears completed tasks. Due dates accept `2026-12-31`, `12/31`, `12/31/2026`, `today`, `tomorrow` or `+3`.
- Shipped empty slots come from `Core/TaskDefaults.inc` (generated by `tools/gen-modules.ps1`). Calendar integration is deferred.

## Performance Panel

- One panel with CPU, memory, GPU, free space on the Storage Manager's first drive, and network, plus an optional CPU/memory graph. Each reading can be hidden, and a hidden reading's measure is disabled.
- It uses the same native sources as the individual monitors. It is meant to replace them, not to run beside them, so it is off by default.

## Notification Panel

- Suite-generated notifications only: CPU above a threshold for N seconds, memory likewise, low free space on the system drive, and weather fetch failures. Thresholds and each alert's on/off switch are on the Notifications page. An optional sound uses `!Play`.
- `Scripts/Notify.lua` keeps up to 10 entries in `Notifications.inc`. A repeat of an undismissed alert with the same key is not posted again. Rows dismiss individually or all at once; the Control Panel shows the history and can clear it.
- Native Windows notifications are deferred: reading them needs a persistent listener process or invasive access.

## Wallpaper Manager

- A library of up to 12 pictures (`Wallpapers.inc`, thumbnails in `Wallpapers\`). Add pictures through the helper's multi-select dialog, or add the current Windows wallpaper. Removing an entry never deletes the picture.
- Applying uses Rainmeter's native `!SetWallpaper` with a fit (Fill, Fit, Stretch, Center, Tile, Span). Rainmeter hands Windows a converted copy (`%APPDATA%\Rainmeter\Wallpaper.bmp`), so Windows Settings then shows that file. Realmforge remembers the source picture in `Wallpaper_Current`, and "Add current" resolves the copy back to it.
- "Windows background settings" opens the system page for slideshow, Spotlight and solid colour, which stay Windows features. No download service is used.

## Rainmeter pitfalls found in Phase D

- **Regex substitutions that can match an empty string must not replace it with an empty string.** `Substitute="^[^|]*$":"` on an empty value sends Rainmeter 4.5 into an endless loop at 100 % of one core; the process stops responding. Use `+` instead of `*` (an empty value is already empty).
- **WebParser does not fetch when `DynamicVariables=1` and its URL contains a section variable** (`[Measure]`). No error is logged; it simply never runs. Build the URL in an action with `!SetOption`, then enable the measure.
- RunCommand output ends with a line break, and PCRE's `$` matches before it, so a value parsed from it carried a hidden CR/LF into an image path. Strip `[\r\n]+` first.

## Rainmeter and Lua pitfalls found in Phase E

- Lua's `os.date` does not support the Windows `#` flag that Rainmeter Time measures use (`%#I` = hour without a leading zero); it silently printed "I:09". Use `winDate()` (Control Panel) or `WX.date()` (weather).
- In the PowerShell generator, `($p += A + B)` where A is a function call passes `+ B` to A as arguments. Wrap each helper call in parentheses.
- Rainmeter 4.5.28 has no Game Mode bang. Game Mode unloads skins and restores a Rainmeter layout on exit; the equivalent test (unload every Realmforge config, then `!LoadLayout`) restored all 13 configs with no errors and did not reopen the wizard.

## Packaging

- `tools/build-rmskin.ps1` builds `dist\Realmforge_<version>.rmskin` from the files Git tracks under `Skins/Realmforge` (as checked out, so UTF-16 files stay UTF-16). Nothing from the user data folder can be included. The script warns about uncommitted changes and publishes nothing.
- Format: a ZIP with `RMSKIN.ini` and `Skins\Realmforge\...`, followed by a 16-byte footer (archive size as uint64, a flags byte 0, `RMSKIN\0`).

## Adding a module

1. Add `Mod_<Name>_*` entries to `Core/Modules.inc`, and add its defaults to `Core/Defaults.inc`.
2. Create `Skins/Realmforge/<Name>/<Name>.ini`. In `[Variables]`:
   - include `#@#Core\Core.inc`
   - set `RF_ModuleTitle`, `RF_SettingsPage` and `S`
   - include `#@#Core\ModuleCommon.inc`
3. Use theme styles only. Never hardcode colors, fonts or images.
4. Set `Mod_<Name>_Ready=1`, then add its settings page in `tools/gen-controlpanel.ps1`.
