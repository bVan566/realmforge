# Realmforge

A modular desktop suite for [Rainmeter](https://www.rainmeter.net/) by **Raven Six Creative**. One package gives you system monitors, a clock, weather, an app launcher and library, media controls, tasks and notes, and more, all configured from one Realmforge Settings window with no file editing.

<p align="center">
  <a href="docs/media/realmforge-neutral.jpg"><img src="docs/media/realmforge-neutral.jpg" width="900" alt="Every Realmforge module in the default neutral theme: CPU, memory, GPU, network, storage, application library, performance panel, user profile, notifications, media player, wallpaper manager, clock, weather, tasks, system controls and two application launcher bars"></a>
  <br><em>Every module in the default neutral theme. Names shown are placeholders.</em>
</p>

<p align="center">
  <a href="docs/media/realmforge-ironbound.jpg"><img src="docs/media/realmforge-ironbound.jpg" width="900" alt="Realmforge with the Ironbound theme: CPU, memory, GPU, network and storage monitors on the left; clock, weather, tasks and system controls on the right; the application launcher bar along the bottom, all in engraved brass frames with red headers"></a>
  <br><em>The Ironbound theme. Click for full size. The wallpaper is not included.</em>
</p>

<p align="center">
  <a href="docs/media/realmforge-modules.jpg"><img src="docs/media/realmforge-modules.jpg" width="900" alt="Every Realmforge module in the Ironbound theme: CPU, memory, GPU, network, storage, application library, performance panel, user profile, notifications, media player, wallpaper manager, clock, weather, tasks, system controls and two application launcher bars"></a>
  <br><em>Every module, in the Ironbound theme. Names shown are placeholders.</em>
</p>

Realmforge is free community software. There are no subscriptions, advertising or paid features.

> **Release candidate 1.0.0-RC2**, available for community use and feedback. See the [release notes](docs/RELEASE_NOTES.md) for what is included and known limitations.

## Features

- **Realmforge Settings**: every setting on one window, with descriptions. No `.ini` editing.
- **First-run setup wizard**: monitor and scale, clock, weather, modules and layout. Every step can be skipped.
- **System monitoring**: CPU, memory, GPU, network, storage and a combined performance panel.
- **Clock & date**, **user profile**, **system controls** (lock, sleep, sign out, restart and shut down, each confirmed).
- **Application Launcher** (up to 3 bars) and **Application Library** (up to 6 categories), with a shared shortcut editor.
- **Media player** for whatever app is playing, **tasks and notes**, **notification panel**, **wallpaper manager**.
- **Weather** (optional): WeatherAPI.com with your own free key, set up from Realmforge Settings. Off until your key passes Test, and can stay off.
- **Themes and layouts**: save and apply layouts, import and export them, and switch themes. Includes a clean neutral theme and Ironbound (engraved brass and obsidian).
- **Desktop work area** (optional, off by default): reserve screen edges so maximized windows stop beside your modules, with automatic recovery when Windows resets it.
- **Backups and recovery**: back up, restore, reset one module or everything.

## Requirements

- Windows 10 or 11
- Rainmeter 4.5 or later (tested with 4.5.28)
- Windows PowerShell 5.1 (included with Windows), used briefly for file dialogs, icon extraction and a few system queries

## Install

1. Install Rainmeter from [rainmeter.net](https://www.rainmeter.net/).
2. Double-click `Realmforge_1.0.0-RC2.rmskin` and choose **Install**.
3. The setup wizard opens. Follow it, or choose **Skip setup** to keep the defaults.

**Upgrading:** install the new package over the old one. Your settings, layouts, shortcuts, tasks and backups live in `%APPDATA%\Rainmeter\Realmforge\` and are kept. The wizard opens after the install and says your settings were kept; just close it.

## Documentation

- [User guide](docs/USER_GUIDE.md): setup, configuration, weather, desktop work area, troubleshooting
- [Theme development](docs/THEMES.md)
- [Release notes and known limitations](docs/RELEASE_NOTES.md)
- [Dependencies and third-party attribution](docs/THIRD_PARTY.md)
- [Architecture](docs/ARCHITECTURE.md) (for contributors)

## Privacy

- Realmforge makes no weather requests until you enter your own WeatherAPI.com key and it passes Test. Then your computer talks to WeatherAPI.com directly. Raven Six Creative runs no server and collects nothing.
- A weather API key you enter is stored only on your computer and is never written to settings, backups, exported layouts or logs.

## License

Realmforge is free community software from Raven Six Creative.

| Part | License |
|---|---|
| Software: skins, scripts, theme settings files, tools, documentation | [MIT](LICENSE) |
| Original theme artwork (the neutral theme's icons and the Ironbound theme) | [CC BY-NC-SA 4.0](LICENSE-ARTWORK.md) |
| Third-party assets | Their own original licenses ([docs/THIRD_PARTY.md](docs/THIRD_PARTY.md)); none are bundled in this release |
| bVan! and Raven Six Creative names, logos and branding | All rights reserved |
| Future custom themes | Licensed individually (license file in each theme's folder) |

The installed skin carries the same files as `LICENSE.txt` and `LICENSE-ARTWORK.md`.

## Developing

The skin lives in `Skins/Realmforge`. Junction it into your Rainmeter skins folder:

```powershell
New-Item -ItemType Junction -Path "$([Environment]::GetFolderPath('MyDocuments'))\Rainmeter\Skins\Realmforge" -Target "$PWD\Skins\Realmforge"
```

Then load `Realmforge\ControlPanel\General.ini` from Rainmeter's Manage window. Realmforge Settings and setup pages are generated: edit `tools/gen-controlpanel.ps1` and re-run it.

Build the package (local only):

```powershell
.\tools\build-rmskin.ps1
```

Test results and the manual checklist are in [docs/ACCEPTANCE.md](docs/ACCEPTANCE.md); the test environment and provider terms are in [docs/ENVIRONMENT.md](docs/ENVIRONMENT.md).
