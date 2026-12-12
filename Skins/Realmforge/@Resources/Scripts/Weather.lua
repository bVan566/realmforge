-- ============================================================================
-- Realmforge Weather module script (provider-neutral)
--
-- The Weather module's meters show only Wx_* variables; this script fills
-- them. Everything specific to a weather service lives in Scripts\Weather\
-- (one file per provider, plus Core.lua), so a provider can be added or
-- replaced without touching the module, its meters or the theme.
--
-- Flow: first update -> read settings, key and cache -> show cached data that
-- is still within the age limits -> set the request URL and enable the native
-- WebParser [MeasureWeather] -> OnData()/OnFail() -> render and cache.
--
-- The API key (WeatherAPI.com) is read from Credentials.ini in the user data
-- folder. It is never written to Settings.inc, a layout, a backup or the log.
--
-- Saved as UTF-16LE so Rainmeter exchanges UTF-8 with it (degree sign, place
-- names). The files under Scripts\Weather\ are plain ASCII.
-- ============================================================================

local WX, P, userDir, cacheFile, units, key
local S = nil          -- last good data: provider fields + at, fresh
local lastError = nil
local started = false

local function var(name, default)
  local v = SKIN:GetVariable(name)
  if v == nil or v == '' then return default end
  return v
end

local function bang(...) SKIN:Bang(...) end
local function setVar(name, value) bang('!SetVariable', name, tostring(value)) end

-- Minimal UTF-8 -> Latin-1 for the one path opened before Core.lua is loaded.
local function bootAnsi(s)
  return (s:gsub('([\194\195])([\128-\191])', function(a, b)
    return string.char((a:byte() - 192) * 64 + b:byte() - 128)
  end))
end

function Initialize()
  local dir = SKIN:GetVariable('@') .. 'Scripts\\Weather\\'
  local f = io.open(bootAnsi(dir .. 'Core.lua'), 'r')
  if f then
    local code = f:read('*a')
    f:close()
    local chunk = loadstring(code, 'Core')
    if chunk then WX = chunk().init(dir) end
  end
  userDir = SKIN:ReplaceVariables('#RF_UserDir#')
  cacheFile = userDir .. 'WeatherCache.ini'
end

-- ------------------------------------------------------------------ helpers
local function clock(t)
  local fmt = var('Clock_TimeFormat', '%H:%M')
  if os.date('%Y-%m-%d', t) ~= os.date('%Y-%m-%d') then fmt = '%b %#d, ' .. fmt end
  return WX.date(fmt, t)
end

local function message(text)
  setVar('Wx_Msg', text)
  bang('!ShowMeter', 'MeterMessage')
  bang('!HideMeterGroup', 'WxData')
  bang('!HideMeterGroup', 'WxForecast')
end

local function status(text, warn)
  setVar('Wx_Status', text)
  setVar('Wx_StatusTip', text)
  setVar('Wx_StatusColor', warn and var('T_ColWarn', '255,180,80') or var('T_ColTextDim', '160,160,160'))
end

local function redraw()
  bang('!UpdateMeter', '*')
  bang('!Redraw')
end

local function notify(text)
  -- If the Notification Panel is hidden Rainmeter only logs a warning.
  bang('!CommandMeasure', 'MeasureNotify', "Post('weather','" .. text:gsub("'", '') .. "')",
    'Realmforge\\Notifications')
end

-- --------------------------------------------------------------- the cache
-- Normalised data only (no raw provider response), tagged with provider,
-- place and units so a settings change never shows the wrong data.
local function cacheTag()
  return { provider = P.id, lat = var('Weather_Lat', ''), lon = var('Weather_Lon', ''), units = units }
end

local function saveCache()
  local t = cacheTag()
  t.at, t.temp, t.feels, t.humidity, t.wind = S.at, S.temp or '', S.feels or '', S.humidity or '', S.wind or ''
  t.cond, t.icon, t.isday, t.n = S.cond or '', S.icon or '', S.isDay and 1 or 0, #S.days
  for k, d in ipairs(S.days) do
    t['d' .. k .. '_date'], t['d' .. k .. '_hi'], t['d' .. k .. '_lo'] = d.date or '', d.hi or '', d.lo or ''
    t['d' .. k .. '_icon'], t['d' .. k .. '_cond'] = d.icon or '', d.cond or ''
  end
  WX.writeKV(cacheFile, t, '; Realmforge weather cache (normalised data, age-limited). Safe to delete.')
