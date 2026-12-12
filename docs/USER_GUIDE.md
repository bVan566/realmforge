# Realmforge user guide (1.0.0-RC1)

This guide covers setup and the parts that need a decision from you. Everything else is on the Realmforge Settings pages, and every page says what its settings do.

## Install

1. Install Rainmeter 4.5 or later from rainmeter.net.
2. Double-click `Realmforge_<version>.rmskin` and choose Install.
3. The setup wizard opens (below).

Your settings live in `%APPDATA%\Rainmeter\Realmforge\`, outside the skin folder, so installing or updating Realmforge never overwrites them.

**Upgrading:** install the new package over the old one. Rainmeter opens the setup wizard after every install; if you have set up Realmforge before, its first page says your settings were kept and you can simply close it.

## First-run setup

The wizard has 7 short steps. Every change applies immediately, every step can be skipped, and **Skip setup** keeps the defaults and shows the default modules.

1. **Display**: the monitor Realmforge uses and the interface scale.
2. **Clock**: how the clock shows the time.
3. **Weather**: set up WeatherAPI.com with your own free key, or skip weather (see Weather below). No weather is requested until your key passes Test.
4. **Storage drives**: which drives the Storage Manager shows.
5. **Modules**: which modules to show.
6. **Application shortcuts**: your first launcher shortcuts.
7. **Layout**: place the modules in their default positions, then **Finish**.

You can change all of it later in Realmforge Settings. General → **Run setup again** reopens the wizard.

## Everyday use and customization

Open **Realmforge Settings** with the **Realmforge** button in the System Controls module, from any module's right-click menu, or from Rainmeter's Manage window (`Realmforge\ControlPanel`). The pages on the left cover each area:

- **General**: monitor, scale, opacity, lock positions, default layout, run setup again.
- **Modules**: show, hide, lock or reset each module. Drag modules to place them (unless positions are locked).
- One page per module (Clock & Date, Weather, System Monitoring, Storage, Media, Tasks & Notes, Notifications, Profile, Wallpaper): what each shows and its size.
- **App Launcher** and **App Library**: add, edit, reorder and remove shortcuts. **Browse** picks a program, file or folder; its icon is extracted automatically.
- **Themes** and **Appearance**: the theme and an accent colour override.
- **Layouts**: save the current arrangement under a name, apply, import or export layouts. Options decide whether a layout also brings its theme, wallpaper and desktop work area.
- **Work Area**: see Desktop work area below.
- **Advanced**: backups, restore and resets (see Troubleshooting).

## Weather

Realmforge does not provide weather data itself. You choose a weather service, and your computer asks that service directly. Nothing is requested until you choose. Raven Six Creative does not run a server, does not share an API key and does not pay for weather requests.

Open **Realmforge Settings → Weather** (or step 3 of the wizard) and choose one of these.

### Upgrading from a build that used Open-Meteo

Open-Meteo is no longer offered: its licence does not cover a free app published by a company unless the company buys a commercial plan. If you had chosen it, Realmforge stops requesting weather after the upgrade, and the module asks you to choose again. Choose WeatherAPI.com (below) or turn weather off. Your location is kept.

### WeatherAPI.com (your own free key)

1. Click **Sign up** to open WeatherAPI.com and create a free account. The free plan allows 100,000 requests a month and needs no credit card. New accounts start with a short trial of a bigger plan and then move to Free automatically.
2. Copy your API key from your WeatherAPI.com account page.
3. In Realmforge, click **Enter...** next to "Your API key", paste the key and press Enter. Typing is masked.
4. Click **Test**. "The key works" turns the weather on. Otherwise the message says what is wrong (for example an invalid key or a used-up monthly quota). The module requests no weather until the key passes Test; it shows "Key not tested yet" meanwhile.
5. Search for your location (below).

- The free plan shows today plus 2 days.
- **Your key is personal.** WeatherAPI.com's terms forbid sharing it. Realmforge keeps it only on your computer, in `%APPDATA%\Rainmeter\Realmforge\Credentials.ini`. It is never written to your settings, backups, exported layouts or the Rainmeter log. Don't send that file to anyone. To replace the key, click **Enter...** again and then **Test**. **Remove** deletes the key from your computer.
- The module shows "Powered by WeatherAPI.com" and a short "Informational only" notice. Click the notice (or open Realmforge Settings → Weather → **Disclaimer**) to read the full weather disclaimer. The Disclaimer tab also links to WeatherAPI.com's terms, documentation and attribution guidance.

### No weather

Choose **Turn off** (Realmforge Settings) or **Skip weather** (wizard). Realmforge makes no weather requests and hides the Weather module. "Skip setup" and "Show all" will not bring it back. Choose WeatherAPI.com to turn it on again.

### Location, units and updates

- **Search...**: type a city or postal code and press Enter, then click a result. Search uses WeatherAPI.com and needs your key first.
- **Display** tab: units (automatic from your Windows region, Fahrenheit or Celsius), refresh interval (each refresh is one request), forecast on/off, and size.
- **Update now** or **Refresh** on the module fetches immediately.

### When the weather service can't be reached

The module keeps showing the last update with its time ("Offline - data from 4:12 PM"; hover for the full reason). Current conditions stay visible for up to 1 hour and the forecast for up to 24 hours, then they are hidden until the next successful update. If the Notification Panel is shown, it also gets a notice.

## Desktop work area (keep maximized windows clear of your modules)

Realmforge Settings → **Work Area**. It is off on a fresh install.

1. Choose the monitor (Next) and set how many pixels to reserve on each edge: use - and + (10 px steps) or Edit to type a value. **Fit to modules** measures the modules docked to each edge of that monitor and fills in the margins for you; you can still adjust them.
2. Press **Apply** (or Toggle). Rainmeter reloads its skins once, then maximized windows stop at the margins. The preview shows the reserved space (accent colour), the taskbar (grey) and what is left for applications.
3. To give the space back, press **Restore Windows work area**, or click **Reserve: On** in the System Controls header. Your margins are kept for next time; Toggle or **Reserve: Off** applies them again.

Good to know:

- Margins count from the inside edge of the taskbar, so the taskbar keeps its own space. An auto-hidden taskbar reserves nothing.
- Margins that would leave less than 40% of the screen's width or height (or less than 640 × 400) for applications are refused.
- The reservation stays on after a restart. **Quitting Rainmeter always gives the space back to Windows.**
- Layouts → Options → "Save the desktop work area with layouts": layouts saved while this is on restore the margins when applied (checked against the monitors connected now); other layouts leave the work area as it is.
- If you set a work area in Rainmeter yourself before, Realmforge remembers it and puts it back when you restore.
- **Keep it in place** (on by default): Windows resets the work area whenever a fullscreen app (a game, a fullscreen video) opens or closes, and whenever another program changes it. Rainmeter does not put it back by itself. While Keep is on, Realmforge notices within a second or two and restores the reservation about 3 seconds later; maximized windows that grew over your modules shrink back. If something keeps resetting it, the page shows "Paused â€¦ keeps being reset" and Realmforge tries again later. Turn Keep off if you prefer to press Apply yourself.
- Fullscreen games are left alone: a game's own window is never resized, and a game that changes the screen resolution is waited out until the resolution is back.
- Windows you have sized or placed yourself are not affected.
- **Before uninstalling Realmforge**, turn the reservation off. If you forget, quit and restart Rainmeter after removing the `DesktopWorkArea…` lines from `%APPDATA%\Rainmeter\Rainmeter.ini`, or just quit Rainmeter: the space returns as soon as it exits.
## Troubleshooting and recovery

- **A module looks wrong or a setting got lost:** Realmforge Settings → Modules → **Reset** next to that module restores its defaults.
- **Undo a lot of changes:** Advanced → **Restore latest backup**. Realmforge backs up before resets; **Back up** makes one now. Backups are in `%APPDATA%\Rainmeter\Realmforge\Backups\`.
- **Start over:** Advanced → **Reset entire suite** (click twice to confirm). It backs up first, then restores every default. Your weather key is kept.
- **Modules disappeared or are off-screen:** General → Monitor (choose the right one), then General → **Apply default layout**.
- **Maximized windows cover the modules:** Work Area → make sure the reservation is On and Keep it in place is On; press **Apply** to re-apply it now.
- **Maximized windows don't fill the screen after removing Realmforge:** quit Rainmeter, or remove the `DesktopWorkArea…` lines from `%APPDATA%\Rainmeter\Rainmeter.ini`.
- **Weather says Offline or shows an error:** hover the message for the reason; Realmforge Settings → Weather → **Test** checks a WeatherAPI.com key. Deleting `WeatherCache.ini` from the Realmforge folder is safe.
- **"Unsupported folder name":** see Known limitations below.
- **Something else:** Rainmeter's tray icon → About → Log (turn logging on in Rainmeter's settings first) shows errors. Include it when you report a problem; it never contains your weather key.

## Uninstall

1. Realmforge Settings → Work Area → if the reservation is On, press **Restore Windows work area**.
2. In Rainmeter's Manage window, unload the Realmforge skins, then delete the `Realmforge` folder from your Rainmeter Skins folder.
3. To remove your settings too, delete `%APPDATA%\Rainmeter\Realmforge\`.

## Known limitations

- **Folder names with non-Latin letters.** If your Windows user name, or the folder where Rainmeter keeps its skins, contains letters outside Western European alphabets (for example Cyrillic, Greek, Chinese or Japanese), Realmforge Settings cannot read or write its files and says "Unsupported folder name". This is a limitation of Rainmeter's Lua scripting. Workaround: install Rainmeter as a portable copy in a folder like `C:\Rainmeter` (Latin letters only) and install Realmforge there. Text you type, such as names, tasks and notes, can use any language.
- Weather from WeatherAPI.com has only been tested with an invalid key so far.
- Native Windows notifications and calendar integration are not included.
- CPU and GPU temperatures show "Unavailable": Windows has no built-in sensor access, and the plugins that read them need separate apps.
- Only one monitor and an integrated Intel GPU have been tested. Discrete GPUs and multi-monitor setups should work but are unconfirmed.
- Desktop work area: after Windows resets it, maximized windows cover the modules for about 3 seconds before Realmforge puts the reservation back. Rainmeter's Game Mode unloads all skins, so nothing is kept during Game Mode.
