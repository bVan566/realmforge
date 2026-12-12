# Theme art specification

For UI designers producing artwork for a Realmforge theme. The first custom theme is **Ironbound**: a clean, flat, smoked-glass MMORPG interface with thin dwarven-forged metallic trim and restrained geometric ornament.

This document describes Realmforge **1.0.0-RC1** as it is built. It was measured from the module source (`Skins\Realmforge\<Module>\*.ini`, `@Resources\Themes\Dev\`) and the Rainmeter 4.5 manual. Each capability is marked:

- **Supported**: works today by changing only the theme folder.
- **Enhancement**: needs a change to Realmforge's presentation layer (module or style files) before artwork of that kind can be used.
- **Untested**: should work by Rainmeter's rules, but no shipped theme does it yet. Prototype it before producing a full asset set.

All dimensions are pixels at **100% scale** unless stated otherwise. For theme file mechanics (tokens, load order, testing), see [THEMES.md](THEMES.md).

---

## 1. Module dimensions

### 1.1 How every module is built

Every desktop module except the launcher bars follows the same skeleton, drawn in this order (back to front):

| Layer | Meter | Geometry | Theme control |
|---|---|---|---|
| Panel | `MeterFrame` | X 0, Y 0, W = module width, H = module height | `StyleFrame` |
| Header strip | `MeterHeader` | X 0, Y 0, W = module width, H = `T_HeaderH` (20) | `StyleHeader` |
| Title | `MeterTitle` | X = `T_Pad` (8), vertically centred in the header (Y 10), left-aligned | `StyleTitle` |
| Header extras | varies | right-aligned at X = width − 8, centred in the header | `StyleTitle` / `StyleText` |
| Content | varies | starts at Y = 20 to 28, inset 8 left and right | the styles in §2.3 |

The current layout tokens are: `T_Pad` = 8 (side inset), `T_HeaderH` = 20 (header height) and `T_BarH` = 8 (resource bar thickness). A theme may change all three. Most content positions, however, are fixed offsets in the modules (for example "Y 30"). Making `T_HeaderH` much taller than 20 therefore overlaps content: leave it between 18 and 24.

The panel and header are plain rectangles with no gap between them: the header sits on top of the panel's top edge. There is no separate border meter. Today the "frame" is just the panel fill.

### 1.2 Scaling

- The effective scale is **S = global interface scale × module scale**. Each setting ranges from 50% to 250% in steps of 10%, so S runs from 0.25 to 6.25. Typical use is 100% to 200%.
- Every position, size and font size in the module is multiplied by S, so a module keeps its proportions at every scale.
- Rainmeter does not apply Windows display scaling to skins. Realmforge's own scale setting is the only DPI mechanism.

### 1.3 Module dimension reference

W × H at 100% scale with default settings. "Fixed" means the size never changes. "Dynamic" means it depends on settings and gives the formula.

| Module (ID) | Default W × H | Sizing | Range of H (W is fixed) | Content area below header |
|---|---|---|---|---|
| CPU Monitor (`CPU`) | 220 × 66 | Fixed | — | 220 × 46 |
| Memory Monitor (`Memory`) | 220 × 66 | Fixed | — | 220 × 46 |
| GPU Monitor (`GPU`) | 220 × 94 | Fixed | — | 220 × 74 |
| Network Monitor (`Network`) | 220 × 116 | Fixed | — | 220 × 96 |
| Storage Manager (`Storage`) | 220 × 98 | Dynamic: H = 68 + 30 × drives | 98 (1 drive) to 248 (6 drives) | 220 × (H − 20) |
| Clock & Date (`Clock`) | 250 × 78 | Fixed | — | 250 × 58 |
| Weather (`Weather`) | 250 × 194 | Dynamic: H = 136 + 58 if the forecast is shown | 136 (no forecast) / 194 | 250 × (H − 20) |
| Task Manager (`Tasks`) | 250 × 234 | Dynamic: H = 54 + 18 × rows | 126 (4 rows) to 270 (12 rows); default 10 rows | 250 × (H − 20) |
| System Controls (`SystemControls`) | 250 × 132 | Fixed | — | 250 × 112 |
| Notification Panel (`Notifications`) | 260 × 128 | Fixed (5 rows) | — | 260 × 108 |
| Performance Panel (`Performance`) | 240 × 174 | Dynamic: H = 30 + 20 × rows shown + 44 if the graph is shown | 50 (1 row, no graph) to 174 (5 rows + graph) | 240 × (H − 20) |
| User Profile (`Profile`) | 230 × 88 | Dynamic: see §1.4 | 56 to 104 | 230 × (H − 20) |
| Media Player (`Media`) | 270 × 130 | Fixed | — | 270 × 110 |
| Wallpaper Manager (`Wallpaper`) | 240 × 188 | Fixed | — | 240 × 168 |
| Application Library (`Library`) | 324 × 252 | Fixed | — | 324 × 232 |
| Application Launcher bars (`Launcher`, `Launcher2`, `Launcher3`) | 310 × 44 (horizontal, 8 slots) | Dynamic: see §1.4 | 44 × 44 (1 slot) to 462 × 44 (12 slots); vertical bars swap W and H | **No header** |
| Realmforge Settings (dialog, not a desktop module) | 660 × 470 | Fixed | — | 32 px header; opaque |
| Setup wizard (dialog) | 600 × 380 | Fixed | — | 32 px header; opaque |

The desktop work-area keeper (`WorkAreaKeeper`) has no visible artwork.

**Shared widths are deliberate.** The defaults form docking columns:

- 220 px: CPU, Memory, GPU, Network and Storage stack into a monitoring column.
- 250 px: Clock, Weather, Tasks and System Controls stack into a right-hand column.

Frame artwork must not change these widths; see §4.1.

### 1.4 Internal layout per module (100% scale)

Coordinates are X, Y from the module's top-left corner. "Right edge" means X = W − 8 with right-aligned text.

**CPU / Memory (220 × 66)**
- Header 220 × 20. The title is on the left; the percentage value is on the right edge (monospace, Y 3).
- Resource bar: X 8, Y 30, 204 × 8 (`T_BarH`).
- Detail row at Y 44: label on the left, value on the right (small text).

**GPU (220 × 94)**
- Same header and bar as CPU.
- Three detail rows at Y 44, 58 and 72.

**Network (220 × 116)**
- Download and upload rows at Y 26 and 41: label on the left, value on the right.
- Line graph: X 8, Y 58, 204 × 34. It has two series and a solid background.
- Status row at Y 97, with the adapter name right-aligned (130 wide).

**Storage (220 × 68 + 30N)**
- One 30 px block per drive, starting at Y 26:
  - name on the left (90 wide), free space on the right;
  - bar at block Y + 17, 204 × **5**. This thickness is fixed in the module; it does not follow `T_BarH`.
- Folder-shortcut row at Y = 32 + 30N: four 28 × 28 icon buttons at X 8, 44, 80 and 116.

**Clock (250 × 78)**
- Time centred at Y 22, in the large style (`T_SizeBig` = 22 pt, light weight).
- Date centred at Y 58, in small text.

**Weather (250 × 194; 136 without the forecast)**
- Header: the title is clipped to 180 wide; a refresh link sits on the right.
- Current conditions:
  - icon 44 × 44 at 8, 26;
  - temperature in the large style at 58, 24;
  - condition, "feels like" and detail lines right-aligned at Y 28, 46 and 62.
- Forecast band: full width, Y 82, H 58.
  - Its background colour is fixed in the module at 0,0,0,40. A theme cannot change it (**Enhancement** to make it a token).
  - Up to 5 day columns share the width equally. The WeatherAPI.com free plan gives 3.
  - Each column has the day name at Y 84, a 22 × 22 icon at Y 98 and the temperature at Y 121.
- Footer: three text lines at H − 44 (status), H − 30 (attribution) and H − 16 (disclaimer link).
  - The attribution line "Powered by WeatherAPI.com" and the disclaimer link are required. Artwork must never cover them.

**Task Manager (250 × 54 + 18R)**
- Header: the title is on the left and a "+" add link on the right.
- Tab strip at Y 24, H 20:
  - 2 to 4 tabs (up to 3 lists plus Notes) share 238 px with 2 px gaps;
  - the selected tab gets a `T_ColNavSel` highlight rectangle.
- Rows start at Y 48 and are 18 px apart:
  - checkbox 14 × 14 at X 8;
  - text from X 28 (162 wide);
  - due date right-aligned.

**System Controls (250 × 132)**
- Header: the title is on the left and the work-area toggle text on the right.
- Two rows of four 28 × 28 icon buttons, starting at X 23 and 56 px apart, at Y 26 and Y 78. Each has a label under it (Y + 31, 54 wide, centred).
- Confirmation overlay: it covers everything below the header (250 × 112) in the opaque dialog colour, with two 70 px text buttons at Y 96.

**Notifications (260 × 128)**
- Header: title, count, "Clear" and "History" links (all title style).
- Five rows of 20 px from Y 26: text (144 wide), time and a dismiss "×".

**Performance (240 × variable)**
- Up to five rows of 20 px from Y 26:
  - label at X 8;
  - bar at X 62, 100 × 8, at row Y + 6;
  - value right-aligned.
- Optional graph below the rows: 224 × 38.
- These row bars use a style defined inside the module, so a theme controls them only through the colour tokens (**Enhancement** to route them through `StyleBar`).

**User Profile (230 × variable)**
- Avatar 50 × 50 at 8, 26. It is cropped to fill the square; the placeholder is `user.png`.
- Text column from X 66 (or X 8 without the avatar):
  - name at Y 28;
  - up to three optional small lines, 16 px apart from Y 50.
- H = the larger of (the text bottom + 6) and 84 when the avatar is shown. That gives 56 to 104; the default is 88.

**Media Player (270 × 130)**
- Header: the title is on the left and the player name on the right (120 wide).
- Album art 56 × 56 at 8, 26, cropped to fill. With no art it shows `media.png`.
- Track, artist and album text from X 72 at Y 26, 44 and 60.
- Control row at Y 88:
  - previous, play/pause and next icon buttons (28 × 28) at X 8, 40 and 72;
  - mute button at X 116;
  - volume bar at X 150, 80 × 8;
  - volume value right-aligned.

**Wallpaper Manager (240 × 188)**
- Thumbnail 224 × 126 (16:9) at 8, 26. It is generated from the user's pictures; it is not theme art.
- Button row at Y 168: previous and next text buttons, the wallpaper name in between, and Apply.

**Application Library (324 × 252)**
- Tab strip at Y 24, H 20: 1 to 6 category tabs share 312 px with 2 px gaps.
- A 4 × 3 grid of 78 × 66 cells from 6, 52:
  - each cell has a 32 × 32 icon centred at the top of the cell;
  - the label is centred 36 px below it, 72 wide and clipped.

**Application Launcher bars (no header)**
- Padding 6, slot size 32 (`Launcher_IconSize`; Realmforge Settings has no setting for it), gap 6.
- Horizontal: W = 12 + 38N − 6, H = 44, with N from 1 to 12 slots (default 8). Vertical swaps W and H.
- Each slot is a 32 × 32 icon on a `T_ColSlot` square.

### 1.5 Collapsed and expanded states

Realmforge has no collapsible modules: no module minimises to its header. The size changes that exist are the dynamic heights above. They come from settings (rows, drives, forecast, avatar), not from a toggle on the desktop.

In-place overlays (the System Controls confirmation) draw inside the existing rectangle. A collapsed or "header only" state would be a new feature (**Enhancement**).

### 1.6 Docking boundaries

- A module's window is the **bounding rectangle of everything it draws**, starting at 0,0. Rainmeter's edge snapping (dragging a module next to another, or to a screen edge) and Realmforge's **Fit to modules** both use that rectangle. Fit to modules counts a module as docked to an edge within 12 px.
- Modules dock flush, with no gap: the outermost pixel of the panel is the docking edge.
- Any artwork that extends beyond the panel rectangle enlarges the window. It changes how modules snap together and how much screen edge Fit to modules reserves (see §4.1–4.2).

---

## 2. Theme architecture

### 2.1 Folder structure

```
Skins\Realmforge\@Resources\
  Themes\
    Dev\                 the default "Neutral" theme (folder name kept for compatibility)
      Theme.inc          tokens: identity, fonts, colours, spacing, optional module titles
      Styles.inc         meter styles (15 named styles)
      Icons\             48 × 48 RGBA PNG icon set (38 files)
    Ironbound\           new theme: same three items, plus
      Images\            frame and ornament art (the T_ImgDir token already points here by convention)
      Preview.png        optional; shown on the Themes page in Realmforge Settings in a 160 × 90 box
      LICENSE.txt        the theme's own licence (each custom theme is licensed individually)
  Fonts\                 Rainmeter loads bundled fonts only from here (shared by all themes; does not exist yet)
```

The Themes page lists every folder that contains a `Theme.inc`. Applying a theme refreshes all modules. If the chosen folder goes missing, Realmforge falls back to Neutral.

### 2.2 Tokens (`Theme.inc`)

A theme must define every token the neutral theme defines. The full list is in [THEMES.md](THEMES.md#themeinc). In summary:

| Group | Tokens | Notes |
|---|---|---|
| Identity | `T_Name`, `T_Author`, `T_Version`, `T_Description` | Shown on the Themes page |
| Images | `T_ImgDir` | The theme's image folder. Defined in the neutral theme but not used by it yet |
| Fonts | `T_Font`, `T_FontMono`, `T_SizeTitle` 10, `T_SizeText` 9, `T_SizeSmall` 8, `T_SizeBig` 22 | Sizes in points, multiplied by S |
| Surfaces | `T_ColPanel` (alpha allowed), `T_ColDialog` (keep opaque), `T_ColHeader`, `T_ColBorder`, `T_ColSlot`, `T_ColButton`, `T_ColButtonHover`, `T_ColNavSel` | `R,G,B,A` |
| Text | `T_ColText`, `T_ColTextDim`, `T_ColTextOff` (disabled / unavailable) | |
| States | `T_ColAccent`, `T_ColGood`, `T_ColWarn`, `T_ColBad` | The user can override the accent colour; the override beats the theme |
| Charts | `T_ColBarBack`, `T_ColBarCPU`, `T_ColBarMem`, `T_ColBarGPU`, `T_ColBarDisk`, `T_ColNetIn`, `T_ColNetOut` | |
| Spacing | `T_Pad` 8, `T_HeaderH` 20, `T_BarH` 8 | Unscaled pixels |
| Titles | `Mod_<ID>_Title` | Optional themed module names (for example "Forge Clock"); IDs never change |

The user's global opacity setting (`UIOpacity`) multiplies the whole module window, artwork included.

### 2.3 Styles (`Styles.inc`)

The modules supply geometry (X, Y, W, H) and content. The theme's styles supply appearance. A theme must define all 15:

| Style | Used for | Neutral appearance | What a theme can change today |
|---|---|---|---|
| `StyleFrame` | Panel background of every module | Solid `T_ColPanel` | Colour, gradient, or an image (§2.5) |
| `StyleHeader` | Header strip of every module | Solid `T_ColHeader` | Colour, gradient, or an image (§2.5) |
| `StyleTitle` | Module titles, header links | Font, 600 weight | Font, colour, weight, alignment |
| `StyleText`, `StyleTextDim`, `StyleValue`, `StyleBig` | Body text, small text, numbers, clock | | Font, colour, weight |
| `StyleBar` | Resource bars (CPU, Memory, GPU, Storage, volume) | Track `T_ColBarBack`, fill accent | Track and fill colours (modules override the fill colour per resource) |
| `StyleButton` | Text buttons | Solid `T_ColButton`, hover `T_ColButtonHover`, padding 6 × 2 | Colours, padding, hover behaviour |
| `StyleSlot` | Launcher slots | 32 × 32, `T_ColSlot` background, hover colour | Background colour, hover behaviour |
| `StyleIconBtn` | System Controls, Media controls, Storage folders | W/H 28 plus padding 4 = 36 × 36 meter with a 28 × 28 icon (padding adds to the size), `T_ColSlot`, hover colour | Size, padding, colours, hover behaviour |
| `StyleTab` | Library and Task tabs | Small text, 20 high | Font, colour |
| `StyleLibIcon`, `StyleLibLabel` | Library icons and labels | 32 × 32 icon; small centred text | Size, font |
| `StyleGraph` | Network and Performance graphs | Two lines on `T_ColBarBack` | Line colours, background colour |

Hover is the only interactive state any style implements: on mouse-over the background colour is swapped. See §3.13.

### 2.4 Image formats and transparency

- **Formats Rainmeter loads:** PNG, JPG, BMP, GIF (first frame only, no animation), TIFF, WebP and ICO. **SVG is not supported.**
- **Use PNG-32 (8-bit RGBA, non-interlaced) for everything.** Use JPG only for fully opaque photographic art, which this theme does not need. Neutral's icons are PNG-32.
- **Transparency** is per-pixel alpha and fully supported. Modules are layered windows, so translucent artwork shows the desktop behind it.
- **Pixels with alpha 0 do not catch the mouse.** Clicks pass through to the desktop. Realmforge relies on this, and uses alpha 1 where it needs an "invisible but clickable" area. Keep alpha ≥ 1 over anything clickable.
- **No background blur.** Rainmeter's built-in "Aero Blur" works only on Windows 7. It does nothing on Windows 10 or 11. "Smoked glass" in Realmforge therefore means a translucent dark tint over the sharp wallpaper, not frosted glass. See §4.4.

### 2.5 Scaling and image positioning

Rainmeter offers these image placement modes. All are set per meter, so a theme can use them inside `StyleFrame`, `StyleHeader` and the other image styles:

| Option | Behaviour | Use in Ironbound |
|---|---|---|
| Stretch (default) | Scales the image to exactly W × H | Plain fills and gradients only. It distorts trim. |
| `PreserveAspectRatio=1` | Fits inside the box, keeping proportions | Icons (already used) |
| `PreserveAspectRatio=2` | Fills and crops, keeping proportions | Avatar and album art (already used) |
| `Tile=1` | Repeats the image across W × H | Seamless textures (glass grain, rivet rows) |
| `ScaleMargins=L,T,R,B` | Keeps the four margins out of scaling and stretches the centre (9-slice) | Frames and headers with corner trim |
| `ImageTint`, `ImageAlpha`, `Greyscale` | Recolour or fade an image | Accent-tinted trim, disabled icons |
| `ImageCrop`, `ImageFlip`, `ImageRotate` | Crop, mirror, rotate | Reusing one corner piece for four corners (needs separate meters, so an **Enhancement**) |

**Important limits:**

1. **9-slice margins do not follow Realmforge's scale.** Rainmeter draws the margins at their source pixel size, so a 6 px corner is 6 px at 100% and still 6 px at 200%. The centre still stretches. At large scales, trim looks thin compared with the scaled text and content. ScaleMargins also cannot be combined with `Tile` or `PreserveAspectRatio`.
2. **Only one image per meter.** A meter has an image or a solid or gradient fill as its background, never a background image *plus* content. A slot frame behind a launcher icon, a portrait frame around the avatar, or a texture under a text button each need an extra meter (**Enhancement**).
3. **Bar images do not scale.** Rainmeter's `BarImage` (the fill) is drawn at its original pixel size and ignores W and H. It would not follow S or the different bar widths (204, 100 and 80 px). Image-based bars are therefore an **Enhancement**. Today's bars are solid colours.

### 2.6 Corner pieces and border segments

| Capability | Status |
|---|---|
| A whole frame as one 9-slice image (corners + stretched edges + centre) on `StyleFrame` | **Supported / Untested.** One image per theme, shared by every module. The Styles.inc comment anticipates this; the neutral theme does not do it. |
| A 9-slice header strip on `StyleHeader` | **Supported / Untested.** Same rules. |
| Separate corner pieces and edge segments as individual files | **Enhancement.** Each piece needs its own meter in every module. |
| Corner ornaments that scale with S | **Enhancement.** For example, scale-specific image sets chosen by the style. |

### 2.7 Unique frame shapes per module

| Capability | Status |
|---|---|
| The same frame on every module | **Supported** (one `StyleFrame`) |
| A distinct frame per module (for example a round clock face) | **Enhancement.** The modules all use the same style name. |
| Non-rectangular silhouettes (clipped corners, notches, chamfers) via transparent pixels in the frame image | **Supported / Untested.** Visual only: the docking rectangle stays rectangular (§4.3). |

### 2.8 Current presentation-layer limitations (summary)

1. All modules share one frame style and one header style.
2. Each meter has only one image: no layered frame + content in a single meter.
3. 9-slice margins and bar images stay at source pixel size at every scale.
4. No pressed, active-button or disabled image states (§3.13). Hover changes a background colour only.
5. Some colours and dimensions are fixed in modules:
   - the Weather forecast band (0,0,0,40);
   - the Storage bar thickness (5 px);
   - the Performance row bars (module-local style);
   - content offsets that assume a header of about 20 px.
6. Fonts can only be bundled in the shared `@Resources\Fonts\` folder. A theme cannot carry its own font.
7. Content is laid out for the current widths and font sizes. A display font noticeably wider than Segoe UI at the same point size will clip labels: names are clipped, not wrapped.
8. No background blur on Windows 10 and 11.
9. No animation (GIF plays only its first frame). Hover is instant.

---

## 3. Asset specifications

Naming convention for new image art: lowercase, underscores, `<family>_<part>[_<state>].png`, in `Ironbound\Images\`. Icon file names are fixed (they must match the neutral set exactly) and live in `Ironbound\Icons\`.

**Resolution rule.** Author vectors at 1×, where 1 unit = 1 px at 100% scale. Export as follows:

- **Icons** at 96 × 96 (a 2× master; see §3.11).
- **Frame and trim 9-slices** at 1×. Their margins do not scale (§2.5), so a 2× export would render double-thick trim at 100%.
- **Tiled textures** at 1×.

Keep trim strokes on whole pixels at 1× (1 px or 2 px) so they stay sharp.

### 3.1 Panel backgrounds and frames

| | |
|---|---|
| Status | **Supported / Untested**: a single 9-slice image in `StyleFrame`. Today: solid `T_ColPanel`. |
| Asset | `frame_panel.png`: one 9-slice, used for every module |
| Recommended source size | 64 × 64. Margins 8 px on all sides, so `ScaleMargins=8,8,8,8`. The centre 48 × 48 must be a flat, uniform smoked tint, because it is stretched up to 462 × 270 at 100%. |
| Format | PNG-32. Centre alpha about 200–235 (see §4.4); trim alpha 255 |
| Constraints | Smallest module 44 × 44 (a 1-slot launcher). Corners plus edges must look right at that size: 2 × 8 px margins leave a 28 px centre. Trim must sit **inside** the rectangle (§4.1). The top 20 px is covered by the header art. |
| Fallback | Keep `T_ColPanel` set to the same tint, for any meter that still draws a solid fill |

### 3.2 Corner ornaments

| | |
|---|---|
| Status | Included in the frame 9-slice corners: **Supported / Untested**. Separate, larger or overhanging ornaments: **Enhancement**. |
| Inside the 9-slice | Up to 8 × 8 per corner, within the margin. A restrained geometric mark (a mitred bevel, a rivet, a small chevron) fits this budget. |
| Future separate asset (Enhancement) | `ornament_corner_tl.png`, 16 × 16. The other three corners would be mirrored in code. |

### 3.3 Horizontal and vertical borders

| | |
|---|---|
| Status | Part of the frame 9-slice edges: **Supported / Untested**. Separate segments: **Enhancement**. |
| Spec | Edge strips in the 9-slice stretch along their length. Avoid any repeating pattern (rivets at intervals): stretching distorts it. Use a continuous 1–2 px metallic line plus an optional 1 px inner highlight. Patterns that must repeat need separate tiled edge meters (**Enhancement**). |

### 3.4 Headers and separators

| | |
|---|---|
| Header status | **Supported / Untested**: 9-slice image in `StyleHeader`. Today: solid `T_ColHeader`. |
| Asset | `header_bar.png`: source 64 × 20, `ScaleMargins=8,0,8,0`, so it stretches horizontally only. Height must equal `T_HeaderH`. |
| Separators | No module draws separator lines today. The only divisions are the header edge, the Weather forecast band and the Library and Task tab strips (solid fills). **Enhancement** to add them. Future spec: `separator_h.png`, 32 × 2, 9-slice `4,0,4,0`. |
| Tabs | Selected tab = a `T_ColNavSel` rectangle 20 px high. Today it is colour only; tab artwork is an **Enhancement**. |
| Dialog header | The Realmforge Settings and Setup headers are 32 px solid `T_ColHeader`, with a 3 px accent line under them. They are colour only (separate dialog styles). |

### 3.5 Resource bars (backgrounds and fills)

| | |
|---|---|
| Status | **Supported**: colours only (`T_ColBarBack` track; `T_ColBarCPU`, `T_ColBarMem`, `T_ColBarGPU`, `T_ColBarDisk`, accent fills). Images: **Enhancement** (§2.5). |
| Sizes in use | CPU, Memory, GPU: 204 × 8 · Storage: 204 × 5 · Performance: 100 × 8 · Volume: 80 × 8 |
| Design now | Choose the track and fill colours. A "forged groove" look can be suggested by a darker track colour. |
| Future assets (Enhancement) | `bar_track.png` 9-slice (32 × 8, margins `3,0,3,0`); `bar_fill_<resource>.png` 9-slice. Needs a bar fill that scales. |

### 3.6 Profile portrait frame

| | |
|---|---|
| Status | Portrait: **Supported** (the user's picture, cropped to fill a 50 × 50 square, on `T_ColSlot`). Frame around it: **Enhancement** (a second meter). |
| Placeholder | `Icons\user.png`: shown when the user has not chosen a picture. Design it to read well when cropped to a square at 50 × 50. |
| Future asset (Enhancement) | `portrait_frame.png`, 58 × 58 with transparent centre, overlapping the 50 × 50 portrait by 4 px each side. It must stay inside the module (the portrait sits 8 px from the left edge). |

### 3.7 Clock presentation

| | |
|---|---|
| Status | **Supported**: typography only. The time uses `StyleBig` (`T_SizeBig` 22 pt, weight 300); the date uses `StyleTextDim`. The theme can change the font, size and colour. |
| Constraint | The time is centred in 250 px. The widest string ("12:59:59 PM" with seconds) must fit about 230 px at 22 pt. Check any display font against that. |
| Not possible today | Analogue face, ornamental clock frame, digit images (**Enhancement**) |

### 3.8 Application launcher slots

| | |
|---|---|
| Status | **Supported**: slot background colour (`T_ColSlot`) and hover colour. Slot frame artwork behind the icon: **Enhancement**. |
| Slot | 32 × 32, gap 6, bar padding 6 |
| Icons | Default shortcut icons come from the theme icon set (§3.11). Users may also pick any PNG in the theme's `Icons\` folder, or their own image. |
| Future asset (Enhancement) | `slot_frame.png` (+ `_hover`), 36 × 36, transparent centre |

### 3.9 Application library slots

| | |
|---|---|
| Status | **Supported**: icon and label styles. Cells have no background today. Cell artwork: **Enhancement**. |
| Cell | 78 × 66; icon 32 × 32 at the top centre; label 72 wide below it |
| Tabs | See §3.4 |

### 3.10 System control buttons

| | |
|---|---|
| Status | **Supported**: `StyleIconBtn` size, padding, background and hover colours, plus the icons. |
| Button | `W`/`H` 28 with 4 px padding. Rainmeter adds padding to the size, so the meter (and its click area) is 36 × 36 and the icon draws at 28 × 28 on a `T_ColSlot` square. (Corrected after implementation: an earlier version of this table said 28 × 28 overall with a 20 px icon.) Ironbound keeps the 36 px click area and draws a 20 px icon inside a 28 px housing (`button_frame.png`). |
| Icons (required) | `lock`, `sleep`, `signout`, `restart`, `power`, `settings`, `taskmgr`, `app` |
| Labels | Small text under each button, 54 wide |
| Shared with | Media controls and Storage folder buttons use the same style |

### 3.11 Icon set (all icon families, including weather and media)

| | |
|---|---|
| Status | **Supported** |
| Format | PNG-32, square, transparent background. Neutral is 48 × 48; **Ironbound: 96 × 96 recommended**. |
| Draw sizes | 14 (task checkboxes), 20 (icon buttons), 22 (forecast), 32 (launcher, library), 44 (current weather), 50 (avatar placeholder), 56 (album art placeholder). Each is × S, up to 6.25 in theory and typically ≤ 2. |
| Design rule | The icons must read at **20 px**, the most common size. Use a 2 px stroke at 48 units, simple silhouettes, no fine filigree. Test every icon at 14, 20 and 32 px. |
| Theme switching | Shortcuts refer to icons by theme-relative file name. When the user switches theme, the matching file from the new theme appears. **Every file name must exist**; a missing one shows as empty. |

Required file names (38). Keep them all, even the ones no module draws: users can pick any of them for shortcuts.

| Family | Files |
|---|---|
| System controls | `lock` `sleep` `signout` `restart` `power` `settings` `taskmgr` `app` |
| Media | `prev` `next` `pause` `media` (play state *and* the "no album art" placeholder), `volume` (mute button), `mute` (present, not currently shown) |
| Weather (8 conditions; unknown falls back to `wx_cloud`) | `wx_clear` `wx_night` `wx_partly` `wx_cloud` `wx_fog` `wx_rain` `wx_snow` `wx_storm` |
| Tasks | `box` (unchecked) `box_on` (checked): drawn at 14 × 14 |
| Profile | `user` (portrait placeholder) |
| Shortcut defaults and library | `folder` `file` `web` `terminal` `chat` `empty` (unassigned slot) |
| Extra icons for the user's choice | `bell` `code` `drive` `game` `image` `mail` `star` |

### 3.12 Media controls

Covered by §3.10 (button style) and §3.11 (icons). The control row is previous / play-pause / next at 28 × 28, 32 px apart, then mute, then a 80 × 8 volume bar. The play button swaps between `media.png` (paused or stopped) and `pause.png` (playing). Album art is 56 × 56, cropped to fill.

### 3.13 Hover, active, pressed and disabled states

| State | Today | Theme control |
|---|---|---|
| Hover | Background colour swap on text buttons, launcher slots and icon buttons (`T_ColButton`/`T_ColSlot` → `T_ColButtonHover`) | **Supported**: colours. The hover action is defined in `Styles.inc`, so a theme may also change it, for example to a tint or alpha change on the same meter (**Untested**). |
| Active / selected | Library and Task tabs and the Realmforge Settings navigation: a `T_ColNavSel` highlight rectangle | **Supported**: colour (use alpha for a glow-like wash) |
| Pressed | None. No meter reacts to mouse-down. | **Enhancement** |
| Disabled / unavailable | Text in `T_ColTextOff` (for example "Unavailable" for CPU temperature) | **Supported**: colour. Greyed icons: **Enhancement**. |
| Toggle on/off | Shown with text and `T_ColGood`/`T_ColTextOff` colours | **Supported**: colour |

Image-based state variants (`_hover`, `_pressed`, `_disabled`) are an **Enhancement**. When they are added, the names will be `<asset>_hover.png`, `<asset>_pressed.png`, `<asset>_disabled.png`, at the same size as the base asset.

### 3.14 Theme preview

| | |
|---|---|
| Status | **Supported** |
| Asset | `Ironbound\Preview.png`: shown fitted into a 160 × 90 box on the Themes page |
| Spec | 320 × 180 PNG (16:9, 2×). A cropped screenshot of a representative module group on a neutral wallpaper. |

---

## 4. Design constraints

### 4.1 Consistent module docking

- Docking uses each module's outer rectangle, flush with no gap. To make neighbouring modules read as one unit, the frame's outer edge should be its outermost metal line, with no drop shadow or glow outside it.
- Keep the column widths (220, 250). Widths come from the modules, not the theme.
- When two frames dock, their trims sit side by side and form a double line (for example 2 + 2 px). Design the edge so a doubled edge still looks intended, or keep the outer trim at 1 px.

### 4.2 Decorations beyond panel boundaries

- **Not supported.** Anything drawn outside 0,0–W,H enlarges the window: snapping then aligns to the ornament, not the panel. Fit to modules also reserves the extra pixels. Anything placed at negative coordinates is cut off.
- Design every ornament inside the rectangle. Overhanging ornaments would need a docking-aware **Enhancement**.

### 4.3 Non-rectangular silhouettes

- Visually possible: chamfered or notched corners made of alpha-0 pixels in the frame art (**Untested**). Those pixels are click-through.
- The docking rectangle is still the full rectangle, so a chamfer leaves a visible gap where two modules meet. Keep chamfers small (≤ 4 px) or use them only on outward-facing corners. With one shared frame image, every corner is chamfered the same way.

### 4.4 Translucent and glossy surfaces

- No blur on Windows 10 and 11 (§2.4). Behind translucent glass the wallpaper stays sharp, so text contrast depends on the wallpaper.
- Recommended panel alpha: **200–235** (neutral uses 235). Below about 180, small text becomes unreliable on busy or bright wallpapers.
- Gloss and highlights: keep them in the header and trim. A gloss gradient across the stretched panel centre distorts as the panel changes height (98 to 270 px). Use a flat centre or a tiled texture.
- The user's global opacity setting multiplies everything, including trim.

### 4.5 Text legibility

- At 100% the sizes are small: body 9 pt, small 8 pt, title 10 pt, in Segoe UI. Text is antialiased; no text shadow or outline is available (**Enhancement**).
- Keep text-to-panel contrast ≥ 4.5:1 for `T_ColText` and ≥ 3:1 for `T_ColTextDim`, measured against the panel colour over a white wallpaper (worst case).
- No texture or ornament under text areas: keep the content area flat.
- The accent colour is user-overridable. Do not bake the accent hue into art that sits next to accent-coloured UI, or those elements will clash when the user changes it.
- Display or "runic" fonts: titles only, and only if their width at the same point size is close to Segoe UI's (labels are clipped, not wrapped). Body text and numbers should stay in a highly legible sans and monospace.

### 4.6 Performance

- Modules redraw on every update (once per second for the monitors). Keep frame images small: a 64 × 64 9-slice is cheap; a full-size 462 × 270 bitmap per module is not.
- Avoid large semi-transparent images layered over each other. Target ≤ 20 KB per frame asset and ≤ 1 MB for the whole theme folder.
- No animated assets (unsupported, §2.8).

### 4.7 High-resolution artwork

- Realmforge's scale, not Windows DPI, sets the size.
- Icons are scaled with the module, so a 96 px master stays sharp to about 300% at 32 px draw size.
- 9-slice trim and bar images stay at source size (§2.5). Design trim at 1× for 100% to 200% use and accept thinner-looking trim at higher scales. Scale-matched trim sets are an **Enhancement**.
- Check every asset at 100%, 150% and 200% (the same scales as THEMES.md's test).

### 4.8 Theme portability

- A theme is a plain folder; copying it to another installation is enough.
- It must contain every token, every style and all 38 icon names, or modules show empty areas.
- It must not contain absolute paths. Use `#@#` and `T_ImgDir` relative paths only.
- Bundled fonts break portability: they must go in the shared `@Resources\Fonts\` folder, which a theme folder copy does not include. Prefer fonts that ship with Windows. If a font is bundled, its licence must allow redistribution, and it must be listed in [THIRD_PARTY.md](THIRD_PARTY.md).
- The theme needs its own `LICENSE.txt` (each custom theme is licensed individually). It must not use the bVan! or Raven Six Creative names or logos as theme artwork unless the owner decides otherwise.

---

## 5. Production checklist

### Work possible now (theme folder only)

- [ ] Colour tokens: panel tint and alpha (200–235), header, border, slot, button, hover, nav highlight, text (3 levels), states (4), charts (7)
- [ ] Contrast check of text tokens against the panel over white and black wallpapers (§4.5)
- [ ] Fonts: title, body and monospace choices (Windows-shipped preferred), with a width check against labels and the clock (§3.7, §4.5)
- [ ] Optional themed module titles (`Mod_<ID>_Title`), each within its header's title width
- [ ] Icon set: all 38 files, 96 × 96 PNG-32, transparent, legible at 14 / 20 / 32 px (§3.11)
  - [ ] System controls (8)
  - [ ] Media (6)
  - [ ] Weather (8)
  - [ ] Tasks checkboxes (2)
  - [ ] Profile placeholder (1)
  - [ ] Shortcut defaults (6) and extras (7)
- [ ] `Preview.png` 320 × 180 (§3.14)
- [ ] `LICENSE.txt` for the theme's artwork

### Prototype first (supported by the engine, untested in Realmforge)

- [ ] `frame_panel.png`: 64 × 64 9-slice, margins 8, flat centre; verify at 44 × 44 and 462 × 270, and at 100% / 200% (§3.1)
- [ ] `header_bar.png`: 64 × 20, horizontal 9-slice (§3.4)
- [ ] Corner treatment inside the 8 px margins (§3.2)
- [ ] Optional small chamfers; check the gap between docked modules (§4.3)
- [ ] Hover behaviour beyond a colour swap, if wanted (§3.13)

### Design for later (needs a presentation-layer enhancement before use)

- [ ] Image resource bars (track + fill per resource) (§3.5)
- [ ] Launcher slot frames, library cell backgrounds (§3.8, §3.9)
- [ ] Portrait frame (§3.6)
- [ ] Separators and tab artwork (§3.4)
- [ ] Separate corner ornaments, repeating border patterns, overhanging ornaments (§3.2, §3.3, §4.2)
- [ ] Per-module frame shapes, clock face (§2.7, §3.7)
- [ ] Pressed and disabled image states (§3.13)
- [ ] Scale-matched trim sets for 150% / 200% (§4.7)

### Final checks before handing over

- [ ] Every module at 100% and 200% (tip: the setup wizard and Realmforge Settings use the same tokens, so check them too)
- [ ] Docked columns (220 and 250) show no gaps or overlaps
- [ ] Changing the accent colour on the Appearance page still looks right
- [ ] The Weather attribution and disclaimer lines remain readable and uncovered
- [ ] No file outside the theme folder is needed (fonts excepted, see §4.8)
