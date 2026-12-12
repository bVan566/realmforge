# Dev-only generator for the Control Panel page .ini files (not shipped).
# The generated .ini files are committed; edit here and re-run, then refresh
# the Realmforge\ControlPanel config.
$out = Join-Path $PSScriptRoot "..\Skins\Realmforge\ControlPanel"
$script:n = 0
function Hdr($nav, $title, $desc, $extra) {
@"
; Realmforge Control Panel - $title
[Variables]
@IncludeCore=#@#Core\Core.inc
CP_NavIndex=$nav
$extra
@IncludeFrame=#@#ControlPanel\Frame.inc

[MeterPageTitle]
Meter=String
MeterStyle=StyleSection
FontSize=13
Y=44
Text=$title

[MeterPageDesc]
Meter=String
MeterStyle=StyleHint
Y=66
Text=$desc

"@
}
function Hint($y, $text) {
  $script:n++
@"
[MeterHint$($script:n)]
Meter=String
MeterStyle=StyleHint
Y=$y
Text=$text

"@
}
function Section($y, $text) {
  $script:n++
@"
[MeterSec$($script:n)]
Meter=String
MeterStyle=StyleSection
Y=$y
Text=$text

"@
}
function Label($y, $text, $tip) {
  $script:n++
  $t = if ($tip) { "ToolTipText=$tip`n" } else { "" }
@"
[MeterLbl$($script:n)]
Meter=String
MeterStyle=StyleLabel
Y=$y
Text=$text
$t
"@
}
function Val($y, $expr) {
  $script:n++
@"
[MeterVal$($script:n)]
Meter=String
MeterStyle=StyleVal
Y=$y
Text=[&MeasureRFScript:$expr]

"@
}
function Btn($x, $y, $text, $action, $tip, $w) {
  $script:n++
  $style = if ($w) { "StyleBtnWide`nW=$w" } else { "StyleBtn" }
  $t = if ($tip) { "ToolTipText=$tip`n" } else { "" }
@"
[MeterBtn$($script:n)]
Meter=String
MeterStyle=$style
X=$x
Y=$y
Text=$text
${t}LeftMouseUpAction=$action

"@
}
function Lua($call) { "[!CommandMeasure MeasureRFScript `"$call`"]" }
function Stepper($y, $label, $expr, $key, $d, $min, $max, $target, $tip) {
  (Label $y $label $tip) + (Val $y $expr) +
  (Btn 498 $y "-" (Lua "Step('$key',-$d,$min,$max,'$target')") "Decrease") +
  (Btn 528 $y "+" (Lua "Step('$key',$d,$min,$max,'$target')") "Increase")
}
function Toggler($y, $label, $key, $target, $tip) {
  (Label $y $label $tip) + (Val $y "OnOff('$key')") +
  (Btn 513 $y "Toggle" (Lua "Toggle('$key','$target')") $null 56)
}

function MonTabs() {
  (Btn 462 44 "CPU / Memory" "[!ActivateConfig `"#CURRENTCONFIG#`" `"Monitoring.ini`"]" $null 76) +
  (Btn 536 44 "GPU / Net" "[!ActivateConfig `"#CURRENTCONFIG#`" `"Monitoring2.ini`"]" $null 64) +
  (Btn 612 44 "Performance" "[!ActivateConfig `"#CURRENTCONFIG#`" `"Monitoring3.ini`"]" $null 80)
}

# Location search (Weather page and setup step 3): a native WebParser that
# stays disabled until the user searches; Lua fills in the URL.
function GeoMeasure() {
@"
[MeasureGeo]
Measure=WebParser
URL=about:blank
RegExp=(?siU)^(.*)$
CodePage=65001
UpdateRate=-1
Disabled=1
FinishAction=[!CommandMeasure MeasureRFScript "GeoDone()"]
OnConnectErrorAction=[!CommandMeasure MeasureRFScript "GeoFail()"]
OnRegExpErrorAction=[!CommandMeasure MeasureRFScript "GeoFail()"]

"@
}
function GeoResults($y, $count = 5) {
  $out = ""
  foreach ($k in 1..$count) {
    $script:n++
    $out += @"
[MeterGeo$k]
Meter=String
MeterStyle=StyleLabel
FontColor=#T_ColAccent#
X=(#CX#+12)
Y=$($y + ($k-1)*20)
W=420
ClipString=1
DynamicVariables=1
Text=[&MeasureRFScript:GeoResult($k)]
ToolTipText=Use this place
LeftMouseUpAction=[!CommandMeasure MeasureRFScript "GeoPick($k)"]

"@
  }
  return $out
}
# Key test for providers that need the user's own API key (no logging of the
# URL: never add Debug= here).
function WxTestMeasure() {
@"
[MeasureWxTest]
Measure=WebParser
URL=about:blank
RegExp=(?siU)^(.*)$
CodePage=65001
UpdateRate=-1
Disabled=1
FinishAction=[!CommandMeasure MeasureRFScript "WxTestDone()"]
OnConnectErrorAction=[!CommandMeasure MeasureRFScript "WxTestFail()"]
OnRegExpErrorAction=[!CommandMeasure MeasureRFScript "WxTestFail()"]

"@
}
function WxTabs() {
  (Btn 466 44 "Provider" "[!ActivateConfig `"#CURRENTCONFIG#`" `"Weather.ini`"]" $null 70) +
  (Btn 538 44 "Display" "[!ActivateConfig `"#CURRENTCONFIG#`" `"Weather2.ini`"]" $null 62) +
  (Btn 602 44 "Disclaimer" "[!ActivateConfig `"#CURRENTCONFIG#`" `"Weather3.ini`"]" $null 78)
}
# A Val-like line of dynamic hint text.
function DynHint($y, $expr) {
  $script:n++
@"
[MeterDynHint$($script:n)]
Meter=String
MeterStyle=StyleHint
Y=$y
DynamicVariables=1
Text=[&MeasureRFScript:$expr]

"@
}
function TaskTabs() {
  (Btn 548 44 "Tasks" "[!ActivateConfig `"#CURRENTCONFIG#`" `"Tasks.ini`"]" $null 76) +
  (Btn 622 44 "Notes" "[!ActivateConfig `"#CURRENTCONFIG#`" `"Notes.ini`"]" $null 60)
}
# ------------------------------------------------------------------ General
$script:n = 0
$p = Hdr 0 "General" "Interface size, transparency, locking and which monitor the suite uses."
$p += Section 100 "Interface"
$p += Stepper 128 "Global interface scale" "Pct('UIScale')" "UIScale" 0.1 0.5 2.5 "Realmforge" "Multiplies the size of every module. Individual modules also have their own scale."
$p += Stepper 156 "Opacity" "Pct255('UIOpacity')" "UIOpacity" 15 40 255 "Realmforge"
$p += Toggler 184 "Lock all module positions" "LockAll" "Realmforge" "When on, modules cannot be dragged. You can still lock a single module from its right-click menu."
$p += Section 222 "Placement"
$p += (Label 250 "Monitor" "Monitor used by the default layout.") + (Val 250 "MonitorLabel()") + (Btn 513 250 "Next" (Lua "Cycle('Monitor','RF_None')") $null 56)
$p += (Label 278 "Default layout") + (Btn 498 278 "Apply to monitor" (Lua "ApplyDefaultLayout()") "Move every shown module to its default position on the selected monitor." 116)
$p += (Label 306 "Modules") + (Btn 498 306 "Show all available" (Lua "ShowAllReady()") $null 116)
$p += Section 344 "Reset"
$p += (Label 372 "Reset settings and backups") + (Btn 498 372 "Open Advanced" "[!ActivateConfig `"#CURRENTCONFIG#`" `"Advanced.ini`"]" $null 116)
$p += (Label 400 "First-run setup" "Walks through display, clock, modules and layout again.") + (Btn 498 400 "Run setup again" "[!ActivateConfig `"Realmforge\Setup`" `"Step1.ini`"]" $null 116)
$p | Set-Content -Encoding utf8NoBOM "$out\General.ini"

# ------------------------------------------------------------------ Modules
$script:n = 0
$mods = "Profile","CPU","Memory","GPU","Clock","Weather","Storage","Launcher","Library","Tasks","Media","Network","Performance","SystemControls","Notifications","ThemeManager","Wallpaper"
$p = Hdr 1 "Modules" "Show, hide, lock or reset each module. The Theme Manager lives in Realmforge Settings (Themes)."
$y = 92
foreach ($m in $mods) {
  $script:n++
  $p += @"
[MeterModName$m]
Meter=String
MeterStyle=StyleLabel
Y=$y
DynamicVariables=1
Text=#Mod_$($m)_Name#

[MeterModState$m]
Meter=String
MeterStyle=StyleVal
X=410
Y=$y
Text=[&MeasureRFScript:ModState('$m')]

"@
  $hide = "Hidden=(1-#Mod_$($m)_Ready#)`nLeftMouseUpAction"
  $p += (Btn 446 $y "Show/Hide" (Lua "ToggleModule('$m')") "Show or hide this module" 64) -replace "LeftMouseUpAction",$hide
  $p += (Btn 512 $y "Lock" "[!Draggable -1 `"#Mod_$($m)_Config#`"]" "Lock or unlock this module's position" 44) -replace "LeftMouseUpAction",$hide
  $p += (Btn 564 $y "Reset" (Lua "ResetModule('$m','$($m)_')") "Restore this module's settings to defaults" 48) -replace "LeftMouseUpAction",$hide
  $y += 20
}
$p | Set-Content -Encoding utf8NoBOM "$out\Modules.ini"

# --------------------------------------------------------------- Monitoring
$script:n = 0
$p = Hdr 7 "System Monitoring" "CPU and memory modules. GPU and network, and the combined Performance Panel, are on the other tabs."
$p += MonTabs
$p += Section 100 "CPU Monitor"
$p += Stepper 128 "Module scale" "Pct('CPU_Scale')" "CPU_Scale" 0.1 0.5 2.5 "RF_CPU"
$p += Stepper 156 "Update interval" "Ms('CPU_UpdateMs')" "CPU_UpdateMs" 500 500 5000 "RF_CPU"
$p += (Label 184 "Temperature source" "Temperature readings need an external provider. Support is validated in Phase C.") + (Val 184 "Raw('RF_TempProvider')")
$p += (Label 212 "Reset CPU module") + (Btn 513 212 "Reset" (Lua "ResetModule('CPU','CPU_')") $null 56)
$p += Section 250 "Memory Monitor"
$p += Stepper 278 "Module scale" "Pct('Memory_Scale')" "Memory_Scale" 0.1 0.5 2.5 "RF_Memory"
$p += Stepper 306 "Update interval" "Ms('Memory_UpdateMs')" "Memory_UpdateMs" 500 500 5000 "RF_Memory"
$p += (Label 334 "Reset Memory module") + (Btn 513 334 "Reset" (Lua "ResetModule('Memory','Memory_')") $null 56)
$p | Set-Content -Encoding utf8NoBOM "$out\Monitoring.ini"

# -------------------------------------------------------------------- Clock
$script:n = 0
$p = Hdr 5 "Clock" "Clock & Date module. Weather is configured separately."
$p += Section 100 "Time"
$p += Toggler 128 "24-hour time" "Clock_24h" "RF_Clock"
$p += Toggler 156 "Show seconds" "Clock_Seconds" "RF_Clock"
$p += (Label 184 "Preview") + (Val 184 "ClockPreview()")
$p += Section 222 "Date"
$p += (Label 250 "Date format") + (Val 250 "DatePreview()") + (Btn 513 250 "Next" (Lua "Cycle('Clock_DateFormat','RF_Clock')") $null 56)
$p += Section 288 "Display"
$p += Stepper 316 "Module scale" "Pct('Clock_Scale')" "Clock_Scale" 0.1 0.5 2.5 "RF_Clock"
$p += (Label 344 "Reset clock settings") + (Btn 513 344 "Reset" (Lua "ResetModule('Clock','Clock_')") $null 56)
$p | Set-Content -Encoding utf8NoBOM "$out\Clock.ini"

# ----------------------------------------------------------------- Advanced
$script:n = 0
$p = Hdr 17 "Advanced" "Backups, restore and full reset. Your settings are stored outside the skin folder, so updates never overwrite them."
$p += Section 100 "Backups"
$p += (Label 128 "Latest backup") + (Val 128 "LatestBackupLabel()")
$p += (Label 156 "Back up all settings now") + (Btn 498 156 "Back up" (Lua "Backup()") $null 116)
$p += (Label 184 "Restore latest backup") + (Btn 498 184 "Restore" (Lua "RestoreLatest()") "Replace current settings with the latest backup." 116)
$p += Section 222 "Storage"
$p += (Label 250 "Settings folder" "#RF_UserDir#") + (Btn 498 250 "Open folder" (Lua "OpenUserFolder()") $null 116)
$p += Section 288 "Reset"
$p += (Label 316 "Reset entire suite" "Backs up your settings first, then restores every default. Requires a second click to confirm.") + (Btn 498 316 "Reset entire suite" (Lua "ResetAll()") $null 116)
$p | Set-Content -Encoding utf8NoBOM "$out\Advanced.ini"



# --------------------------------------------------------------- Appearance
$script:n = 0
$p = Hdr 13 "Appearance" "Theme and colour overrides. Overrides are stored separately from the theme, so switching or updating a theme keeps them." "RF_PageList=themes"
$p += Section 100 "Theme"
$p += (Label 128 "Active theme" "Themes are folders in @Resources\Themes. Each provides tokens (Theme.inc) and meter styles (Styles.inc).") + (Val 128 "ThemeLabel()") + (Btn 513 128 "Themes..." "[!ActivateConfig `"#CURRENTCONFIG#`" `"Themes.ini`"]" "Open the Theme Manager" 56)
$p += Section 166 "Overrides"
$p += (Label 194 "Accent colour") + (Val 194 "AccentLabel()") + (Btn 513 194 "Next" (Lua "CycleAccent()") "Next preset of the active theme" 56) + (Btn 575 194 "Custom..." (Lua "CustomAccent(194)") "Type any colour as #RRGGBB or R,G,B, then press Enter" 70)
$p += Stepper 222 "Opacity" "Pct255('UIOpacity')" "UIOpacity" 15 40 255 "Realmforge"
$p += (Label 250 "Reset appearance overrides" "Backs up first, then returns to the theme's own colours.") + (Btn 513 250 "Reset" (Lua "ResetAppearance()") $null 56)
$p | Set-Content -Encoding utf8NoBOM "$out\Appearance.ini"

# ------------------------------------------------------------------ Layouts
$script:n = 0
$p = Hdr 15 "Layouts" "Save which modules are shown, where they sit and whether they are locked. Layouts cover Realmforge only; your other skins are not touched." "RF_PageList=layouts"
$p += Section 100 "Saved layouts"
$p += (Label 128 "Selected layout") + (Val 128 "LayoutLabel()") + (Btn 513 128 "Next" (Lua "CycleLayout()") $null 56)
$p += (Label 156 "Apply selected layout") + (Btn 498 156 "Apply" (Lua "LoadLayout()") $null 116)
$p += (Label 184 "Save current arrangement as...") + (Btn 498 184 "Save as..." (Lua "AskInput('savelayout',176,173,250,'My layout')") "Type a name and press Enter." 116)
$p += (Label 212 "Default arrangement") + (Btn 498 212 "Apply default" (Lua "ApplyDefaultLayout()") "Default positions on the monitor chosen in General." 116)
$p += Section 250 "Share"
$p += (Label 278 "Export selected layout to a file") + (Btn 498 278 "Export..." (Lua "ExportLayoutDialog()") "Choose where to save a copy of the selected layout." 116)
$p += (Label 306 "Import a layout file") + (Btn 498 306 "Import..." (Lua "ImportLayoutDialog()") "Browse for a Realmforge layout (.inc) file." 116)
$p += (Label 334 "Layouts folder") + (Btn 498 334 "Open folder" (Lua "OpenLayoutsFolder()") $null 116)
$p += Section 372 "Options"
$p += Toggler 400 "Save the desktop work area with layouts" "Layout_WorkArea" "RF_None" "Layouts saved while this is on also restore the work area margins (checked against the monitors connected). Layouts saved without it leave the work area unchanged."
$p | Set-Content -Encoding utf8NoBOM "$out\Appearance.ini".Replace('Appearance','Layouts')

# -------------------------------------------------------------------- Setup
$setupOut = Join-Path $PSScriptRoot "..\Skins\Realmforge\Setup"
New-Item -ItemType Directory -Force $setupOut | Out-Null
function SetupHdr($step, $title, $desc) {
  $prev = "Step$($step-1).ini"
  if ($step -lt 7) { $nextLabel = "Next"; $nextAction = "[!ActivateConfig `"#CURRENTCONFIG#`" `"Step$($step+1).ini`"]" }
  else { $nextLabel = "Finish"; $nextAction = "[!CommandMeasure MeasureRFScript `"FinishSetup()`"]" }
@"
; Realmforge Setup - step $step
[Variables]
@IncludeCore=#@#Core\Core.inc
SetupStep=$step
SetupTitle=$title
SetupPrev=$prev
SetupNextLabel=$nextLabel
SetupNextAction=$nextAction
@IncludeFrame=#@#Setup\Frame.inc

[MeterStepDesc]
Meter=String
MeterStyle=StyleHint
Y=76
Text=$desc

"@
}
function Later($y, $text) {
  $script:n++
@"
[MeterLater$($script:n)]
Meter=String
MeterStyle=StyleHint
FontColor=#T_ColWarn#
Y=$y
Text=$text

"@
}
$script:n = 0
$p = SetupHdr 1 "Display" "Choose the monitor Realmforge uses and how large the interface should be. Changes apply immediately."
$p += (Label 128 "Monitor") + (Val 128 "MonitorLabel()") + (Btn 513 128 "Next" (Lua "Cycle('Monitor','RF_None')") $null 56)
$p += Stepper 156 "Interface scale" "Pct('UIScale')" "UIScale" 0.1 0.5 2.5 "Realmforge"
# Rainmeter's installer opens this page after every install, upgrades too.
$p += @"
[MeterAlreadySetUp]
Meter=String
MeterStyle=StyleHint
FontColor=#T_ColAccent#
Y=100
Hidden=(#RF_FirstRunDone#=0)
Text=Realmforge is already set up and your settings were kept. Close this window, or step through to review them.

"@
$p | Set-Content -Encoding utf8NoBOM "$setupOut\Step1.ini"

$script:n = 0
$p = SetupHdr 2 "Clock" "How the Clock & Date module shows time."
$p += Toggler 128 "24-hour time" "Clock_24h" "RF_Clock"
$p += Toggler 156 "Show seconds" "Clock_Seconds" "RF_Clock"
$p += (Label 184 "Date format") + (Val 184 "DatePreview()") + (Btn 513 184 "Next" (Lua "Cycle('Clock_DateFormat','RF_Clock')") $null 56)
$p += (Label 212 "Preview") + (Val 212 "ClockPreview()")
$p | Set-Content -Encoding utf8NoBOM "$setupOut\Step2.ini"

$script:n = 0
$p = SetupHdr 3 "Weather" "Use WeatherAPI.com with your own free key, or skip weather."
$p += (GeoMeasure) + (WxTestMeasure)
$p += (Label 100 "Provider") + (Val 100 "WxProviderLabel()")
$p += (Btn 300 124 "Use WeatherAPI.com" (Lua "WxProvider('WeatherAPI')") "Uses your own free WeatherAPI.com account and key." 128) + (Btn 434 124 "Skip weather" (Lua "WxProvider('Off')") "Skip weather; the Weather module is hidden." 80)
$p += DynHint 142 "WxSummary()"
$p += (Label 188 "Your API key" "Stored only on this computer. Never in settings, backups, layouts or logs.") + (Val 188 "WxKeyLabel()")
$p += (Btn 400 212 "Sign up" (Lua "WxLink('signup')") "Create your own free account" 56) + (Btn 462 212 "Enter..." (Lua "WxKeyAsk(212)") "Paste your own key and press Enter (typed masked)" 56) + (Btn 516 212 "Test" (Lua "WxTest()") "Send one request to check the key" 40)
$p += (Label 238 "Location") + (Val 238 "WeatherPlaceLabel()") + (Btn 513 238 "Search..." (Lua "GeoAsk(238)") "Type a city or postal code and press Enter" 56)
$p += GeoResults 258 3
$p += DynHint 320 "WxSearchCredit()"
$p | Set-Content -Encoding utf8NoBOM "$setupOut\Step3.ini"

$script:n = 0
$p = SetupHdr 4 "Storage drives" "Which drives the Storage Manager shows. Detect finds the drives on this computer."
$p += (Label 128 "Drives shown") + (Val 128 "DrivesLabel()") + (Btn 513 128 "Detect" (Lua "DetectDrives()") "Find the fixed and removable drives on this computer." 56)
$p | Set-Content -Encoding utf8NoBOM "$setupOut\Step4.ini"

$script:n = 0
$p = SetupHdr 5 "Modules" "Choose which modules to show. Only modules available in this version are listed."
$cols = @(@("CPU","Memory","GPU","Network","Storage","Performance","Clock","Weather"),
          @("Profile","Launcher","Library","Media","Tasks","Notifications","SystemControls","Wallpaper"))
foreach ($c in 0,1) {
  $y = 104
  $lx = 24 + 290 * $c
  foreach ($m in $cols[$c]) {
    $p += @"
[MeterSetupMod$m]
Meter=String
MeterStyle=StyleLabel
X=$lx
Y=$y
DynamicVariables=1
Text=#Mod_$($m)_Name#

[MeterSetupState$m]
Meter=String
MeterStyle=StyleBtnWide
X=$($lx + 222)
Y=$y
W=70
DynamicVariables=1
Text=[&MeasureRFScript:ModState('$m')]
ToolTipText=Click to show or hide
LeftMouseUpAction=$(Lua "ToggleModule('$m')")

"@
    $y += 26
  }
}
$p += Hint 318 "Performance Panel combines CPU, memory, GPU, disk and network; use it instead of the individual monitors."
$p | Set-Content -Encoding utf8NoBOM "$setupOut\Step5.ini"

$script:n = 0
$p = SetupHdr 6 "Application shortcuts" "Your first launcher shortcuts. Click an empty slot on the bar, or use the editor, to add your own."
$p += (Hint 118 "The Application Launcher starts with common Windows tools: File Explorer, Settings, Task Manager, Notepad, Calculator, Documents, Downloads and Command Prompt.")
$p += (Label 164 "Application Launcher") + (Val 164 "ModState('Launcher')") + (Btn 513 164 "Show/Hide" (Lua "ToggleModule('Launcher')") $null 64)
$p += (Label 192 "Add or change shortcuts") + (Btn 498 192 "Open editor" "[!ActivateConfig `"Realmforge\ControlPanel`" `"Launcher.ini`"]" "Browse for applications, files and folders, add websites and pick icons." 116)
$p | Set-Content -Encoding utf8NoBOM "$setupOut\Step6.ini"

$script:n = 0
$p = SetupHdr 7 "Layout" "Place the shown modules in their default positions on the chosen monitor, or keep them where they are. Then choose Finish."
$p += (Label 128 "Default layout") + (Btn 498 128 "Apply default layout" (Lua "ApplyDefaultLayout()") $null 130)
$p += (Label 156 "Lock positions") + (Val 156 "OnOff('LockAll')") + (Btn 513 156 "Toggle" (Lua "Toggle('LockAll','Realmforge')") $null 56)
$p | Set-Content -Encoding utf8NoBOM "$setupOut\Step7.ini"

# =============================================================== Phase C ====

function NB($x, $y, $text, $call, $tip) { Btn $x $y $text (Lua $call) $tip 40 }

# Shared shortcut editor rows (same for launcher bars, library, folders).
function Editor($y, [switch]$FolderOnly) {
  $p = (Label $y "Selected") + (Val $y "ItemLabel()") +
       (NB 506 $y "<" "SelItem(-1)" "Previous") + (NB 548 $y ">" "SelItem(1)" "Next") +
       (NB 590 $y "<<" "MoveShortcut(-1)" "Move earlier") + (NB 632 $y ">>" "MoveShortcut(1)" "Move later")
  $y += 28
  $p += (Label $y "Name") + (Val $y "Field('Name')") + (Btn 548 $y "Edit name" (Lua "EditField('Name',$y)") $null 124)
  $y += 28
  if ($FolderOnly) {
    $p += (Label $y "Folder") + (Val $y "Field('Target')") + (Btn 548 $y "Browse..." (Lua "Browse('folder')") $null 124)
  } else {
    $p += (Label $y "Target" "What the shortcut opens: an application, file, folder or website/URI.") + (Val $y "Field('Target')") +
      (NB 506 $y "App" "Browse('app')" "Browse for an application") + (NB 548 $y "File" "Browse('file')" "Browse for a file") +
      (NB 590 $y "Folder" "Browse('folder')" "Browse for a folder") + (NB 632 $y "URL" "EditField('url',$y)" "Type a website address or URI")
    $y += 28
    $p += (Label $y "Arguments" "Optional command-line arguments for applications.") + (Val $y "Field('Args')") + (Btn 548 $y "Edit arguments" (Lua "EditField('Args',$y)") $null 124)
  }
  $y += 28
  $script:n++
  $p += (Label $y "Icon") + (Val $y "Field('Icon')") + @"
[MeterIconPreview$($script:n)]
Meter=Image
ImageName=[&MeasureRFScript:IconPreview()]
X=294
Y=$($y-11)
W=22
H=22
PreserveAspectRatio=1
DynamicVariables=1

"@ + (NB 506 $y "Auto" "IconAuto()" "Use the application's or file's own icon") + (NB 548 $y "Next" "IconCycle()" "Next icon from the theme's icon library") +
     (Btn 611 $y "Image..." (Lua "IconBrowse()") "Use your own image file" 82)
  $y += 28
  $p += (Label $y "Tooltip") + (Val $y "Field('Tip')") + (Btn 548 $y "Edit tooltip" (Lua "EditField('Tip',$y)") $null 124)
  $y += 32
  $p += (Btn 216 $y "Test" (Lua "TestShortcut()") "Run this shortcut now" 76) + (Btn 300 $y "Clear" (Lua "ClearShortcut()") "Make this slot empty" 76)
  return $p
}

# ----------------------------------------------------- System Monitoring 2
$script:n = 0
$p = Hdr 7 "System Monitoring" "GPU and network modules. GPU temperature has no native source and shows as unavailable."
$p += MonTabs
$p += Section 100 "GPU Monitor"
$p += (Label 128 "Display adapter" "Reads the adapter name and dedicated memory size reported by the driver.") + (Val 128 "GpuLabel()") + (Btn 513 128 "Detect" (Lua "DetectGPU()") $null 56)
$p += Stepper 156 "Module scale" "Pct('GPU_Scale')" "GPU_Scale" 0.1 0.5 2.5 "RF_GPU"
$p += Stepper 184 "Update interval" "Ms('GPU_UpdateMs')" "GPU_UpdateMs" 500 1000 5000 "RF_GPU"
$p += (Label 212 "Reset GPU module") + (Btn 513 212 "Reset" (Lua "ResetModule('GPU','GPU_')") $null 56)
$p += Section 250 "Network Monitor"
$p += Stepper 278 "Module scale" "Pct('Network_Scale')" "Network_Scale" 0.1 0.5 2.5 "RF_Network"
$p += Stepper 306 "Update interval" "Ms('Network_UpdateMs')" "Network_UpdateMs" 1000 1000 10000 "RF_Network"
$p += (Label 334 "Reset Network module") + (Btn 513 334 "Reset" (Lua "ResetModule('Network','Network_')") $null 56)
$p | Set-Content -Encoding utf8NoBOM "$out\Monitoring2.ini"

# ------------------------------------------------------ Application Launcher
$script:n = 0
$ex = "@IncludeShortcuts=#@#Core\Shortcuts.inc`nRF_Editor=bar`nRF_PageList=icons|profiles"
$p = Hdr 3 "Application Launcher" "Up to three bars of 12 slots. Right-click a slot on the desktop to edit it here." $ex
$p += (Label 96 "Bar") + (Val 96 "GroupLabel()") + (NB 506 96 "<" "SelGroup(-1)" "Previous bar") + (NB 548 96 ">" "SelGroup(1)" "Next bar") + (Btn 611 96 "Show/Hide" (Lua "ToggleCurrentBar()") $null 82)
$p += (Label 124 "Slots / orientation") + (Val 124 "BarSlotsLabel()") + (NB 506 124 "-" "BarStep(-1)" "Fewer slots") + (NB 548 124 "+" "BarStep(1)" "More slots") + (Btn 611 124 "Orientation" (Lua "BarToggleOrient()") "Switch between horizontal and vertical" 82)
$p += (Label 152 "Scale") + (Val 152 "BarScaleLabel()") + (NB 506 152 "-" "BarScaleStep(-0.1)" "Smaller") + (NB 548 152 "+" "BarScaleStep(0.1)" "Larger") + (Btn 611 152 "Reset bar" (Lua "ResetGroup()") "Restore this bar's default shortcuts (backed up first)" 82)
$p += (Label 180 "Profile" "A profile is a complete set of bar shortcuts. Switch profiles to swap every bar at once.") + (Val 180 "ProfileLabel()") + (NB 506 180 "Next" "CycleProfile()" "Switch to the next saved profile") + (Btn 590 180 "Save as..." (Lua "AskInput('profile',176,169,250,'')") "Save the current bars as a new profile" 82)
$p += Section 206 "Slot"
$p += Editor 234
$p | Set-Content -Encoding utf8NoBOM "$out\Launcher.ini"

# ------------------------------------------------------- Application Library
$script:n = 0
$ex = "@IncludeShortcuts=#@#Core\Shortcuts.inc`nRF_Editor=lib`nRF_PageList=icons"
$p = Hdr 4 "Application Library" "Categorised shortcuts, using the same shortcut store and editor as the launcher bars." $ex
$p += (Label 96 "Category") + (Val 96 "GroupLabel()") + (NB 506 96 "<" "SelGroup(-1)" "Previous category") + (NB 548 96 ">" "SelGroup(1)" "Next category") + (Btn 611 96 "Rename" (Lua "RenameCategory(96)") $null 82)
$p += (Label 124 "Categories") + (Btn 452 124 "Add category" (Lua "AddCategory()") $null 96) + (Btn 552 124 "Remove last" (Lua "RemoveCategory()") "Remove the last category and its items (backed up first)" 96) + (Btn 632 124 "Reset" (Lua "ResetGroup()") "Restore this category's default items (backed up first)" 40)
$p += Stepper 152 "Library scale" "Pct('Library_Scale')" "Library_Scale" 0.1 0.5 2.5 "RF_Library"
$p += Section 186 "Item"
$p += Editor 214
$p | Set-Content -Encoding utf8NoBOM "$out\Library.ini"

# ------------------------------------------------------------ Storage Manager
$script:n = 0
$ex = "@IncludeShortcuts=#@#Core\Shortcuts.inc`nRF_Editor=fold`nRF_PageList=icons"
$p = Hdr 8 "Storage Manager" "Drive capacity and folder shortcuts. Click a drive on the desktop to open it." $ex
$p += (Label 100 "Drives shown") + (Val 100 "DrivesLabel()") + (Btn 513 100 "Detect" (Lua "DetectDrives()") "Find the fixed and removable drives on this computer" 56)
$p += Stepper 128 "Capacity refresh" "Ms('Storage_UpdateMs')" "Storage_UpdateMs" 30000 30000 600000 "RF_Storage"
$p += Stepper 156 "Module scale" "Pct('Storage_Scale')" "Storage_Scale" 0.1 0.5 2.5 "RF_Storage"
$p += Section 190 "Folder shortcuts"
$p += Editor 218 -FolderOnly
$p += (Btn 384 358 "Reset folders" (Lua "ResetGroup()") "Restore the default folder shortcuts (backed up first)" 76)
$p | Set-Content -Encoding utf8NoBOM "$out\Storage.ini"

# =============================================================== Phase D ====

# --------------------------------------------------------------- sidebar ----
# Generated so page order and highlight positions stay in one place.
$nav = @(
  @("General", "General.ini"), @("Modules", "Modules.ini"), @("Profile", "Profile.ini"),
  @("App Launcher", "Launcher.ini"), @("App Library", "Library.ini"), @("Clock & Date", "Clock.ini"),
  @("Weather", "Weather.ini"), @("System Monitoring", "Monitoring.ini"), @("Storage", "Storage.ini"),
  @("Media", "Media.ini"), @("Tasks & Notes", "Tasks.ini"), @("Notifications", "Notifications.ini"),
  @("Themes", "Themes.ini"), @("Appearance", "Appearance.ini"), @("Wallpaper", "Wallpaper.ini"),
  @("Layouts", "Layouts.ini"), @("Work Area", "WorkArea.ini"), @("Advanced", "Advanced.ini")
)
$navOut = @"
; Realmforge Control Panel - sidebar (generated by tools\gen-controlpanel.ps1)
[MeterNavHighlight]
Meter=Image
SolidColor=#T_ColNavSel#
X=14
Y=(34+22*#CP_NavIndex#)
W=148
H=20

"@
for ($k = 0; $k -lt $nav.Count; $k++) {
  $navOut += @"
[MeterNav$k]
Meter=String
MeterStyle=StyleNav
Y=$(44 + 22 * $k)
Text=$($nav[$k][0])
LeftMouseUpAction=[!ActivateConfig "#CURRENTCONFIG#" "$($nav[$k][1])"]

"@
}
$navOut | Set-Content -Encoding utf8NoBOM (Join-Path $PSScriptRoot "..\Skins\Realmforge\@Resources\ControlPanel\Nav.inc")

# ------------------------------------------------------------------ Profile
$script:n = 0
$p = Hdr 2 "User Profile" "Name, picture and system details shown by the User Profile module. Everything here is optional."
$p += Section 100 "Identity"
$p += (Label 128 "Display name") + (Val 128 "ProfileNameLabel()") + (Btn 520 128 "Edit" (Lua "EditProfileName(128)") "Type a name and press Enter" 80) + (Btn 610 128 "Use account" (Lua "ClearProfileName()") "Show the Windows account name" 84)
$p += (Label 156 "Picture") + (Val 156 "AvatarLabel()") + (Btn 520 156 "Browse..." (Lua "AvatarBrowse()") "Choose an image; a 128-pixel copy is stored in your Realmforge folder" 80) + (Btn 610 156 "Placeholder" (Lua "AvatarReset()") "Use the theme's placeholder picture" 84)
$p += Section 194 "Show on the module"
$p += Toggler 222 "Picture" "Profile_ShowAvatar" "RF_Profile"
$p += Toggler 250 "Account name" "Profile_ShowAccount" "RF_Profile" "The Windows user name, useful when the display name differs."
$p += Toggler 278 "Computer name" "Profile_ShowComputer" "RF_Profile"
$p += Toggler 306 "Uptime" "Profile_ShowUptime" "RF_Profile"
$p += Section 344 "Display"
$p += Stepper 372 "Module scale" "Pct('Profile_Scale')" "Profile_Scale" 0.1 0.5 2.5 "RF_Profile"
$p += (Label 400 "Reset User Profile") + (Btn 513 400 "Reset" (Lua "ResetModule('Profile','Profile_')") $null 56)
$p | Set-Content -Encoding utf8NoBOM "$out\Profile.ini"

# ------------------------------------------------------------------ Weather
$script:n = 0
$p = Hdr 6 "Weather" "Choose the weather service, enter your own key if it needs one, and set your location."
$p += (GeoMeasure) + (WxTestMeasure) + (WxTabs)
$p += Section 100 "Weather provider"
$p += (Label 128 "Provider") + (Val 128 "WxProviderLabel()")
$p += (Label 152 "Choose") + (Btn 330 152 "WeatherAPI.com" (Lua "WxProvider('WeatherAPI')") "Uses your own free WeatherAPI.com account and key." 104) + (Btn 440 152 "Turn off" (Lua "WxProvider('Off')") "No weather requests; hides the Weather module." 70)
$p += DynHint 172 "WxSummary()"
$p += (Label 222 "Provider pages") + (Btn 460 222 "Sign up" (Lua "WxLink('signup')") "Create your own free account (providers that need a key)" 60) + (Btn 520 222 "Docs" (Lua "WxLink('docs')") "Provider documentation" 50) + (Btn 580 222 "Terms" (Lua "WxLink('terms')") "Provider terms of use" 54)
$p += (Label 250 "Your API key" "Stored only on this computer, in Credentials.ini in the Realmforge user folder. Never in settings, backups, layouts or logs.") + (Val 250 "WxKeyLabel()") + (Btn 510 250 "Enter..." (Lua "WxKeyAsk(250)") "Paste your own key and press Enter (typed masked)" 56) + (Btn 563 250 "Test" (Lua "WxTest()") "Send one request to check the key" 40) + (Btn 618 250 "Remove" (Lua "WxKeyRemove()") "Delete the key from this computer" 56)
$p += Section 282 "Location"
$p += (Label 310 "Location") + (Val 310 "WeatherPlaceLabel()") + (Btn 520 310 "Search..." (Lua "GeoAsk(310)") "Type a city or postal code and press Enter, then click a result" 80) + (Btn 610 310 "Update now" (Lua "WeatherRefresh()") "Fetch the weather now" 84)
$p += GeoResults 332
$p += DynHint 432 "WxSearchCredit()"
$p | Set-Content -Encoding utf8NoBOM "$out\Weather.ini"

$script:n = 0
$p = Hdr 6 "Weather" "How the Weather module shows and refreshes the weather."
$p += WxTabs
$p += Section 100 "Units and updates"
$p += (Label 128 "Units") + (Val 128 "UnitsLabel()") + (Btn 513 128 "Next" (Lua "Cycle('Weather_Units','RF_Weather')") "Automatic, Fahrenheit or Celsius" 56)
$p += (Label 156 "Refresh interval" "Each refresh is one request to the weather provider.") + (Val 156 "RefreshLabel()") + (Btn 498 156 "-" (Lua "Step('Weather_RefreshMin',-15,15,180,'RF_Weather')") "Less often") + (Btn 528 156 "+" (Lua "Step('Weather_RefreshMin',15,15,180,'RF_Weather')") "More minutes between updates")
$p += Toggler 184 "Show forecast" "Weather_ShowForecast" "RF_Weather" "The WeatherAPI.com free plan shows 3 days."
$p += Stepper 212 "Module scale" "Pct('Weather_Scale')" "Weather_Scale" 0.1 0.5 2.5 "RF_Weather"
$p += Hint 250 "While offline the module keeps showing the last update: current conditions for up to 1 hour and the forecast for up to 24 hours, marked with the time of that update."
$p | Set-Content -Encoding utf8NoBOM "$out\Weather2.ini"

# Weather disclaimer. The quoted text is WeatherAPI.com's End-User Disclaimer
# Obligation (https://www.weatherapi.com/terms, checked 2026-12-09); the
# module's short notice links here. Keep it word for word with their terms.
$script:n = 0
$p = Hdr 6 "Weather" "Please read before relying on the Weather module."
$p += WxTabs
$p += Section 100 "Weather disclaimer"
$p += Hint 126 "`"Weather information displayed here is provided for general informational purposes only. Forecasts and conditions are probabilistic and may not be accurate for your specific location or time. This data should not be used as the sole basis for decisions involving personal safety, aviation, marine navigation, emergency planning, or other safety-critical activities. Always consult official meteorological services and relevant authorities for decisions where accuracy is critical.`""
$p += Hint 214 "This applies to all weather shown by Realmforge. Realmforge does not produce weather data; it shows what your chosen provider sends."
$p += Section 262 "Data source"
$p += Hint 288 "Powered by WeatherAPI.com. The disclaimer above is required by their terms."
$p += (Label 320 "WeatherAPI.com") + (Btn 460 320 "Terms" "[`"https://www.weatherapi.com/terms.aspx`"]" "Opens WeatherAPI.com's terms in your browser" 60) + (Btn 526 320 "Docs" "[`"https://www.weatherapi.com/docs/`"]" "Opens WeatherAPI.com's documentation in your browser" 54) + (Btn 586 320 "Attribution" "[`"https://www.weatherapi.com/docs/attribution/`"]" "Opens WeatherAPI.com's attribution guidance in your browser" 84)
$p | Set-Content -Encoding utf8NoBOM "$out\Weather3.ini"
# ------------------------------------------------ System Monitoring 3 (Performance)
$script:n = 0
$p = Hdr 7 "System Monitoring" "The Performance Panel combines CPU, memory, GPU, storage and network. Use it instead of the individual monitors so nothing is measured twice."
$p += MonTabs
$p += Section 100 "Performance Panel readings"
$p += Toggler 128 "CPU" "Performance_ShowCPU" "RF_Performance"
$p += Toggler 156 "Memory" "Performance_ShowMem" "RF_Performance"
$p += Toggler 184 "GPU" "Performance_ShowGPU" "RF_Performance"
$p += Toggler 212 "Storage (first Storage Manager drive)" "Performance_ShowDisk" "RF_Performance"
$p += Toggler 240 "Network" "Performance_ShowNet" "RF_Performance"
$p += Toggler 268 "History graph (CPU and memory)" "Performance_Graph" "RF_Performance"
$p += Section 304 "Display"
$p += Stepper 332 "Update interval" "Ms('Performance_UpdateMs')" "Performance_UpdateMs" 500 500 5000 "RF_Performance"
$p += Stepper 360 "Module scale" "Pct('Performance_Scale')" "Performance_Scale" 0.1 0.5 2.5 "RF_Performance"
$p += (Label 388 "Performance Panel") + (Val 388 "ModState('Performance')") + (Btn 498 388 "Show/Hide" (Lua "ToggleModule('Performance')") $null 56) + (Btn 560 388 "Reset" (Lua "ResetModule('Performance','Performance_')") $null 56)
$p | Set-Content -Encoding utf8NoBOM "$out\Monitoring3.ini"

# -------------------------------------------------------------------- Media
$script:n = 0
$p = Hdr 9 "Media Player" "Playback controls, track details, artwork and system volume."
$p += Section 100 "Player"
$p += (Label 128 "Player" "System works with most modern apps. The others use Rainmeter's NowPlaying plugin.") + (Val 128 "PlayerLabel()") + (Btn 513 128 "Next" (Lua "CycleMedia()") $null 56)
$p += DynHint 146 "PlayerHint()"
$p += (Label 184 "Track details refresh" "System player only: how often the on-demand helper reads the current track (it also reads after each button press). Each read starts and ends a short PowerShell process.") + (Val 184 "PollLabel()") + (Btn 498 184 "-" (Lua "Step('Media_PollSec',-15,0,120,'RF_Media')") "More often / off") + (Btn 528 184 "+" (Lua "Step('Media_PollSec',15,0,300,'RF_Media')") "Less often")
$p += Toggler 212 "Album artwork" "Media_ShowArt" "RF_Media"
$p += Section 250 "Volume"
$p += (Label 278 "Windows sound settings") + (Btn 520 278 "Volume mixer" "[`"ms-settings:apps-volume`"]" "Per-app volume" 80) + (Btn 610 278 "Sound" "[`"ms-settings:sound`"]" "Output device and sound settings" 84)
$p += Hint 296 "The module's volume bar controls the default output device: click to set, scroll to adjust, speaker icon to mute."
$p += Section 330 "Display"
$p += Stepper 358 "Module scale" "Pct('Media_Scale')" "Media_Scale" 0.1 0.5 2.5 "RF_Media"
$p += (Label 386 "Reset Media Player") + (Btn 513 386 "Reset" (Lua "ResetModule('Media','Media_')") $null 56)
$p | Set-Content -Encoding utf8NoBOM "$out\Media.ini"

# -------------------------------------------------------------------- Tasks
$script:n = 0
$p = Hdr 10 "Tasks" "Local task lists, stored only on this computer. Tick tasks off on the module." "RF_Page=tasks"
$p += TaskTabs
$p += (Label 96 "List") + (Val 96 "TaskListLabel()") + (NB 506 96 "<" "TaskSelList(-1)" "Previous list") + (NB 548 96 ">" "TaskSelList(1)" "Next list") + (Btn 611 96 "Rename" (Lua "TaskRenameList(96)") $null 82)
$p += (Label 124 "Lists (up to 3)") + (Btn 520 124 "Add list" (Lua "TaskAddList()") $null 80) + (Btn 610 124 "Remove last" (Lua "TaskRemoveList()") "Remove the last list and its tasks (backed up first)" 84)
$p += Section 158 "Task"
$p += (Label 186 "Selected") + (Val 186 "TaskItemLabel()") + (NB 506 186 "<" "TaskSel(-1)" "Previous") + (NB 548 186 ">" "TaskSel(1)" "Next") + (NB 590 186 "<<" "TaskMove(-1)" "Move up") + (NB 632 186 ">>" "TaskMove(1)" "Move down")
$p += (Label 214 "Text") + (Val 214 "TaskField('Text')") + (Btn 590 214 "Edit text" (Lua "TaskEdit(214)") $null 124)
$p += (Label 242 "Due date" "Optional. Type 2026-12-31, 12/31, today, tomorrow or +3. Overdue tasks are highlighted.") + (Val 242 "TaskField('Due')") + (Btn 548 242 "Set date" (Lua "TaskDueEdit(242)") $null 80) + (Btn 632 242 "Clear" (Lua "TaskDueClear()") $null 40)
$p += (Label 270 "Status") + (Val 270 "TaskField('Done')") + (Btn 590 270 "Done / open" (Lua "TaskToggle()") $null 124)
$p += (Btn 222 304 "Add task" (Lua "TaskAdd(304)") "Type the task and press Enter" 92) + (Btn 322 304 "Delete" (Lua "TaskDelete()") $null 92) + (Btn 438 304 "Clear completed" (Lua "TaskClearDone()") "Delete every completed task in this list" 124)
$p += Section 340 "Display"
$p += (Label 368 "Rows shown") + (Val 368 "Raw('Tasks_Rows')") + (Btn 498 368 "-" (Lua "Step('Tasks_Rows',-1,4,12,'RF_Tasks')") "Fewer") + (Btn 528 368 "+" (Lua "Step('Tasks_Rows',1,4,12,'RF_Tasks')") "More")
$p += Stepper 396 "Module scale" "Pct('Tasks_Scale')" "Tasks_Scale" 0.1 0.5 2.5 "RF_Tasks"
$p | Set-Content -Encoding utf8NoBOM "$out\Tasks.ini"

$script:n = 0
$p = Hdr 10 "Notes" "Short notes shown on the Task Manager's Notes tab. Stored only on this computer." "RF_Page=notes"
$p += TaskTabs
$p += Section 100 "Note"
$p += (Label 128 "Selected") + (Val 128 "NoteLabel()") + (NB 506 128 "<" "NoteSel(-1)" "Previous") + (NB 548 128 ">" "NoteSel(1)" "Next")
$p += (Label 156 "Title") + (Val 156 "NoteField('Title')") + (Btn 590 156 "Edit title" (Lua "NoteEdit('Title',156)") $null 124)
$p += (Label 184 "Text") + (Val 184 "NoteField('Text')") + (Btn 590 184 "Edit text" (Lua "NoteEdit('Text',184)") $null 124)
$p += (Btn 222 218 "Add note" (Lua "NoteAdd(218)") "Type a title and press Enter" 92) + (Btn 322 218 "Delete" (Lua "NoteDelete()") $null 92)
$p += Hint 250 "Up to 6 notes. A note is one paragraph; the module shows its first line, and the whole note as a tooltip."
$p | Set-Content -Encoding utf8NoBOM "$out\Notes.ini"

# ------------------------------------------------------------ Notifications
function Rule($y, $label, $key, $tip, [switch]$NoSeconds) {
  $r = (Label $y $label $tip) + (Val $y "PctRaw('Notify_$($key)Pct')") +
    (Btn 490 $y "-" (Lua "Step('Notify_$($key)Pct',-5,5,100,'RF_Notifications')") "Lower threshold") +
    (Btn 516 $y "+" (Lua "Step('Notify_$($key)Pct',5,5,100,'RF_Notifications')") "Higher threshold")
  if (-not $NoSeconds) {
    $r += (Btn 548 $y "s-" (Lua "Step('Notify_$($key)Sec',-10,10,600,'RF_Notifications')") "Shorter duration") +
          (Btn 574 $y "s+" (Lua "Step('Notify_$($key)Sec',10,10,600,'RF_Notifications')") "Longer duration")
  }
  $r += (Btn 626 $y "[&MeasureRFScript:OnOff('Notify_$key')]" (Lua "Toggle('Notify_$key','RF_Notifications')") "Turn this alert on or off" 48) -replace "Text=\[&", "DynamicVariables=1`nText=[&"
  return $r
}
$script:n = 0
$p = Hdr 11 "Notifications" "Alerts raised by the suite. They appear in the Notification Panel; Windows notifications are not used." "RF_Page=notifications"
$p += Section 100 "Alerts"
$p += Rule 128 "CPU usage" "CPU" "Alert when CPU usage stays at or above the threshold for the set time."
$p += DynHint 141 "ForSeconds('Notify_CPUSec')"
$p += Rule 166 "Memory usage" "Mem" "Alert when memory usage stays at or above the threshold for the set time."
$p += DynHint 179 "ForSeconds('Notify_MemSec')"
$p += Rule 204 "Low disk space" "Disk" "Alert when the first Storage Manager drive has less free space than this." -NoSeconds
$p += Toggler 232 "Weather update failures" "Notify_Weather" "RF_Notifications"
$p += Toggler 260 "Play a sound" "Notify_Sound" "RF_Notifications" "Plays the Windows notification sound when a new alert arrives."
$p += Section 292 "History (newest first)"
foreach ($k in 1..5) { $p += DynHint (314 + ($k-1)*16) "HistoryRow($k)" }
$p += (Btn 222 404 "Dismiss all" (Lua "DismissAllNotifications()") $null 92) + (Btn 322 404 "Clear history" (Lua "ClearHistory()") $null 92) + (Btn 438 404 "Send test" (Lua "TestNotification()") "Post a test notification to the panel" 92)
$p | Set-Content -Encoding utf8NoBOM "$out\Notifications.ini"

# ------------------------------------------------------------------- Themes
$script:n = 0
$p = Hdr 12 "Theme Manager" "Installed themes are folders in @Resources\Themes. Applying a theme keeps your appearance overrides." "RF_PageList=themes"
$p += Section 100 "Installed themes"
foreach ($k in 1..5) {
  $y = 124 + ($k-1)*20
  $p += @"
[MeterThemeMark$k]
Meter=String
MeterStyle=StyleLabel
FontColor=#T_ColAccent#
Y=$y
DynamicVariables=1
Text=[&MeasureRFScript:ThemeRowSelected($k)]

[MeterThemeRow$k]
Meter=String
MeterStyle=StyleLabel
X=(#CX#+16)
Y=$y
W=420
ClipString=1
DynamicVariables=1
Text=[&MeasureRFScript:ThemeRow($k)]
LeftMouseUpAction=$(Lua "ThemeSelect($k)")

"@
}
$p += Section 232 "Selected theme"
$p += (Label 260 "Name") + (Val 260 "ThemeInfo('Name')")
$p += (Label 284 "Author") + (Val 284 "ThemeInfo('Author')")
$p += (Label 308 "Version") + (Val 308 "ThemeInfo('Version')")
$p += (Label 332 "Folder") + (Val 332 "ThemeInfo('Folder')")
$p += DynHint 350 "ThemeInfo('Description')"
$p += @"
[MeterThemePreview]
Meter=Image
ImageName=[&MeasureRFScript:ThemePreview()]
X=490
Y=250
W=160
H=90
PreserveAspectRatio=1
SolidColor=#T_ColSlot#
DynamicVariables=1

[MeterThemePreviewNote]
Meter=String
MeterStyle=StyleHint
X=496
Y=284
W=150
DynamicVariables=1
Text=[&MeasureRFScript:ThemePreviewLabel()]

"@
$p += (Btn 498 396 "Apply theme" (Lua "ThemeApply()") "Switch the whole suite to the selected theme" 116) + (Btn 610 396 "Overrides..." "[!ActivateConfig `"#CURRENTCONFIG#`" `"Appearance.ini`"]" "Colour and opacity overrides" 84)
$p | Set-Content -Encoding utf8NoBOM "$out\Themes.ini"

# ---------------------------------------------------------------- Wallpaper
$script:n = 0
$p = Hdr 14 "Wallpaper" "A library of your own pictures, applied with Windows' wallpaper setting. Nothing is downloaded." "RF_Page=wallpaper"
$p += @"
[MeasureWinWall]
Measure=Registry
RegHKey=HKEY_CURRENT_USER
RegKey=Control Panel\Desktop
RegValue=WallPaper

[MeterWallThumb]
Meter=Image
ImageName=[&MeasureRFScript:WallThumb()]
X=176
Y=124
W=224
H=126
PreserveAspectRatio=2
SolidColor=#T_ColSlot#
DynamicVariables=1

"@
$p += Section 96 "Library"
$p += (DynHint 254 "WallLabel()")
$p += (NB 548 96 "<" "WallSel(-1)" "Previous picture") + (NB 590 96 ">" "WallSel(1)" "Next picture")
$p += (Btn 528 140 "Add pictures..." (Lua "WallAdd()") "Choose one or more pictures; small thumbnails are made once" 220)
$p += (Btn 528 168 "Add current wallpaper" (Lua "WallAddCurrent()") "Add the picture Windows is using now" 220)
$p += (Btn 528 196 "Remove from library" (Lua "WallRemove()") "The picture file itself is not deleted" 220)
$p += (Btn 528 232 "Apply as wallpaper" (Lua "WallApply()") $null 220)
$p += Section 280 "Options"
$p += (Label 308 "Fit") + (Val 308 "Raw('Wallpaper_Fit')") + (Btn 513 308 "Next" (Lua "Cycle('Wallpaper_Fit','RF_Wallpaper')") "Fill, Fit, Stretch, Center, Tile or Span" 56)
$p += (Label 336 "Windows wallpaper now") + (Val 336 "WinWallLabel()") + (Btn 513 336 "Windows..." (Lua "OpenWindowsBackground()") "Open Windows background settings (slideshow, Spotlight, colours)" 56)
$p += Toggler 364 "Apply theme and wallpaper saved with layouts" "Layout_Extras" "RF_None" "Layouts record the theme and the wallpaper last applied through Realmforge."
$p += Stepper 392 "Module scale" "Pct('Wallpaper_Scale')" "Wallpaper_Scale" 0.1 0.5 2.5 "RF_Wallpaper"
$p | Set-Content -Encoding utf8NoBOM "$out\Wallpaper.ini"

# ------------------------------------------------------- Desktop Work Area
function Margin($y, $edge, $name) {
  (Label $y $name) + (Val $y "WAMargin('$edge')") +
  (Btn 498 $y "-" (Lua "WAStep('$edge',-10)") "10 px less") +
  (Btn 528 $y "+" (Lua "WAStep('$edge',10)") "10 px more") +
  (Btn 573 $y "Edit" (Lua "WAEdit('$edge',$y)") "Type a value in pixels and press Enter" 44)
}
$script:n = 0
$p = Hdr 16 "Desktop Work Area" "Reserve screen edges for your modules so maximized windows stop beside them. Uses Rainmeter's own work area setting; the taskbar keeps its space." "RF_Page=workarea`nWAP_X=176`nWAP_Y=340`nWAP_W=0`nWAP_H=0`nWAP_FX=176`nWAP_FY=340`nWAP_FW=0`nWAP_FH=0`nWAP_TBLW=0`nWAP_TBTH=0`nWAP_TBRW=0`nWAP_TBBH=0`nWAP_TBRX=176`nWAP_TBBY=340`nWAP_Free="
$p += Section 100 "Reservation"
$p += (Label 128 "Reserve space for modules" "Off by default. Quitting Rainmeter always gives the space back to Windows.") + (Val 128 "WAStateLabel()") + (Btn 513 128 "Toggle" (Lua "WAToggle()") $null 56)
$p += (Label 154 "Keep it in place" "Windows resets the work area when a fullscreen app opens or closes, or when another program changes it. While this is on, a hidden Realmforge skin puts the reservation back a few seconds later.") + (Val 154 "WAKeepLabel()") + (Btn 513 154 "Toggle" (Lua "WAKeepToggle()") $null 56)
$p += (Label 180 "Monitor") + (Val 180 "WAMonitorLabel()") + (Btn 513 180 "Next" (Lua "WACycleMonitor()") $null 56)
$p += Section 210 "Margins (pixels, beyond the taskbar)"
$p += Margin 236 "L" "Left"
$p += Margin 262 "T" "Top"
$p += Margin 288 "R" "Right"
$p += Margin 314 "B" "Bottom"
$p += @"
[MeterWAScreen]
Meter=Image
SolidColor=#T_ColAccent#
X=#WAP_X#
Y=#WAP_Y#
W=#WAP_W#
H=#WAP_H#
DynamicVariables=1
ToolTipText=Reserved for modules

[MeterWATaskbarL]
Meter=Image
SolidColor=#T_ColTextDim#
X=#WAP_X#
Y=#WAP_Y#
W=#WAP_TBLW#
H=#WAP_H#
DynamicVariables=1

[MeterWATaskbarT]
Meter=Image
SolidColor=#T_ColTextDim#
X=#WAP_X#
Y=#WAP_Y#
W=#WAP_W#
H=#WAP_TBTH#
DynamicVariables=1

[MeterWATaskbarR]
Meter=Image
SolidColor=#T_ColTextDim#
X=#WAP_TBRX#
Y=#WAP_Y#
W=#WAP_TBRW#
H=#WAP_H#
DynamicVariables=1

[MeterWATaskbarB]
Meter=Image
SolidColor=#T_ColTextDim#
X=#WAP_X#
Y=#WAP_TBBY#
W=#WAP_W#
H=#WAP_TBBH#
DynamicVariables=1

[MeterWAFree]
Meter=Image
SolidColor=#T_ColSlot#
X=#WAP_FX#
Y=#WAP_FY#
W=#WAP_FW#
H=#WAP_FH#
DynamicVariables=1
ToolTipText=Space for maximized applications

[MeterWAFreeText]
Meter=String
MeterStyle=StyleHint
X=(#WAP_FX#+#WAP_FW#/2)
Y=(#WAP_FY#+#WAP_FH#/2)
W=#WAP_FW#
StringAlign=CenterCenter
ClipString=1
DynamicVariables=1
Text=#WAP_Free#

[MeterWALegend]
Meter=String
MeterStyle=StyleHint
X=360
Y=346
W=110
ClipString=2
Text=Accent: reserved#CRLF#Grey: taskbar

"@
$p += (Btn 560 344 "Apply" (Lua "WAApply()") "Reserve the margins above. Rainmeter reloads its skins once." 150)
$p += (Btn 560 368 "Restore Windows work area" (Lua "WARestore()") "Give the space back to Windows. Your margins are kept." 150)
$p += (Btn 560 392 "Reset margins" (Lua "WAReset()") "Set this monitor's margins to 0 (not applied until Apply)" 150)
$p += (Btn 560 416 "Fit to modules" (Lua "WAFit()") "Measure the modules docked to each edge of this monitor and fill in the margins (not applied until Apply)" 150)
$p | Set-Content -Encoding utf8NoBOM "$out\WorkArea.ini"
"pages written"
