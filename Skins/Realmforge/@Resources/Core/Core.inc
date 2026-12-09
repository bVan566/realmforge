; ============================================================================
; Realmforge - Core include chain
; Every Realmforge skin includes this file first. Order matters: later files
; override earlier ones.
;
;   1. Defaults.inc      shipped defaults (never edited by the user)
;   2. Modules.inc       module registry (shipped)
;   3. User Settings.inc user overrides, outside the skin folder
;   4. Theme.inc         visual tokens of the selected theme
;   5. User Appearance   user overrides of theme tokens
;   6. Styles.inc        meter styles of the selected theme
;
; User files live in %APPDATA%\Rainmeter\Realmforge\ (#SETTINGSPATH#), so
; reinstalling or updating the .rmskin never touches them. Missing user files
; are fine: the defaults apply.
; ============================================================================

[Variables]
@IncludeRFDefaults=#@#Core\Defaults.inc
@IncludeRFRegistry=#@#Core\Modules.inc
@IncludeRFUser=#SETTINGSPATH#Realmforge\Settings.inc
@IncludeRFTheme=#@#Themes\#RF_Theme#\Theme.inc
@IncludeRFAppearance=#SETTINGSPATH#Realmforge\Appearance.inc
@IncludeRFStyles=#@#Themes\#RF_Theme#\Styles.inc
