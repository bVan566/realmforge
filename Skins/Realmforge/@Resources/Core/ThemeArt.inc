; ============================================================================
; Realmforge - optional theme presentation layers: panel frame and header
; Included from inside a module's [MeterFrame] section, so these meters draw
; directly above the panel and below the header, title and content.
;
; Off unless the theme sets T_Art=1 (Core\Defaults.inc keeps it off), so the
; Neutral theme and older themes look exactly as before. The layers take their
; size from [MeterFrame] and stay inside it: module geometry and docking are
; unchanged. They have no mouse actions, so they never take clicks from the
; module's own controls.
;
; The frame image is cut into nine pieces with ImageCrop. Corners and edges
; are drawn at T_FrameC x scale, so the engraved corners keep their
; proportions at every interface scale (ScaleMargins would keep them at their
; source pixel size). Positions are rounded once (Cp) so the pieces meet
; without gaps at fractional scales.
; ============================================================================

[RFArtTL]
Meter=Image
ImageName=#T_FrameImg#
ImageCrop=#T_FrameCropTL#
X=0
Y=0
W=(Round(#T_FrameC#*#S#))
H=(Round(#T_FrameC#*#S#))
Hidden=((1-#T_Art#)||#RF_NoFrameArt#)

[RFArtT]
Meter=Image
ImageName=#T_FrameImg#
ImageCrop=#T_FrameCropT#
X=(Round(#T_FrameC#*#S#))
Y=0
W=(Max([MeterFrame:W]-2*Round(#T_FrameC#*#S#),1))
H=(Round(#T_FrameC#*#S#))
Hidden=((1-#T_Art#)||#RF_NoFrameArt#)
DynamicVariables=1
UpdateDivider=-1

[RFArtTR]
Meter=Image
ImageName=#T_FrameImg#
ImageCrop=#T_FrameCropTR#
X=([MeterFrame:W]-Round(#T_FrameC#*#S#))
Y=0
W=(Round(#T_FrameC#*#S#))
H=(Round(#T_FrameC#*#S#))
Hidden=((1-#T_Art#)||#RF_NoFrameArt#)
DynamicVariables=1
UpdateDivider=-1

[RFArtL]
Meter=Image
ImageName=#T_FrameImg#
ImageCrop=#T_FrameCropL#
X=0
Y=(Round(#T_FrameC#*#S#))
W=(Round(#T_FrameC#*#S#))
H=(Max([MeterFrame:H]-2*Round(#T_FrameC#*#S#),1))
Hidden=((1-#T_Art#)||#RF_NoFrameArt#)
DynamicVariables=1
UpdateDivider=-1

[RFArtC]
Meter=Image
ImageName=#T_FrameImgC#
SolidColor=#T_FrameFillC#
ImageCrop=#T_FrameCropC#
X=(Round(#T_FrameC#*#S#))
Y=(Round(#T_FrameC#*#S#))
W=(Max([MeterFrame:W]-2*Round(#T_FrameC#*#S#),1))
H=(Max([MeterFrame:H]-2*Round(#T_FrameC#*#S#),1))
Hidden=((1-#T_Art#)||#RF_NoFrameArt#)
DynamicVariables=1
UpdateDivider=-1

[RFArtR]
Meter=Image
ImageName=#T_FrameImg#
ImageCrop=#T_FrameCropR#
X=([MeterFrame:W]-Round(#T_FrameC#*#S#))
Y=(Round(#T_FrameC#*#S#))
W=(Round(#T_FrameC#*#S#))
H=(Max([MeterFrame:H]-2*Round(#T_FrameC#*#S#),1))
Hidden=((1-#T_Art#)||#RF_NoFrameArt#)
DynamicVariables=1
UpdateDivider=-1

[RFArtBL]
Meter=Image
ImageName=#T_FrameImg#
ImageCrop=#T_FrameCropBL#
X=0
Y=([MeterFrame:H]-Round(#T_FrameC#*#S#))
W=(Round(#T_FrameC#*#S#))
H=(Round(#T_FrameC#*#S#))
Hidden=((1-#T_Art#)||#RF_NoFrameArt#)
DynamicVariables=1
UpdateDivider=-1

[RFArtB]
Meter=Image
ImageName=#T_FrameImg#
ImageCrop=#T_FrameCropB#
X=(Round(#T_FrameC#*#S#))
Y=([MeterFrame:H]-Round(#T_FrameC#*#S#))
W=(Max([MeterFrame:W]-2*Round(#T_FrameC#*#S#),1))
H=(Round(#T_FrameC#*#S#))
Hidden=((1-#T_Art#)||#RF_NoFrameArt#)
DynamicVariables=1
UpdateDivider=-1

[RFArtBR]
Meter=Image
ImageName=#T_FrameImg#
ImageCrop=#T_FrameCropBR#
X=([MeterFrame:W]-Round(#T_FrameC#*#S#))
Y=([MeterFrame:H]-Round(#T_FrameC#*#S#))
W=(Round(#T_FrameC#*#S#))
H=(Round(#T_FrameC#*#S#))
Hidden=((1-#T_Art#)||#RF_NoFrameArt#)
DynamicVariables=1
UpdateDivider=-1

; Header inlay between the top corners, tinted with the accent colour.
[RFArtHead]
Meter=Image
ImageName=#T_HeadImg#
ImageCrop=#T_HeadCrop#
ImageTint=#T_ColAccent#
X=(Round(#T_FrameC#*#S#))
Y=0
W=(Max([MeterFrame:W]-2*Round(#T_FrameC#*#S#),1))
H=(Round(#T_HeaderH#*#S#))
Hidden=((1-#T_Art#)||#RF_NoHeadArt#)
DynamicVariables=1
UpdateDivider=-1
