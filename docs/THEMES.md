# Theme development

A Realmforge theme changes how the suite looks: colours, fonts, sizes, icons and module titles. It never changes what modules do. Modules contain no colours, fonts or image paths of their own; they read everything from the active theme.

## Where themes live

Each theme is a folder in `Skins\Realmforge\@Resources\Themes\`. The **Themes** page in Realmforge Settings lists every folder that contains a `Theme.inc`. The default theme, "Neutral", lives in the folder `Dev` (the folder name is kept for compatibility with existing settings).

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
  - surfaces: `T_ColPanel` (modules), `T_ColDialog` (Realmforge Settings and setup, keep it opaque), `T_ColHeader`, `T_ColBorder`, `T_ColSlot`, `T_ColButton`, `T_ColButtonHover`, `T_ColNavSel`
  - text: `T_ColText`, `T_ColTextDim`, `T_ColTextOff`
  - states: `T_ColAccent`, `T_ColGood`, `T_ColWarn`, `T_ColBad`
  - charts: `T_ColBarBack`, `T_ColBarCPU`, `T_ColBarMem`, `T_ColBarGPU`, `T_ColBarDisk`, `T_ColNetIn`, `T_ColNetOut`
- **Spacing** (unscaled pixels): `T_Pad`, `T_HeaderH`, `T_BarH`. Realmforge multiplies them by the user's scale.
- **Module titles** (optional): `Mod_<ID>_Title=<name>` renames what a module shows on the desktop, for example `Mod_Clock_Title=Timekeeper`. IDs are listed in `Core\Modules.inc`; never change the IDs.

### Optional art layers

A theme can draw artwork on top of the token colours. Each layer is off unless the theme sets `T_Art=1` and names the images, and every token has a default in `Core\Defaults.inc`, so a theme that ignores them looks exactly as before. Ironbound is the worked example. Image paths are usually built from the theme's own `T_ImgDir`.

- **Panel frame** (`Core\ThemeArt.inc`, included by every module's `[MeterFrame]`): `T_FrameImg` cut into nine pieces with `T_FrameCropTL` … `T_FrameCropBR` (`X,Y,W,H` in image pixels). `T_FrameC` is the corner size; corners and edges scale with the module scale, so they keep their proportions at 150% and 200%. The centre is `T_FrameImgC` (cropped by `T_FrameCropC`) and/or the flat fill `T_FrameFillC`. If the art's centre is one colour, use the fill: a stretched image costs much more to redraw.
- **Header inlay**: `T_HeadImg` cropped by `T_HeadCrop`, tinted with the accent, drawn between the top corners. `T_HeadInset` moves header text inwards to clear the corners. `T_FootInset` lifts footer lines that sit on a module's bottom edge. `T_ColHeadOn` colours "on" text in a header (empty means the accent).
- **Centred headers**: `T_HeadCenter=1` centres module titles (also set `StringAlign=CenterCenter` in `StyleTitle`) and moves what sits on the right of a header into the body: the CPU, GPU and Memory percentages go to the end of the bar row, Weather's Refresh to the status line, Tasks' "+ Add" to the tab row, and the Notifications count and buttons, Media's player name and System Controls' work-area toggle to a footer line. System Controls, Notifications and Media grow by one footer line (16–18 px) for it.
- **Storage folder row**: `T_FolderRowLift` (px) raises the row; `T_FolderRowCenter=1` centres it horizontally.
- **Bars**: `T_BarTrackImg` and `T_BarFillImg`, stretched with `T_BarTrackMargins` / `T_BarFillMargins` (Rainmeter `ScaleMargins`). The fill is tinted with the accent and clipped to the value; zero shows no fill. Set the plain bar colours (`T_ColBarCPU` and so on, and `StyleBar`) to `0,0,0,0` so only the art shows.
- **Buttons and slots**: `T_ButtonImg` (a 28 px housing behind icon buttons), `T_ButtonAccImg` (a tinted inlay shown on hover), `T_SlotImg` (launcher and library slots), `T_PortraitImg` (58 px frame over the 50 px profile picture). Click areas do not change.
- **Launcher housing**: `T_LauncherImg` with `T_LauncherMargins`, used for horizontal bars of two or more slots; one-slot and vertical bars use the panel frame.
- **Tabs**: `T_SelImg` cropped by `T_SelCrop`, tinted with the accent, over `T_ColNavSel`.
- **Accent presets**: `T_Accents=Name|R,G,B,A|Name|R,G,B,A|…` replaces the built-in list that the Appearance page's **Next** button cycles through. **Custom...** takes any colour as `#RRGGBB` or `R,G,B`.

Tint (`ImageTint`) only suits grayscale art; never tint metal, text, status colours or user icons. Rainmeter cannot read SVG; use PNG.

## Styles.inc

Meter styles the modules refer to: `StyleFrame`, `StyleHeader`, `StyleTitle`, `StyleText`, `StyleTextDim`, `StyleValue`, `StyleBig`, `StyleBar`, `StyleButton`, `StyleSlot`, `StyleTab`, `StyleLibIcon`, `StyleLibLabel`, `StyleIconBtn`, `StyleGraph`. A theme must define all of them. Build them from the tokens rather than repeating values, so a user's accent override still applies.

## Icons

The `Icons\` folder holds the PNG icons the modules use. Keep every file name the neutral theme has (for example `power.png`, `settings.png`, `wx_rain.png`); a missing icon shows as empty. Icons are drawn at small sizes and scaled, so use square images (the neutral set is 48 × 48) with transparent backgrounds.

## Testing a theme

1. Put the folder in `@Resources\Themes\` and choose it on the Themes page in Realmforge Settings.
2. Check every module at 100% and 200% scale, Realmforge Settings and the setup wizard.
3. Change the accent colour on the Appearance page: it should show everywhere the theme uses the accent.

If the chosen theme folder is missing (for example after uninstalling it), Realmforge falls back to the neutral theme automatically.

## Sharing a theme

A theme is a plain folder. Mention the Realmforge version you tested with in `T_Version` or `T_Description`, and credit any third-party fonts or artwork you include, following their licences.

Each custom theme is licensed individually: put a license file (for example `LICENSE.txt`) in the theme's folder saying how its artwork may be used. The neutral theme's icons are CC BY-NC-SA 4.0 (`LICENSE-ARTWORK.md`); a theme that adapts them must keep that license for the adapted icons. Theme settings files copied from the neutral theme are MIT, so you may reuse them freely. The bVan! and Raven Six Creative names and logos may not be used in your theme.
