# Dependencies and third-party attribution

## Required

| Dependency | Used for | Notes |
|---|---|---|
| [Rainmeter](https://www.rainmeter.net/) 4.5 or later | Runs the skins | Free, GPL-2.0. Not bundled; users install it. Tested with 4.5.28. |
| Rainmeter's built-in plugins and measures | Monitoring, launching, input, media | RunCommand, UsageMonitor, InputText, Win7AudioPlugin, NowPlaying, MediaKey, SysInfo, WebParser and the native measures all ship with Rainmeter. **No third-party plugins are bundled.** |
| Windows PowerShell 5.1 and .NET Framework | `Helper.ps1`: file and folder dialogs, icon extraction, thumbnails, drive and GPU detection, media session info, sleep, desktop work area | Included with Windows 10 and 11. Runs only on demand and exits. |
| Windows 10 or 11 | | |

## Optional

| Service or app | When | Notes |
|---|---|---|
| [WeatherAPI.com](https://www.weatherapi.com/) | Only if the user chooses it and enters their own key | Each user's own free account. The module shows "Powered by WeatherAPI.com" with a link and a short disclaimer; the full disclaimer required by their terms is on Control Panel → Weather → Disclaimer. |
| CPU temperature apps (Core Temp and similar) | Not used yet | Temperatures show "Unavailable" in this release. |

## Included assets

- **Icons** (`@Resources\Themes\Dev\Icons\`): simple geometric glyphs drawn by Realmforge's own script (`tools/gen-dev-icons.ps1`). No third-party artwork.
- **Fonts**: none bundled. The neutral theme uses Segoe UI and Consolas, which ship with Windows.
- **Wallpapers and images**: none bundled. The Wallpaper Manager only uses pictures the user adds.

## License compatibility (checked 2026-12-09)

Realmforge's licenses: software MIT, original theme artwork CC BY-NC-SA 4.0, branding all rights reserved (see `LICENSE`, `LICENSE-ARTWORK.md`). Checked against everything Realmforge uses or ships:

- **Bundled third-party files: none.** Every packaged file is Realmforge's own: skins and scripts (MIT), the neutral theme's icons, drawn by Realmforge's own script (CC BY-NC-SA 4.0 as artwork; the script itself is MIT), and the Ironbound theme's original artwork (CC BY-NC-SA 4.0; confirmed as Raven Six Creative's own by the project owner, 2026-12-11).
- **Rainmeter (GPL-2.0) and its built-in plugins:** not bundled or modified. Skins are configuration and scripts run by Rainmeter, which is how Rainmeter skins are normally distributed. No conflict.
- **Windows components (PowerShell, .NET, Segoe UI, Consolas):** used from the user's Windows installation, not redistributed. No conflict.
- **WeatherAPI.com:** a service each user accesses with their own key; no data or key is distributed, and attribution and the disclaimer are shown as their terms require. No conflict.

No third-party licensing conflict found.

Trademarks (Rainmeter, Windows, WeatherAPI.com and the names of applications a user adds to a launcher) belong to their owners. Realmforge is not affiliated with or endorsed by them.