end

local function loadCache()
  local c, tag = WX.readKV(cacheFile), cacheTag()
  for k, v in pairs(tag) do if c[k] ~= tostring(v) then return nil end end
  local at = tonumber(c.at)
  if not at or os.time() - at > WX.FORECAST_MAX then return nil end
  local r = { at = at, temp = c.temp, feels = c.feels, humidity = c.humidity, wind = c.wind,
    cond = c.cond, icon = c.icon, isDay = c.isday == '1', days = {}, fresh = false }
  for k = 1, tonumber(c.n) or 0 do
    r.days[k] = { date = c['d' .. k .. '_date'], hi = c['d' .. k .. '_hi'], lo = c['d' .. k .. '_lo'],
      icon = c['d' .. k .. '_icon'], cond = c['d' .. k .. '_cond'] }
  end
  return r
end

-- ------------------------------------------------------------------ render
local function iconPath(k)
  if not WX.icons[k or ''] then k = 'cloud' end
  return SKIN:ReplaceVariables('#@#Themes\\#RF_Theme#\\Icons\\wx_') .. k .. '.png'
end

function Render()
  if not P or not S then return end
  local age = os.time() - S.at
  local f = units == 'fahrenheit'
  if age > WX.FORECAST_MAX then
    message('No weather data from the last 24 hours. ' .. (lastError or 'Waiting for the next update.'))
    status(lastError or 'No recent data', true)
    redraw()
    return
  end

  if age <= WX.CURRENT_MAX then
    local ic = S.icon
    if ic == 'clear' and not S.isDay then ic = 'night' end
    setVar('Wx_Temp', WX.round(S.temp))
    setVar('Wx_Unit', f and '°F' or '°C')
    setVar('Wx_Feels', WX.round(S.feels) .. (f and '°F' or '°C'))
    setVar('Wx_Humidity', WX.round(S.humidity))
    setVar('Wx_Wind', WX.round(S.wind) .. (f and ' mph' or ' km/h'))
    setVar('Wx_Cond', S.cond or '')
    setVar('Wx_Icon', iconPath(ic))
    bang('!HideMeter', 'MeterMessage')
    bang('!ShowMeterGroup', 'WxData')
  else
    message('Current conditions are hidden: the last update (' .. clock(S.at) .. ') is over an hour old.')
  end

  -- Forecast: today onwards, within the 24-hour cache limit.
  local today, days = os.date('%Y-%m-%d'), {}
  if age <= WX.FORECAST_MAX then
    for _, d in ipairs(S.days) do
      if (d.date or '') >= today and #days < math.min(P.maxDays, 5) then days[#days + 1] = d end
    end
  end
  local n = #days
  setVar('Wx_N', math.max(n, 1))
  for k = 1, 5 do
    local d = days[k]
    if d then
      local y, m, dd = (d.date or ''):match('^(%d+)-(%d+)-(%d+)$')
      local name = '?'
      if d.date == today then name = 'Today'
      elseif y then name = os.date('%a', os.time({ year = y, month = m, day = dd, hour = 12 })) end
      setVar('Wx_D' .. k .. '_Name', name)
      setVar('Wx_D' .. k .. '_Icon', iconPath(d.icon))
      setVar('Wx_D' .. k .. '_Temp', WX.round(d.hi) .. '/' .. WX.round(d.lo))
      setVar('Wx_D' .. k .. '_Tip', d.cond or '')
    end
  end
  if n > 0 and var('Weather_ShowForecast', '1') == '1' then
    bang('!ShowMeterGroup', 'WxForecast')
    for k = n + 1, 5 do bang('!HideMeterGroup', 'WxDay' .. k) end
  else
    bang('!HideMeterGroup', 'WxForecast')
  end

  -- Status line: fresh, stale or offline.
  local refresh = (tonumber(var('Weather_RefreshMin', '30')) or 30) * 60
  if lastError then
    -- Short line; the full error is in the tooltip and the notification.
    status((lastError:find('^Offline') and 'Offline' or 'Update failed') .. ' - data from ' .. clock(S.at), true)
    setVar('Wx_StatusTip', lastError)
  elseif not S.fresh then
    status('Saved data from ' .. clock(S.at) .. '. Updating...', true)
  elseif age > refresh + 300 then
    status('Not updated since ' .. clock(S.at), true)
  else
    status('Updated ' .. clock(S.at), false)
  end
  redraw()
