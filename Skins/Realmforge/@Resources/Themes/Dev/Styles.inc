; ============================================================================
; Theme: Dev - meter styles
; Modules reference these styles by name and supply geometry (X/Y/W/H).
; A future theme can swap SolidColor for ImageName + ScaleMargins (9-slice
; frames), BarColor for BarImage, and so on, without touching module logic.
; Geometry multiplies by #S#, the module's effective scale.
; ============================================================================

[StyleFrame]
SolidColor=#T_ColPanel#

[StyleHeader]
SolidColor=#T_ColHeader#

[StyleTitle]
FontFace=#T_Font#
FontSize=(#T_SizeTitle#*#S#)
FontWeight=600
FontColor=#T_ColText#
AntiAlias=1
StringAlign=LeftCenter

[StyleText]
FontFace=#T_Font#
FontSize=(#T_SizeText#*#S#)
FontColor=#T_ColText#
AntiAlias=1

[StyleTextDim]
FontFace=#T_Font#
FontSize=(#T_SizeSmall#*#S#)
FontColor=#T_ColTextDim#
AntiAlias=1

[StyleValue]
FontFace=#T_FontMono#
FontSize=(#T_SizeText#*#S#)
FontColor=#T_ColText#
AntiAlias=1
StringAlign=Right

[StyleBig]
FontFace=#T_Font#
FontSize=(#T_SizeBig#*#S#)
FontWeight=300
FontColor=#T_ColText#
AntiAlias=1

[StyleBar]
BarOrientation=Horizontal
SolidColor=#T_ColBarBack#
BarColor=#T_ColAccent#

[StyleButton]
FontFace=#T_Font#
FontSize=(#T_SizeText#*#S#)
FontColor=#T_ColText#
SolidColor=#T_ColButton#
AntiAlias=1
StringAlign=CenterCenter
Padding=(6*#S#),(2*#S#),(6*#S#),(2*#S#)
MouseOverAction=[!SetOption #CURRENTSECTION# SolidColor "#T_ColButtonHover#"][!UpdateMeter #CURRENTSECTION#][!Redraw]
MouseLeaveAction=[!SetOption #CURRENTSECTION# SolidColor "#T_ColButton#"][!UpdateMeter #CURRENTSECTION#][!Redraw]

; ---- Shortcut surfaces (Application Launcher, Application Library) ----
[StyleSlot]
W=(#IS#*#S#)
H=(#IS#*#S#)
SolidColor=#T_ColSlot#
PreserveAspectRatio=1
AntiAlias=1
MouseOverAction=[!SetOption #CURRENTSECTION# SolidColor "#T_ColButtonHover#"][!UpdateMeter #CURRENTSECTION#][!Redraw]
MouseLeaveAction=[!SetOption #CURRENTSECTION# SolidColor "#T_ColSlot#"][!UpdateMeter #CURRENTSECTION#][!Redraw]

[StyleTab]
FontFace=#T_Font#
FontSize=(#T_SizeSmall#*#S#)
FontColor=#T_ColText#
AntiAlias=1
StringAlign=CenterCenter
ClipString=1
H=(20*#S#)

[StyleLibIcon]
W=(32*#S#)
H=(32*#S#)
PreserveAspectRatio=1
AntiAlias=1

[StyleLibLabel]
FontFace=#T_Font#
FontSize=(#T_SizeSmall#*#S#)
FontColor=#T_ColText#
AntiAlias=1
StringAlign=Center
ClipString=1

; ---- Icon buttons (System Controls, Storage folder shortcuts) ----
[StyleIconBtn]
W=(28*#S#)
H=(28*#S#)
Padding=(4*#S#),(4*#S#),(4*#S#),(4*#S#)
SolidColor=#T_ColSlot#
PreserveAspectRatio=1
AntiAlias=1
MouseOverAction=[!SetOption #CURRENTSECTION# SolidColor "#T_ColButtonHover#"][!UpdateMeter #CURRENTSECTION#][!Redraw]
MouseLeaveAction=[!SetOption #CURRENTSECTION# SolidColor "#T_ColSlot#"][!UpdateMeter #CURRENTSECTION#][!Redraw]

[StyleGraph]
LineColor=#T_ColBarCPU#
LineColor2=#T_ColBarMem#
LineCount=2
SolidColor=#T_ColBarBack#
AntiAlias=1
AutoScale=1
