; ============================================================================
; Theme: Ironbound
; Smoked obsidian panels with engraved brass trim and an accent-tinted inlay.
; Theme by Raven Six Creative. Artwork: see LICENSE.txt in this
; folder. Tokens only; the artwork is in Images\ and Icons\.
; ============================================================================

[Variables]
T_Name=Ironbound
T_Author=Raven Six Creative
T_Version=1.0.0-RC2
T_Description=Obsidian panels, engraved brass trim and an accent inlay. Artwork CC BY-NC-SA 4.0.
T_ImgDir=#@#Themes\Ironbound\Images\

; Accent presets offered on the Appearance page (name|R,G,B,A|...). The first
; is the theme default (T_ColAccent). Any other colour can be set as Custom.
T_Accents=Bloodforge|172,32,41,255|Arcane|49,111,192,255|Fel|67,141,56,255|Void|133,72,178,255|Ember|193,138,50,255|Frost|69,158,174,255

; Fonts (Windows fonts, Neutral sizes)
T_Font=Segoe UI
T_FontMono=Consolas
T_SizeTitle=10
T_SizeText=9
T_SizeSmall=8
T_SizeBig=22

; Colors (R,G,B[,A]). The plain bar colours are transparent: the bar art
; (track and accent-tinted fill) draws every resource bar.
T_ColPanel=19,16,19,225
T_ColDialog=24,19,21,255
T_ColHeader=46,26,28,255
T_ColBorder=167,120,73,255
T_ColText=242,227,207,255
T_ColTextDim=196,181,165,255
T_ColTextOff=166,155,144,255
T_ColAccent=172,32,41,255
T_ColGood=90,200,120,255
T_ColWarn=230,180,70,255
T_ColBad=225,85,85,255
T_ColBarBack=11,9,10,255
T_ColBarCPU=0,0,0,0
T_ColBarMem=0,0,0,0
T_ColButton=38,28,29,255
T_ColButtonHover=74,44,40,255
T_ColNavSel=172,32,41,60
T_ColSlot=23,17,18,255
T_ColBarGPU=0,0,0,0
T_ColNetIn=214,168,96,255
T_ColNetOut=196,181,165,255
T_ColBarDisk=0,0,0,0

; Spacing (unscaled pixels)
T_Pad=8
T_HeaderH=20
T_BarH=8

; ---- Presentation layers (Core\ThemeArt.inc and the module art meters) ----
T_Art=1
; Header text clears the 16 px engraved corners.
T_HeadInset=8
T_FootInset=4
T_FolderRowLift=10
T_FolderRowCenter=1
T_HeadCenter=1
; Rich panel frame: 64 x 64 source, 16 px engraved corners.
T_FrameImg=#T_ImgDir#frame_panel_rich.png
T_FrameC=16
T_FrameCropTL=0,0,16,16
T_FrameCropT=16,0,32,16
T_FrameCropTR=48,0,16,16
T_FrameCropL=0,16,16,32
T_FrameCropC=16,16,32,32
; The art's centre is one flat colour (19,16,19,225), so it is drawn as a
; fill of exactly that colour: identical pixels, a fraction of the redraw cost.
T_FrameImgC=
T_FrameFillC=19,16,19,225
T_FrameCropR=48,16,16,32
T_FrameCropBL=0,48,16,16
T_FrameCropB=16,48,32,16
T_FrameCropBR=48,48,16,16
; Header inlay: the visible columns 8-55 of the 64 x 20 grayscale master.
T_HeadImg=#T_ImgDir#header_accent.png
T_HeadCrop=8,0,48,20
T_BarTrackImg=#T_ImgDir#bar_track.png
T_BarTrackMargins=3,0,3,0
T_BarFillImg=#T_ImgDir#bar_fill.png
T_BarFillMargins=3,0,3,0
T_ButtonImg=#T_ImgDir#button_frame.png
T_ButtonAccImg=#T_ImgDir#button_accent.png
T_SlotImg=#T_ImgDir#slot_frame_32px.png
T_SelImg=#T_ImgDir#header_accent.png
T_SelCrop=8,3,48,14
T_PortraitImg=#T_ImgDir#portrait_frame.png
T_LauncherImg=#T_ImgDir#launcher_frame.png
T_LauncherMargins=22,0,22,0

; "On" text in headers (drawn over the accent inlay, so not the accent)
T_ColHeadOn=242,227,207,255
