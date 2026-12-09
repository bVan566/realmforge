; ============================================================================
; Theme: Neutral (folder "Dev"; the default theme)
; Tokens only. A theme may replace any of these and Styles.inc; modules never
; hardcode colors, fonts, sizes or image paths.
; ============================================================================

[Variables]
T_Name=Neutral
T_Author=Raven Six Creative
T_Version=1.0.0-RC1
T_Description=The default Realmforge theme. Neutral colours and simple icons (icons CC BY-NC-SA 4.0).
T_ImgDir=#@#Themes\Dev\Images\

; Fonts
T_Font=Segoe UI
T_FontMono=Consolas
T_SizeTitle=10
T_SizeText=9
T_SizeSmall=8
T_SizeBig=22

; Colors (R,G,B[,A])
T_ColPanel=28,30,35,235
T_ColDialog=28,30,35,255
T_ColHeader=42,46,54,255
T_ColBorder=70,75,85,255
T_ColText=226,229,234,255
T_ColTextDim=150,156,168,255
T_ColTextOff=95,100,110,255
T_ColAccent=90,160,240,255
T_ColGood=90,200,120,255
T_ColWarn=230,180,70,255
T_ColBad=225,85,85,255
T_ColBarBack=50,54,62,255
T_ColBarCPU=90,160,240,255
T_ColBarMem=160,110,230,255
T_ColButton=52,57,66,255
T_ColButtonHover=70,77,90,255
T_ColNavSel=90,160,240,60
T_ColSlot=44,48,56,255
T_ColBarGPU=90,200,160,255
T_ColNetIn=90,160,240,255
T_ColNetOut=230,170,60,255
T_ColBarDisk=120,180,220,255

; Module titles. A theme may rename what a module shows on the desktop
; without touching its ID, settings or logic, e.g.:
;   Mod_Clock_Title=<themed name>
; The development theme keeps the functional names from Core\Modules.inc.

; Spacing (unscaled pixels)
T_Pad=8
T_HeaderH=20
T_BarH=8
