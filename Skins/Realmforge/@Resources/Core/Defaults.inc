; ============================================================================
; Realmforge - shipped defaults
; Do not put user data here. The Control Panel writes overrides to
; #RF_UserSettings#; any key there replaces the value below.
; Naming: Global keys have no prefix; module keys use <Module>_<Key>.
; ============================================================================

[Variables]
RF_Version=1.0.0-RC1
RF_UserDir=#SETTINGSPATH#Realmforge\
RF_UserSettings=#SETTINGSPATH#Realmforge\Settings.inc
RF_UserAppearance=#SETTINGSPATH#Realmforge\Appearance.inc
RF_Theme=Dev
RF_FirstRunDone=0

; ---- General ----
UIScale=1
UIOpacity=255
LockAll=0
Monitor=1

; ---- Clock & Date ----
Clock_24h=0
Clock_Seconds=0
Clock_TimeFormat=%#I:%M %p
Clock_DateFormat=%A, %B %#d

; ---- Per-module scale and update intervals (ms) ----
CPU_Scale=1
CPU_UpdateMs=1000
RF_TempProvider=Unavailable
Memory_Scale=1
Memory_UpdateMs=1000
Clock_Scale=1

; ---- GPU Monitor ----
GPU_Scale=1
GPU_UpdateMs=1000
GPU_Name=
GPU_VRAMTotal=0

; ---- Network Monitor ----
Network_Scale=1
Network_UpdateMs=2000

; ---- Storage Manager ----
Storage_Scale=1
Storage_UpdateMs=60000
Storage_DriveCount=1
Storage_Drive1=C:
Storage_Drive2=
Storage_Drive3=
Storage_Drive4=
Storage_Drive5=
Storage_Drive6=

; ---- Application Launcher (bars 1-3) and Application Library ----
Launcher_Profile=Default
Launcher_IconSize=32
Launcher_Scale=1
Launcher_Slots=8
Launcher_Vertical=0
Launcher2_Scale=1
Launcher2_Slots=8
Launcher2_Vertical=0
Launcher3_Scale=1
Launcher3_Slots=8
Launcher3_Vertical=1
Library_Scale=1
Library_CatCount=4
Library_Cat1_Name=System
Library_Cat2_Name=Accessories
Library_Cat3_Name=Folders
Library_Cat4_Name=Web
Library_Cat5_Name=Category 5
Library_Cat6_Name=Category 6

; ---- System Controls ----
SystemControls_Scale=1

; ---- Hand-off from a module to its editor page (bar:1:3 etc.) ----
UI_Edit=

; ---- User Profile ----
; Empty Profile_Name shows the Windows account name; empty Profile_Avatar
; shows the theme's placeholder picture.
Profile_Scale=1
Profile_Name=
Profile_Avatar=
Profile_ShowAvatar=1
Profile_ShowComputer=1
Profile_ShowUptime=1
Profile_ShowAccount=0

; ---- Weather ----
; Weather_Units: auto (Windows region setting) | fahrenheit | celsius
; Weather_Provider: empty until the user chooses one (no request is ever made before that) |
;   WeatherAPI | Off (OpenMeteo is no longer offered; a saved OpenMeteo makes no requests). Provider code: @Resources\Scripts\Weather\. API keys are never
;   stored here; they live in Credentials.ini in the user data folder.
Weather_Provider=
; Weather_KeyOK: 1 once the saved key passed the Control Panel's Test; reset to 0 when the key is
;   entered again or removed. Key providers make no forecast requests until it is 1.
Weather_KeyOK=0
Weather_Scale=1
Weather_Set=0
Weather_Lat=0
Weather_Lon=0
Weather_Place=
Weather_Units=auto
Weather_RefreshMin=30
Weather_ShowForecast=1

; ---- Media Player ----
; Media_Player: System (any app, through the Windows media session) or a
; player supported by Rainmeter's NowPlaying plugin. Media_Native mirrors it
; (1 = NowPlaying) and is maintained by the Control Panel.
Media_Scale=1
Media_Player=System
Media_Native=0
Media_NPName=WMP
; Each read costs about 0.5 s of CPU in a short-lived PowerShell process, so poll gently.
Media_PollSec=60
Media_ShowArt=1

; ---- Task Manager (lists, items and notes live in Tasks.inc) ----
Tasks_Scale=1
Tasks_Rows=10

