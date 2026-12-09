-- ============================================================================
-- Realmforge weather core. Shared by the Weather module (Scripts\Weather.lua)
-- and the Control Panel (Scripts\Realmforge.lua).
--
-- Holds everything that is not specific to one weather service: file helpers,
-- a small JSON decoder and the provider loader. Each provider lives in its own
-- file next to this one (currently WeatherAPI.lua) and returns a table with
-- the same fields and functions (contract below).
-- To add a provider: add its file and list its id in WX.ids.
--
-- Provider contract (every provider file returns a table with these):
--   id, name          identifier (matches the file name) and display name
--   needsKey          true if the user must enter their own API key
--   maxDays           forecast days the module can show (1-5)
--   links             site, docs, terms, and optionally signup, account, licence
--   attribution       credit line shown on the module; attributionUrl opens on click
--   note, noteUrl     second footer line (licence or disclaimer); notePage
--                     instead of noteUrl opens that Control Panel page
--   summary           one-paragraph explanation of terms for the Control Panel
--   searchCredit      credit line for place search
--   forecastUrl(o)    o = { lat, lon, units = 'fahrenheit'|'celsius', key }
--   searchUrl(q, key) place search by city or postal code
--   validateUrl(key)  (key providers) cheap request that proves the key works
--   error(data)       friendly message if the decoded response is an error
--   parseForecast(data, o) -> { temp, feels, humidity, wind, cond, icon,
--                     isDay, days = { { date = 'YYYY-MM-DD', hi, lo, icon, cond } } }
--   parseSearch(data) -> { { name, admin, country, lat, lon } } (up to 5)
-- Icons are normalised keys: clear, partly, cloud, fog, rain, snow, storm.
--
-- Plain ASCII on purpose: these files are read with io.open and loadstring,
-- not by Rainmeter, so they must not be UTF-16.
-- ============================================================================
local WX = {}

WX.ids = { 'WeatherAPI' }

-- Providers that are no longer offered. A saved choice of one of these makes
-- no requests; the module and Control Panel ask the user to choose again.
-- Open-Meteo: its licence requires a paid commercial plan for an app published
-- by a company, with private keys and server-side routing (2026-12-09).
WX.retired = { OpenMeteo = 'Open-Meteo' }

-- Cache limits (seconds). WeatherAPI.com's terms allow caching current
-- conditions for at most 60 minutes and forecasts for at most 24 hours; the
-- same limits apply to every provider so the behaviour is uniform.
WX.CURRENT_MAX = 3600
WX.FORECAST_MAX = 86400

-- ------------------------------------------------------------ file access --
-- Lua's io.open takes ANSI (Windows-1252) paths; Rainmeter hands scripts
-- UTF-8. Convert, so paths with accented Latin letters work.
local CP1252 = { [0x20AC]=0x80, [0x201A]=0x82, [0x0192]=0x83, [0x201E]=0x84, [0x2026]=0x85, [0x2020]=0x86,
  [0x2021]=0x87, [0x02C6]=0x88, [0x2030]=0x89, [0x0160]=0x8A, [0x2039]=0x8B, [0x0152]=0x8C, [0x017D]=0x8E,
  [0x2018]=0x91, [0x2019]=0x92, [0x201C]=0x93, [0x201D]=0x94, [0x2022]=0x95, [0x2013]=0x96, [0x2014]=0x97,
  [0x02DC]=0x98, [0x2122]=0x99, [0x0161]=0x9A, [0x203A]=0x9B, [0x0153]=0x9C, [0x017E]=0x9E, [0x0178]=0x9F }
function WX.toAnsi(s)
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
function WX.fopen(path, mode) return io.open(WX.toAnsi(path), mode) end

-- Private key=value files (credentials, cache). They are read only by these
-- scripts, never included by a skin, so they are plain UTF-8 text.
function WX.readKV(path)
  local t, f = {}, WX.fopen(path, 'r')
  if not f then return t end
  for line in f:lines() do
    local k, v = line:match('^%s*([%w_]+)%s*=(.*)$')
    if k then t[k] = v:gsub('\r$', '') end
  end
  f:close()
  return t
end

