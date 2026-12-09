; ============================================================================
; Realmforge - module registry
; Functional identifiers only. Module IDs, config folders and setting
; prefixes are theme-agnostic and must never carry presentation terminology.
;
; One entry per module. The Control Panel and Scripts\Realmforge.lua read
; this list; nothing else depends on another module being loaded.
;   _Name     functional name (used by the Control Panel; never themed)
;   _Title    visible title on the module itself. Defaults to _Name; a theme
;             may override it in its Theme.inc (e.g. Mod_Clock_Title=...)
;             without changing the module ID, settings or logic.
;   _Config   Rainmeter config path
;   _File     skin file inside the config
;   _Ready    1 = implemented, 0 = planned (shown greyed out)
;   _PosX/Y   default layout position, fraction of the monitor work area
;   _Default  0 = not shown by the default setup (still under 'Show all')
;   _Panel    1 = lives inside the Control Panel (no desktop skin)
; Setting prefix for a module is always <ID>_ (e.g. Clock_24h, CPU_Scale).
; ============================================================================

[Variables]
RF_ModuleList=Profile|CPU|Memory|GPU|Clock|Weather|Storage|Launcher|Launcher2|Launcher3|Library|Tasks|Media|Network|Performance|SystemControls|Notifications|ThemeManager|Wallpaper

Mod_Profile_Name=User Profile
Mod_Profile_Title=#Mod_Profile_Name#
Mod_Profile_Config=Realmforge\Profile
Mod_Profile_File=Profile.ini
Mod_Profile_Ready=1
Mod_Profile_PosX=0.66
Mod_Profile_PosY=0.04

Mod_CPU_Name=CPU Monitor
Mod_CPU_Title=CPU
Mod_CPU_Config=Realmforge\CPU
Mod_CPU_File=CPU.ini
Mod_CPU_Ready=1
Mod_CPU_PosX=0.02
Mod_CPU_PosY=0.04

Mod_Memory_Name=Memory Monitor
Mod_Memory_Title=Memory
Mod_Memory_Config=Realmforge\Memory
Mod_Memory_File=Memory.ini
Mod_Memory_Ready=1
Mod_Memory_PosX=0.02
Mod_Memory_PosY=0.16

Mod_GPU_Name=GPU Monitor
Mod_GPU_Title=GPU
Mod_GPU_Config=Realmforge\GPU
Mod_GPU_File=GPU.ini
Mod_GPU_Ready=1
Mod_GPU_PosX=0.02
Mod_GPU_PosY=0.28

Mod_Clock_Name=Clock & Date
Mod_Clock_Title=#Mod_Clock_Name#
Mod_Clock_Config=Realmforge\Clock
Mod_Clock_File=Clock.ini
Mod_Clock_Ready=1
Mod_Clock_PosX=0.835
Mod_Clock_PosY=0.04

Mod_Weather_Name=Weather
Mod_Weather_Title=#Mod_Weather_Name#
Mod_Weather_Config=Realmforge\Weather
Mod_Weather_File=Weather.ini
Mod_Weather_Ready=1
Mod_Weather_PosX=0.835
Mod_Weather_PosY=0.30

Mod_Storage_Name=Storage Manager
Mod_Storage_Title=#Mod_Storage_Name#
Mod_Storage_Config=Realmforge\Storage
Mod_Storage_File=Storage.ini
Mod_Storage_Ready=1
Mod_Storage_PosX=0.02
Mod_Storage_PosY=0.52

Mod_Launcher_Name=Application Launcher
Mod_Launcher_Title=#Mod_Launcher_Name#
Mod_Launcher_Config=Realmforge\Launcher\Bar1
Mod_Launcher_File=Bar1.ini
Mod_Launcher_Ready=1
Mod_Launcher_PosX=0.36
Mod_Launcher_PosY=0.90

Mod_Launcher2_Name=Application Launcher 2
Mod_Launcher2_Title=#Mod_Launcher2_Name#
Mod_Launcher2_Config=Realmforge\Launcher\Bar2
Mod_Launcher2_File=Bar2.ini
Mod_Launcher2_Ready=1
Mod_Launcher2_PosX=0.36
Mod_Launcher2_PosY=0.84
Mod_Launcher2_Default=0

Mod_Launcher3_Name=Application Launcher 3
Mod_Launcher3_Title=#Mod_Launcher3_Name#
Mod_Launcher3_Config=Realmforge\Launcher\Bar3
Mod_Launcher3_File=Bar3.ini
Mod_Launcher3_Ready=1
Mod_Launcher3_PosX=0.975
Mod_Launcher3_PosY=0.30
Mod_Launcher3_Default=0

Mod_Library_Name=Application Library
Mod_Library_Title=#Mod_Library_Name#
Mod_Library_Config=Realmforge\Library
Mod_Library_File=Library.ini
Mod_Library_Ready=1
Mod_Library_PosX=0.4
Mod_Library_PosY=0.3
Mod_Library_Default=0

Mod_Tasks_Name=Task Manager
Mod_Tasks_Title=#Mod_Tasks_Name#
Mod_Tasks_Config=Realmforge\Tasks
Mod_Tasks_File=Tasks.ini
Mod_Tasks_Ready=1
Mod_Tasks_PosX=0.835
Mod_Tasks_PosY=0.56

Mod_Media_Name=Media Player
Mod_Media_Title=#Mod_Media_Name#
Mod_Media_Config=Realmforge\Media
Mod_Media_File=Media.ini
Mod_Media_Ready=1
Mod_Media_PosX=0.66
Mod_Media_PosY=0.36

Mod_Network_Name=Network Monitor
Mod_Network_Title=#Mod_Network_Name#
Mod_Network_Config=Realmforge\Network
Mod_Network_File=Network.ini
Mod_Network_Ready=1
Mod_Network_PosX=0.02
Mod_Network_PosY=0.4

Mod_Performance_Name=Performance Panel
Mod_Performance_Title=#Mod_Performance_Name#
Mod_Performance_Config=Realmforge\Performance
Mod_Performance_File=Performance.ini
Mod_Performance_Ready=1
Mod_Performance_PosX=0.14
Mod_Performance_PosY=0.04
Mod_Performance_Default=0

Mod_SystemControls_Name=System Controls
Mod_SystemControls_Title=#Mod_SystemControls_Name#
Mod_SystemControls_Config=Realmforge\SystemControls
Mod_SystemControls_File=SystemControls.ini
Mod_SystemControls_Ready=1
Mod_SystemControls_PosX=0.835
Mod_SystemControls_PosY=0.16

Mod_Notifications_Name=Notification Panel
Mod_Notifications_Title=#Mod_Notifications_Name#
Mod_Notifications_Config=Realmforge\Notifications
Mod_Notifications_File=Notifications.ini
Mod_Notifications_Ready=1
Mod_Notifications_PosX=0.66
Mod_Notifications_PosY=0.16

Mod_ThemeManager_Name=Theme Manager
Mod_ThemeManager_Title=#Mod_ThemeManager_Name#
Mod_ThemeManager_Config=Realmforge\ControlPanel
Mod_ThemeManager_File=Themes.ini
Mod_ThemeManager_Ready=1
Mod_ThemeManager_Panel=1

Mod_Wallpaper_Name=Wallpaper Manager
Mod_Wallpaper_Title=#Mod_Wallpaper_Name#
Mod_Wallpaper_Config=Realmforge\Wallpaper
Mod_Wallpaper_File=Wallpaper.ini
Mod_Wallpaper_Ready=1
Mod_Wallpaper_PosX=0.66
Mod_Wallpaper_PosY=0.56
Mod_Wallpaper_Default=0
