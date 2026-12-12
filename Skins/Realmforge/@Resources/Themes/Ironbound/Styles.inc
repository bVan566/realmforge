; ============================================================================
; Theme: Ironbound - meter styles
; Modules reference these styles by name and supply geometry (X/Y/W/H).
; The panel, header, bars, buttons and slots are drawn by the presentation
; layers (Core\ThemeArt.inc and the art meters in each module); these styles
; make the plain surfaces transparent and inset icons inside their housings.
; Hit areas keep their Neutral sizes. Geometry multiplies by #S#.
; ============================================================================

[StyleFrame]
SolidColor=0,0,0,0

[StyleHeader]
SolidColor=0,0,0,0

[StyleTitle]
FontFace=#T_Font#
FontSize=(#T_SizeTitle#*#S#)
FontWeight=600
FontColor=#T_ColText#
AntiAlias=1
StringAlign=CenterCenter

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
SolidColor=0,0,0,0
BarColor=0,0,0,0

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
W=((#IS#*0.625)*#S#)
H=((#IS#*0.625)*#S#)
Padding=((#IS#*0.1875)*#S#),((#IS#*0.1875)*#S#),((#IS#*0.1875)*#S#),((#IS#*0.1875)*#S#)
SolidColor=0,0,0,1
PreserveAspectRatio=1
AntiAlias=1
MouseOverAction=[!ShowMeter #CURRENTSECTION#Acc][!Redraw]
MouseLeaveAction=[!HideMeter #CURRENTSECTION#Acc][!Redraw]

[StyleTab]
FontFace=#T_Font#
FontSize=(#T_SizeSmall#*#S#)
FontColor=#T_ColText#
AntiAlias=1
StringAlign=CenterCenter
ClipString=1
H=(20*#S#)

[StyleLibIcon]
W=(20*#S#)
H=(20*#S#)
Padding=(6*#S#),(6*#S#),(6*#S#),(6*#S#)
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
W=(20*#S#)
H=(20*#S#)
Padding=(8*#S#),(8*#S#),(8*#S#),(8*#S#)
SolidColor=0,0,0,1
PreserveAspectRatio=1
AntiAlias=1
MouseOverAction=[!ShowMeter #CURRENTSECTION#Acc][!Redraw]
MouseLeaveAction=[!HideMeter #CURRENTSECTION#Acc][!Redraw]

[StyleGraph]
LineColor=#T_ColAccent#
LineColor2=#T_ColBorder#
LineCount=2
SolidColor=#T_ColBarBack#
AntiAlias=1
AutoScale=1
