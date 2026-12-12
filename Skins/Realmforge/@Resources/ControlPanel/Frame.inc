; ============================================================================
; Realmforge Control Panel - shared frame
; Every page of the Control Panel is a separate .ini in the same config, so
; switching pages is a native !ActivateConfig and keeps the window position.
; Each page sets CP_NavIndex (sidebar highlight) and includes this file.
; Settings save immediately when changed; there is no separate Save step.
; ============================================================================

[Rainmeter]
Update=1000
Group=RF_ControlPanel
AccurateText=1
OnRefreshAction=[!ZPos 1]
ContextTitle=Close Realmforge Settings
ContextAction=[!DeactivateConfig]

[Variables]
S=1
CPW=660
CPH=470
CX=176
RF_Status=Changes save automatically and apply immediately.

@IncludeControls=#@#ControlPanel\Controls.inc

; ------------------------------------------------------------------ styles --
[StyleNav]
FontFace=#T_Font#
FontSize=#T_SizeText#
FontColor=#T_ColText#
AntiAlias=1
X=14
W=148
H=20
StringAlign=LeftCenter
Padding=8,0,0,0
SolidColor=0,0,0,1
MouseOverAction=[!SetOption #CURRENTSECTION# SolidColor "#T_ColButton#"][!UpdateMeter #CURRENTSECTION#][!Redraw]
MouseLeaveAction=[!SetOption #CURRENTSECTION# SolidColor "0,0,0,1"][!UpdateMeter #CURRENTSECTION#][!Redraw]

; ------------------------------------------------------------------ frame ---
[MeterCPBack]
Meter=Image
SolidColor=#T_ColDialog#
W=#CPW#
H=#CPH#

[MeterCPHeader]
Meter=Image
SolidColor=#T_ColHeader#
W=#CPW#
H=32

[MeterCPTitle]
Meter=String
FontFace=#T_Font#
FontSize=#T_SizeTitle#
FontWeight=600
FontColor=#T_ColText#
AntiAlias=1
X=14
Y=16
StringAlign=LeftCenter
Text=Realmforge Settings

[MeterCPVersion]
Meter=String
FontFace=#T_Font#
FontSize=#T_SizeSmall#
FontColor=#T_ColTextDim#
AntiAlias=1
X=6R
Y=17
StringAlign=LeftCenter
Text=v#RF_Version#  |  theme: #T_Name#

[MeterCPClose]
Meter=String
MeterStyle=StyleBtn
X=(#CPW#-22)
Y=16
Text=X
ToolTipText=Close
LeftMouseUpAction=[!DeactivateConfig]

[MeterCPSidebar]
Meter=Image
SolidColor=0,0,0,40
X=0
Y=32
W=164
H=(#CPH#-32-34)

@IncludeNav=#@#ControlPanel\Nav.inc

[MeterCPFooter]
Meter=Image
SolidColor=#T_ColHeader#
X=0
Y=(#CPH#-34)
W=#CPW#
H=34

[MeterCPStatus]
Meter=String
FontFace=#T_Font#
FontSize=#T_SizeSmall#
FontColor=#T_ColTextDim#
AntiAlias=1
X=14
Y=(#CPH#-17)
W=400
ClipString=1
StringAlign=LeftCenter
DynamicVariables=1
Text=#RF_Status#

[MeterCPBackup]
Meter=String
MeterStyle=StyleBtnWide
X=(#CPW#-178)
Y=(#CPH#-17)
W=96
Text=Back up now
ToolTipText=Save a copy of all your settings. Restore it from Advanced.
LeftMouseUpAction=[!CommandMeasure MeasureRFScript "Backup()"]

[MeterCPDone]
Meter=String
MeterStyle=StyleBtnWide
X=(#CPW#-60)
Y=(#CPH#-17)
W=96
Text=Close
LeftMouseUpAction=[!DeactivateConfig]

; ------------------------------------------------------------ page content --
