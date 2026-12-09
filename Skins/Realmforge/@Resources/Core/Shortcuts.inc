; ============================================================================
; Realmforge - shortcut store include
; Included only by skins that show or edit shortcuts (Application Launcher,
; Application Library, Storage Manager, and their Control Panel pages), so
; other modules don't parse ~900 shortcut variables.
;   1. ShortcutDefaults.inc               shipped defaults
;   2. User Shortcuts\<profile>.inc       launcher bars (switchable profiles)
;   3. User Library.inc                   library items and folder shortcuts
; Only Scripts\Realmforge.lua writes the user files.
; ============================================================================

[Variables]
@IncludeSCDefaults=#@#Core\ShortcutDefaults.inc
@IncludeSCProfile=#SETTINGSPATH#Realmforge\Shortcuts\#Launcher_Profile#.inc
@IncludeSCLibrary=#SETTINGSPATH#Realmforge\Library.inc
