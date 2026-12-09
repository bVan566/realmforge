-- ============================================================================
-- Weather provider: WeatherAPI.com (https://www.weatherapi.com)
--
-- Each user registers their own free account and enters their own key in the
-- Control Panel. Realmforge never ships, shares or proxies a key. The key is
-- stored only in the user's Credentials.ini (see Scripts\Weather.lua).
--
-- Terms checked 2026-12-08 (re-check before any public release):
--   * Free plan: 100,000 calls a month, 3-day forecast, no credit card.
--   * Free users credit WeatherAPI.com: "Powered by WeatherAPI.com" (shown
--     on the module footer whenever this provider is active).
--   * End-User Disclaimer Obligation: a short visible notice on the module
--     plus the full text on the Control Panel's Weather > Disclaimer tab.
--     WeatherAPI.com support confirmed in writing (2026-12-09) that this
--     arrangement is acceptable. The full text is in tools\gen-controlpanel.ps1
--     (page Weather3.ini); keep it in step with their current terms.
--   * Caching: current conditions at most 60 minutes, forecasts at most
--     24 hours (enforced by WX.CURRENT_MAX / WX.FORECAST_MAX).
--   * Keys must not be shared or published.
-- See Core.lua for the provider contract.
-- ============================================================================
local WX = ...

local P = {
  id = 'WeatherAPI',
  name = 'WeatherAPI.com',
  needsKey = true,
  maxDays = 3,
  links = {
    site = 'https://www.weatherapi.com/',
    signup = 'https://www.weatherapi.com/signup.aspx',
    account = 'https://www.weatherapi.com/my/',
    docs = 'https://www.weatherapi.com/docs/',
    terms = 'https://www.weatherapi.com/terms.aspx',
  },
  attribution = 'Powered by WeatherAPI.com',
  attributionUrl = 'https://www.weatherapi.com/',
  -- Short visible disclaimer; clicking it opens the full disclaimer in the
  -- Control Panel (notePage), as agreed with WeatherAPI.com.
  note = 'Informational only - not for safety decisions',
  notePage = 'Weather3.ini',
  summary = 'Uses your own free WeatherAPI.com account and API key. Free plan: 100,000 requests a month and a 3-day forecast. Keys are personal: never share yours.',
  searchCredit = 'Place search: WeatherAPI.com (uses your key).',
}

local function q(o) return o.lat .. ',' .. o.lon end

function P.forecastUrl(o)
  return 'https://api.weatherapi.com/v1/forecast.json?key=' .. WX.urlenc(o.key) .. '&q=' .. q(o) ..
    '&days=3&aqi=no&alerts=no'
end

function P.searchUrl(text, key)
  return 'https://api.weatherapi.com/v1/search.json?key=' .. WX.urlenc(key or '') .. '&q=' .. WX.urlenc(text)
end

function P.validateUrl(key)
  return 'https://api.weatherapi.com/v1/current.json?key=' .. WX.urlenc(key) .. '&q=London&aqi=no'
end

local ERR = {
  [1002] = 'No API key was sent. Enter your WeatherAPI.com key.',
  [1003] = 'No location was sent.',
  [1005] = 'The request address is invalid.',
  [1006] = 'WeatherAPI.com found no place matching this location.',
  [2006] = 'The API key is not valid. Check it on your WeatherAPI.com account page.',
  [2007] = 'This key has used its monthly quota. It resets on the 1st of the month (UTC).',
  [2008] = 'This API key has been disabled. Check your WeatherAPI.com account.',
  [2009] = 'Your WeatherAPI.com plan does not include this data.',
  [2010] = 'This key is restricted and does not allow requests from this computer.',
  [2011] = 'The monthly limit set on this key has been reached.',
  [2012] = 'Too many requests. Realmforge will try again at the next update.',
  [9999] = 'WeatherAPI.com reported an internal error. Try again later.',
}

function P.error(d)
  if type(d) == 'table' and type(d.error) == 'table' then
    local code = tonumber(d.error.code)
    return ERR[code] or ('WeatherAPI.com error ' .. tostring(code) .. ': ' .. tostring(d.error.message or ''))
  end
end

-- Condition codes: https://www.weatherapi.com/docs/ (conditions list).
local function icon(c)
  c = tonumber(c)
  if not c then return 'cloud' end
  if c == 1000 then return 'clear' end
  if c == 1003 then return 'partly' end
  if c == 1006 or c == 1009 then return 'cloud' end
  if c == 1030 or c == 1135 or c == 1147 then return 'fog' end
  if c == 1087 or (c >= 1273 and c <= 1282) then return 'storm' end
  if c == 1066 or c == 1069 or c == 1114 or c == 1117 or (c >= 1204 and c <= 1237) or
    (c >= 1249 and c <= 1264) then return 'snow' end
  if c == 1063 or c == 1072 or (c >= 1150 and c <= 1201) or (c >= 1240 and c <= 1246) then return 'rain' end
  return 'cloud'
end

function P.parseForecast(d, o)
  local c = d.current
  local fd = type(d.forecast) == 'table' and d.forecast.forecastday or nil
  if type(c) ~= 'table' or type(fd) ~= 'table' then
    return nil, 'WeatherAPI.com sent an unexpected response.'
  end
  local f = o.units == 'fahrenheit'
  local cc = type(c.condition) == 'table' and c.condition or {}
  local r = {
    temp = f and c.temp_f or c.temp_c, feels = f and c.feelslike_f or c.feelslike_c,
    humidity = c.humidity, wind = f and c.wind_mph or c.wind_kph,
    cond = cc.text or 'Unknown', icon = icon(cc.code), isDay = c.is_day ~= 0, days = {},
  }
  for k = 1, math.min(5, #fd) do
    local day = type(fd[k].day) == 'table' and fd[k].day or {}
    local dc = type(day.condition) == 'table' and day.condition or {}
    r.days[k] = { date = fd[k].date, hi = f and day.maxtemp_f or day.maxtemp_c,
      lo = f and day.mintemp_f or day.mintemp_c, icon = icon(dc.code), cond = dc.text or '' }
  end
  return r
end

function P.parseSearch(d)
  local out = {}
  if type(d) ~= 'table' then return out end
  for _, g in ipairs(d) do
    if g.lat and g.lon then
      out[#out + 1] = { name = g.name or '?', admin = g.region or '', country = g.country or '',
        lat = g.lat, lon = g.lon }
    end
    if #out >= 5 then break end
  end
  return out
end

return P
