local addonName, ns = ...

-- Bounded debug log. State lives in a table the caller hands in (the SavedVariables
-- sub-table): { enabled = bool, max = number, entries = { {t=, msg=}, ... } }.
local Log = {}
ns.Log = Log

local DEFAULT_MAX = 500

local store
local printer  -- optional function(text); only ever called while debug is on
local clock = function() return time and time() or 0 end

local logger, factory
local function shared()
  local lib = ns.LTTProvider and ns.LTTProvider(14, "NewLogger")
  if not lib then return end
  if factory ~= lib.NewLogger then
    logger = lib.NewLogger({
      addon = "DontDoThat", entries = function() return store.entries end,
      limit = function() return store.max end, clock = function() return clock() end,
      debug = Log.IsEnabled, recording = Log.IsEnabled, setDebug = Log.SetEnabled,
    })
    factory = lib.NewLogger
  end
  return logger
end

function Log.Command(input, actions)
  local log = shared()
  if log then return log.HandleCommand(input, actions) end
  if input == "log" then return actions.show() end
  return actions.confirmClear(function() Log.ClearAll(); return true end, function() end)
end

-- Asks before a deletion: the recording, or what the title and button name. A question inside a window has its theme.
local questions = {}
function Log.CancelClear()
  for _,question in pairs(questions) do question.Close() end
end

function Log.AskClear(text, accept, cancel, parent, title, button)
  local L, db, saved = ns.L, ns.db, store
  local ui = ns.LTTProvider and ns.LTTProvider(17, "NewConfirmation")
  if not ui then return false end
  local profile, global = db and db.profile, db and db.global
  local trace, key = global and global.itemTrace, parent or _G.UIParent
  local function unchanged()
    return store == saved and db == ns.db and (not db or db.profile == profile and db.global == global)
      and (not parent or not global or trace == global.itemTrace)
  end
  local active
  local ok, opened = pcall(function()
    local question = questions[key] or assert(ui.NewConfirmation(key, not parent and ns.Style and { style = ns.Style.Window() } or nil))
    questions[key] = question
    return question.Open({
      title = title or L["Clear the recording?"], summary = text, label = L["Confirm"],
      reason = L["You cannot undo this action."], confirmTitle = button or L["Clear recording"], cancelTitle = L["Cancel"],
      canConfirm = function()
        if unchanged() then return true end
        return false,L["Settings changed. Try again."]
      end,
      confirm = function()
        if active and unchanged() then active = false; accept() end
      end,
      cancel = function()
        if active then active = false; if cancel then cancel() end end
      end,
    })
  end)
  active = ok and opened == true
  return active, active and questions[key] or nil
end

local function fresh()
  return { enabled = false, max = DEFAULT_MAX, entries = {} }
end

-- Binds the log to persisted state, filling defaults. Returns the store.
function Log.Init(saved, opts)
  logger, factory = nil, nil
  store = saved or fresh()
  if store.enabled == nil then store.enabled = false end
  if type(store.max) ~= "number" or not (store.max >= 1 and store.max < math.huge) then store.max = DEFAULT_MAX end
  store.max = math.floor(store.max)
  if type(store.entries) ~= "table" then store.entries = {} end
  printer = opts and opts.printer or nil
  if opts and opts.clock then clock = opts.clock end
  Log.Trim()
  return store
end

function Log.Trim()
  local log = shared()
  if log then return log.Trim() end
  local entries = store.entries
  local extra = #entries - store.max
  if extra <= 0 then return end
  local kept = {}
  for i = extra + 1, #entries do kept[#kept + 1] = entries[i] end
  for i = #entries, 1, -1 do entries[i] = nil end
  for i = 1, #kept do entries[i] = kept[i] end
end

function Log.IsEnabled()
  return store ~= nil and store.enabled == true
end

function Log.Enable() if store then store.enabled = true end end
function Log.Disable() if store then store.enabled = false end end

-- Slash handlers call these.
function Log.SetEnabled(on)
  if not store then Log.Init() end
  store.enabled = on and true or false
  return store.enabled
end

-- The player turned debug recording on or off (/ddt debug, the settings page, Reset all settings). The switch is
-- the log's own first or last line, so a report shows when recording started and stopped.
function Log.Switch(on)
  if not store then Log.Init() end
  local log = shared()
  if log then
    log.HandleCommand(on and "debug on" or "debug off")
    return store.enabled
  end
  if on then
    store.enabled = true
    Log.Add("debug log turned on")
  else
    Log.Add("debug log turned off")
    store.enabled = false
  end
  return store.enabled
end

function Log.SetMax(n)
  if not store then Log.Init() end
  if type(n) == "number" and n >= 1 and n < math.huge then store.max = math.floor(n) end
  Log.Trim()
end

-- Records a message when debug is on. Extra args are string.format arguments.
-- Never raises: bad format arguments fall back to the raw message.
function Log.Add(msg, ...)
  if not Log.IsEnabled() then return false end
  local text = tostring(msg)
  if select("#", ...) > 0 then
    local ok, formatted = pcall(string.format, text, ...)
    if ok then text = formatted end
  end
  local log = shared()
  if log then return log.Add(text) end
  store.entries[#store.entries + 1] = { t = clock(), msg = text }
  Log.Trim()
  if printer then pcall(printer, text) end
  return true
end

function Log.Clear()
  if store then
    local log = shared()
    if log then return log.Clear() end
    for i = #store.entries, 1, -1 do store.entries[i] = nil end
  end
end

function Log.ClearAll()
  Log.Clear()
end

-- Returns the live entries array (oldest first).
function Log.Entries()
  return store and store.entries or {}
end

function Log.Count()
  return #Log.Entries()
end
