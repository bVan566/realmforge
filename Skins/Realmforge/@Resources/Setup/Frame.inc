; ============================================================================
; Realmforge Setup (first-run wizard) - shared frame
; Each step is a separate .ini in Realmforge\Setup; Back/Next switch files
; with !ActivateConfig, so the window keeps its place. Every step can be
; skipped, and "Skip setup" keeps all defaults. Pages set SetupStep,
; SetupTitle, SetupPrev and SetupNext before including this file.
; ============================================================================

[Rainmeter]
Update=1000
Group=RF_Setup
AccurateText=1
OnRefreshAction=[!ZPos 1]
ContextTitle=Close setup
ContextAction=[!DeactivateConfig]

[Variables]
S=1
CPW=600
CPH=380
CX=24
SetupSteps=7
RF_Status=You can change everything later in Realmforge Settings.
@IncludeControls=#@#ControlPanel\Controls.inc

; A new install opens the wizard at 0,0 (Rainmeter's default for a new
; config): centre it on the primary work area once. Later opens keep the
; position the user chose.
[MeasureSetupCentre]
Measure=Calc
Formula=((#CURRENTCONFIGX#=0) && (#CURRENTCONFIGY#=0)) ? 1 : 0
UpdateDivider=-1
IfCondition=MeasureSetupCentre=1
IfTrueAction=[!Move ((#WORKAREAWIDTH#-#CPW#)/2+#WORKAREAX#) ((#WORKAREAHEIGHT#-#CPH#)/2+#WORKAREAY#)]

[MeterSetupBack]
Meter=Image
SolidColor=#T_ColDialog#
W=#CPW#
H=#CPH#

[MeterSetupHeader]
Meter=Image
SolidColor=#T_ColHeader#
W=#CPW#
H=32

[MeterSetupTitle]
Meter=String
FontFace=#T_Font#
FontSize=#T_SizeTitle#
FontWeight=600
FontColor=#T_ColText#
AntiAlias=1
X=#CX#
Y=16
StringAlign=LeftCenter
Text=Realmforge Setup

[MeterSetupStepOf]
Meter=String
FontFace=#T_Font#
FontSize=#T_SizeSmall#
FontColor=#T_ColTextDim#
AntiAlias=1
X=(#CPW#-#CX#)
Y=16
StringAlign=RightCenter
Text=Step #SetupStep# of #SetupSteps#

[MeterSetupProgressBack]
Meter=Image
SolidColor=#T_ColBarBack#
X=0
Y=32
W=#CPW#
H=3

[MeterSetupProgress]
Meter=Image
SolidColor=#T_ColAccent#
X=0
Y=32
W=(#CPW#*#SetupStep#/#SetupSteps#)
H=3

[MeterSetupFooter]
Meter=Image
SolidColor=#T_ColHeader#
X=0
Y=(#CPH#-40)
W=#CPW#
H=40

[MeterSetupStatus]
Meter=String
FontFace=#T_Font#
FontSize=#T_SizeSmall#
FontColor=#T_ColTextDim#
AntiAlias=1
X=#CX#
Y=(#CPH#-20)
W=250
ClipString=1
StringAlign=LeftCenter
DynamicVariables=1
Text=#RF_Status#

[MeterSetupSkipAll]
Meter=String
MeterStyle=StyleBtnWide
X=(#CPW#-270)
Y=(#CPH#-20)
W=84
Text=Skip setup
ToolTipText=Keep the defaults: show the available modules in the default layout.
LeftMouseUpAction=[!CommandMeasure MeasureRFScript "SkipSetup()"]

[MeterSetupPrev]
Meter=String
MeterStyle=StyleBtnWide
X=(#CPW#-176)
Y=(#CPH#-20)
W=76
Text=Back
Hidden=(#SetupStep#=1)
LeftMouseUpAction=[!ActivateConfig "#CURRENTCONFIG#" "#SetupPrev#"]

[MeterSetupNext]
Meter=String
MeterStyle=StyleBtnWide
X=(#CPW#-62)
Y=(#CPH#-20)
W=96
Text=#SetupNextLabel#
LeftMouseUpAction=#SetupNextAction#

; -------------------------------------------------------------- step body --
[MeterStepTitle]
Meter=String
MeterStyle=StyleSection
FontSize=13
Y=52
Text=#SetupTitle#
