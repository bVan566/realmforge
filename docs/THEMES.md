# Theme development

A Realmforge theme changes how the suite looks: colours, fonts, sizes, icons and module titles. It never changes what modules do. Modules contain no colours, fonts or image paths of their own; they read everything from the active theme.

## Where themes live

Each theme is a folder in `Skins\Realmforge\@Resources\Themes\`. The Control Panel's **Themes** page lists every folder that contains a `Theme.inc`. The default theme, "Neutral", lives in the folder `Dev` (the folder name is kept for compatibility with existing settings).

```
Themes\
  MyTheme\
    Theme.inc      required: tokens (variables)
    Styles.inc     required: meter styles
    Icons\         the icon set (PNG)
    Preview.png    optional: shown on the Themes page
```

The easiest start is to copy `Dev` to a new folder and change it.

## Load order

Every skin includes, in this order (later files win):

1. `Core\Defaults.inc`: shipped defaults
2. `Core\Modules.inc`: module registry
3. the user's `Settings.inc`
4. `Themes\<theme>\Theme.inc`
5. the user's `Appearance.inc` (for example the accent colour override)
6. `Themes\<theme>\Styles.inc`

So a user's accent override always beats the theme, and the theme can override module titles and defaults.

## Theme.inc

A `[Variables]` section with these tokens. Keep every name the neutral theme defines: modules use all of them.

- **Identity** (shown on the Themes page): `T_Name`, `T_Author`, `T_Version`, `T_Description`.
- **Fonts**: `T_Font`, `T_FontMono`, sizes `T_SizeTitle`, `T_SizeText`, `T_SizeSmall`, `T_SizeBig`. Prefer fonts that ship with Windows. Rainmeter loads bundled fonts only from `Skins\Realmforge\@Resources\Fonts\`, so a theme that bundles a font must put it there.
- **Colours** (`R,G,B,A`):
  - surfaces: `T_ColPanel` (modules), `T_ColDialog` (Control Panel and setup, keep it opaque), `T_ColHeader`, `T_ColBorder`, `T_ColSlot`, `T_ColButton`, `T_ColButtonHover`, `T_ColNavSel`
  - text: `T_ColText`, `T_ColTextDim`, `T_ColTextOff`
  - states: `T_ColAccent`, `T_ColGood`, `T_ColWarn`, `T_ColBad`
  - charts: `T_ColBarBack`, `T_ColBarCPU`, `T_ColBarMem`, `T_ColBarGPU`, `T_ColBarDisk`, `T_ColNetIn`, `T_ColNetOut`
- **Spacing** (unscaled pixels): `T_Pad`, `T_HeaderH`, `T_BarH`. Realmforge multiplies them by the user's scale.
- **Module titles** (optional): `Mod_<ID>_Title=<name>` renames what a module shows on the desktop, for example `Mod_Clock_Title=Timekeeper`. IDs are listed in `Core\Modules.inc`; never change the IDs.

## Styles.inc

Meter styles the modules refer to: `StyleFrame`, `StyleHeader`, `StyleTitle`, `StyleText`, `StyleTextDim`, `StyleValue`, `StyleBig`, `StyleBar`, `StyleButton`, `StyleSlot`, `StyleTab`, `StyleLibIcon`, `StyleLibLabel`, `StyleIconBtn`, `StyleGraph`. A theme must define all of them. Build them from the tokens rather than repeating values, so a user's accent override still applies.

## Icons

The `Icons\` folder holds the PNG icons the modules use. Keep every file name the neutral theme has (for example `power.png`, `settings.png`, `wx_rain.png`); a missing icon shows as empty. Icons are drawn at small sizes and scaled, so use square images (the neutral set is 48 × 48) with transparent backgrounds.

## Testing a theme

1. Put the folder in `@Resources\Themes\` and choose it on the Control Panel's Themes page.
2. Check every module at 100% and 200% scale, the Control Panel and the setup wizard.
3. Change the accent colour on the Appearance page: it should show everywhere the theme uses the accent.

If the chosen theme folder is missing (for example after uninstalling it), Realmforge falls back to the neutral theme automatically.

## Sharing a theme

A theme is a plain folder. Mention the Realmforge version you tested with in `T_Version` or `T_Description`, and credit any third-party fonts or artwork you include, following their licences.

Each custom theme is licensed individually: put a license file (for example `LICENSE.txt`) in the theme's folder saying how its artwork may be used. The neutral theme's icons are CC BY-NC-SA 4.0 (`LICENSE-ARTWORK.md`); a theme that adapts them must keep that license for the adapted icons. Theme settings files copied from the neutral theme are MIT, so you may reuse them freely. The bVan! and Raven Six Creative names and logos may not be used in your theme.