function WX.writeKV(path, t, header)
  local keys = {}
  for k in pairs(t) do keys[#keys + 1] = k end
  table.sort(keys)
  local f = WX.fopen(path, 'w')
  if not f then return false end
  if header then f:write(header, '\n') end
  for _, k in ipairs(keys) do
    f:write(k, '=', (tostring(t[k]):gsub('[\r\n]', ' ')), '\n')
  end
  f:close()
  return true
end

function WX.urlenc(s)
  return (tostring(s):gsub('[^%w%-_%.~]', function(c) return string.format('%%%02X', c:byte()) end))
end

-- os.date with the Windows '#' flag used by Rainmeter Time formats (%#I =
-- hour without a leading zero), which Lua does not support.
function WX.date(fmt, t)
  return (fmt:gsub('%%(#?)(.)', function(flag, c)
    if c == '%' then return '%' end
    local s = os.date('%' .. c, t)
    if flag == '#' then s = s:gsub('^0+(%d)', '%1') end
    return s
  end))
end

function WX.round(x)
  x = tonumber(x)
  if not x then return '-' end
  return tostring(math.floor(x + 0.5))
end

-- ------------------------------------------------------------------ JSON --
-- Minimal decoder: objects, arrays, strings (with \u escapes), numbers,
-- true/false/null. Returns the value, or nil and an error message.
local function utf8char(c)
  if c < 0x80 then return string.char(c) end
  if c < 0x800 then return string.char(0xC0 + math.floor(c / 64), 0x80 + c % 64) end
  if c < 0x10000 then
    return string.char(0xE0 + math.floor(c / 4096), 0x80 + math.floor(c / 64) % 64, 0x80 + c % 64)
  end
  return string.char(0xF0 + math.floor(c / 262144), 0x80 + math.floor(c / 4096) % 64,
    0x80 + math.floor(c / 64) % 64, 0x80 + c % 64)
end

local ESC = { b = '\b', f = '\f', n = '\n', r = '\r', t = '\t' }

function WX.json(s)
  if type(s) ~= 'string' or s == '' then return nil, 'empty response' end
  local pos = 1
  local value
  local function fail(what) error(what .. ' at character ' .. pos, 0) end
  local function ws() pos = s:find('[^ \t\r\n]', pos) or (#s + 1) end
  local function str()
    local out, i = {}, pos + 1
    while true do
      local c = s:sub(i, i)
      if c == '' then pos = i fail('unterminated string') end
      if c == '"' then pos = i + 1 return table.concat(out) end
      if c == '\\' then
        local e = s:sub(i + 1, i + 1)
        if e == 'u' then
          local cp = tonumber(s:sub(i + 2, i + 5), 16) or 63
          i = i + 6
          if cp >= 0xD800 and cp <= 0xDBFF and s:sub(i, i + 1) == '\\u' then
            local lo = tonumber(s:sub(i + 2, i + 5), 16)
            if lo then cp = 0x10000 + (cp - 0xD800) * 0x400 + (lo - 0xDC00) i = i + 6 end
          end
          out[#out + 1] = utf8char(cp)
        else
          out[#out + 1] = ESC[e] or e
          i = i + 2
        end
      else
        local j = s:find('["\\]', i) or (#s + 1)
        out[#out + 1] = s:sub(i, j - 1)
        i = j
      end
    end
  end
  function value()
    ws()
    local c = s:sub(pos, pos)
    if c == '{' then
      local t = {}
      pos = pos + 1 ws()
      if s:sub(pos, pos) == '}' then pos = pos + 1 return t end
      while true do
        ws()
        if s:sub(pos, pos) ~= '"' then fail('expected a name') end
        local k = str()
        ws()
        if s:sub(pos, pos) ~= ':' then fail('expected ":"') end
        pos = pos + 1
        t[k] = value()
        ws()
        local d = s:sub(pos, pos)
        pos = pos + 1
        if d == '}' then return t end
        if d ~= ',' then fail('expected "," or "}"') end
      end
    elseif c == '[' then
      local t, n = {}, 0
      pos = pos + 1 ws()
      if s:sub(pos, pos) == ']' then pos = pos + 1 return t end
      while true do
        n = n + 1
        t[n] = value()
        ws()
        local d = s:sub(pos, pos)
        pos = pos + 1
        if d == ']' then return t end
        if d ~= ',' then fail('expected "," or "]"') end
      end
    elseif c == '"' then return str()
    elseif s:sub(pos, pos + 3) == 'true' then pos = pos + 4 return true
    elseif s:sub(pos, pos + 4) == 'false' then pos = pos + 5 return false
    elseif s:sub(pos, pos + 3) == 'null' then pos = pos + 4 return nil
    end
    local num = s:match('^-?%d+%.?%d*[eE]?[-+]?%d*', pos)
    if not num or num == '' then fail('unexpected character') end
    pos = pos + #num
    return tonumber(num)
  end
  local ok, res = pcall(value)
  if ok then return res end
  return nil, res
end

-- ------------------------------------------------------------- providers --
local base, loaded = '', {}

function WX.init(dir) base = dir return WX end

function WX.known(id)
  for _, k in ipairs(WX.ids) do if k == id then return true end end
  return false
end

-- Returns the provider table for id, or nil (unknown id, '' or 'Off').
function WX.provider(id)
  if not WX.known(id) then return nil end
  if not loaded[id] then
    local f = WX.fopen(base .. id .. '.lua', 'r')
    if not f then return nil end
    local code = f:read('*a')
    f:close()
    local chunk = loadstring(code, id)
    if not chunk then return nil end
    loaded[id] = chunk(WX)
  end
  return loaded[id]
end

-- Normalised condition keys used by every provider. The module maps them to
-- the theme's icons (wx_<key>.png).
WX.icons = { clear = 1, night = 1, partly = 1, cloud = 1, fog = 1, rain = 1, snow = 1, storm = 1 }

return WX
