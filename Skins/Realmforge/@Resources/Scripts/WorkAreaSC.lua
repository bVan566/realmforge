-- System Controls: the compact Desktop Work Area toggle in the header.
-- All logic is in WorkArea.lua (shared with the Control Panel). Runs only when
-- the module loads or the toggle is clicked. Plain ASCII.
local W, purpose

local function var(k, d) return SKIN:GetVariable(k, d) end
local function on() return tonumber(var('WA_On')) == 1 end
local function openPage()
  SKIN:Bang('!ActivateConfig', 'Realmforge\\ControlPanel', 'WorkArea.ini')
end

function Initialize()
  local f = io.open(var('@') .. 'Scripts\\WorkArea.lua', 'r')
  local chunk = f and loadstring(f:read('*a'), 'WorkArea')
  if f then f:close() end
  if not chunk then return end
  setfenv(chunk, getfenv(1))   -- Rainmeter's per-script environment holds SKIN
  W = chunk().init({
    var = var,
    setting = function(k, v)
      SKIN:Bang('!WriteKeyValue', 'Variables', k, v, var('RF_UserSettings'))
      SKIN:Bang('!SetVariable', k, v)
    end,
    -- No status line here: a refused change opens the Control Panel page,
    -- where the margins and the reason can be seen.
    status = function(msg)
      if msg:find('^Not applied') or msg:find('^Set at least') or msg:find('^Could not') then openPage() end
    end,
    run = function(args, p)
      purpose = p
      SKIN:Bang('!SetOption', 'MeasureWAHelper', 'Parameter',
        '-NoProfile -NonInteractive -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "' ..
        var('@') .. 'Helpers\\Helper.ps1" ' .. args)
      SKIN:Bang('!UpdateMeasure', 'MeasureWAHelper')
      SKIN:Bang('!CommandMeasure', 'MeasureWAHelper', 'Run')
    end,
  })
  -- 'On' uses the theme's header-active colour (T_ColHeadOn), else the accent.
  local onCol = var('T_ColHeadOn', '')
  if onCol == '' then onCol = var('T_ColAccent') end
  SKIN:Bang('!SetOption', 'MeterWAToggle', 'FontColor', on() and onCol or var('T_ColTextDim'))
end

function Label() return on() and 'Reserve: On' or 'Reserve: Off' end

function Toggle()
  if not W then return end
  if on() then
    W.restore()
  elseif not W.configured() then
    openPage()
    return
  elseif not W.apply() then
    return
  end
  SKIN:Bang('!SetOption', 'MeterWAToggle', 'Text', 'Reserve: ...')
  SKIN:Bang('!UpdateMeter', 'MeterWAToggle')
  SKIN:Bang('!Redraw')
end

function HelperDone()
  local out = (SKIN:GetMeasure('MeasureWAHelper'):GetStringValue() or ''):match('^%s*(.-)%s*$')
  local p = purpose
  purpose = nil
  if not p then return end
  if out == '' or out:sub(1, 1) == '~' then openPage() SKIN:Bang('!Refresh') return end
  W.done(p, out)
end
