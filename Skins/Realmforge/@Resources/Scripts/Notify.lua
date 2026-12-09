-- ============================================================================
-- Realmforge Notification Panel script
-- Runs only when something happens (a threshold is crossed, another module
-- posts, or the user dismisses); the measure has UpdateDivider=-1.
-- History (newest first, at most MAX entries) is kept in memory and saved
-- with !WriteKeyValue to Notifications.inc in the user folder, which the
-- module includes at load:  N_Count, N_<k>_Text, _Time, _Key, _Dis (1 = dismissed)
-- Saved as UTF-16LE so notification text keeps any Unicode characters.
-- ============================================================================

local MAX, ROWS = 10, 5
local items, file, shown = {}, nil, {}

local function var(n, d) return SKIN:GetVariable(n, d) end

function Initialize()
  file = var('RF_UserDir') .. 'Notifications.inc'
  items = {}
  local n = tonumber(var('N_Count', '0')) or 0
  for k = 1, math.min(n, MAX) do
    items[#items + 1] = {
      text = var('N_' .. k .. '_Text', ''), time = var('N_' .. k .. '_Time', ''),
      key = var('N_' .. k .. '_Key', ''), dis = var('N_' .. k .. '_Dis', '0') == '1',
    }
  end
  -- Render() runs from the skin's OnRefreshAction, once the meters exist.
end

function Update() return #shown end

local function save(from)
  for k = from or 1, #items do
    local it = items[k]
    SKIN:Bang('!WriteKeyValue', 'Variables', 'N_' .. k .. '_Text', it.text, file)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'N_' .. k .. '_Time', it.time, file)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'N_' .. k .. '_Key', it.key, file)
    SKIN:Bang('!WriteKeyValue', 'Variables', 'N_' .. k .. '_Dis', it.dis and '1' or '0', file)
  end
  SKIN:Bang('!WriteKeyValue', 'Variables', 'N_Count', tostring(#items), file)
end

-- Post a notification. key groups repeats: while one with the same key is
-- still undismissed, a new one only refreshes its time and text.
function Post(key, text)
  if key == 'weather' and var('Notify_Weather', '1') ~= '1' then return end
  local stamp = os.date('%b %d %H:%M')
  for k, it in ipairs(items) do
    if it.key == key and not it.dis then
      it.time, it.text = stamp, text
      save(k) Render() return
    end
  end
  table.insert(items, 1, { text = text, time = stamp, key = key, dis = false })
  while #items > MAX do table.remove(items) end
  save()
  if var('Notify_Sound', '0') == '1' then
    SKIN:Bang('!Play', (os.getenv('WINDIR') or 'C:\\Windows') .. '\\Media\\Windows Notify System Generic.wav')
  end
  Render()
end

function Dismiss(row)
  local k = shown[row]
  if not k then return end
  items[k].dis = true
  SKIN:Bang('!WriteKeyValue', 'Variables', 'N_' .. k .. '_Dis', '1', file)
  Render()
end

function DismissAll()
  for k, it in ipairs(items) do
    if not it.dis then it.dis = true SKIN:Bang('!WriteKeyValue', 'Variables', 'N_' .. k .. '_Dis', '1', file) end
  end
  Render()
end

-- Show the newest undismissed notifications in the module's rows.
function Render()
  shown = {}
  for k, it in ipairs(items) do
    if not it.dis and #shown < ROWS then shown[#shown + 1] = k end
  end
  for r = 1, ROWS do
    local it = items[shown[r] or 0]
    local hide = it and '0' or '1'
    SKIN:Bang('!SetOption', 'MeterRowText' .. r, 'Text', it and it.text or '')
    SKIN:Bang('!SetOption', 'MeterRowText' .. r, 'ToolTipText', it and (it.time .. '  ' .. it.text) or '')
    SKIN:Bang('!SetOption', 'MeterRowTime' .. r, 'Text', it and it.time or '')
    for _, m in ipairs({ 'MeterRowText', 'MeterRowTime', 'MeterRowX' }) do
      SKIN:Bang('!SetOption', m .. r, 'Hidden', hide)
    end
  end
  local active = 0
  for _, it in ipairs(items) do if not it.dis then active = active + 1 end end
  SKIN:Bang('!SetOption', 'MeterCount', 'Text', active > 0 and tostring(active) or '')
  SKIN:Bang('!SetOption', 'MeterNone', 'Hidden', #shown > 0 and '1' or '0')
  SKIN:Bang('!UpdateMeter', '*')
  SKIN:Bang('!Redraw')
end
