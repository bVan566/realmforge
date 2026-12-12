-- ============================================================================
-- Realmforge core script
-- Used by the Control Panel and the first-run wizard. Modules do not run Lua,
-- except the Notification Panel's small event script (Notify.lua).
-- Saved as UTF-16LE (see toAnsi below); keep that encoding when editing. It handles:
--   * creating the user data folder on first use (RunCommand, on demand)
--   * writing settings (WriteKeyValue) and refreshing the affected modules
--   * reading which modules are active (from Rainmeter.ini, the source of truth)
--   * default layout / monitor placement
--   * backups, restore, per-module and full reset
-- ============================================================================

local userDir, settingsFile, appearanceFile, backupDir
local modules = {}
local resetArmedAt = 0

-- Preset lists for settings that cycle through fixed choices.
local CYCLES = {
  Clock_DateFormat = { '%A, %B %#d', '%a %#d %b %Y', '%Y-%m-%d', '%#m/%#d/%Y', '%#d/%#m/%Y' },
  Weather_Units = { 'auto', 'fahrenheit', 'celsius' },
  Wallpaper_Fit = { 'Fill', 'Fit', 'Stretch', 'Center', 'Tile', 'Span' },
}

-- ---------------------------------------------------------------- helpers ---
local function var(name, default) return SKIN:GetVariable(name, default) end

-- This file is saved as UTF-16LE, which makes Rainmeter exchange UTF-8
-- strings with it (bangs, variables, meters): full Unicode for names and
-- text. Lua's own io library, however, opens paths in the system ANSI code
-- page, so every file path is converted to Windows-1252 first. Paths with
-- characters outside that code page cannot be opened by Lua (documented
-- limitation); bangs such as WriteKeyValue are unaffected.
local CP1252 = { [0x20AC]=0x80, [0x201A]=0x82, [0x0192]=0x83, [0x201E]=0x84, [0x2026]=0x85, [0x2020]=0x86,
  [0x2021]=0x87, [0x02C6]=0x88, [0x2030]=0x89, [0x0160]=0x8A, [0x2039]=0x8B, [0x0152]=0x8C, [0x017D]=0x8E,
  [0x2018]=0x91, [0x2019]=0x92, [0x201C]=0x93, [0x201D]=0x94, [0x2022]=0x95, [0x2013]=0x96, [0x2014]=0x97,
  [0x02DC]=0x98, [0x2122]=0x99, [0x0161]=0x9A, [0x203A]=0x9B, [0x0153]=0x9C, [0x017E]=0x9E, [0x0178]=0x9F }
