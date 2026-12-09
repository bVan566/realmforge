-- ============================================================================
-- Realmforge - Desktop Work Area keeper (hidden skin WorkAreaKeeper).
--
-- Windows (Explorer) puts the work area back to its own default whenever a
-- fullscreen window opens or closes, and whenever any program announces a
-- work area change. Rainmeter notices (it updates #WORKAREA...@N#) but does
-- not re-apply DesktopWorkArea. This script compares those variables with the
-- reservation once a second - a string comparison, no process - and, when the
-- reservation has been missing for SETTLE seconds, runs the on-demand helper
-- once to set it again quietly (Helper.ps1 -Mode workarea -Name reapply).
-- No full Rainmeter refresh is involved.
--
-- Loop guard: more than FAST re-applies within FAST_WINDOW seconds, or more
-- than SLOW within SLOW_WINDOW, pauses the keeper (60 s, doubling up to
-- 10 min) and leaves a note on the Control Panel page.
-- Manual control stays authoritative: Restore / turning Keep off unloads this
-- skin, and before every re-apply the settings file itself is checked.
-- Plain ASCII.
-- ============================================================================
local SETTLE, FAST, FAST_WINDOW, SLOW, SLOW_WINDOW = 2, 4, 30, 8, 300
local W, busy, lostFor, now, pause, backoff, recent = nil, false, 0, 0, 0, 60, {}

local function var(k, d) return SKIN:GetVariable(k, d) end
local function setting(k, v)
  SKIN:Bang('!WriteKeyValue', 'Variables', k, v, var('RF_UserSettings'))
  SKIN:Bang('!SetVariable', k, v)
end

function Initialize()
  local f = io.open(var('@') .. 'Scripts\\WorkArea.lua', 'r')
  local chunk = f and loadstring(f:read('*a'), 'WorkArea')
  if f then f:close() end
  if not chunk then return end
  setfenv(chunk, getfenv(1))   -- Rainmeter's per-script environment holds SKIN
  W = chunk().init({
    var = var,
    setting = setting,
    status = function() end,
    run = function(args, p)
      SKIN:Bang('!SetOption', 'MeasureKeeperHelper', 'Parameter',
        '-NoProfile -NonInteractive -ExecutionPolicy Bypass -WindowStyle Hidden -File "' ..
        var('@') .. 'Helpers\\Helper.ps1" ' .. args)
      SKIN:Bang('!UpdateMeasure', 'MeasureKeeperHelper')
      SKIN:Bang('!CommandMeasure', 'MeasureKeeperHelper', 'Run')
    end,
  })
end

-- WA_On / WA_Maintain as they are in the settings file now (the variables
-- of this skin are only as fresh as its last load).
local function wanted()
  local f = io.open(var('RF_UserSettings'), 'rb')
  if not f then return false end
  local text = f:read('*a'):gsub('%z', '')
  f:close()
  local on = text:match('\nWA_On=(%d)')
  local keep = text:match('\nWA_Maintain=(%d)')
  return on == '1' and keep ~= '0'
end

local function count(window)
  local c = 0
  for _, t in ipairs(recent) do if now - t <= window then c = c + 1 end end
  return c
end

function Update()
  now = now + 1
  if not W or busy then return 0 end
  if var('WA_Refit', '') == '1' then
    -- Just applied from the Control Panel: re-fit windows already maximized.
    setting('WA_Refit', '')
    local all = W.lost(true)
    if all then busy = true W.reapply(all) return 0 end
  end
  if pause > 0 then pause = pause - 1 return 0 end
  local spec = W.lost()
  if not spec then lostFor = 0 return 0 end
  lostFor = lostFor + 1
  if lostFor < SETTLE then return 0 end
  lostFor = 0
  if not wanted() then SKIN:Bang('!DeactivateConfig') return 0 end
  if count(FAST_WINDOW) >= FAST or count(SLOW_WINDOW) >= SLOW then
    pause, recent = backoff, {}
    setting('WA_KeepNote', 'Paused ' .. (backoff >= 60 and math.floor(backoff / 60) .. ' min' or backoff .. ' s') ..
      ', keeps being reset')
    backoff = math.min(backoff * 2, 600)
    return 0
  end
  recent[#recent + 1] = now
  while #recent > SLOW do table.remove(recent, 1) end
  busy = true
  W.reapply(spec)
  return 0
end

function HelperDone()
  busy = false
  local out = (SKIN:GetMeasure('MeasureKeeperHelper'):GetStringValue() or ''):match('^%s*(.-)%s*$')
  if out == '' or out:sub(1, 1) == '~' then return end
  W.done('wa:reapply', out)
  if count(SLOW_WINDOW) <= 1 then
    backoff = 60
    if var('WA_KeepNote', '') ~= '' then setting('WA_KeepNote', '') end
  end
end