; ---- Performance Panel (reuses the CPU, memory, GPU, storage and
; network sources; drive = first Storage Manager drive) ----
Performance_Scale=1
Performance_UpdateMs=1000
Performance_ShowCPU=1
Performance_ShowMem=1
Performance_ShowGPU=1
Performance_ShowDisk=1
Performance_ShowNet=1
Performance_Graph=1

; ---- Notification Panel ----
Notifications_Scale=1
Notify_CPU=1
Notify_CPUPct=90
Notify_CPUSec=30
Notify_Mem=1
Notify_MemPct=90
Notify_MemSec=30
Notify_Disk=1
Notify_DiskPct=10
Notify_Weather=1
Notify_Sound=0

; ---- Wallpaper Manager (library entries live in Wallpapers.inc) ----
; Wallpaper_Fit: Fill | Fit | Stretch | Center | Tile | Span
Wallpaper_Scale=1
Wallpaper_Fit=Fill
Wallpaper_Sel=1
Wallpaper_Current=
Wall_Count=0
Wall_1_Path=
Wall_1_Thumb=
Wall_1_Name=

; ---- Layouts: also apply the theme and wallpaper saved with a layout ----
Layout_Extras=0
; Layouts: save the desktop work area with new layouts
Layout_WorkArea=0

; ---- Desktop Work Area (Scripts\WorkArea.lua). Off on fresh installs. ----
; Per-monitor margins are WA_<N>_L/T/R/B (Rainmeter monitor @N), added when set.
WA_On=0
WA_Mon=1
; Keep the reservation in place when Windows resets it (WorkAreaKeeper skin)
WA_Maintain=1
WA_KeepNote=
WA_Refit=
WA_Managed=
WA_Prior=
WA_PriorType=

; ---- Optional theme presentation layers (Core\ThemeArt.inc) ----
; A theme turns image layers on with T_Art=1 and names its images in its own
; Theme.inc. These defaults keep them off, so themes written before the layers
; existed (and the Neutral theme) look exactly as before. Sizes are unscaled.
T_Art=0
; Extra inset of header text and header buttons, for themes whose frame has
; corner ornaments the text must clear.
T_HeadInset=0
; Extra space (px) above footer lines that sit at a module's bottom edge, for
; frames whose bottom border would otherwise touch them.
T_FootInset=0
; Lift (px) for the Storage folder button row, to centre it above a frame's
; bottom border.
T_FolderRowLift=0
; 1 = centre the Storage folder button row horizontally (0 = left aligned).
T_FolderRowCenter=0
; 1 = centre module titles and move the items on the right of a header into
; the module body (bar rows, footers, the Tasks tab row). Set StyleTitle to
; StringAlign=CenterCenter as well.
T_HeadCenter=0
; Panel frame: one square image cut into nine pieces (corners keep their
; proportions at every scale). T_FrameC = drawn corner size.
T_FrameImg=
T_FrameC=16
T_FrameCropTL=
T_FrameCropT=
T_FrameCropTR=
T_FrameCropL=
T_FrameCropC=
; Frame centre: an image (T_FrameImgC, cropped by T_FrameCropC) and/or a flat
; fill (T_FrameFillC). A flat fill is much cheaper to redraw than a stretched
; image, so use it when the centre of the art is a single colour.
T_FrameImgC=
T_FrameFillC=0,0,0,0
T_FrameCropR=
T_FrameCropBL=
T_FrameCropB=
T_FrameCropBR=
; Header inlay, tinted with the accent colour, drawn between the frame corners.
T_HeadImg=
T_HeadCrop=
; Resource bars: recessed track (9-slice) and a fill tinted with the accent,
; shown in proportion to the value.
T_BarTrackImg=
T_BarTrackMargins=0,0,0,0
T_BarFillImg=
T_BarFillMargins=0,0,0,0
; Icon buttons and shortcut slots: housing behind the icon, inlay on hover.
T_ButtonImg=
T_ButtonAccImg=
T_SlotImg=
; Tab and selection highlight image (tinted with the accent); empty = colour only.
T_SelImg=
T_SelCrop=
; Profile picture surround (drawn over the 50 px picture, transparent centre).
T_PortraitImg=
; Application Launcher housing (horizontal 9-slice with fixed end caps).
T_LauncherImg=
T_LauncherMargins=0,0,0,0
; Set by a module to leave out the panel frame or header layers (Launcher).
RF_NoFrameArt=0
RF_NoHeadArt=0
; Colour of "on" text in a module header (empty = the accent colour). Themes
; whose header is drawn in the accent set a contrasting colour here.
T_ColHeadOn=
