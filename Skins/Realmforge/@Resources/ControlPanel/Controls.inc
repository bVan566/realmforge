; ============================================================================
; Realmforge - shared controls for configuration skins (Control Panel and
; Setup wizard): script measures and control meter styles. The including
; skin defines CX (content left edge), CPW (window width) and RF_Status.
; ============================================================================
; ---------------------------------------------------------------- measures --
[MeasureRFScript]
Measure=Script
ScriptFile=#@#Scripts\Realmforge.lua

[MeasureRFMkDir]
Measure=Plugin
Plugin=RunCommand
Program=cmd.exe
Parameter=/c for %d in (Backups Layouts Shortcuts Icons Wallpapers) do if not exist "#RF_UserDir#%d" mkdir "#RF_UserDir#%d"
State=Hide
FinishAction=[!CommandMeasure MeasureRFScript "Bootstrap()"][!Refresh]

; On-demand folder listing (themes, layouts). Lua sets Parameter, runs it,
; and reads the output in FinishAction. Nothing runs until a page asks.
[MeasureRFList]
Measure=Plugin
Plugin=RunCommand
Program=cmd.exe
Parameter=/c echo.
State=Hide
OutputType=ANSI
DynamicVariables=1
FinishAction=[!CommandMeasure MeasureRFScript "ListDone()"]

; On-demand helper (Helpers\Helper.ps1): dialogs, icon extraction, hardware
; detection. Lua sets Parameter and runs it; output is read in HelperDone().
[MeasureRFHelper]
Measure=Plugin
Plugin=RunCommand
Program=powershell.exe
Parameter=-NoProfile -Command exit
State=Hide
OutputType=UTF8
DynamicVariables=1
FinishAction=[!CommandMeasure MeasureRFScript "HelperDone()"]

; Generic text input. Lua positions it and records what the text is for
; (AskInput), then InputDone() receives it. Triple quotes keep any quote
; characters the user types from breaking the bang.
[MeasureRFInput]
Measure=Plugin
Plugin=InputText
SolidColor=#T_ColButtonHover#
FontColor=#T_ColText#
FontFace=#T_Font#
FontSize=#T_SizeText#
X=0
Y=0
W=200
H=22
DefaultValue=
DynamicVariables=1
Command1=[!SetVariable RF_Input """$UserInput$"""][!CommandMeasure MeasureRFScript "InputDone()"]
; ------------------------------------------------------------------ styles --
[StyleSection]
FontFace=#T_Font#
FontSize=#T_SizeTitle#
FontWeight=600
FontColor=#T_ColAccent#
AntiAlias=1
X=#CX#

[StyleLabel]
FontFace=#T_Font#
FontSize=#T_SizeText#
FontColor=#T_ColText#
AntiAlias=1
X=#CX#
StringAlign=LeftCenter

[StyleHint]
FontFace=#T_Font#
FontSize=#T_SizeSmall#
FontColor=#T_ColTextDim#
AntiAlias=1
X=#CX#
ClipString=2
W=(#CPW#-#CX#-20)

[StyleVal]
FontFace=#T_FontMono#
FontSize=#T_SizeText#
FontColor=#T_ColText#
AntiAlias=1
X=470
W=180
ClipString=1
StringAlign=RightCenter
DynamicVariables=1

[StyleBtn]
FontFace=#T_Font#
FontSize=#T_SizeText#
FontColor=#T_ColText#
SolidColor=#T_ColButton#
AntiAlias=1
StringAlign=CenterCenter
W=26
H=20
MouseOverAction=[!SetOption #CURRENTSECTION# SolidColor "#T_ColButtonHover#"][!UpdateMeter #CURRENTSECTION#][!Redraw]
MouseLeaveAction=[!SetOption #CURRENTSECTION# SolidColor "#T_ColButton#"][!UpdateMeter #CURRENTSECTION#][!Redraw]

[StyleBtnWide]
FontFace=#T_Font#
FontSize=#T_SizeText#
FontColor=#T_ColText#
SolidColor=#T_ColButton#
AntiAlias=1
StringAlign=CenterCenter
H=22
MouseOverAction=[!SetOption #CURRENTSECTION# SolidColor "#T_ColButtonHover#"][!UpdateMeter #CURRENTSECTION#][!Redraw]
MouseLeaveAction=[!SetOption #CURRENTSECTION# SolidColor "#T_ColButton#"][!UpdateMeter #CURRENTSECTION#][!Redraw]

