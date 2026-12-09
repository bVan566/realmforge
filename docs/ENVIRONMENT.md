# Development environment and measurements

## Environment (inspected 2026-12-08)

- Windows 11 Home 10.0.26300
- Rainmeter 4.5.28.3936 (64-bit), skins folder in the user's Documents (Rainmeter default)
- Bundled plugins: ActionTimer, AdvancedCPU, AudioLevel, CoreTemp, FileView, FolderInfo, InputText, iTunes, PerfMon, Ping, Power, Quote, ResMon, RunCommand, SpeedFan, UsageMonitor, Win7Audio, WindowMessage
- CPU: Intel Core i5-1155G7 (8 logical processors). One physical monitor, which Rainmeter reports as 4 identical display devices.
- Dev setup: the repo's `Skins\Realmforge` is junctioned into the Rainmeter skins folder.

## Validation status of planned providers

| Feature | Status |
|---|---|
| CPU temperature | Not yet validated. The CoreTemp plugin needs the Core Temp app running. HWiNFO and LibreHardwareMonitor need external apps too. The module shows "Unavailable" until a provider is detected. |
| GPU usage / VRAM | Validated with UsageMonitor (`Alias=GPU`) on Intel Iris Xe. Usage is the 3D engine only. Dedicated memory reads 0 and shared memory about 600 to 800 MB, as expected for an iGPU. The adapter name comes from the helper's detection (CIM). Total VRAM isn't reported for this iGPU. Discrete GPUs: UNKNOWN, not tested. |
| GPU temperature | Not available natively. The module shows "Unavailable". |
| Network | Validated: native NetIn/NetOut with `Interface=Best`, and SysInfo for connectivity and adapter name. |
| Storage | Validated: native FreeDiskSpace. Drive detection through the helper found C: and D:. |
| Weather, Open-Meteo | Validated: forecast and geocoding through the native WebParser plugin, via the provider adapter (Phase E). Search works for postal codes (10001 → New York) and accented names (Paris, Île-de-France Region). |
| Weather, WeatherAPI.com | Error path validated live with an invalid test key: HTTP 401 body `{"error":{"code":2006,...}}` reaches the script and shows "The API key is not valid". The key never appeared in the Rainmeter log. **Success path with a real key: UNKNOWN, not tested** (no account was created; it is on the manual acceptance checklist). |
| Media, system player | Validated with no session playing: the helper reports "none" and the module says "No app is playing media." Track details, artwork and play state while an app is playing: UNKNOWN, not yet observed. Keys go through the native MediaKey plugin. |
| Media, NowPlaying players | Not tested. The plugin supports AIMP, CD Art Display, iTunes, Winamp and legacy Windows Media Player; none is installed here. |
| System volume | Validated with Win7AudioPlugin (read 46 %). Mute was not toggled during testing. |
| Profile | Validated: SysInfo `USER_NAME` and `COMPUTER_NAME`, native Uptime measure. |

## Weather provider terms

Licensing decision (project owner, 2026-12-09): software MIT, original theme artwork CC BY-NC-SA 4.0, third-party assets under their own licenses, bVan! and Raven Six Creative branding all rights reserved, future custom themes licensed individually. See `LICENSE`, `LICENSE-ARTWORK.md` and the compatibility check in [THIRD_PARTY.md](THIRD_PARTY.md).

Distribution decision (project owner, 2026-12-08): Realmforge will be a free community project from Raven Six Creative (GitHub, Reddit, DeviantArt), with no subscriptions, advertising or paid features. Raven Six Creative will not buy API plans, run a weather proxy or pay for users' requests. Each user's requests go straight from their computer to the provider they choose.

**Weather licensing is a public-release acceptance requirement.** A user acknowledgment does not replace compliance. Before any public release, the open items below must be closed and the terms re-checked, because both providers can change them at any time.

### Open-Meteo: removed from the provider choice (2026-12-09)

- **Their response to release item O-1** (received 2026-12-09, as reported by the project owner): a free application published by a commercial entity requires a commercial API licence. Their commercial arrangement also requires confidential credentials and server-side request routing.
- **Decision (project owner, 2026-12-09):** Realmforge will not buy a weather subscription or run a weather proxy, so the Open-Meteo commercial service is not pursued. Open-Meteo is removed from the publicly distributed provider choice. **O-1 is closed** by this decision.
- Implementation: `OpenMeteo.lua` is removed from the skin and `OpenMeteo` from `WX.ids`; `WX.retired` in `Core.lua` names it so an existing saved choice is handled. An install that had chosen Open-Meteo makes **no** weather requests after upgrading: the module says Open-Meteo is no longer offered and asks the user to choose WeatherAPI.com or turn weather off; the Control Panel shows "Open-Meteo (retired)". The saved location is kept; old cached Open-Meteo data is never shown (the cache is tagged by provider). The provider-neutral architecture is unchanged, and the adapter remains in Git history (commit 39e098b and earlier).
- Recommended: keep their original message with the project records.
### WeatherAPI.com (checked 2026-12-08 on weatherapi.com: pricing, terms, docs)