end

-- ------------------------------------------------------------------- start
local function setFooter()
  setVar('Wx_Attr', P.attribution)
  setVar('Wx_AttrUrl', P.attributionUrl)
  setVar('Wx_Note', P.note or '')
  setVar('Wx_NoteUrl', P.noteUrl or P.links.terms)
  if P.notePage then
    setVar('Wx_NoteAction', '[!ActivateConfig Realmforge\\ControlPanel ' .. P.notePage .. ']')
    setVar('Wx_NoteTip', (P.note or '') .. '. Weather data may be inaccurate for your location or time. Click for the full weather disclaimer.')
  else
    setVar('Wx_NoteAction', '[' .. (P.noteUrl or P.links.terms) .. ']')
    setVar('Wx_NoteTip', (P.note or '') .. ' - click for details')
  end
  setVar('Wx_ProviderName', P.name)
end

local function start()
  local id = var('Weather_Provider', '')
  if not WX then
    -- Usually a folder name outside Windows-1252 (Lua cannot open it).
    message('The weather scripts could not be loaded. If your Windows user or Rainmeter folder name uses non-Latin letters, see the User Guide (Known limitations); otherwise reinstall Realmforge.')
    status('', false) redraw() return
  end
  P = WX.provider(id)
  if id == 'Off' then
    message('Weather is turned off. Choose a provider in Realmforge Settings to turn it on.')
    status('', false) redraw() return
  end
  if not P and WX.retired[id] then
    message(WX.retired[id] .. ' is no longer offered; no weather is requested. Choose WeatherAPI.com or turn weather off. Click here.')
    status('Choose a provider again', false) redraw() return
  end
  if not P then
    message('Choose a weather provider in Realmforge Settings (Weather) to start. Click here.')
    status('No provider selected', false) redraw() return
  end
  setFooter()
  bang('!ShowMeterGroup', 'WxFooter')
  if P.needsKey then
    key = WX.readKV(userDir .. 'Credentials.ini')[P.id .. '_Key']
    if not key or key == '' then
      message('Enter your own ' .. P.name .. ' API key in Realmforge Settings (Weather). Click here.')
      status('API key needed', true) redraw() return
    end
    if var('Weather_KeyOK', '0') ~= '1' then
      message('Click Test next to your API key in Realmforge Settings (Weather) to start. Click here.')
      status('Key not tested yet', true) redraw() return
    end
  end
  if var('Weather_Set', '0') ~= '1' then
    message('No location set. Click here to search for your city or postal code.')
    status('', false) redraw() return
  end
  units = SKIN:GetMeasure('MeasureUnits'):GetStringValue()
  S = loadCache()
  if S then Render() else message('Loading weather...') status('Updating...', false) redraw() end
  bang('!SetOption', 'MeasureWeather', 'URL',
    P.forecastUrl({ lat = var('Weather_Lat'), lon = var('Weather_Lon'), units = units, key = key }))
  bang('!SetOption', 'MeterRefresh', 'Hidden', '0')
  bang('!EnableMeasure', 'MeasureWeather')
  bang('!UpdateMeasure', 'MeasureWeather')
end

-- Runs every minute (UpdateDivider): starts once, then re-applies the age
-- limits so stale data is marked and expired data disappears while offline.
function Update()
  if not started then
    started = true
    start()
  else
    Render()
  end
  return 0
end

-- ------------------------------------------------------- WebParser results
local function fail(text, notifyUser)
  lastError = text
  if S then Render() else message(text) status(text, true) redraw() end
  if notifyUser then notify('Weather update failed: ' .. text) end
end

function OnData()
  if not P then return end
  local body = SKIN:GetMeasure('MeasureWeather'):GetStringValue()
  local d = WX.json(body)
  if type(d) ~= 'table' then return fail('The weather service sent an unreadable response.', true) end
  local perr = P.error(d)
  if perr then return fail(perr, true) end
  local r, err = P.parseForecast(d, { units = units })
  if not r then return fail(err, true) end
  r.at, r.fresh = os.time(), true
  S, lastError = r, nil
  saveCache()
  Render()
end

function OnFail()
  if not P then return end
  fail('Offline: ' .. P.name .. ' could not be reached.', true)
end

function RefreshNow()
  if not P then return end
  status('Updating...', false)
  redraw()
  bang('!CommandMeasure', 'MeasureWeather', 'Update')
end
