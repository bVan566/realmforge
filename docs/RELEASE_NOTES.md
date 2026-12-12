# Realmforge release notes

## Unreleased

- Media Player: in the neutral theme the panel is 12 px taller, so the buttons no longer stick out below it.

## 1.0.0-RC2 (release candidate, 2026-12-11)

- **Ironbound theme**: obsidian panels, engraved brass frames and an accent inlay, with six accent presets. Original artwork by Raven Six Creative, CC BY-NC-SA 4.0. Choose it in Realmforge Settings → Themes. On the test PC the artwork raises idle use from about 2 % to about 4 % of one CPU core.
- **Custom accent colour**: Realmforge Settings → Appearance → Custom...
- **"Control Panel" is now "Realmforge Settings"**, so it is not mistaken for the Windows one. In System Controls, the "Suite" button is now "Realmforge" and "Settings" (Windows Settings) is now "Windows".
- Themes can add optional frame, button and header artwork (see [THEMES.md](THEMES.md)). Themes without it look the same as before.

Upgrading from RC1 keeps your settings, layouts, shortcuts and tasks, and your current theme. The known limitations listed under RC1 still apply.

## 1.0.0-RC1 (release candidate, 2026-12-09)

The first complete Realmforge release: the whole functional foundation in one package with the neutral theme. Released publicly as a release candidate for community use and feedback.

### Included

- Control Panel with pages for every module and setting, and a 7-step first-run setup wizard.
- Modules: CPU, Memory, GPU, Network, Storage Manager, Performance Panel, Clock & Date, User Profile, Weather, Media Player, Task Manager (tasks and notes), Notification Panel, Wallpaper Manager, System Controls.
- Application Launcher (up to 3 bars) and Application Library (up to 6 categories) with a shared shortcut editor and automatic icons.
- Themes (Themes page, accent override) and layouts (save, apply, import, export; optionally with theme, wallpaper and work area).
- Optional weather: WeatherAPI.com with the user's own free key; off and silent until chosen, and can be turned off entirely.
- Desktop work area: reserve screen edges per monitor so maximized windows stop beside the modules; Fit to modules; System Controls toggle; automatic recovery when Windows resets it ("Keep it in place"). **Off by default.**
- Backups, restore, per-module and full reset.

### Changes since the development builds

- Version 1.0.0-RC1 throughout; the default theme is named "Neutral".
- Desktop work area recovery: a hidden helper skin puts the reservation back after fullscreen apps or other programs reset it, and re-fits maximized windows.
- After an upgrade, the setup wizard (which Rainmeter opens after every install) says your settings were kept.
- Open-Meteo removed from the weather provider choice: its licence requires a paid commercial plan, private credentials and server-side routing for a free app published by a company, and Realmforge will not buy weather subscriptions or run a proxy. Installs that had chosen Open-Meteo make no further requests and are asked to choose WeatherAPI.com or turn weather off.
- Weather stays off until the user's own WeatherAPI.com key passes Test in the Control Panel or wizard; entering a new key or removing it turns it off again. Wizard step 3 is now "Use WeatherAPI.com" or "Skip weather".
- Licensing finalized (project owner, 2026-12-09): software MIT (`LICENSE`), original theme artwork CC BY-NC-SA 4.0 (`LICENSE-ARTWORK.md`), third-party assets under their own licenses (none bundled), bVan! and Raven Six Creative branding all rights reserved, future custom themes licensed individually. Every skin's `License=` metadata updated; the package now includes `LICENSE.txt` and `LICENSE-ARTWORK.md`.
- Weather module: unused forecast slots no longer widen the window (with 3 forecast days the module could shift 125 px left after a Rainmeter restart).
- Weather disclaimer: the Weather module shows a short "Informational only - not for safety decisions" notice when WeatherAPI.com is the provider; clicking it opens the full disclaimer on the new Control Panel → Weather → Disclaimer tab (release item W-1, agreed with WeatherAPI.com).

### Defaults on a fresh install

- Weather: no provider; no network requests until you choose one.
- Desktop work area: off. Layouts don't save it unless you turn that option on.
- Settings, layouts, shortcuts, tasks and backups live in `%APPDATA%\Rainmeter\Realmforge\` and are kept across upgrades.

### Known limitations

- Desktop work area: Windows resets it when fullscreen apps open or close and when other programs change it (a Windows and Rainmeter behaviour, rainmeter/rainmeter#192). Realmforge restores it about 3 seconds later; maximized windows cover the modules in between. Nothing is kept during Rainmeter's Game Mode. Only Windows taskbars are measured, not other docked toolbars. Turning it off leaves two empty, harmless lines in `Rainmeter.ini`. Turn it off before uninstalling.
- Apply and Restore of the work area reload all Rainmeter skins once.
- CPU and GPU temperatures show "Unavailable".
- Native Windows notifications and calendar integration are not included.
- User or Rainmeter folder names with letters outside Western European alphabets are not supported (the Control Panel detects this; see the user guide for a workaround).
- Tested on one 1920 × 1080 monitor with an integrated Intel GPU and an auto-hidden taskbar. Multi-monitor, discrete GPUs, a visible taskbar, Game Mode and display changes are not yet confirmed.

### Release status

No open blockers. The clean install and upgrade test with Rainmeter's real installer passed on 2026-12-09 (on the development account with Realmforge removed; results in [ACCEPTANCE.md](ACCEPTANCE.md)). Repeating it on a separate Windows account or VM is optional extra assurance.

Weather licensing is settled: WeatherAPI.com is cleared (W-1 disclaimer implemented, W-2 individual-user keys confirmed), and Open-Meteo item O-1 is closed by removing that provider (see Changes). Details: [ENVIRONMENT.md](ENVIRONMENT.md#weather-provider-terms).