- Each user creates their own free account and key (signup: https://www.weatherapi.com/signup.aspx). Free plan: 100,000 calls a month, 3-day forecast, no credit card. New accounts start with a 7-day Business trial, then move to Free.
- Keys must not be shared, transferred or published. Realmforge ships no key and stores the user's key only on their computer.
- Free users must credit WeatherAPI.com: the module shows "Powered by WeatherAPI.com" with a link whenever this provider is active (the only place its data is shown).
- **End-User Disclaimer Obligation** (terms checked 2026-12-09, https://www.weatherapi.com/terms): users must be shown a clear disclaimer that the data is for general information only, may be inaccurate for their location or time, must not be the sole basis for safety-critical decisions, and that official services should be consulted. Realmforge shows a short notice on the module ("Informational only - not for safety decisions", with the gist in its tooltip); clicking it opens Control Panel → Weather → **Disclaimer**, which shows WeatherAPI.com's disclaimer text word for word (generated from `tools/gen-controlpanel.ps1`, page `Weather3.ini`).
- **Release item W-1: RESOLVED (2026-12-09)**, implemented as above.

**Written confirmation from WeatherAPI.com support (received 2026-12-09, as reported by the project owner):**
- Commercial and non-commercial use is permitted on all plans, including Free.
- A short, visible disclaimer on the weather widget, with easy access to the full disclaimer through the Control Panel, is acceptable.
- "Powered by WeatherAPI.com" is sufficient attribution on the Free plan.
- API keys must remain confidential and must not be included in the repository or default configuration. (Realmforge ships no key; a user's key lives only in their own `Credentials.ini`, excluded from Git, settings, backups, layouts, logs and the package.)
- Recommended: keep the original message with the project records.

Other WeatherAPI.com terms:
- Caching: current conditions at most 60 minutes, forecasts at most 24 hours. Enforced in `Core.lua`.
- **Release item W-2: RESOLVED (2026-12-09).** The terms speak of one key per "online or mobile application/service". The project owner confirmed on 2026-12-09 that WeatherAPI.com has verified Realmforge's arrangement (each user creates and enters their own key). Keep that confirmation with the project records.
- Data must not be resold. A data processing agreement applies to account holders (the user, not Raven Six Creative).

## Performance measurements

| Date | Loaded | Window | Rainmeter CPU (whole machine) | Working set / private |
|---|---|---|---|---|
| 2026-12-08 | CPU, Memory, Clock & Date (then named Minimap) (1 s updates); Control Panel closed; no other skins | 60 s idle | 0.029 % | 41.0 MB / 11.1 MB |

| 2026-12-08 | Phase C default set: CPU, Memory, Clock & Date, GPU (1 s), Network (2 s), Storage (60 s), System Controls, Launcher bar 1. Control Panel closed. Measured right after a Rainmeter restart. | 60 s idle | 0.26 % | 74.8 MB / 55.3 MB |
| 2026-12-08 | Same set plus the Application Library, after a long test session with many refreshes and no restart | 60 s idle | 0.28–0.31 % | 98–100 MB / 70–72 MB |

| 2026-12-08 | Phase D default set: the Phase C set plus User Profile, Weather, Media Player, Task Manager, Notification Panel. Control Panel closed. Right after a Rainmeter restart. | 60 s idle | 0.39–0.46 % | 85.6–86.8 MB / 62.5–65.6 MB |
| 2026-12-08 | Every functional module shown (18 desktop modules, including Library, launcher bars 2–3, Performance Panel, Wallpaper Manager) | 60 s idle | 0.48–0.52 % | 94.3–94.6 MB / 67.9–69.5 MB |
| 2026-12-08 | Phase D default set after visiting all 20 Control Panel pages, 5 media reads and a weather update | 30 s idle | 0.34 % | 91.0 MB / 70.2 MB |
| 2026-12-08 | Phase D default set after 20, 40 and 60 `!RefreshApp` | 30–60 s idle | 0.47–0.59 % | 92.3–92.9 MB / 70.7–73.9 MB (no upward trend) |
| 2026-12-08 | Phase E: the developer's 13 shown configs, provider-neutral Weather (Open-Meteo), after a long test session | 60 s idle | 0.47 % | 84.9 MB / 66.8 MB |

Phase D notes:

- One-minute CPU samples vary by about ±0.1 percentage points between identical runs. Treat differences below that as noise.
- Media was the largest single cost (about 0.2 points) before two fixes: the helper-output parse measures now update only when the helper finishes (`UpdateDivider=-1`), and the default track-details refresh went from 15 s to 60 s. After the fixes Media costs about 0.07 points.
- The system-player media read is a short PowerShell process that takes about 0.5 s and 0.5 s of CPU per read (measured 3 times). It is outside the Rainmeter process, so the table above does not include it. At the 60 s default that is about 0.1 % of this 8-thread machine. Set the interval to "Only when used" to remove it.
- The Notification Panel costs nothing measurable (0.55 % with it, 0.54 % without). Rainmeter cannot share measures between skins, so it has its own native CPU and memory measures (1 s) and checks free disk space once a minute. The Performance Panel does the same for its readings and disables the measure behind any reading you hide.

Before Realmforge loaded, Rainmeter used about 38.5 MB working set with no active skins.

The figures above are the whole Rainmeter process.
- With the default set, Realmforge stays within its targets (about 1 % CPU and 100 MB).
- Memory grows with repeated skin refreshes during development. A normal session refreshes rarely.
- The Library adds almost nothing on top, because it is mostly static images with `Update=-1`.
- The helper starts only when a button needs it, so no helper process runs at idle.
