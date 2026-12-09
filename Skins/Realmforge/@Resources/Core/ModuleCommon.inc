; ============================================================================
; Realmforge - common module behaviour
; Included by every module after it sets RF_ModuleTitle and RF_SettingsPage
; in its [Variables]. Adds the shared context menu. Keys merge into the
; module's own [Rainmeter] section.
; ============================================================================

[Rainmeter]
AlphaValue=#UIOpacity#
AccurateText=1
ContextTitle=#RF_ModuleTitle# settings...
ContextAction=[!ActivateConfig "Realmforge\ControlPanel" "#RF_SettingsPage#"]
ContextTitle2=Realmforge Control Panel
ContextAction2=[!ActivateConfig "Realmforge\ControlPanel" "General.ini"]
ContextTitle3=Lock / unlock position
ContextAction3=[!Draggable -1]
ContextTitle4=Hide this module
ContextAction4=[!DeactivateConfig]