local function toAnsi(s)
  if not s:find('[\128-\255]') then return s end
  local out, i, n = {}, 1, #s
  while i <= n do
    local b, c, len = s:byte(i), 0, 1
    local function cb(k) return (s:byte(i + k) or 128) % 64 end
    if b < 0x80 then c = b
    elseif b < 0xE0 then c, len = (b % 32) * 64 + cb(1), 2
    elseif b < 0xF0 then c, len = (b % 16) * 4096 + cb(1) * 64 + cb(2), 3
    else c, len = 0x10000, 4 end
    i = i + len
    if c < 0x80 or (c >= 0xA0 and c <= 0xFF) then out[#out + 1] = string.char(c)
    elseif CP1252[c] then out[#out + 1] = string.char(CP1252[c])
    else out[#out + 1] = '?' end
  end
  return table.concat(out)
end
local function fopen(path, mode) return io.open(toAnsi(path), mode) end

-- Literal text in user values: Rainmeter would expand #Name# if Name is a
-- variable. #*Name*# is Rainmeter's escape for a literal #Name#.
local function esc(s) return (tostring(s):gsub('#([%w_@%-]+)#', '#*%1*#')) end
local function unesc(s) return (tostring(s):gsub('#%*([%w_@%-]+)%*#', '#%1#')) end

local function exists(path)
  local f = fopen(path, 'r')
  if f then f:close() return true end
  return false
end

local function dirWritable(dir)
  local probe = dir .. '.rf_probe'
  local f = fopen(probe, 'w')
  if f then f:close() os.remove(toAnsi(probe)) return true end
  return false
end

-- Encoding: Lua strings here are UTF-8. Realmforge user files are written as
-- UTF-16LE with BOM, the encoding Rainmeter (and WriteKeyValue) needs for
-- non-ASCII text such as names and paths. Reads accept UTF-16LE, UTF-8 or ASCII.
local function utf16ToUtf8(s, start)
  local out, i, n = {}, start or 1, #s
  while i < n do
    local c = s:byte(i) + s:byte(i + 1) * 256
    i = i + 2
    if c >= 0xD800 and c <= 0xDBFF and i < n then
      local c2 = s:byte(i) + s:byte(i + 1) * 256
      i = i + 2
      c = 0x10000 + (c - 0xD800) * 0x400 + (c2 - 0xDC00)
    end
    if c < 0x80 then out[#out + 1] = string.char(c)
    elseif c < 0x800 then out[#out + 1] = string.char(0xC0 + math.floor(c / 64), 0x80 + c % 64)
    elseif c < 0x10000 then out[#out + 1] = string.char(0xE0 + math.floor(c / 4096), 0x80 + math.floor(c / 64) % 64, 0x80 + c % 64)
    else out[#out + 1] = string.char(0xF0 + math.floor(c / 262144), 0x80 + math.floor(c / 4096) % 64, 0x80 + math.floor(c / 64) % 64, 0x80 + c % 64) end
  end
  return table.concat(out)
end

local function utf8ToUtf16(s)
  local out, i, n = {}, 1, #s
  local function put(c) out[#out + 1] = string.char(c % 256, math.floor(c / 256)) end
  while i <= n do
    local b, c, len = s:byte(i), 0, 1
    local function cb(k) return (s:byte(i + k) or 128) % 64 end
    if b < 0x80 then c = b
    elseif b < 0xE0 then c, len = (b % 32) * 64 + cb(1), 2
    elseif b < 0xF0 then c, len = (b % 16) * 4096 + cb(1) * 64 + cb(2), 3
    else c, len = (b % 8) * 262144 + cb(1) * 4096 + cb(2) * 64 + cb(3), 4 end
    i = i + len
    if c >= 0x10000 then c = c - 0x10000 put(0xD800 + math.floor(c / 1024)) put(0xDC00 + c % 1024) else put(c) end
  end
  return table.concat(out)
end

local function readRaw(path)
  local f = fopen(path, 'rb')
  if not f then return nil end
  local s = f:read('*a') f:close()
  return s
end

local function writeRaw(path, data)
  local f = fopen(path, 'wb')
  if not f then return false end
  f:write(data) f:close()
  return true
end

local function copyFile(src, dst)
  local data = readRaw(src)
  return data ~= nil and writeRaw(dst, data)
end

-- Text as UTF-8 regardless of the file's encoding.
local function readFile(path)
  local s = readRaw(path)
  if not s then return nil end
  if s:sub(1, 2) == '\255\254' then return utf16ToUtf8(s, 3) end
  if s:sub(1, 3) == '\239\187\191' then return s:sub(4) end
  return s
end

-- Write UTF-8 text as UTF-16LE with BOM and CRLF line endings.
local function writeFile(path, text)
  text = text:gsub('\r\n', '\n'):gsub('\n', '\r\n')
  return writeRaw(path, '\255\254' .. utf8ToUtf16(text))
end

-- Set Key=Value in the [Variables] section of a user file, writing the raw
-- text (no bang parsing, so quotes and #var# references are kept as typed).
local function iniSet(path, key, value)
  local text = readFile(path) or '[Variables]\n'
  local lines, found = {}, false
  for line in (text .. '\n'):gmatch('(.-)\r?\n') do
    local k = line:match('^%s*([^;=%[][^=]-)%s*=')
    if k == key then
      if not found then lines[#lines + 1] = key .. '=' .. value found = true end
    else
      lines[#lines + 1] = line
    end
  end
  while #lines > 0 and lines[#lines] == '' do lines[#lines] = nil end
  if not found then lines[#lines + 1] = key .. '=' .. value end
  return writeFile(path, table.concat(lines, '\n') .. '\n')
end

-- Remove every key starting with prefix from a user file.
local function iniRemovePrefix(path, prefix)
  local text = readFile(path)
  if not text then return end
  local lines = {}
  for line in (text .. '\n'):gmatch('(.-)\r?\n') do
    if line:sub(1, #prefix) ~= prefix then lines[#lines + 1] = line end
  end
  while #lines > 0 and lines[#lines] == '' do lines[#lines] = nil end
  writeFile(path, table.concat(lines, '\n') .. '\n')
end

local function status(msg)
  SKIN:Bang('!SetVariable', 'RF_Status', msg)
  SKIN:Bang('!UpdateMeter', '*')
  SKIN:Bang('!Redraw')
end

local function split(s, sep)
  local out = {}
  for part in string.gmatch(s, '([^' .. sep .. ']+)') do out[#out + 1] = part end
  return out
end

-- ------------------------------------------------------------- lifecycle ---
function Initialize()
  userDir = var('RF_UserDir')
  settingsFile = userDir .. 'Settings.inc'
  appearanceFile = userDir .. 'Appearance.inc'
  backupDir = userDir .. 'Backups\\'
  modules = split(var('RF_ModuleList', ''), '|')
  Bootstrap()
  ReadModuleStates()
  ValidateTheme()
  -- Pages that show folder contents set RF_PageList (themes|layouts).
  InitEditor()
  InitPageD()
  local want = split(var('RF_PageList', ''), '|')
  if #want > 0 then
    listQueue = want
    List(table.remove(listQueue, 1))
  end
end

function Update()
  return var('RF_Status', '')
end

-- Ensure the user data folder and empty override files exist.
-- Folder creation needs one hidden cmd call (Lua cannot mkdir); it only runs
-- when the folder is missing, i.e. on first use.
local USER_SUBDIRS = { 'Backups', 'Layouts', 'Shortcuts', 'Icons', 'Wallpapers' }
local USER_FILES_INIT = { 'Settings.inc', 'Appearance.inc', 'Library.inc', 'Shortcuts\\Default.inc',
  'Tasks.inc', 'Notifications.inc', 'Wallpapers.inc' }

-- Lua can open only paths that fit Windows-1252 (see toAnsi). A user folder
-- name in another script (Cyrillic, Greek, CJK...) cannot be used: say so
-- plainly instead of failing silently. Documented in docs/USER_GUIDE.md.
local function ansiSafe(p) return not toAnsi(p):find('?', 1, true) end

function Bootstrap()
  for _, p in ipairs({ userDir, var('@') }) do
    if not ansiSafe(p) then
      status('Unsupported folder name: ' .. p .. ' has characters Realmforge cannot use yet. See the User Guide (Known limitations).')
      return 'unsupported'
    end
  end
  local ready = dirWritable(userDir)
  for _, d in ipairs(USER_SUBDIRS) do ready = ready and dirWritable(userDir .. d .. '\\') end
  if not ready then
    if not bootstrapTried then
      bootstrapTried = true
      SKIN:Bang('!CommandMeasure', 'MeasureRFMkDir', 'Run')
    end
    return 'pending'
  end
  local header = '; Realmforge user settings. Managed by the Control Panel.\n[Variables]\n'
  for _, name in ipairs(USER_FILES_INIT) do
    local path = userDir .. name
    local raw = readRaw(path)
    if not raw then
      writeFile(path, header)
    elseif raw:sub(1, 2) ~= '\255\254' then
      -- Files from 0.1.0 dev builds were ASCII; convert so Unicode text works.
      writeFile(path, readFile(path))
    end
  end
  return 'ready'
end

-- -------------------------------------------------------------- settings ---
-- Write one setting, apply it in this skin, and refresh the target group.
-- A bang resolves one level of #*Name*# escapes before it runs, so values that
-- carry escaped text (see esc) need a second level to arrive unchanged.
local function bangSafe(v) return (tostring(v):gsub('#%*', '#**'):gsub('%*#', '**#')) end

function Set(key, value, target)
  value = bangSafe(value)
  SKIN:Bang('!WriteKeyValue', 'Variables', key, value, settingsFile)
  SKIN:Bang('!SetVariable', key, value)
  SKIN:Bang('!RefreshGroup', target or 'Realmforge')
  status('Saved')
end

function Step(key, delta, min, max, target)
  local v = tonumber(var(key)) or min
  v = math.floor((v + delta) * 100 + 0.5) / 100
  v = math.max(min, math.min(max, v))
  Set(key, v, target)
end

function Toggle(key, target)
  local v = (tonumber(var(key)) == 1) and 0 or 1
  Set(key, v, target)
  if key == 'LockAll' then
    SKIN:Bang('!DraggableGroup', v == 1 and '0' or '1', 'Realmforge')
  elseif key == 'Clock_24h' or key == 'Clock_Seconds' then
    UpdateClockFormat()
  end
end

function Cycle(key, target)
  local list = CYCLES[key]
  if key == 'Monitor' then
    list = {}
    for i = 1, MonitorCount() do list[i] = tostring(i) end
  end
  if not list then return end
  local cur, idx = var(key), 0
  for i, v in ipairs(list) do if v == cur then idx = i end end
  Set(key, list[(idx % #list) + 1], target)
end

-- Derive the Time measure format from the two clock toggles.
function UpdateClockFormat()
  local h24 = tonumber(var('Clock_24h')) == 1
  local sec = tonumber(var('Clock_Seconds')) == 1
  local fmt = h24 and '%H:%M' or '%#I:%M'
  if sec then fmt = fmt .. ':%S' end
  if not h24 then fmt = fmt .. ' %p' end
  Set('Clock_TimeFormat', fmt, 'RF_Clock')
end

-- Text input from InputText: free text settings.
function SetText(key, value, target)
  Set(key, value, target)
end

-- ---------------------------------------------------------------- labels ---
-- Used inline from meters: Text=[&MeasureRFScript:Pct('UIScale')]
function Pct(key) return string.format('%d%%', math.floor((tonumber(var(key)) or 0) * 100 + 0.5)) end
function OnOff(key) return (tonumber(var(key)) == 1) and 'On' or 'Off' end
function Raw(key) return var(key, '') end
function Ms(key) return string.format('%s ms', var(key, '?')) end
function Opacity() return Pct255('UIOpacity') end
function Pct255(key) return string.format('%d%%', math.floor((tonumber(var(key)) or 255) / 255 * 100 + 0.5)) end
-- Rainmeter Time formats use the Windows '#' flag (%#I = hour without a
-- leading zero), which Lua's os.date does not support: format field by field.
local function winDate(fmt, t)
  return (fmt:gsub('%%(#?)(.)', function(flag, c)
    if c == '%' then return '%' end
    local s = os.date('%' .. c, t)
    if flag == '#' then s = s:gsub('^0+(%d)', '%1') end
    return s
  end))
end
function DatePreview() return winDate(var('Clock_DateFormat')) end
function ClockPreview() return winDate(var('Clock_TimeFormat')) end
function MonitorLabel()
  return string.format('%s of %d', var('Monitor'), MonitorCount())
end

-- --------------------------------------------------------------- modules ---
-- Rainmeter.ini is the source of truth for which configs are active, so
-- closing a module through Rainmeter's own menu never desynchronises us.
function ReadModuleStates()
  -- Rainmeter.ini is UTF-16LE; config names are ASCII-safe for matching once
  -- the zero bytes are dropped.
  local text = (readFile(var('SETTINGSPATH') .. 'Rainmeter.ini') or ''):gsub('%z', '')
  local active, section = {}, nil
  for line in text:gmatch('[^\r\n]+') do
    local s = line:match('^%[(.-)%]$')
    if s then section = s:lower()
    elseif section then
      local a = line:match('^Active=(%d+)')
      if a then active[section] = tonumber(a) > 0 end
    end
  end
  for _, m in ipairs(modules) do
    local cfg = (var('Mod_' .. m .. '_Config', '')):lower()
    SKIN:Bang('!SetVariable', 'Mod_' .. m .. '_On', active[cfg] and 1 or 0)
  end
end

function IsOn(m) return tonumber(var('Mod_' .. m .. '_On')) == 1 end

-- A module with _Panel=1 lives inside the Control Panel (no desktop skin):
-- it is never shown, hidden or recorded in layouts.
local function isPanel(m) return var('Mod_' .. m .. '_Panel', '0') == '1' end

-- Modules the user turned off by choice (weather provider 'Off') are not
-- re-shown by bulk actions.
local function optedOut(m) return m == 'Weather' and var('Weather_Provider', '') == 'Off' end

function ModState(m)
  if tonumber(var('Mod_' .. m .. '_Ready')) ~= 1 then return 'Planned' end
  if isPanel(m) then return 'In Settings' end
  return IsOn(m) and 'Shown' or 'Hidden'
end

function ToggleModule(m)
  if tonumber(var('Mod_' .. m .. '_Ready')) ~= 1 then return end
  if isPanel(m) then
    SKIN:Bang('!ActivateConfig', var('Mod_' .. m .. '_Config'), var('Mod_' .. m .. '_File'))
    return
  end
  local cfg, file = var('Mod_' .. m .. '_Config'), var('Mod_' .. m .. '_File')
  if IsOn(m) then
    SKIN:Bang('!DeactivateConfig', cfg)
    SKIN:Bang('!SetVariable', 'Mod_' .. m .. '_On', 0)
  else
    SKIN:Bang('!ActivateConfig', cfg, file)
    SKIN:Bang('!SetVariable', 'Mod_' .. m .. '_On', 1)
  end
  status(var('Mod_' .. m .. '_Name') .. ': ' .. ModState(m))
end

function ShowAllReady()
  for _, m in ipairs(modules) do
    if tonumber(var('Mod_' .. m .. '_Ready')) == 1 and not isPanel(m) and not IsOn(m) and not optedOut(m) then ToggleModule(m) end
  end
  status('All available modules shown')
end

-- ---------------------------------------------------------------- layout ---
-- Rainmeter can expose inactive/mirrored display devices as extra @N indices
-- carrying the same geometry. Keep only indices with a distinct screen area.
function Monitors()
  local list, seen = {}, {}
  for i = 1, 16 do
    local rect = SKIN:ReplaceVariables('#SCREENAREAX@' .. i .. '#,#SCREENAREAY@' .. i ..
      '#,#SCREENAREAWIDTH@' .. i .. '#,#SCREENAREAHEIGHT@' .. i .. '#')
    if rect:find('#', 1, true) then break end
    if not seen[rect] then seen[rect] = true list[#list + 1] = i end
  end
  if #list == 0 then list[1] = 1 end
  return list
end

function MonitorCount() return #Monitors() end

-- Rainmeter @N index for the user's Monitor setting (1-based among distinct).
local function monitorIndex()
  local list = Monitors()
  local n = tonumber(var('Monitor')) or 1
  return list[n] or list[1]
end

-- Place every shown module at its registry default on the chosen monitor.
function ApplyDefaultLayout()
  local mon = monitorIndex()
  local function wa(k) return tonumber(SKIN:ReplaceVariables('#WORKAREA' .. k .. '@' .. mon .. '#')) or 0 end
  local ax, ay, aw, ah = wa('X'), wa('Y'), wa('WIDTH'), wa('HEIGHT')
  local moved = 0
  for _, m in ipairs(modules) do
    local fx, fy = tonumber(var('Mod_' .. m .. '_PosX', '')), tonumber(var('Mod_' .. m .. '_PosY', ''))
    if fx and fy and IsOn(m) then
      SKIN:Bang('!Move', math.floor(ax + fx * aw), math.floor(ay + fy * ah), var('Mod_' .. m .. '_Config'))
      moved = moved + 1
    end
  end
  status(string.format('Default layout applied to monitor %s (%d modules)', var('Monitor'), moved))
end

-- --------------------------------------------------------------- backups ---
-- Backed-up user files: relative path -> flat name inside Backups\.
-- Includes the active shortcut profile.
local function userFiles()
  local profile = var('Launcher_Profile', 'Default')
  return {
    { 'Settings.inc', 'Settings' },
    { 'Appearance.inc', 'Appearance' },
    { 'Library.inc', 'Library' },
    { 'Shortcuts\\' .. profile .. '.inc', 'Shortcuts-' .. profile },
    { 'Tasks.inc', 'Tasks' },
    { 'Wallpapers.inc', 'Wallpapers' },
  }
end

function Backup(silent)
  if Bootstrap() ~= 'ready' then status('User folder not ready yet') return nil end
  local stamp = os.date('%Y%m%d-%H%M%S')
  for _, f in ipairs(userFiles()) do
    copyFile(userDir .. f[1], backupDir .. f[2] .. '_' .. stamp .. '.inc')
  end
  local idx = fopen(backupDir .. 'index.txt', 'a')
  if idx then idx:write(stamp .. '\n') idx:close() end
  if not silent then status('Backup saved (' .. stamp .. ')') end
  return stamp
end

function LatestBackup()
  local text = readFile(backupDir .. 'index.txt') or ''
  local last
  for line in text:gmatch('[^\r\n]+') do last = line end
  return last
end

function LatestBackupLabel() return LatestBackup() or 'none yet' end

function RestoreLatest()
  local stamp = LatestBackup()
  if not stamp then status('No backup to restore') return end
  for _, f in ipairs(userFiles()) do
    local src = backupDir .. f[2] .. '_' .. stamp .. '.inc'
    if exists(src) then copyFile(src, userDir .. f[1]) end
  end
  SKIN:Bang('!RefreshGroup', 'Realmforge')
  SKIN:Bang('!Refresh')
end

-- Remove all overrides with the given prefix (e.g. 'CPU_') from Settings.inc.
function ResetModule(m, prefix)
  Backup(true)
  local text = readFile(settingsFile) or '[Variables]\n'
  local out = {}
  for line in (text .. '\n'):gmatch('(.-)\r?\n') do
    if not line:match('^' .. prefix) then out[#out + 1] = line end
  end
  writeFile(settingsFile, table.concat(out, '\n') .. '\n')
  SKIN:Bang('!RefreshGroup', 'RF_' .. m)
  SKIN:Bang('!Refresh')
end

-- Two-click confirmation: first click arms, second within 5 s resets.
function ResetAll()
  if os.time() - resetArmedAt > 5 then
    resetArmedAt = os.time()
    status('Click "Reset entire suite" again within 5 seconds to confirm')
    return
  end
  resetArmedAt = 0
  local stamp = Backup(true)
  local header = '; Realmforge user settings. Managed by the Control Panel.\n[Variables]\n'
  writeFile(settingsFile, header)
  writeFile(appearanceFile, header)
  SKIN:Bang('!DraggableGroup', '1', 'Realmforge')
  SKIN:Bang('!RefreshGroup', 'Realmforge')
  SKIN:Bang('!SetVariable', 'RF_Status', 'Suite reset. Previous settings backed up as ' .. tostring(stamp))
  SKIN:Bang('!Refresh')
end

function OpenUserFolder()
  SKIN:Bang('"' .. userDir .. '"')
end

-- ============================================================ Phase B ======

-- ------------------------------------------------------------ ini reading ---
-- Parse an ini file into { [section_lower] = { _name = 'Section', key = value } }.
-- Handles UTF-16LE files (Rainmeter.ini) by dropping zero bytes.
local function readIni(path)
  local text = readFile(path)
  if not text then return nil end
  local out, cur = {}, nil
  for line in text:gmatch('[^\r\n]+') do
    local s = line:match('^%s*%[(.-)%]%s*$')
    if s then
      cur = { _name = s }
      out[s:lower()] = cur
    elseif cur then
      local k, v = line:match('^%s*([^;=][^=]-)%s*=%s*(.-)%s*$')
      if k then cur[k] = v end
    end
  end
  return out
end

local function themeDir(name) return var('@') .. 'Themes\\' .. name .. '\\' end

-- --------------------------------------------------------- folder listing ---
-- Lua cannot enumerate folders, so a hidden `dir /b` runs on demand through
-- the RunCommand measure. Results are cached per kind for this skin session.
local lists, pendingList = { themes = {}, layouts = {}, icons = {}, profiles = {} }, nil

function List(kind)
  local param
  if kind == 'themes' then
    param = '/c dir /b /ad "' .. var('@') .. 'Themes"'
  elseif kind == 'layouts' then
    param = '/c dir /b /a-d "' .. userDir .. 'Layouts\\*.inc"'
  elseif kind == 'icons' then
    param = '/c dir /b /a-d "' .. themeDir(var('RF_Theme', 'Dev')) .. 'Icons\\*.png"'
  elseif kind == 'profiles' then
    param = '/c dir /b /a-d "' .. userDir .. 'Shortcuts\\*.inc"'
  else return end
  pendingList = kind
  SKIN:Bang('!SetOption', 'MeasureRFList', 'Parameter', param)
  SKIN:Bang('!UpdateMeasure', 'MeasureRFList')
  SKIN:Bang('!CommandMeasure', 'MeasureRFList', 'Run')
end

function ListDone()
  local kind = pendingList
  if not kind then return end
  pendingList = nil
  local out = SKIN:GetMeasure('MeasureRFList'):GetStringValue() or ''
  local items = {}
  for line in out:gmatch('[^\r\n]+') do
    line = line:match('^%s*(.-)%s*$')
    if kind == 'themes' then
      if exists(themeDir(line) .. 'Theme.inc') then items[#items + 1] = line end
    elseif kind == 'layouts' or kind == 'profiles' then
      local name = line:match('^(.-)%.inc$')
      if name then items[#items + 1] = name end
    elseif kind == 'icons' then
      local name = line:match('^(.-)%.png$')
      if name then items[#items + 1] = name end
    end
  end
  table.sort(items)
  lists[kind] = items
  if kind == 'layouts' and not selectedLayout then selectedLayout = items[1] end
  -- Pages can ask for several listings in sequence (e.g. icons|profiles).
  if #listQueue > 0 then List(table.remove(listQueue, 1)) end
  SKIN:Bang('!UpdateMeter', '*')
  SKIN:Bang('!Redraw')
end

-- ------------------------------------------------------------- appearance ---
-- Built-in presets; a theme may offer its own with T_Accents (see accents()).
local ACCENTS = {
  { 'Blue',   '90,160,240,255' },
  { 'Teal',   '60,190,180,255' },
  { 'Green',  '90,200,120,255' },
  { 'Amber',  '230,170,60,255' },
  { 'Red',    '225,85,85,255' },
  { 'Violet', '160,110,230,255' },
}

-- If the selected theme folder is missing (deleted or renamed), fall back to
-- the development theme so the suite stays usable.
function ValidateTheme()
  local t = var('RF_Theme', 'Dev')
  if t ~= 'Dev' and not exists(themeDir(t) .. 'Theme.inc') then
    Set('RF_Theme', 'Dev', 'Realmforge')
    status('Theme "' .. t .. '" was not found; switched to the development theme')
  end
end

function ThemeLabel()
  local n = #lists.themes
  return var('T_Name', var('RF_Theme')) .. (n > 0 and string.format('  (%d installed)', n) or '')
end

function CycleTheme()
  local list = lists.themes
  if #list == 0 then status('No themes found') return end
  local cur, idx = var('RF_Theme'), 0
  for i, v in ipairs(list) do if v == cur then idx = i end end
  local nextTheme = list[(idx % #list) + 1]
  if nextTheme == cur then status('Only one theme is installed') return end
  Set('RF_Theme', nextTheme, 'Realmforge')
  SKIN:Bang('!Refresh')
end

-- Appearance overrides go to Appearance.inc, which loads after the theme.
function SetAppearance(key, value)
  SKIN:Bang('!WriteKeyValue', 'Variables', key, value, appearanceFile)
  SKIN:Bang('!RefreshGroup', 'Realmforge')
  SKIN:Bang('!Refresh')
end

-- The active theme's presets: T_Accents=Name|R,G,B,A|Name|R,G,B,A|...
-- Themes without it get the built-in list.
local function accents()
  local list, s = {}, var('T_Accents', '')
  local parts = {}
  for p in s:gmatch('[^|]+') do parts[#parts + 1] = p:match('^%s*(.-)%s*$') end
  for i = 1, #parts - 1, 2 do list[#list + 1] = { parts[i], parts[i + 1] } end
  return #list > 0 and list or ACCENTS
end

function AccentLabel()
  local cur = var('T_ColAccent', '')
  for _, a in ipairs(accents()) do if a[2] == cur then return a[1] end end
  return 'Custom (' .. cur:gsub(',255$', '') .. ')'
end

function CycleAccent()
  local list, cur, idx = accents(), var('T_ColAccent', ''), 0
  for i, a in ipairs(list) do if a[2] == cur then idx = i end end
  SetAppearance('T_ColAccent', list[(idx % #list) + 1][2])
end

-- Custom accent: #RRGGBB, RRGGBB or R,G,B (0-255). Returns R,G,B,255 or nil.
local function parseColour(s)
  s = s:gsub('%s', '')
  local h = s:match('^#?(%x%x%x%x%x%x)$')
  if h then
    return string.format('%d,%d,%d,255', tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
  end
  local r, g, b = s:match('^(%d+),(%d+),(%d+)$')
  r, g, b = tonumber(r), tonumber(g), tonumber(b)
  if r and g and b and r <= 255 and g <= 255 and b <= 255 then return string.format('%d,%d,%d,255', r, g, b) end
end

function CustomAccent(y)
  local cur = var('T_ColAccent', ''):gsub(',255$', '')
  AskInput('accent', 176, y - 11, 250, cur)
end

function ResetAppearance()
  Backup(true)
  writeFile(appearanceFile, '; Realmforge user settings. Managed by the Control Panel.\n[Variables]\n')
  SKIN:Bang('!RefreshGroup', 'Realmforge')
  SKIN:Bang('!Refresh')
end

-- ------------------------------------------------------------- text input ---
local inputPurpose

-- Open the shared InputText box over a control. purpose: 'savelayout' | 'importlayout'
function AskInput(purpose, x, y, w, default)
  inputPurpose = purpose
  SKIN:Bang('!SetOption', 'MeasureRFInput', 'X', tostring(x))
  SKIN:Bang('!SetOption', 'MeasureRFInput', 'Y', tostring(y))
  SKIN:Bang('!SetOption', 'MeasureRFInput', 'W', tostring(w))
  SKIN:Bang('!SetOption', 'MeasureRFInput', 'DefaultValue', default or '')
  -- API keys are typed masked.
  SKIN:Bang('!SetOption', 'MeasureRFInput', 'Password', purpose == 'wxkey' and '1' or '0')
  SKIN:Bang('!UpdateMeasure', 'MeasureRFInput')
  SKIN:Bang('!CommandMeasure', 'MeasureRFInput', 'ExecuteBatch 1')
end

function InputDone()
  local text = (var('RF_Input', '')):match('^%s*(.-)%s*$')
  local purpose = inputPurpose
  inputPurpose = nil
  if text == '' then return end
  if InputDoneD(purpose, text) then return end
  if purpose == 'savelayout' then SaveLayout(text)
  elseif purpose == 'importlayout' then ImportLayout(text)
  elseif purpose == 'profile' then SaveProfileAs(text)
  elseif purpose == 'cat:rename' then Set('Library_Cat' .. sel.g .. '_Name', text, 'RF_Library') redraw()
  elseif purpose and purpose:sub(1, 3) == 'sc:' then SetField(purpose:sub(4), text) end
end

-- ---------------------------------------------------------------- layouts ---
-- A Realmforge layout records, per module: shown/hidden, position and drag
-- lock. It is scoped to Realmforge, unlike Rainmeter's own layouts, which
-- replace every loaded skin. Settings are not part of a layout (see backups).
-- Files: <UserDir>\Layouts\<name>.inc, plain ini, safe to copy and share.

local function safeName(s)
  s = s:gsub('[^%w%s%-_%.]', ''):gsub('^%s+', ''):gsub('%s+$', ''):gsub('%.+$', '')
  if #s > 40 then s = s:sub(1, 40) end
  return s
end

local function layoutPath(name) return userDir .. 'Layouts\\' .. name .. '.inc' end

function SaveLayout(name)
  name = safeName(name)
  if name == '' then status('Layout name can only use letters, numbers, spaces, - and _') return end
  local rm = readIni(var('SETTINGSPATH') .. 'Rainmeter.ini') or {}
  local lines = { '; Realmforge layout', '[Layout]', 'Name=' .. name,
    'Saved=' .. os.date('%Y-%m-%d %H:%M'), 'Version=' .. var('RF_Version'), '' }
  local count = 0
  for _, m in ipairs(modules) do
    local sec = rm[(var('Mod_' .. m .. '_Config', '')):lower()]
    if sec and tonumber(var('Mod_' .. m .. '_Ready')) == 1 and not isPanel(m) then
      lines[#lines + 1] = '[' .. m .. ']'
      lines[#lines + 1] = 'Active=' .. ((tonumber(sec.Active) or 0) > 0 and '1' or '0')
      lines[#lines + 1] = 'X=' .. (sec.WindowX or '0')
      lines[#lines + 1] = 'Y=' .. (sec.WindowY or '0')
      lines[#lines + 1] = 'Draggable=' .. (sec.Draggable or '1')
      lines[#lines + 1] = ''
      count = count + 1
    end
  end
  -- Optional association: the theme and the wallpaper last applied through
  -- Realmforge. Applied on load only when "Apply theme and wallpaper" is on.
  lines[#lines + 1] = '[Extras]'
  lines[#lines + 1] = 'Theme=' .. var('RF_Theme', 'Dev')
  lines[#lines + 1] = 'Wallpaper=' .. var('Wallpaper_Current', '')
  lines[#lines + 1] = 'WallpaperFit=' .. var('Wallpaper_Fit', 'Fill')
  lines[#lines + 1] = ''
  -- Optional: the desktop work area (margins per monitor, beyond the taskbar).
  if var('Layout_WorkArea', '0') == '1' then
    local WAm, mons = WA(), {}
    lines[#lines + 1] = '[WorkArea]'
    lines[#lines + 1] = 'On=' .. var('WA_On', '0')
    for _, m in ipairs(WAm.monitors()) do
      local mg = WAm.margins(m.n)
      mons[#mons + 1] = m.n
      lines[#lines + 1] = 'M' .. m.n .. '=' .. mg.L .. ',' .. mg.T .. ',' .. mg.R .. ',' .. mg.B
      lines[#lines + 1] = 'M' .. m.n .. 'Res=' .. m.w .. 'x' .. m.h
    end
    lines[#lines + 1] = 'Monitors=' .. table.concat(mons, '|')
    lines[#lines + 1] = ''
  end
  if not writeFile(layoutPath(name), table.concat(lines, '\n')) then
    status('Could not write the layout file') return
  end
  selectedLayout = name
  status(string.format('Layout "%s" saved (%d modules)', name, count))
  List('layouts')
end

function LayoutLabel()
  if not selectedLayout then return (#lists.layouts == 0) and 'No saved layouts' or '' end
  return string.format('%s  (%d of %d)', selectedLayout, (function()
    for i, v in ipairs(lists.layouts) do if v == selectedLayout then return i end end
    return 0 end)(), #lists.layouts)
end

function CycleLayout()
  local list = lists.layouts
  if #list == 0 then status('No saved layouts yet') return end
  local idx = 0
  for i, v in ipairs(list) do if v == selectedLayout then idx = i end end
  selectedLayout = list[(idx % #list) + 1]
  SKIN:Bang('!UpdateMeter', '*') SKIN:Bang('!Redraw')
end

function LoadLayout()
  if not selectedLayout then status('Choose a layout first') return end
  local lay = readIni(layoutPath(selectedLayout))
  if not lay or not lay.layout then status('Layout file is missing or invalid') return end
  local applied, skipped = 0, 0
  for _, m in ipairs(modules) do
    local sec = lay[m:lower()]
    if sec then
      if tonumber(var('Mod_' .. m .. '_Ready')) ~= 1 then
        skipped = skipped + 1
      else
        local cfg = var('Mod_' .. m .. '_Config')
        if sec.Active == '1' then
          if not IsOn(m) then SKIN:Bang('!ActivateConfig', cfg, var('Mod_' .. m .. '_File')) end
          SKIN:Bang('!SetVariable', 'Mod_' .. m .. '_On', 1)
          local x, y = tonumber(sec.X), tonumber(sec.Y)
          if x and y then SKIN:Bang('!Move', x, y, cfg) end
          SKIN:Bang('!Draggable', sec.Draggable == '0' and '0' or '1', cfg)
        elseif IsOn(m) then
          SKIN:Bang('!DeactivateConfig', cfg)
          SKIN:Bang('!SetVariable', 'Mod_' .. m .. '_On', 0)
        end
        applied = applied + 1
      end
    end
  end
  local msg = string.format('Layout "%s" applied (%d modules)', selectedLayout, applied)
  if skipped > 0 then msg = msg .. string.format(', %d not available in this version', skipped) end
  waLayoutPending = false
  if lay.workarea then
    local note = LoadLayoutWorkArea(lay.workarea)
    if note ~= '' then msg = msg .. '; ' .. note end
  end
  local ex = lay.extras
  if ex and var('Layout_Extras', '0') == '1' then
    if ex.Wallpaper and ex.Wallpaper ~= '' then
      if exists(ex.Wallpaper) then ApplyWallpaper(ex.Wallpaper, ex.WallpaperFit)
      else msg = msg .. '; its wallpaper file is missing' end
    end
    if ex.Theme and ex.Theme ~= '' and ex.Theme ~= var('RF_Theme') then
      if exists(themeDir(ex.Theme) .. 'Theme.inc') then
        -- A work area change ends in !RefreshApp, which refreshes this skin too;
        -- refreshing now would stop the helper before it finishes.
        status(msg) Set('RF_Theme', ex.Theme, 'Realmforge')
        if not waLayoutPending then SKIN:Bang('!Refresh') end
        return
      else msg = msg .. '; its theme is not installed' end
    end
  end
  status(msg)
end

-- Import a layout file from a path the user pastes (e.g. a shared file).
function ImportLayout(path)
  path = path:gsub('^"(.*)"$', '%1')
  local lay = readIni(path)
  if not lay or not lay.layout then status('That file is not a Realmforge layout') return end
  local name = safeName(lay.layout.Name or path:match('([^\\/]-)%.%w+$') or 'Imported')
  if name == '' then name = 'Imported' end
  if exists(layoutPath(name)) then name = name .. ' (imported ' .. os.date('%H%M%S') .. ')' end
  writeFile(layoutPath(name), readFile(path))
  selectedLayout = name
  status('Imported layout "' .. name .. '"')
  List('layouts')
end

function OpenLayoutsFolder() SKIN:Bang('"' .. userDir .. 'Layouts\\"') end

-- ------------------------------------------------------------------ setup ---
function FinishSetup()
  Set('RF_FirstRunDone', 1, 'RF_None')
  status('Setup complete')
  SKIN:Bang('!DeactivateConfig')
end

-- Skip the wizard entirely: keep defaults, show available modules, place them.
-- Show the modules marked as part of the default desktop (_Default not 0).
function ShowDefaults()
  for _, m in ipairs(modules) do
    if tonumber(var('Mod_' .. m .. '_Ready')) == 1 and var('Mod_' .. m .. '_Default', '1') ~= '0' and not isPanel(m) and not IsOn(m) and not optedOut(m) then
      ToggleModule(m)
    end
  end
end

function SkipSetup()
  ShowDefaults()
  ApplyDefaultLayout()
  FinishSetup()
end

-- ============================================================ Phase C ======

-- ------------------------------------------------------- on-demand helper ---
-- Helpers\Helper.ps1 provides file/folder/save dialogs, icon extraction and
-- hardware detection. It runs hidden, only when the user asks, then exits.
local helperPurpose, helperCtx
listQueue = {}

-- Quote one argument for powershell -File (Windows command-line rules:
-- double quotes only; a trailing backslash would escape the closing quote).
local function psq(s)
  s = tostring(s):gsub('"', '')
  if s:sub(-1) == '\\' then s = s .. '\\' end
  return '"' .. s .. '"'
end

local function helper(purpose, args, ctx)
  helperPurpose, helperCtx = purpose, ctx
  SKIN:Bang('!SetOption', 'MeasureRFHelper', 'Parameter',
    '-NoProfile -NonInteractive -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "' ..
    var('@') .. 'Helpers\\Helper.ps1" ' .. args)
  SKIN:Bang('!UpdateMeasure', 'MeasureRFHelper')
  SKIN:Bang('!CommandMeasure', 'MeasureRFHelper', 'Run')
end

-- ----------------------------------------------------- shortcut store -------
-- One schema for every shortcut in the suite (Application Launcher bars,
-- Application Library items, Storage Manager folder shortcuts):
--   <prefix>Name, Type (empty|app|file|folder|url), Target, Args, Icon, Tip,
--   On (1 = has a target), Action (the Rainmeter action the skins run)
-- Skins only read these variables; this script is the only writer.
local SC_FIELDS = { 'Name', 'Type', 'Target', 'Args', 'Icon', 'Tip', 'On', 'Action' }
local CONTAINERS = {
  bar  = { prefix = 'Bar%d_%d_',   groups = 3, items = 12, refresh = 'RF_Launcher', page = 'Launcher.ini' },
  lib  = { prefix = 'Lib_%d_%d_',  groups = 6, items = 12, refresh = 'RF_Library',  page = 'Library.ini' },
  fold = { prefix = 'Fold_%d_%d_', groups = 1, items = 4,  refresh = 'RF_Storage',  page = 'Storage.ini' },
}
local TYPE_LABEL = { empty = 'Empty', app = 'Application', file = 'File', folder = 'Folder', url = 'Website / URI' }
local sc = {}     -- merged raw values: shipped defaults, then user files
sel = nil         -- { kind = 'bar'|'lib'|'fold', g = group, i = item }

local function iconLib(name) return '#@#Themes\\#RF_Theme#\\Icons\\' .. name .. '.png' end

local function scFile(kind)
  if kind == 'bar' then return userDir .. 'Shortcuts\\' .. var('Launcher_Profile', 'Default') .. '.inc' end
  return userDir .. 'Library.inc'
end

function scLoad()
  sc = {}
  local function load(path)
    local t = readIni(path)
    if t and t.variables then
      for k, v in pairs(t.variables) do if k ~= '_name' then sc[k] = v end end
    end
  end
  load(var('@') .. 'Core\\ShortcutDefaults.inc')
  load(scFile('bar'))
  load(scFile('lib'))
end

local function pfx(kind, g, i) return string.format(CONTAINERS[kind].prefix, g, i) end
local function P() return pfx(sel.kind, sel.g, sel.i) end
local function get(key) return sc[key] or '' end

local function readSC(kind, g, i)
  local p, t = pfx(kind, g, i), {}
  for _, f in ipairs(SC_FIELDS) do t[f] = get(p .. f) end
  if t.Type == '' then t.Type = 'empty' end
  return t
end

-- Clicking an empty slot opens its editor.
local function editAction(kind, g, i)
  return string.format('[!WriteKeyValue Variables UI_Edit "%s:%d:%d" "#RF_UserSettings#"][!ActivateConfig "Realmforge\\ControlPanel" "%s"][!Refresh "Realmforge\\ControlPanel"]',
    kind, g, i, CONTAINERS[kind].page)
end

local function q(s)
  if s:find('"', 1, true) then return '"""' .. s .. '"""' end
  return '"' .. s .. '"'
end

local function buildAction(kind, g, i, t)
  if t.Type == 'empty' or t.Target == '' then return editAction(kind, g, i) end
  if t.Type == 'folder' then return '[' .. q('explorer.exe') .. ' ' .. q(t.Target) .. ']' end
  if t.Args ~= '' and (t.Type == 'app' or t.Type == 'file') then
    return '[' .. q(t.Target) .. ' ' .. q(t.Args) .. ']'
  end
  return '[' .. q(t.Target) .. ']'
end

local function writeSC(kind, g, i, t)
  if t.Type == 'empty' or t.Target == '' then
    t = { Name = '', Type = 'empty', Target = '', Args = '', Icon = iconLib('empty'),
          Tip = 'Empty - click to add a shortcut' }
  end
  if t.Tip == '' then t.Tip = t.Name end
  t.On = (t.Type == 'empty') and '0' or '1'
  t.Action = buildAction(kind, g, i, t)
  local p, file = pfx(kind, g, i), scFile(kind)
  for _, f in ipairs(SC_FIELDS) do
    iniSet(file, p .. f, t[f])
    sc[p .. f] = t[f]
  end
  SKIN:Bang('!RefreshGroup', CONTAINERS[kind].refresh)
end

local function itemLimit()
  if sel.kind == 'bar' then
    local sfx = (sel.g == 1) and '' or tostring(sel.g)
    return tonumber(var('Launcher' .. sfx .. '_Slots')) or 12
  elseif sel.kind == 'lib' then return CONTAINERS.lib.items end
  return CONTAINERS.fold.items
end

local function groupLimit()
  if sel.kind == 'lib' then return tonumber(var('Library_CatCount')) or 1 end
  return CONTAINERS[sel.kind].groups
end

local function redraw() SKIN:Bang('!UpdateMeter', '*') SKIN:Bang('!Redraw') end

function InitEditor()
  local kind = var('RF_Editor', '')
  if kind == '' then return end
  scLoad()
  sel = { kind = kind, g = 1, i = 1 }
  -- Hand-off from a module (right-click or empty-slot click): "bar:2:5".
  local k, g, i = (var('UI_Edit', '')):match('^(%a+):(%d+):(%d+)$')
  if k == kind then
    sel.g, sel.i = tonumber(g), tonumber(i)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'UI_Edit', '', settingsFile)
  end
end

-- Selection --------------------------------------------------------------
function SelItem(d)
  local n = itemLimit()
  sel.i = ((sel.i - 1 + d) % n) + 1
  redraw()
end

function SelGroup(d)
  local n = groupLimit()
  sel.g = ((sel.g - 1 + d) % n) + 1
  if sel.i > itemLimit() then sel.i = 1 end
  redraw()
end

function ItemLabel()
  local noun = (sel.kind == 'bar') and 'Slot' or ((sel.kind == 'lib') and 'Item' or 'Shortcut')
  return string.format('%s %d of %d', noun, sel.i, itemLimit())
end

function GroupLabel()
  if sel.kind == 'bar' then
    local id = (sel.g == 1) and 'Launcher' or ('Launcher' .. sel.g)
    return string.format('Bar %d  (%s)', sel.g, IsOn(id) and 'shown' or 'hidden')
  elseif sel.kind == 'lib' then
    return string.format('%s  (%d of %d)', var('Library_Cat' .. sel.g .. '_Name', '?'), sel.g, groupLimit())
  end
  return ''
end

function Field(f)
  local v = get(P() .. f)
  if f == 'Type' then return TYPE_LABEL[v ~= '' and v or 'empty'] or v end
  if f == 'Icon' then return v:match('([^\\/]+)$') or v end
  if v == '' then return '-' end
  return SKIN:ReplaceVariables(v)
end

function IconPreview() return SKIN:ReplaceVariables(get(P() .. 'Icon')) end

-- Editing ----------------------------------------------------------------
local function cur() return readSC(sel.kind, sel.g, sel.i) end
local function save(t) writeSC(sel.kind, sel.g, sel.i, t) redraw() end

local function baseName(path)
  return (path:match('([^\\/]+)$') or path):gsub('%.%w+$', '')
end

-- Apply a new target. Name defaults from the target when it was empty.
-- Target validation, separate from saving, icons and launching. Returns a
-- reason the target cannot be launched, or nil. Bare names (calc.exe,
-- ms-settings:...) are resolved by Windows at launch and are not checked; nor
-- are paths Lua cannot open (characters outside Windows-1252).
function targetProblem(t)
  if t.Type == 'empty' or t.Type == 'url' then return nil end
  local p = SKIN:ReplaceVariables(unesc(t.Target or ''))
  if p == '' then return 'no target is set.' end
  if not (p:find('^%a:\\') or p:find('^\\\\')) or not ansiSafe(p) then return nil end
  if t.Type == 'folder' then
    -- Renaming a folder to itself changes nothing. It fails with 'No such file'
    -- only when the folder is missing (protected folders fail differently).
    local a = toAnsi((p:gsub('\\$', '')))
    local ok, err = os.rename(a, a)
    if not ok and tostring(err):find('No such file', 1, true) then return 'the folder was not found: ' .. p end
    return nil
  end
  if not exists(p) then return 'the file was not found: ' .. p end
  return nil
end

function SetTarget(kind, target)
  target = esc(target)
  local t = cur()
  local wasEmpty = (t.Type == 'empty')
  t.Type, t.Target = kind, target
  if wasEmpty or t.Name == '' then
    if kind == 'url' then t.Name = target:match('^%a[%w+.-]*://([^/]+)') or target
    else t.Name = baseName(target) end
    t.Tip = ''
  end
  if kind ~= 'app' and kind ~= 'file' then t.Args = '' end
  -- A new target always starts with the generic icon, so a failed icon
  -- extraction never leaves the previous target's icon in place.
  if kind == 'folder' then t.Icon = iconLib('folder')
  elseif kind == 'url' then t.Icon = iconLib('web')
  else t.Icon = iconLib(kind == 'app' and 'app' or 'file') end
  -- Persist first: the shortcut is saved and launchable whatever happens to
  -- the icon step below.
  save(t)
  local problem = targetProblem(t)
  if problem then status('Saved, but ' .. problem) return end
  status(TYPE_LABEL[kind] .. ' set: ' .. unesc(target))
  if kind == 'app' or kind == 'file' then IconAuto() end
end

function Browse(kind)
  if kind == 'folder' then
    helper('sc:folder', '-Mode folder -Title ' .. psq('Choose a folder for this shortcut'))
  elseif kind == 'app' then
    helper('sc:app', '-Mode open -Title ' .. psq('Choose an application') ..
      ' -Filter ' .. psq('Programs and shortcuts|*.exe;*.lnk;*.bat;*.cmd;*.msc|All files|*.*'))
  else
    helper('sc:file', '-Mode open -Title ' .. psq('Choose a file') .. ' -Filter ' .. psq('All files|*.*'))
  end
  status('Waiting for the file dialog...')
end

local FIELD_INPUT = { Name = 'Name', Args = 'Args', Tip = 'Tip', url = 'Target' }

function EditField(field, y)
  local t = cur()
  local current = (field == 'url') and ((t.Type == 'url') and t.Target or 'https://') or (t[field] or '')
  AskInput('sc:' .. field, 176, y - 11, 300, unesc(current))
end

function SetField(field, text)
  if field == 'url' then SetTarget('url', text) return end
  local t = cur()
  if t.Type == 'empty' then status('Choose a target first') return end
  t[field] = esc(text)
  save(t)
  status(field .. ' saved')
end

function IconAuto()
  local t = cur()
  if t.Type == 'app' or t.Type == 'file' then
    local name = P() .. os.time() .. '.png'
    helper('sc:icon', '-Mode icon -Source ' .. psq(SKIN:ReplaceVariables(t.Target)) ..
      ' -Out ' .. psq(userDir .. 'Icons\\' .. name), name)
  else
    t.Icon = iconLib(t.Type == 'url' and 'web' or (t.Type == 'folder' and 'folder' or 'empty'))
    save(t)
  end
end

function IconCycle()
  local list = lists.icons or {}
  if #list == 0 then status('Icon library not loaded yet') return end
  local t = cur()
  local curName = (t.Icon:match('([^\\/]+)%.png$')) or ''
  local idx = 0
  for k, v in ipairs(list) do if v == curName then idx = k end end
  t.Icon = iconLib(list[(idx % #list) + 1])
  save(t)
end

function IconBrowse()
  helper('sc:iconfile', '-Mode open -Title ' .. psq('Choose an icon image') ..
    ' -Filter ' .. psq('Images|*.png;*.jpg;*.jpeg;*.bmp;*.ico|All files|*.*'))
end

function TestShortcut()
  local t = cur()
  if t.Type == 'empty' then status('This slot is empty') return end
  local problem = targetProblem(t)
  if problem then status('Cannot launch: ' .. problem .. ' Choose the target again.') return end
  SKIN:Bang(buildAction(sel.kind, sel.g, sel.i, t))
  status('Launched: ' .. t.Name)
end

function ClearShortcut()
  save({ Type = 'empty' })
  status('Cleared')
end

function MoveShortcut(d)
  local j = sel.i + d
  if j < 1 or j > itemLimit() then return end
  local a, b = cur(), readSC(sel.kind, sel.g, j)
  writeSC(sel.kind, sel.g, j, a)
  writeSC(sel.kind, sel.g, sel.i, b)
  sel.i = j
  redraw()
end

-- Restore one bar or library category to the shipped defaults.
function ResetGroup()
  Backup(true)
  local p = (sel.kind == 'bar') and ('Bar' .. sel.g .. '_') or ((sel.kind == 'lib') and ('Lib_' .. sel.g .. '_') or 'Fold_')
  iniRemovePrefix(scFile(sel.kind), p)
  scLoad()
  SKIN:Bang('!RefreshGroup', CONTAINERS[sel.kind].refresh)
  redraw()
  status('Restored defaults (previous version backed up)')
end

-- Library categories -------------------------------------------------------
function RenameCategory(y) AskInput('cat:rename', 176, y - 11, 250, var('Library_Cat' .. sel.g .. '_Name', '')) end

function AddCategory()
  local n = groupLimit()
  if n >= CONTAINERS.lib.groups then status('The library has the maximum of 6 categories') return end
  Set('Library_Cat' .. (n + 1) .. '_Name', 'New category', 'RF_Library')
  Set('Library_CatCount', n + 1, 'RF_Library')
  sel.g, sel.i = n + 1, 1
  redraw()
end

-- Removes the last category (after a backup), keeping the others in order.
function RemoveCategory()
  local n = groupLimit()
  if n <= 1 then status('The library needs at least one category') return end
  Backup(true)
  iniRemovePrefix(scFile('lib'), 'Lib_' .. n .. '_')
  scLoad()
  Set('Library_CatCount', n - 1, 'RF_Library')
  if sel.g > n - 1 then sel.g = n - 1 end
  redraw()
  status('Removed the last category (backed up first)')
end

-- Launcher profiles ----------------------------------------------------------
function ProfileLabel()
  return string.format('%s  (%d saved)', var('Launcher_Profile', 'Default'), #(lists.profiles or {}))
end

function CycleProfile()
  local list = lists.profiles or {}
  if #list < 2 then status('Only one profile; use "Save as..." to create another') return end
  local cur, idx = var('Launcher_Profile', 'Default'), 0
  for k, v in ipairs(list) do if v == cur then idx = k end end
  Set('Launcher_Profile', list[(idx % #list) + 1], 'RF_Launcher')
  SKIN:Bang('!Refresh')
end

function SaveProfileAs(name)
  name = safeName(name)
  if name == '' then status('Profile names can use letters, numbers, spaces, - and _') return end
  copyFile(scFile('bar'), userDir .. 'Shortcuts\\' .. name .. '.inc')
  Set('Launcher_Profile', name, 'RF_Launcher')
  SKIN:Bang('!Refresh')
end

-- Storage --------------------------------------------------------------------
function DetectDrives() helper('drives', '-Mode drives') status('Detecting drives...') end

function DrivesLabel()
  local n, out = tonumber(var('Storage_DriveCount')) or 0, {}
  for k = 1, n do out[#out + 1] = var('Storage_Drive' .. k, '') end
  return (#out > 0) and table.concat(out, '  ') or 'None'
end

-- GPU ----------------------------------------------------------------------
function DetectGPU() helper('gpu', '-Mode gpu') status('Detecting display adapters...') end

function GpuLabel()
  local name = var('GPU_Name', '')
  if name == '' then return 'Not detected yet' end
  local total = tonumber(var('GPU_VRAMTotal')) or 0
  return name .. (total > 0 and string.format('  (%.1f GB)', total / 1073741824) or '')
end

-- Layout import/export through dialogs ---------------------------------------
function ExportLayoutDialog()
  if not selectedLayout then status('Choose a layout first') return end
  helper('layout:export', '-Mode save -Title ' .. psq('Export layout') ..
    ' -Filter ' .. psq('Realmforge layout|*.inc') .. ' -Name ' .. psq(selectedLayout .. '.inc'))
end

function ImportLayoutDialog()
  helper('layout:import', '-Mode open -Title ' .. psq('Import a Realmforge layout') ..
    ' -Filter ' .. psq('Realmforge layout|*.inc|All files|*.*'))
end

-- Helper results -------------------------------------------------------------
function HelperDone()
  local purpose, ctx = helperPurpose, helperCtx
  helperPurpose, helperCtx = nil, nil
  local out = (SKIN:GetMeasure('MeasureRFHelper'):GetStringValue() or ''):match('^%s*(.-)%s*$')
  if not purpose then return end
  if out == '' then
    status('The helper could not run. PowerShell may be blocked by policy (see README).')
    return
  end
  if out == '~cancel' then status('Cancelled') return end
  if out:sub(1, 6) == '~error' then
    if purpose == 'sc:icon' then
      -- The shortcut is already saved with the generic icon and works.
      status('Shortcut saved. Its icon could not be read, so the generic icon is used (Next icon or Browse to change it).')
    else
      status('Could not complete: ' .. out:sub(8))
    end
    return
  end
  if HelperDoneD(purpose, ctx, out) then return end
  if purpose == 'sc:app' or purpose == 'sc:file' then
    SetTarget(purpose:sub(4), out)
  elseif purpose == 'sc:folder' then
    SetTarget('folder', out)
  elseif purpose == 'sc:icon' then
    local t = cur()
    t.Icon = '#SETTINGSPATH#Realmforge\\Icons\\' .. ctx
    save(t)
    status('Icon extracted')
  elseif purpose == 'sc:iconfile' then
    if ansiSafe(out) and not exists(out) then status('That icon file was not found') return end
    local t = cur()
    t.Icon = esc(out)
    save(t)
    status('Icon set')
  elseif purpose == 'drives' then
    local list = split(out, '|')
    for k = 1, 6 do Set('Storage_Drive' .. k, list[k] or '', 'RF_None') end
    Set('Storage_DriveCount', math.min(#list, 6), 'RF_Storage')
    status('Found ' .. #list .. ' drive(s)')
  elseif purpose == 'gpu' then
    local best
    for _, entry in ipairs(split(out, '|')) do
      local name, size = entry:match('^(.*);(%d+)$')
      if name and (not best or tonumber(size) > best[2]) then best = { name, tonumber(size) } end
    end
    if best then
      Set('GPU_Name', best[1], 'RF_None')
      Set('GPU_VRAMTotal', best[2], 'RF_GPU')
      status('Detected ' .. best[1])
    end
  elseif purpose == 'layout:import' then
    ImportLayout(out)
  elseif purpose == 'layout:export' then
    if copyFile(layoutPath(selectedLayout), out) then status('Exported to ' .. out)
    else status('Could not write ' .. out) end
  end
end

-- Launcher bar settings for the bar selected in the editor ------------------
local function barId() return (sel.g == 1) and 'Launcher' or ('Launcher' .. sel.g) end
function ToggleCurrentBar() ToggleModule(barId()) redraw() end
function BarSlotsLabel() return var(barId() .. '_Slots', '?') .. ' slots' end
function BarStep(d) Step(barId() .. '_Slots', d, 1, 12, 'RF_' .. barId()) if sel.i > itemLimit() then sel.i = itemLimit() end redraw() end
function BarOrientLabel() return (tonumber(var(barId() .. '_Vertical')) == 1) and 'Vertical' or 'Horizontal' end
function BarToggleOrient() Toggle(barId() .. '_Vertical', 'RF_' .. barId()) redraw() end
function BarScaleLabel() return Pct(barId() .. '_Scale') end
function BarScaleStep(d) Step(barId() .. '_Scale', d, 0.5, 2.5, 'RF_' .. barId()) redraw() end

-- ============================================================ Phase D ======

-- Write several keys to one user file in a single read/write.
local function iniSetMany(path, kv)
  local text = readFile(path) or '[Variables]\n'
  local lines, done = {}, {}
  for line in (text .. '\n'):gmatch('(.-)\r?\n') do
    local k = line:match('^%s*([^;=%[][^=]-)%s*=')
    if k and kv[k] ~= nil then
      if not done[k] then lines[#lines + 1] = k .. '=' .. kv[k] done[k] = true end
    else
      lines[#lines + 1] = line
    end
  end
  while #lines > 0 and lines[#lines] == '' do lines[#lines] = nil end
  local keys = {}
  for k in pairs(kv) do if not done[k] then keys[#keys + 1] = k end end
  table.sort(keys)
  for _, k in ipairs(keys) do lines[#lines + 1] = k .. '=' .. kv[k] end
  return writeFile(path, table.concat(lines, '\n') .. '\n')
end

local function loadVars(map, path)
  local t = readIni(path)
  if t and t.variables then
    for k, v in pairs(t.variables) do if k ~= '_name' then map[k] = v end end
  end
end

local function writeSetting(key, value)
  value = bangSafe(value)
  SKIN:Bang('!WriteKeyValue', 'Variables', key, value, settingsFile)
  SKIN:Bang('!SetVariable', key, value)
end

local page = ''

function InitPageD()
  page = var('RF_Page', '')
  if page == 'tasks' or page == 'notes' then InitTasks()
  elseif page == 'notifications' then LoadHistory()
  elseif page == 'wallpaper' then LoadWalls()
  elseif page == 'workarea' then WAPreview() end
end

-- ------------------------------------------------------------ User Profile --
function ProfileNameLabel()
  local n = var('Profile_Name', '')
  return n ~= '' and unesc(n) or 'Windows account name'
end
function EditProfileName(y) AskInput('pname', 176, y - 11, 250, unesc(var('Profile_Name', ''))) end
function ClearProfileName() Set('Profile_Name', '', 'RF_Profile') end
function AvatarLabel()
  local a = var('Profile_Avatar', '')
  return a ~= '' and 'Custom picture' or 'Theme placeholder'
end
function AvatarBrowse()
  helper('avatar', '-Mode avatar -Title ' .. psq('Choose a profile picture') ..
    ' -Out ' .. psq(userDir .. 'Icons\\avatar_' .. os.time() .. '.png'))
  status('Waiting for the picture dialog...')
end
function AvatarReset() Set('Profile_Avatar', '', 'RF_Profile') end

-- ------------------------------------------------------------------ Weather --
local geo = {}

function WeatherPlaceLabel()
  if var('Weather_Set', '0') ~= '1' then return 'Not set' end
  return var('Weather_Place', '')
end

function UnitsLabel()
  local u = var('Weather_Units', 'auto')
  if u == 'auto' then return 'Automatic (Windows region)' end
  return u == 'fahrenheit' and 'Fahrenheit' or 'Celsius'
end

function RefreshLabel() return var('Weather_RefreshMin', '30') .. ' min' end

-- Provider-specific code lives in Scripts\Weather\ (shared with the Weather
-- module). The Control Panel uses it for place search and key validation.
local wxCore
local function wx()
  if not wxCore then
    local dir = var('@') .. 'Scripts\\Weather\\'
    local f = fopen(dir .. 'Core.lua', 'r')
    if f then
      local chunk = loadstring(f:read('*a'), 'Core')
      f:close()
      if chunk then wxCore = chunk().init(dir) end
    end
  end
  return wxCore
end
local function wxProvider() return wx() and wx().provider(var('Weather_Provider', '')) end
local function credFile() return userDir .. 'Credentials.ini' end
local function wxKey(p)
  if not p or not p.needsKey then return '' end
  return wx().readKV(credFile())[p.id .. '_Key'] or ''
end

function WxProviderLabel()
  local id = var('Weather_Provider', '')
  if id == 'Off' then return 'Off (no weather requests)' end
  if wx() and wx().retired[id] then return wx().retired[id] .. ' (retired)' end
  local p = wxProvider()
  return p and p.name or 'Not chosen'
end

function WxSummary()
  local p = wxProvider()
  if var('Weather_Provider', '') == 'Off' then return 'Weather is turned off. Choose a provider to turn it on.' end
  local old = wx() and wx().retired[var('Weather_Provider', '')]
  if old then return old .. ' is no longer offered: its licence does not cover Realmforge. No weather requests are made. Choose WeatherAPI.com or turn weather off.' end
  if not p then return 'Choose a provider. Realmforge makes no weather requests until you do.' end
  return p.summary
end

function WxProvider(id)
  if id ~= 'Off' and not (wx() and wx().known(id)) then return end
  geo = {}
  Set('Weather_Provider', id, 'RF_Weather')
  if id == 'Off' then
    if IsOn('Weather') then ToggleModule('Weather') end
    status('Weather turned off and the Weather module hidden')
  else
    status('Weather provider: ' .. wxProvider().name)
  end
  redraw()
end

-- Opens one of the provider's pages: signup, account, docs, terms, licence.
function WxLink(kind)
  local p = wxProvider()
  if not p then status('Choose a provider first') return end
  local url = p.links[kind]
  if not url then status(p.name .. ' has no ' .. kind .. ' page') return end
  SKIN:Bang('["' .. url .. '"]')
end

function WxKeyLabel()
  local p = wxProvider()
  if not p then return '-' end
  if not p.needsKey then return 'Not needed' end
  local k = wxKey(p)
  if k == '' then return 'Not entered' end
  if var('Weather_KeyOK', '0') ~= '1' then return 'Not tested (ends ' .. k:sub(-4) .. ')' end
  return 'Tested (ends ' .. k:sub(-4) .. ')'
end

function WxKeyAsk(y)
  local p = wxProvider()
  if not p then status('Choose a provider first') return end
  if not p.needsKey then status(p.name .. ' needs no key') return end
  AskInput('wxkey', 176, y - 11, 300, '')
end

-- Records whether the saved key passed Test (the module waits for it).
local function keyOK(v)
  SKIN:Bang('!WriteKeyValue', 'Variables', 'Weather_KeyOK', v, settingsFile)
  SKIN:Bang('!SetVariable', 'Weather_KeyOK', v)
end

local function saveKey(p, k)
  keyOK('0')
  local c = wx().readKV(credFile())
  c[p.id .. '_Key'] = k
  if k == '' then c[p.id .. '_Key'] = nil end
  return wx().writeKV(credFile(), c,
    '; Realmforge private credentials. Never share this file. It is not included in backups or layouts.')
end

function WxKeyRemove()
  local p = wxProvider()
  if not p or not p.needsKey then return end
  saveKey(p, '')
  SKIN:Bang('!RefreshGroup', 'RF_Weather')
  status('Key removed from this computer')
  redraw()
end

-- Sends one cheap request with the saved key and reports the result.
function WxTest()
  local p = wxProvider()
  if not p then status('Choose a provider first') return end
  if not p.needsKey then status(p.name .. ' needs no key; use "Update now" to test it') return end
  local k = wxKey(p)
  if k == '' then status('Enter your key first') return end
  SKIN:Bang('!SetOption', 'MeasureWxTest', 'URL', p.validateUrl(k))
  SKIN:Bang('!EnableMeasure', 'MeasureWxTest')
  SKIN:Bang('!UpdateMeasure', 'MeasureWxTest')
  SKIN:Bang('!CommandMeasure', 'MeasureWxTest', 'Update')
  status('Testing the key with ' .. p.name .. '...')
end

function WxTestDone()
  local p = wxProvider()
  local d = wx().json(SKIN:GetMeasure('MeasureWxTest'):GetStringValue() or '')
  SKIN:Bang('!SetOption', 'MeasureWxTest', 'URL', 'about:blank')
  if not p then return end
  if type(d) ~= 'table' then status('The test failed: unreadable response from ' .. p.name) return end
  local err = p.error(d)
  if err then status('Key test failed: ' .. err) return end
  keyOK('1')
  status('The key works. Weather will update with ' .. p.name .. '.')
  SKIN:Bang('!RefreshGroup', 'RF_Weather')
end

function WxTestFail()
  SKIN:Bang('!SetOption', 'MeasureWxTest', 'URL', 'about:blank')
  status('The test failed: the weather service could not be reached')
end

function WxSearchCredit()
  local p = wxProvider()
  return p and p.searchCredit or ''
end

function GeoAsk(y)
  local p = wxProvider()
  if not p then status('Choose a weather provider first') return end
  if p.needsKey and wxKey(p) == '' then status('Enter your ' .. p.name .. ' key first') return end
  AskInput('geo', 176, y - 11, 250, '')
end

function GeoSearch(text)
  local p = wxProvider()
  if not p then status('Choose a weather provider first') return end
  geo = {}
  SKIN:Bang('!SetOption', 'MeasureGeo', 'URL', p.searchUrl(text, wxKey(p)))
  SKIN:Bang('!EnableMeasure', 'MeasureGeo')
  SKIN:Bang('!UpdateMeasure', 'MeasureGeo')
  SKIN:Bang('!CommandMeasure', 'MeasureGeo', 'Update')
  status('Searching for "' .. text .. '"...')
end

function GeoDone()
  local p = wxProvider()
  local d = wx().json(SKIN:GetMeasure('MeasureGeo'):GetStringValue() or '')
  SKIN:Bang('!SetOption', 'MeasureGeo', 'URL', 'about:blank')
  geo = {}
  if not p then return end
  local err = type(d) == 'table' and p.error(d)
  if err then status('Search failed: ' .. err) redraw() return end
  geo = p.parseSearch(d)
  status(#geo > 0 and ('Found ' .. #geo .. ' place(s). Click one to use it.') or 'No places found. Try a city name or postal code.')
  redraw()
end

function GeoFail()
  SKIN:Bang('!SetOption', 'MeasureGeo', 'URL', 'about:blank')
  status('Location search failed: could not reach the location service.')
end

function GeoResult(k)
  local g = geo[k]
  if not g then return '' end
  local parts = { g.name }
  if g.admin ~= '' then parts[#parts + 1] = g.admin end
  if g.country ~= '' then parts[#parts + 1] = g.country end
  return table.concat(parts, ', ')
end

function GeoPick(k)
  local g = geo[k]
  if not g then return end
  local place = g.name .. ((g.admin ~= '' and g.admin ~= g.name) and (', ' .. g.admin) or '')
  writeSetting('Weather_Lat', g.lat)
  writeSetting('Weather_Lon', g.lon)
  writeSetting('Weather_Place', esc(place))
  Set('Weather_Set', 1, 'RF_Weather')
  geo = {}
  status('Location set to ' .. place)
end

function WeatherRefresh()
  if not IsOn('Weather') then status('The Weather module is hidden') return end
  SKIN:Bang('!CommandMeasure', 'MeasureWeatherScript', 'RefreshNow()', 'Realmforge\\Weather')
  status('Weather update requested')
end
-- -------------------------------------------------------------------- Media --
-- System = Windows media session (any app); the rest are NowPlaying players.
local PLAYERS = {
  { 'System', 'Any app that shows in the Windows media overlay (browsers, Spotify, Media Player...)' },
  { 'AIMP', 'AIMP' },
  { 'CAD', 'CD Art Display interface (MusicBee, foobar2000 with foo_cad, and others)' },
  { 'iTunes', 'iTunes' },
  { 'Winamp', 'Winamp' },
  { 'WMP', 'Windows Media Player (legacy)' },
}

function PlayerLabel() return var('Media_Player', 'System') end
function PlayerHint()
  local p = var('Media_Player', 'System')
  for _, e in ipairs(PLAYERS) do if e[1] == p then return e[2] end end
  return ''
end

function CycleMedia()
  local cur, idx = var('Media_Player', 'System'), 0
  for k, e in ipairs(PLAYERS) do if e[1] == cur then idx = k end end
  local nextP = PLAYERS[(idx % #PLAYERS) + 1][1]
  writeSetting('Media_Native', nextP == 'System' and 0 or 1)
  if nextP ~= 'System' then writeSetting('Media_NPName', nextP) end
  Set('Media_Player', nextP, 'RF_Media')
end

function PollLabel()
  local s = tonumber(var('Media_PollSec')) or 0
  return s == 0 and 'Only when used' or (s .. ' s')
end

-- -------------------------------------------------------------------- Tasks --
-- Lists keep their items contiguous (1..count); edits rewrite the list.
local TK, tasksFile = {}, nil
tsel = { l = 1, i = 1, n = 1 }

local function tget(k) return TK[k] or '' end

function InitTasks()
  tasksFile = userDir .. 'Tasks.inc'
  TK = {}
  loadVars(TK, var('@') .. 'Core\\TaskDefaults.inc')
  loadVars(TK, tasksFile)
  local k, l, i = (var('UI_Edit', '')):match('^(%a+):(%d+):(%d+)$')
  if k == 'task' or k == 'note' then
    if k == 'task' then tsel.l = math.max(1, tonumber(l)) if tonumber(i) > 0 then tsel.i = tonumber(i) end
    else tsel.n = tonumber(i) end
    SKIN:Bang('!WriteKeyValue', 'Variables', 'UI_Edit', '', settingsFile)
  end
end

local function listCount() return tonumber(tget('Tasks_ListCount')) or 1 end
local function itemCount(l) return tonumber(tget('Tasks_L' .. l .. '_Count')) or 0 end
local function noteCount() return tonumber(tget('Tasks_NoteCount')) or 0 end

local function readItems(l)
  local out = {}
  for i = 1, itemCount(l) do
    local p = 'Task_' .. l .. '_' .. i .. '_'
    out[i] = { Text = tget(p .. 'Text'), Done = tget(p .. 'Done'), Due = tget(p .. 'Due') }
  end
  return out
end

-- Rainmeter Time measure value (seconds since 1601, local) at 23:59:59.
local function dueValue(y, m, d)
  local t = os.time({ year = y, month = m, day = d, hour = 23, min = 59, sec = 59 })
  if not t then return nil end
  local now = os.time()
  local offset = os.difftime(now, os.time(os.date('!*t', now)))
  return string.format('%.0f', t + offset + 11644473600), t
end

local function writeItems(l, items)
  local kv = {}
  for i = 1, 12 do
    local p, it = 'Task_' .. l .. '_' .. i .. '_', items[i]
    if it then
      local done = (it.Done == '1') and '1' or '0'
      local y, m, d = (it.Due or ''):match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
      local dn, t = '0', nil
      if y then dn, t = dueValue(tonumber(y), tonumber(m), tonumber(d)) end
      kv[p .. 'Text'], kv[p .. 'Done'], kv[p .. 'Toggle'] = it.Text, done, (done == '1') and '0' or '1'
      kv[p .. 'Due'], kv[p .. 'DueN'] = y and it.Due or '', dn or '0'
      kv[p .. 'DueShort'] = t and (os.date('%b ', t) .. tonumber(os.date('%d', t))) or ''
      kv[p .. 'On'] = '1'
    else
      kv[p .. 'Text'], kv[p .. 'Done'], kv[p .. 'Toggle'], kv[p .. 'Due'] = '', '0', '1', ''
      kv[p .. 'DueN'], kv[p .. 'DueShort'], kv[p .. 'On'] = '0', '', '0'
    end
  end
  kv['Tasks_L' .. l .. '_Count'] = tostring(#items)
  iniSetMany(tasksFile, kv)
  for k, v in pairs(kv) do TK[k] = v end
  SKIN:Bang('!RefreshGroup', 'RF_Tasks')
  redraw()
end

local function writeTK(kv)
  iniSetMany(tasksFile, kv)
  for k, v in pairs(kv) do TK[k] = v end
  SKIN:Bang('!RefreshGroup', 'RF_Tasks')
  redraw()
end

function TaskListLabel()
  return string.format('%s  (%d of %d)', unesc(tget('Tasks_List' .. tsel.l .. '_Name')), tsel.l, listCount())
end
function TaskSelList(d)
  tsel.l = ((tsel.l - 1 + d) % listCount()) + 1
  tsel.i = 1
  redraw()
end
function TaskRenameList(y) AskInput('tlist', 176, y - 11, 250, unesc(tget('Tasks_List' .. tsel.l .. '_Name'))) end
function TaskAddList()
  local n = listCount()
  if n >= 3 then status('Up to 3 task lists') return end
  writeTK({ Tasks_ListCount = tostring(n + 1), ['Tasks_List' .. (n + 1) .. '_Name'] = 'List ' .. (n + 1) })
  tsel.l, tsel.i = n + 1, 1
  redraw()
end
function TaskRemoveList()
  local n = listCount()
  if n <= 1 then status('At least one task list is needed') return end
  Backup(true)
  writeItems(n, {})
  writeTK({ Tasks_ListCount = tostring(n - 1) })
  if tsel.l >= n then tsel.l = n - 1 end
  status('Removed the last list (backed up first)')
end

function TaskItemLabel()
  local n = itemCount(tsel.l)
  if n == 0 then return 'No tasks yet' end
  if tsel.i > n then tsel.i = n end
  return string.format('Task %d of %d', tsel.i, n)
end
function TaskSel(d)
  local n = itemCount(tsel.l)
  if n == 0 then return end
  tsel.i = ((tsel.i - 1 + d) % n) + 1
  redraw()
end
function TaskField(f)
  local n = itemCount(tsel.l)
  if n == 0 or tsel.i > n then return '-' end
  local v = tget('Task_' .. tsel.l .. '_' .. tsel.i .. '_' .. f)
  if f == 'Done' then return v == '1' and 'Done' or 'Open' end
  if v == '' then return (f == 'Due') and 'No due date' or '-' end
  return unesc(v)
end
function TaskAdd(y)
  if itemCount(tsel.l) >= 12 then status('A list holds up to 12 tasks') return end
  AskInput('task:new', 176, y - 11, 300, '')
end
function TaskEdit(y)
  if itemCount(tsel.l) == 0 then TaskAdd(y) return end
  AskInput('task:text', 176, y - 11, 300, unesc(tget('Task_' .. tsel.l .. '_' .. tsel.i .. '_Text')))
end
function TaskDueEdit(y)
  if itemCount(tsel.l) == 0 then status('Add a task first') return end
  local cur = tget('Task_' .. tsel.l .. '_' .. tsel.i .. '_Due')
  AskInput('task:due', 176, y - 11, 200, cur ~= '' and cur or os.date('%Y-%m-%d'))
end

-- Accepts YYYY-MM-DD, M/D, M/D/YYYY, today, tomorrow or +N (days).
local function parseDue(s)
  s = s:lower():gsub('%s', '')
  local now = os.date('*t')
  local function fmt(t) return os.date('%Y-%m-%d', os.time(t)) end
  if s == 'today' then return fmt(now) end
  if s == 'tomorrow' then now.day = now.day + 1 return fmt(now) end
  local plus = s:match('^%+(%d+)$')
  if plus then now.day = now.day + tonumber(plus) return fmt(now) end
  local y, m, d = s:match('^(%d%d%d%d)%-(%d%d?)%-(%d%d?)$')
  if not y then
    m, d, y = s:match('^(%d%d?)/(%d%d?)/?(%d*)$')
    if m and (y == '' or not y) then y = now.year end
  end
  y, m, d = tonumber(y), tonumber(m), tonumber(d)
  if not (y and m and d) or m < 1 or m > 12 or d < 1 or d > 31 then return nil end
  if y < 100 then y = y + 2000 end
  return fmt({ year = y, month = m, day = d, hour = 12 })
end

function TaskDueClear()
  local items = readItems(tsel.l)
  if not items[tsel.i] then return end
  items[tsel.i].Due = ''
  writeItems(tsel.l, items)
end
function TaskToggle()
  local items = readItems(tsel.l)
  local it = items[tsel.i]
  if not it then return end
  it.Done = (it.Done == '1') and '0' or '1'
  writeItems(tsel.l, items)
end
function TaskDelete()
  local items = readItems(tsel.l)
  if not items[tsel.i] then return end
  table.remove(items, tsel.i)
  if tsel.i > #items then tsel.i = math.max(1, #items) end
  writeItems(tsel.l, items)
  status('Task deleted')
end
function TaskMove(d)
  local items = readItems(tsel.l)
  local j = tsel.i + d
  if not items[j] or not items[tsel.i] then return end
  items[j], items[tsel.i] = items[tsel.i], items[j]
  tsel.i = j
  writeItems(tsel.l, items)
end
function TaskClearDone()
  local items, kept = readItems(tsel.l), {}
  for _, it in ipairs(items) do if it.Done ~= '1' then kept[#kept + 1] = it end end
  tsel.i = 1
  writeItems(tsel.l, kept)
  status(string.format('Removed %d completed task(s)', #items - #kept))
end

-- Notes ----------------------------------------------------------------------
local function readNotes()
  local out = {}
  for n = 1, noteCount() do out[n] = { Title = tget('Note_' .. n .. '_Title'), Text = tget('Note_' .. n .. '_Text') } end
  return out
end
local function writeNotes(notes)
  local kv = {}
  for n = 1, 6 do
    local it = notes[n]
    kv['Note_' .. n .. '_Title'] = it and it.Title or ''
    kv['Note_' .. n .. '_Text'] = it and it.Text or ''
    kv['Note_' .. n .. '_On'] = it and '1' or '0'
  end
  kv.Tasks_NoteCount = tostring(#notes)
  writeTK(kv)
end
function NoteLabel()
  local n = noteCount()
  if n == 0 then return 'No notes yet' end
  if tsel.n > n then tsel.n = n end
  return string.format('Note %d of %d', tsel.n, n)
end
function NoteSel(d)
  local n = noteCount()
  if n == 0 then return end
  tsel.n = ((tsel.n - 1 + d) % n) + 1
  redraw()
end
function NoteField(f)
  if noteCount() == 0 then return '-' end
  local v = tget('Note_' .. tsel.n .. '_' .. f)
  return v ~= '' and unesc(v) or '-'
end
function NoteAdd(y)
  if noteCount() >= 6 then status('Up to 6 notes') return end
  AskInput('note:new', 176, y - 11, 250, '')
end
function NoteEdit(f, y)
  if noteCount() == 0 then NoteAdd(y) return end
  AskInput('note:' .. f, 176, y - 11, 360, unesc(tget('Note_' .. tsel.n .. '_' .. f)))
end
function NoteDelete()
  local notes = readNotes()
  if not notes[tsel.n] then return end
  table.remove(notes, tsel.n)
  if tsel.n > #notes then tsel.n = math.max(1, #notes) end
  writeNotes(notes)
  status('Note deleted')
end

-- ------------------------------------------------------------ Notifications --
local history = {}

function LoadHistory()
  history = {}
  local v = {}
  loadVars(v, userDir .. 'Notifications.inc')
  for k = 1, tonumber(v.N_Count or '0') or 0 do
    history[k] = { text = v['N_' .. k .. '_Text'] or '', time = v['N_' .. k .. '_Time'] or '',
      dis = v['N_' .. k .. '_Dis'] == '1' }
  end
end

function HistoryRow(k)
  local h = history[k]
  if not h then return (k == 1) and 'No notifications yet.' or '' end
  return h.time .. '   ' .. h.text .. (h.dis and '' or '   (new)')
end

function ClearHistory()
  writeFile(userDir .. 'Notifications.inc', '; Realmforge notification history.\n[Variables]\nN_Count=0\n')
  SKIN:Bang('!RefreshGroup', 'RF_Notifications')
  history = {}
  redraw()
  status('Notification history cleared')
end

function TestNotification()
  if not IsOn('Notifications') then status('Show the Notification Panel first (Modules page)') return end
  SKIN:Bang('!CommandMeasure', 'MeasureNotify', "Post('test','Test notification from Realmforge Settings.')", 'Realmforge\\Notifications')
  status('Test notification sent')
end

function DismissAllNotifications()
  if IsOn('Notifications') then
    SKIN:Bang('!CommandMeasure', 'MeasureNotify', 'DismissAll()', 'Realmforge\\Notifications')
  end
  local kv = {}
  for k = 1, #history do kv['N_' .. k .. '_Dis'] = '1' history[k].dis = true end
  if next(kv) then iniSetMany(userDir .. 'Notifications.inc', kv) end
  redraw()
end

-- ------------------------------------------------------------ Theme Manager --
local themeSel, themeInfo = nil, {}

local function themeName(k) return lists.themes[k] end
local function selTheme() return themeSel or var('RF_Theme', 'Dev') end

local function info(name)
  if not themeInfo[name] then
    local t = {}
    loadVars(t, themeDir(name) .. 'Theme.inc')
    themeInfo[name] = t
  end
  return themeInfo[name]
end

function ThemeRow(k)
  local name = themeName(k)
  if not name then return '' end
  local label = info(name).T_Name or name
  if name == var('RF_Theme') then label = label .. '   (active)' end
  return label
end
function ThemeRowSelected(k) return (themeName(k) == selTheme()) and '>' or '' end
function ThemeSelect(k) if themeName(k) then themeSel = themeName(k) redraw() end end
function ThemeInfo(f)
  local v = info(selTheme())['T_' .. f]
  if f == 'Folder' then return selTheme() end
  return (v and v ~= '') and v or '-'
end
function ThemePreview()
  local p = themeDir(selTheme()) .. 'Preview.png'
  return exists(p) and p or ''
end
function ThemePreviewLabel() return ThemePreview() == '' and 'This theme has no preview image.' or '' end
function ThemeApply()
  local name = selTheme()
  if name == var('RF_Theme') then status('This theme is already active') return end
  if not exists(themeDir(name) .. 'Theme.inc') then status('Theme files are missing') return end
  Set('RF_Theme', name, 'Realmforge')
  SKIN:Bang('!Refresh')
end

-- ---------------------------------------------------------------- Wallpaper --
local walls, wallFile = {}, nil

function LoadWalls()
  wallFile = userDir .. 'Wallpapers.inc'
  walls = {}
  local v = {}
  loadVars(v, wallFile)
  for k = 1, tonumber(v.Wall_Count or '0') or 0 do
    walls[k] = { path = v['Wall_' .. k .. '_Path'] or '', thumb = v['Wall_' .. k .. '_Thumb'] or '' }
  end
end

local function saveWalls()
  local kv = { Wall_Count = tostring(#walls) }
  for k = 1, 12 do
    local w = walls[k]
    kv['Wall_' .. k .. '_Path'] = w and w.path or ''
    kv['Wall_' .. k .. '_Thumb'] = w and w.thumb or ''
    kv['Wall_' .. k .. '_Name'] = w and baseName(w.path) or ''
  end
  iniSetMany(wallFile, kv)
  local sel = tonumber(var('Wallpaper_Sel')) or 1
  if sel > #walls then writeSetting('Wallpaper_Sel', math.max(1, #walls)) end
  SKIN:Bang('!RefreshGroup', 'RF_Wallpaper')
  redraw()
end

local function wsel()
  local s = tonumber(var('Wallpaper_Sel')) or 1
  if s > #walls then s = 1 end
  return s
end

function WallLabel()
  if #walls == 0 then return 'Library is empty' end
  return string.format('%s  (%d of %d)', baseName(walls[wsel()].path), wsel(), #walls)
end
function WallThumb() return (#walls > 0) and walls[wsel()].thumb or '' end
function WallPath() return (#walls > 0) and walls[wsel()].path or '-' end
function WallSel(d)
  if #walls == 0 then return end
  writeSetting('Wallpaper_Sel', ((wsel() - 1 + d) % #walls) + 1)
  SKIN:Bang('!RefreshGroup', 'RF_Wallpaper')
  redraw()
end
function WallAdd()
  if #walls >= 12 then status('The library holds up to 12 pictures') return end
  helper('wallpapers', '-Mode wallpapers -Title ' .. psq('Add pictures to the wallpaper library') ..
    ' -Out ' .. psq(userDir .. 'Wallpapers'))
  status('Waiting for the picture dialog...')
end
-- Rainmeter's !SetWallpaper hands Windows a converted copy (Rainmeter\Wallpaper.bmp)
-- that the next apply overwrites; report the picture it came from instead.
local function winWall()
  local m = SKIN:GetMeasure('MeasureWinWall')
  local v = m and m:GetStringValue() or ''
  if v:lower():find('\\rainmeter\\wallpaper%.bmp$') and var('Wallpaper_Current', '') ~= '' then
    v = var('Wallpaper_Current')
  end
  return v
end

function WallAddCurrent()
  local cur = winWall()
  if cur == '' then status('Windows reports no wallpaper file (solid colour, slideshow or Spotlight)') return end
  if #walls >= 12 then status('The library holds up to 12 pictures') return end
  helper('wallthumb', '-Mode thumb -Source ' .. psq(cur) .. ' -Out ' ..
    psq(userDir .. 'Wallpapers\\thumb_' .. os.time() .. '.png'), cur)
end
function WallRemove()
  if #walls == 0 then return end
  local w = table.remove(walls, wsel())
  if w.thumb ~= '' then os.remove(toAnsi(w.thumb)) end
  saveWalls()
  status('Removed from the library (the picture itself is not deleted)')
end
function ApplyWallpaper(path, fit)
  SKIN:Bang('!SetWallpaper', path, fit or var('Wallpaper_Fit', 'Fill'))
  writeSetting('Wallpaper_Current', path)
  status('Wallpaper applied (' .. (fit or var('Wallpaper_Fit', 'Fill')) .. ')')
end
function WallApply()
  if #walls == 0 then status('Add a picture first') return end
  ApplyWallpaper(walls[wsel()].path)
end
function WinWallLabel()
  local v = winWall()
  return v ~= '' and (v:match('([^\\]+)$') or v) or 'None (colour, slideshow or Spotlight)'
end
function OpenWindowsBackground() SKIN:Bang('["ms-settings:personalization-background"]') end

-- ----------------------------------------------------- text and helper hooks --
function InputDoneD(purpose, text)
  if purpose:match('^wa:[LTRB]$') then WASetMargin(purpose:sub(4), tonumber((text:gsub('[^%d]', ''))) or 0)
  elseif purpose == 'pname' then Set('Profile_Name', esc(text), 'RF_Profile')
  elseif purpose == 'accent' then
    local c = parseColour(text)
    if c then SetAppearance('T_ColAccent', c) else status('Type a colour as #RRGGBB or R,G,B (0-255)') end
  elseif purpose == 'geo' then GeoSearch(text)
  elseif purpose == 'wxkey' then
    local p = wxProvider()
    if p and p.needsKey then
      saveKey(p, (text:gsub('%s', '')))
      SKIN:Bang('!RefreshGroup', 'RF_Weather')
      status('Key saved on this computer only. Click Test to start the weather.')
      redraw()
    end
  elseif purpose == 'tlist' then writeTK({ ['Tasks_List' .. tsel.l .. '_Name'] = esc(text) })
  elseif purpose == 'task:new' then
    local items = readItems(tsel.l)
    items[#items + 1] = { Text = esc(text), Done = '0', Due = '' }
    tsel.i = #items
    writeItems(tsel.l, items)
    status('Task added')
  elseif purpose == 'task:text' then
    local items = readItems(tsel.l)
    if items[tsel.i] then items[tsel.i].Text = esc(text) writeItems(tsel.l, items) end
  elseif purpose == 'task:due' then
    local d = parseDue(text)
    if not d then status('Use a date like 2026-12-31, 12/31, today, tomorrow or +3') return true end
    local items = readItems(tsel.l)
    if items[tsel.i] then items[tsel.i].Due = d writeItems(tsel.l, items) end
  elseif purpose == 'note:new' then
    local notes = readNotes()
    notes[#notes + 1] = { Title = esc(text), Text = '' }
    tsel.n = #notes
    writeNotes(notes)
    status('Note added. Use "Edit text" to write it.')
  elseif purpose == 'note:Title' or purpose == 'note:Text' then
    local notes = readNotes()
    if notes[tsel.n] then notes[tsel.n][purpose:sub(6)] = esc(text) writeNotes(notes) end
  else
    return false
  end
  return true
end

function HelperDoneD(purpose, ctx, out)
  if purpose:sub(1, 3) == 'wa:' then
    WA().done(purpose, out)
    WAPreview()
  elseif purpose == 'avatar' then
    Set('Profile_Avatar', out, 'RF_Profile')
    status('Profile picture updated')
  elseif purpose == 'wallpapers' then
    local added = 0
    for _, entry in ipairs(split(out, '|')) do
      local path, thumb = entry:match('^(.*)%*(.*)$')
      if path and #walls < 12 then walls[#walls + 1] = { path = path, thumb = thumb } added = added + 1 end
    end
    saveWalls()
    status(string.format('Added %d picture(s)', added))
  elseif purpose == 'wallthumb' then
    walls[#walls + 1] = { path = ctx, thumb = out }
    saveWalls()
    status('Added the current Windows wallpaper')
  else
    return false
  end
  return true
end
function PctRaw(key) return var(key, '?') .. '%' end
function ForSeconds(key) return 'For ' .. var(key, '?') .. ' seconds' end

-- ===================================================== Desktop Work Area ===
-- Logic lives in WorkArea.lua (shared with System Controls); these are the
-- Control Panel's page functions.
local waMod
function WA()
  if not waMod then
    local f = fopen(var('@') .. 'Scripts\\WorkArea.lua', 'r')
    local chunk = f and loadstring(f:read('*a'), 'WorkArea')
    if f then f:close() end
    -- Rainmeter gives each script its own environment (SKIN lives there).
    setfenv(chunk, getfenv(1))
    waMod = chunk().init({
      var = var, status = status,
      setting = function(k, v) writeSetting(k, v) end,
      run = function(args, purpose) helper(purpose, args) end,
    })
  end
  return waMod
end

local function waMon() return WA().selected() end

-- Preview: the selected monitor scaled into a 168 x 94 box. The whole screen
-- is drawn in the accent colour (reserved), the taskbar in grey and the
-- space left for applications on top.
function WAPreview()
  local m = waMon()
  if not m then return end
  local mg, tb = WA().margins(m.n), WA().taskbar(m.n)
  local s = math.min(168 / m.w, 94 / m.h)
  local function px(v) return math.floor(v * s + 0.5) end
  local x0, y0 = 176, 340
  local v = {
    WAP_W = px(m.w), WAP_H = px(m.h), WAP_X = x0, WAP_Y = y0,
    WAP_FX = x0 + px(tb.L + mg.L), WAP_FY = y0 + px(tb.T + mg.T),
    WAP_FW = math.max(0, px(m.w - tb.L - tb.R - mg.L - mg.R)), WAP_FH = math.max(0, px(m.h - tb.T - tb.B - mg.T - mg.B)),
    WAP_TBLW = px(tb.L), WAP_TBTH = px(tb.T), WAP_TBRW = px(tb.R), WAP_TBBH = px(tb.B),
    WAP_TBRX = x0 + px(m.w - tb.R), WAP_TBBY = y0 + px(m.h - tb.B),
    WAP_Free = string.format('Applications %d x %d', m.w - tb.L - tb.R - mg.L - mg.R, m.h - tb.T - tb.B - mg.T - mg.B),
  }
  for k, val in pairs(v) do SKIN:Bang('!SetVariable', k, val) end
  SKIN:Bang('!UpdateMeter', '*') SKIN:Bang('!Redraw')
end

function WAStateLabel()
  if tonumber(var('WA_On')) ~= 1 then return 'Off' end
  return WA().pending() and 'On (changes not applied)' or 'On'
end
function WAMonitorLabel()
  local m, list = waMon(), WA().monitors()
  if not m then return '?' end
  local idx = 1
  for i, x in ipairs(list) do if x.n == m.n then idx = i end end
  return string.format('%d of %d  (%d x %d)', idx, #list, m.w, m.h)
end
function WACycleMonitor()
  local list, m = WA().monitors(), waMon()
  local idx = 1
  for i, x in ipairs(list) do if m and x.n == m.n then idx = i end end
  writeSetting('WA_Mon', list[(idx % #list) + 1].n)
  WAPreview()
end
function WAMargin(e)
  local m = waMon()
  if not m then return '' end
  local tb = WA().taskbar(m.n)[e]
  local s = WA().margins(m.n)[e] .. ' px'
  if tb > 0 then s = s .. '  + taskbar ' .. tb end
  return s
end
function WASetMargin(e, v)
  local m = waMon()
  if not m then return end
  local limit = (e == 'L' or e == 'R') and math.floor(m.w / 2) or math.floor(m.h / 2)
  v = math.max(0, math.min(limit, math.floor(v)))
  writeSetting('WA_' .. m.n .. '_' .. e, v)
  status(tonumber(var('WA_On')) == 1 and 'Saved. Use Apply to update the reservation.' or 'Saved. Use Apply to reserve the space.')
  WAPreview()
end
function WAStep(e, d)
  local m = waMon()
  if m then WASetMargin(e, WA().margins(m.n)[e] + d) end
end
function WAEdit(e, y)
  local m = waMon()
  if m then AskInput('wa:' .. e, 380, y - 11, 90, tostring(WA().margins(m.n)[e])) end
end
function WAReset()
  local m = waMon()
  if not m then return end
  for _, e in ipairs({ 'L', 'T', 'R', 'B' }) do writeSetting('WA_' .. m.n .. '_' .. e, 0) end
  status('Margins for this monitor set to 0. Use Apply to update the reservation.')
  WAPreview()
end
function WAApply() WA().apply() end
function WARestore() WA().restore() end
function WAFit() WA().fit() end
function WAToggle()
  if tonumber(var('WA_On')) == 1 then WA().restore() else WA().apply() end
end
-- Keep it in place: the hidden WorkAreaKeeper skin (see WorkAreaKeeper.lua).
function WAKeepLabel()
  if not WA().maintain() then return 'Off' end
  local note = var('WA_KeepNote', '')
  return note ~= '' and note or 'On'
end
function WAKeepToggle()
  local on = not WA().maintain()
  WA().setMaintain(on)
  status(on and 'The reservation is put back when Windows resets it.'
    or 'Not kept: Windows may reset the reservation until the next Apply.')
  SKIN:Bang('!UpdateMeter', '*') SKIN:Bang('!Redraw')
end

-- Work area saved with a layout: margins per monitor, checked against the
-- monitors and resolution connected now. Returns a note for the status line.
function LoadLayoutWorkArea(sec)
  local W, notes, seen = WA(), {}, {}
  for _, s in ipairs(split(sec.Monitors or '', '|')) do
    local n = tonumber(s)
    local m = n and W.monitor(n)
    local v = {}
    for x in string.gmatch(sec['M' .. s] or '', '%d+') do v[#v + 1] = tonumber(x) end
    if not m then
      notes[#notes + 1] = 'work area for monitor ' .. s .. ' skipped (not connected)'
    elseif #v == 4 then
      local mg = { L = v[1], T = v[2], R = v[3], B = v[4] }
      local p = W.problem(m, mg, W.taskbar(n))
      if p then
        notes[#notes + 1] = 'work area for monitor ' .. n .. ' skipped: ' .. p
        seen[n] = true   -- keep this monitor's current margins
      else
        if (sec['M' .. s .. 'Res'] or '') ~= (m.w .. 'x' .. m.h) then
          notes[#notes + 1] = 'work area saved at ' .. (sec['M' .. s .. 'Res'] or '?') .. ', checked for ' .. m.w .. 'x' .. m.h
        end
        for k, e in ipairs({ 'L', 'T', 'R', 'B' }) do writeSetting('WA_' .. n .. '_' .. e, v[k]) end
        seen[n] = true
      end
    end
  end
  for _, m in ipairs(W.monitors()) do
    if not seen[m.n] then for _, e in ipairs({ 'L', 'T', 'R', 'B' }) do writeSetting('WA_' .. m.n .. '_' .. e, 0) end end
  end
  if sec.On == '1' and W.configured() then waLayoutPending = W.apply()
  elseif tonumber(var('WA_On')) == 1 then W.restore() waLayoutPending = true end
  return table.concat(notes, '; ')
end