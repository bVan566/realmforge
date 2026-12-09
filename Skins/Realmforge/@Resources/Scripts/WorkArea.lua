-- ============================================================================
-- Realmforge - Desktop Work Area (shared by the Control Panel and System
-- Controls). Reserves screen edges so maximized windows stop at the modules.
--
-- Native: Rainmeter's own [Rainmeter] DesktopWorkAreaType=1 (margins from the
-- screen edges) and DesktopWorkArea@N. Rainmeter applies them at start and on
-- !RefreshApp, and puts the Windows work area back when it exits. It does NOT
-- undo them when the keys are cleared, so Restore asks the on-demand helper
-- (Helper.ps1 -Mode workarea) to reset the work area to the Windows default.
-- The helper also measures the taskbar: Rainmeter's margins count from the
-- screen edge, so the taskbar's own reservation is added to the user's margin.
--
-- Settings (Settings.inc):
--   WA_On            1 while Realmforge's reservation is applied
--   WA_Mon           Rainmeter monitor index (@N) shown on the page
--   WA_<N>_L/T/R/B   the user's margins in pixels, beyond the taskbar
--   WA_<N>_TB        taskbar reservation last measured (l,t,r,b)
--   WA_<N>_Applied   margins as last applied (l,t,r,b), WA_<N>_Res its WxH
--   WA_Maintain      0 turns the keeper off (default 1: keep the reservation)
--   WA_KeepNote      set by the keeper when it pauses; shown on the page
--   WA_Managed       DesktopWorkArea keys Realmforge wrote (|-separated)
--   WA_Prior, WA_PriorType  work area keys that existed before Realmforge
--                    took over; written back on Restore
-- Plain ASCII on purpose; loaded with loadstring by both scripts.
-- ============================================================================
local M = {}
local env
local EDGES = { 'L', 'T', 'R', 'B' }
local EDGE_NAME = { L = 'left', T = 'top', R = 'right', B = 'bottom' }

local function var(k, d) return env.var(k, d) end
local function num(k) return math.floor(tonumber(var(k, '0')) or 0) end
local function rmIni() return var('SETTINGSPATH') .. 'Rainmeter.ini' end
local function rmSet(key, value) SKIN:Bang('!WriteKeyValue', 'Rainmeter', key, value, rmIni()) end
local function split(s, sep)
  local out = {}
  for part in string.gmatch(s or '', '([^' .. sep .. ']+)') do out[#out + 1] = part end
  return out
end
local function nums(s)
  local t = {}
  for v in string.gmatch(s or '', '-?%d+') do t[#t + 1] = tonumber(v) end
  return t
end

-- Monitors as Rainmeter numbers them (@N), skipping duplicate geometry.
function M.monitors()
  local list, seen = {}, {}
  for i = 1, 16 do
    local r = SKIN:ReplaceVariables('#SCREENAREAX@' .. i .. '#,#SCREENAREAY@' .. i ..
      '#,#SCREENAREAWIDTH@' .. i .. '#,#SCREENAREAHEIGHT@' .. i .. '#')
    if r:find('#', 1, true) then break end
    if not seen[r] then
      seen[r] = true
      local v = nums(r)
      list[#list + 1] = { n = i, x = v[1], y = v[2], w = v[3], h = v[4] }
    end
  end
  return list
end
function M.monitor(n)
  for _, m in ipairs(M.monitors()) do if m.n == n then return m end end
end
function M.selected()
  local mons = M.monitors()
  local n = num('WA_Mon')
  for _, m in ipairs(mons) do if m.n == n then return m end end
  return mons[1]
end

function M.margins(n)
  return { L = num('WA_' .. n .. '_L'), T = num('WA_' .. n .. '_T'), R = num('WA_' .. n .. '_R'), B = num('WA_' .. n .. '_B') }
end
function M.taskbar(n)
  local v = nums(var('WA_' .. n .. '_TB', ''))
  return { L = v[1] or 0, T = v[2] or 0, R = v[3] or 0, B = v[4] or 0 }
end
local function any(mg) return mg.L + mg.T + mg.R + mg.B > 0 end
local function fmt(mg) return mg.L .. ',' .. mg.T .. ',' .. mg.R .. ',' .. mg.B end

-- Room left for applications must stay usable: at least 40% of each
-- dimension and never below 640 x 400.
function M.problem(m, mg, tb)
  for _, e in ipairs(EDGES) do
    if mg[e] < 0 then return 'margins cannot be negative' end
  end
  local w = m.w - tb.L - tb.R - mg.L - mg.R
  local h = m.h - tb.T - tb.B - mg.T - mg.B
  local minW, minH = math.max(640, math.floor(m.w * 0.4)), math.max(400, math.floor(m.h * 0.4))
  if w < minW then return string.format('only %d px of width would be left for applications (minimum %d)', w, minW) end
  if h < minH then return string.format('only %d px of height would be left for applications (minimum %d)', h, minH) end
end

-- Pending: margins edited since the last Apply.
function M.pending()
  if num('WA_On') ~= 1 then return false end
  for _, m in ipairs(M.monitors()) do
    local applied = var('WA_' .. m.n .. '_Applied', '')
    local now = M.margins(m.n)
    if (applied == '' and any(now)) or (applied ~= '' and applied ~= fmt(now)) then return true end
  end
  return false
end
function M.configured()
  for _, m in ipairs(M.monitors()) do if any(M.margins(m.n)) then return true end end
  return false
end

-- --------------------------------------------------- Rainmeter.ini keys ----
local function rainmeterSection(name)
  name = (name or 'Rainmeter'):lower()
  local f = io.open(rmIni(), 'rb')
  if not f then return {} end
  -- UTF-16LE: dropping the zero bytes leaves ASCII keys; drop the BOM too.
  local text = f:read('*a'):gsub('%z', ''):gsub('^\255\254', '')
  f:close()
  local t, inSec = {}, false
  for line in text:gmatch('[^\r\n]+') do
    local s = line:match('^%s*%[(.-)%]%s*$')
    if s then inSec = (s:lower() == name)
    elseif inSec then
      local k, v = line:match('^%s*([^;=]-)%s*=(.*)$')
      if k then t[k] = v end
    end
  end
  return t
end

local function workAreaKeys(sec)
  local keys = {}
  for k, v in pairs(sec) do
    local lk = k:lower()
    if (lk == 'desktopworkarea' or lk:match('^desktopworkarea@%d+$')) and v ~= '' then keys[#keys + 1] = k end
  end
  table.sort(keys)
  return keys
end

-- First time Realmforge takes over, remember any work area the user had set
-- in Rainmeter themselves, so Restore can put it back.
local function capturePrior()
  if var('WA_Managed', '') ~= '' or num('WA_On') == 1 then return end
  local sec, prior = rainmeterSection(), {}
  for _, k in ipairs(workAreaKeys(sec)) do prior[#prior + 1] = k .. '=' .. sec[k] end
  env.setting('WA_Prior', table.concat(prior, '|'))
  env.setting('WA_PriorType', sec.DesktopWorkAreaType or '')
end

-- ----------------------------------------------------------- operations ----
local function runHelper(op, purpose, source)
  env.run('-Mode workarea -Name ' .. op .. ' -Start "' .. var('SKINSPATH'):gsub('\\$', '') .. '"' ..
    (source and (' -Source "' .. source .. '"') or ''), purpose)
end

-- ------------------------------------------------------------- keeper ----
-- Windows (Explorer) resets the work area to its own default when a
-- fullscreen window opens or closes and whenever a program announces a work
-- area change; Rainmeter does not re-apply it. The keeper is a hidden skin
-- (WorkAreaKeeper\WorkAreaKeeper.ini) that notices this and puts the
-- reservation back. It runs only while the reservation is on and
-- WA_Maintain is not 0.
M.KEEPER = 'Realmforge\\WorkAreaKeeper'
function M.maintain() return var('WA_Maintain', '1') ~= '0' end
function M.keeper(on)
  if on then
    SKIN:Bang('!ActivateConfig', M.KEEPER, 'WorkAreaKeeper.ini')
  elseif rainmeterSection(M.KEEPER).Active == '1' then
    SKIN:Bang('!DeactivateConfig', M.KEEPER)
  end
end
function M.setMaintain(on)
  env.setting('WA_Maintain', on and 1 or 0)
  env.setting('WA_KeepNote', '')
  if num('WA_On') == 1 then M.keeper(on) end
end

-- The work area each reserved monitor should have, as Rainmeter's
-- #WORKAREAX@N#,#WORKAREAY@N#,#WORKAREAWIDTH@N#,#WORKAREAHEIGHT@N# give it.
-- Uses the margins as last applied, not edits waiting for Apply.
function M.expected(m)
  local a = nums(var('WA_' .. m.n .. '_Applied', ''))
  if #a ~= 4 then return nil end
  local tb = M.taskbar(m.n)
  return (m.x + tb.L + a[1]) .. ',' .. (m.y + tb.T + a[2]) .. ',' ..
    (m.w - tb.L - tb.R - a[1] - a[3]) .. ',' .. (m.h - tb.T - tb.B - a[2] - a[4])
end
function M.current(m)
  return SKIN:ReplaceVariables('#WORKAREAX@' .. m.n .. '#,#WORKAREAY@' .. m.n .. '#,#WORKAREAWIDTH@' ..
    m.n .. '#,#WORKAREAHEIGHT@' .. m.n .. '#')
end
-- Monitors whose reservation is missing. A monitor at another resolution than
-- when it was applied (a game changed it, or the display changed) is left
-- alone until it is back. all: every reserved monitor (re-fit after Apply).
function M.lost(all)
  local spec = {}
  for _, m in ipairs(M.monitors()) do
    local want = M.expected(m)
    if want and var('WA_' .. m.n .. '_Res', '') == m.w .. 'x' .. m.h and (all or M.current(m) ~= want) then
      spec[#spec + 1] = m.x .. ',' .. m.y .. ',' .. m.w .. ',' .. m.h .. '=' .. var('WA_' .. m.n .. '_Applied')
    end
  end
  if #spec > 0 then return table.concat(spec, ';') end
end
function M.reapply(spec) runHelper('reapply', 'wa:reapply', spec) end

local function parse(out)
  local mons, skins = {}, {}
  for _, entry in ipairs(split(out, ';')) do
    local r, tb = entry:match('^M:([-%d,]+):([-%d,]+)$')
    if r then
      local a, b = nums(r), nums(tb)
      mons[#mons + 1] = { l = a[1], t = a[2], r = a[3], b = a[4], tb = { L = b[1], T = b[2], R = b[3], B = b[4] } }
    else
      local cfg, sr = entry:match('^S:(.-):([-%d,]+)$')
      if cfg then local a = nums(sr) skins[#skins + 1] = { cfg = cfg, l = a[1], t = a[2], r = a[3], b = a[4] } end
    end
  end
  return mons, skins
end

-- Match helper monitors to Rainmeter's @N by screen rectangle; store the
-- taskbar reservation of each.
local function storeTaskbars(hmons)
  local byN = {}
  for _, m in ipairs(M.monitors()) do
    for _, h in ipairs(hmons) do
      if h.l == m.x and h.t == m.y and h.r - h.l == m.w and h.b - h.t == m.h then
        byN[m.n] = h
        if var('WA_' .. m.n .. '_TB', '') ~= fmt(h.tb) then env.setting('WA_' .. m.n .. '_TB', fmt(h.tb)) end
      end
    end
  end
  return byN
end

function M.apply()
  if not M.configured() then env.status('Set at least one margin first (or use Fit to modules)') return false end
  -- Quick check with the last known taskbar sizes; checked again below.
  for _, m in ipairs(M.monitors()) do
    local mg = M.margins(m.n)
    if any(mg) then
      local p = M.problem(m, mg, M.taskbar(m.n))
      if p then env.status('Not applied: monitor ' .. m.n .. ', ' .. p) return false end
    end
  end
  env.status('Applying the desktop work area...')
  M.keeper(false)   -- started again once applied
  runHelper('restore', 'wa:apply')
  return true
end

function M.restore()
  env.status('Restoring the Windows work area...')
  M.keeper(false)   -- first, so it cannot put the reservation back
  if var('WA_KeepNote', '') ~= '' then env.setting('WA_KeepNote', '') end
  runHelper('restore', 'wa:restore')
end

function M.fit()
  env.status('Measuring docked modules...')
  runHelper('query', 'wa:fit')
end

-- Put back the keys Rainmeter had before Realmforge (or clear ours).
local function writeRestoredKeys()
  for _, k in ipairs(split(var('WA_Managed', ''), '|')) do rmSet(k, '') end
  for _, kv in ipairs(split(var('WA_Prior', ''), '|')) do
    local k, v = kv:match('^(.-)=(.*)$')
    if k then rmSet(k, v) end
  end
  rmSet('DesktopWorkAreaType', var('WA_PriorType', ''))
  -- Handed back: the next Apply captures whatever is there then.
  env.setting('WA_Prior', '')
  env.setting('WA_PriorType', '')
  env.setting('WA_Managed', '')
  env.setting('WA_On', 0)
end

local function finishApply(byN)
  local writes, managed = {}, {}
  for _, m in ipairs(M.monitors()) do
    local mg = M.margins(m.n)
    if any(mg) then
      if not byN[m.n] then
        env.status('Not applied: monitor ' .. m.n .. ' could not be measured')
        return false
      end
      local tb = byN[m.n].tb
      local p = M.problem(m, mg, tb)
      if p then env.status('Not applied: monitor ' .. m.n .. ', ' .. p) return false end
      writes[#writes + 1] = { 'DesktopWorkArea@' .. m.n,
        (tb.L + mg.L) .. ',' .. (tb.T + mg.T) .. ',' .. (tb.R + mg.R) .. ',' .. (tb.B + mg.B) }
      managed[#managed + 1] = 'DesktopWorkArea@' .. m.n
      env.setting('WA_' .. m.n .. '_Applied', fmt(mg))
      env.setting('WA_' .. m.n .. '_Res', m.w .. 'x' .. m.h)
    else
      env.setting('WA_' .. m.n .. '_Applied', '')
    end
  end
  capturePrior()
  -- While Realmforge manages the work area it owns every work area key:
  -- earlier values are saved in WA_Prior and written back by Restore.
  for _, k in ipairs(workAreaKeys(rainmeterSection())) do rmSet(k, '') end
  rmSet('DesktopWorkAreaType', '1')
  for _, kv in ipairs(writes) do rmSet(kv[1], kv[2]) end
  env.setting('WA_Managed', table.concat(managed, '|'))
  env.setting('WA_On', 1)
  return true
end

-- Fit to modules: for each edge of the monitor's Windows work area, the
-- deepest visible Realmforge module docked to it (within 12 px). A module
-- touching a side edge counts for that side unless it spans half the width.
function M.fitResult(m, tb, skins)
  local tol = 12
  local L, T, R, B = m.x + tb.L, m.y + tb.T, m.x + m.w - tb.R, m.y + m.h - tb.B
  local mg, used = { L = 0, T = 0, R = 0, B = 0 }, { L = {}, T = {}, R = {}, B = {} }
  for _, s in ipairs(skins) do
    local lc = s.cfg:lower()
    local own = lc:find('^realmforge\\controlpanel') or lc:find('^realmforge\\setup') or lc:find('^realmforge\\workareakeeper')
    local inside = s.r > L and s.l < R and s.b > T and s.t < B
    if not own and inside then
      local name = s.cfg:match('([^\\]+)$')
      local tl, tr = s.l <= L + tol, s.r >= R - tol
      local tt, tbm = s.t <= T + tol, s.b >= B - tol
      local function take(e, depth) if depth > mg[e] then mg[e] = depth end used[e][#used[e] + 1] = name end
      if (tl or tr) and (s.r - s.l) < (R - L) / 2 then
        if tl then take('L', s.r - L) end
        if tr then take('R', R - s.l) end
      elseif (tt or tbm) and (s.b - s.t) < (B - T) / 2 then
        if tt then take('T', s.b - T) end
        if tbm then take('B', B - s.t) end
      end
    end
  end
  return mg, used
end

function M.done(purpose, out)
  if purpose == 'wa:fit' then
    local hm, skins = parse(out)
    local byN = storeTaskbars(hm)
    local m = M.selected()
    if not (m and byN[m.n]) then env.status('Could not measure monitor ' .. (m and m.n or '?')) return true end
    local mg, used = M.fitResult(m, byN[m.n].tb, skins)
    local parts = {}
    for _, e in ipairs(EDGES) do
      env.setting('WA_' .. m.n .. '_' .. e, mg[e])
      if mg[e] > 0 then parts[#parts + 1] = EDGE_NAME[e] .. ' ' .. mg[e] .. ' (' .. table.concat(used[e], ', ') .. ')' end
    end
    if #parts == 0 then env.status('No modules are docked to an edge of monitor ' .. m.n)
    else
      local p = M.problem(m, mg, byN[m.n].tb)
      env.status((p and 'Too large: ' .. p .. '. ' or 'Fitted, not applied yet: ') .. table.concat(parts, '; '))
    end
    return true
  elseif purpose == 'wa:apply' then
    local byN = storeTaskbars((parse(out)))
    if not finishApply(byN) then
      -- Nothing was written. The helper has reset the work area, so if a
      -- reservation was on, let Rainmeter re-apply the unchanged keys.
      if num('WA_On') == 1 then
        if M.maintain() then M.keeper(true) end
        SKIN:Bang('!RefreshApp')
      end
      return true
    end
    if var('WA_KeepNote', '') ~= '' then env.setting('WA_KeepNote', '') end
    -- Rainmeter sets the new area quietly, so windows already maximized keep
    -- their size; the keeper re-fits them once when it loads.
    if M.maintain() then env.setting('WA_Refit', 1) M.keeper(true) end
    SKIN:Bang('!RefreshApp')
    return true
  elseif purpose == 'wa:reapply' then
    storeTaskbars((parse(out)))
    return tonumber(out:match('A:(%d+)')) or 0
  elseif purpose == 'wa:restore' then
    storeTaskbars((parse(out)))
    writeRestoredKeys()
    SKIN:Bang('!RefreshApp')
    return true
  end
  return false
end

function M.init(e) env = e return M end
return M
