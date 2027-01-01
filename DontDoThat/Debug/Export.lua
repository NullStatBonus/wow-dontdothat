local addonName, ns = ...

-- The debug report: a short summary made only of known fields, and details that the player can add. It shows in a window
-- with the exact text that is copied.
local Export = {}
ns.Export = Export

-- The wiring code sets this to a function returning the sources table for Summary and Build:
-- { settings = table, ledger = table, log = entries array, trace = entries array, items = table|function,
--   probe = string|function, names = list of private names, env = globals table (default _G) }
Export.sourceProvider = nil

local MAX_DEPTH = 5

local function sortedKeys(t)
  local keys = {}
  for k in pairs(t) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b)
    local ta, tb = type(a), type(b)
    if ta ~= tb then return ta < tb end
    if ta == "number" or ta == "string" then return a < b end
    return tostring(a) < tostring(b)
  end)
  return keys
end

-- Deterministic, depth-limited, cycle-safe dump of a plain table.
local function dump(value, indent, depth, seen, lines)
  if type(value) ~= "table" then
    lines[#lines + 1] = indent .. tostring(value)
    return
  end
  if seen[value] or depth > MAX_DEPTH then
    lines[#lines + 1] = indent .. "<...>"
    return
  end
  seen[value] = true
  for _, k in ipairs(sortedKeys(value)) do
    local v = value[k]
    if type(v) == "table" then
      lines[#lines + 1] = ("%s%s:"):format(indent, tostring(k))
      dump(v, indent .. "  ", depth + 1, seen, lines)
    else
      lines[#lines + 1] = ("%s%s = %s"):format(indent, tostring(k), tostring(v))
    end
  end
  seen[value] = nil
end

local function dumpTable(t)
  if type(t) ~= "table" then return { "  (not available)" } end
  local lines = {}
  dump(t, "  ", 1, {}, lines)
  if #lines == 0 then lines[1] = "  (empty)" end
  return lines
end

local function formatTime(t)
  if type(t) ~= "number" then return "?" end
  if date then
    local ok, s = pcall(date, "%Y-%m-%d %H:%M:%S", t)
    if ok then return s end
  end
  return tostring(t)
end

-- LibStub keeps loaded libs in LibStub.libs and versions in LibStub.minors (LibStub internals).
local function libraryLines(env)
  local lib = ns.LTTProvider and ns.LTTProvider(14, "VersionReport")
  if lib then return { lib.VersionReport(ns.LibThatThatPins) } end
  local stub = env.LibStub
  if type(stub) ~= "table" and type(stub) ~= "function" then return { "  LibStub not present" } end
  local ok, lines = pcall(function()
    local out = {}
    local libs = type(stub) == "table" and stub.libs
    local minors = type(stub) == "table" and stub.minors
    if type(libs) ~= "table" then return { "  LibStub present, library list unavailable" } end
    for _, name in ipairs(sortedKeys(libs)) do
      out[#out + 1] = ("  %s (minor %s)"):format(tostring(name), tostring(type(minors) == "table" and minors[name] or "?"))
    end
    return out
  end)
  return ok and lines or { "  LibStub query failed: " .. tostring(lines) }
end

local function logLines(entries)
  if type(entries) ~= "table" or #entries == 0 then return { "  (empty)" } end
  local out = {}
  for _, e in ipairs(entries) do
    local msg = tostring(e.msg):gsub("profile copied from .*", "profile copied")
    local stamped = msg:match("^%d%d:%d%d:%d%d %[%w+%] ")
    out[#out + 1] = stamped and ("  " .. msg) or ("  [%s] %s"):format(formatTime(e.t), msg)
  end
  return out
end

-- The time of the newest recorded line that tells of a failure ("... failed: ..." or "FAILED"). Its text can hold
-- anything, so only the details have it.
local function lastFailure(entries)
  for i = type(entries) == "table" and #entries or 0, 1, -1 do
    local e = entries[i]
    local msg = type(e) == "table" and tostring(e.msg) or ""
    if msg:find("FAILED", 1, true) or msg:find(" failed", 1, true) then return formatTime(e.t) end
  end
  return "none"
end

-- The text values that the addon itself saves. Any other text in the settings shows as "other".
local function knownWords()
  local words = { off = true, vendor = true, ah = true, both = true, classic = true, black = true }
  for _, channel in ipairs({ "Master", "SFX", "Music", "Ambience", "Dialog" }) do words[channel] = true end
  for _, sound in ipairs(ns.Sounds and ns.Sounds.list or {}) do words[sound.key] = true end
  local themes = ns.Style and ns.Style.Themes and ns.Style.Themes()
  for _, theme in ipairs(themes and themes.choices or {}) do words[theme.id] = true end
  return words
end

local function versionText(v)
  return type(v) == "string" and v:find("^%d+%.%d+%.%d+$") and v or "unknown"
end

-- A setting as it acts: the saved value, else the default. Only the addon's own keys show. A table that the player fills
-- (switched-off rules, for example) shows its number of entries.
local function effective(saved, default, words)
  if type(default) ~= "table" then
    if type(saved) ~= type(default) then saved = default end
    if type(saved) == "string" and saved ~= default and not words[saved] then return "other" end
    return tostring(saved)
  end
  if type(saved) ~= "table" then saved = {} end
  if next(default) == nil then
    local n = 0
    for _ in pairs(saved) do n = n + 1 end
    return n .. " set"
  end
  local parts = {}
  for _, k in ipairs(sortedKeys(default)) do parts[#parts + 1] = tostring(k) .. "=" .. effective(saved[k], default[k], words) end
  return "{" .. table.concat(parts, ", ") .. "}"
end

local function clientLine(env)
  if type(env.GetBuildInfo) ~= "function" then return "unknown" end
  local ok, version, build, _, interface = pcall(env.GetBuildInfo)
  if not ok then return "unknown" end
  return ("%s build %s, interface %s"):format(tostring(version), tostring(build), tostring(interface))
end

-- Collects titled sections. Each is isolated so one failure cannot lose the rest. An error text can hold private data, so
-- only the details show it.
local function sections(out, detailed)
  return function(title, fn)
    out[#out + 1] = ""
    out[#out + 1] = "== " .. title .. " =="
    local ok, lines = pcall(fn)
    if not ok then lines = { "  FAILED" .. (detailed and (": " .. tostring(lines)) or "") } end
    for _, l in ipairs(lines) do out[#out + 1] = l end
  end
end

-- Removes the given names, longest first, so a name inside another one leaves nothing behind.
local function private(text, sources)
  local names = {}
  local function add(name)
    if type(name) == "string" and name ~= "" then
      names[#names + 1] = name
      -- The game's chat and the log double a bar.
      local plain = name:gsub("||", "|")
      if plain ~= name then names[#names + 1] = plain end
      if plain:find("|", 1, true) then names[#names + 1] = (plain:gsub("|", "||")) end
    end
  end
  for _, name in ipairs(sources.names or {}) do add(name) end
  add(sources.profileName); add(sources.testSettings)
  table.sort(names, function(a, b) return #a > #b end)
  for _, name in ipairs(names) do
    local literal = name:gsub("(%W)", "%%%1")
    text = text:gsub("%f[%w]" .. literal .. "%f[%W]", "[private]")
    if name:find("%W") then text = text:gsub(literal, "[private]") end
  end
  return text
end

function Export.Events(sources)
  local function count(t) return type(t) == "table" and #t or 0 end
  return count(sources.log) + count(sources.trace)
end

local function summary(sources)
  local env = sources.env or _G
  local p = type(sources.settings) == "table" and sources.settings or nil
  local version = sources.dataVersion or {}
  local checkThat = tostring(sources.checkThat or "not detected")
  local out = {
    "== " .. addonName .. " report ==",
    "addon version: " .. tostring(ns.version or "unknown"),
    "client: " .. clientLine(env),
    "saved data version: " .. versionText(version.current)
      .. (version.previous and (" (earlier: " .. versionText(version.previous) .. ")") or ""),
    "scope: settings shared by the profile; savings, mount marks, profession answers and allowed items per character; debug account-wide",
    "test settings: " .. (sources.testSettings and "on" or "off"),
    "CheckThat: " .. (checkThat:match("^failed") or checkThat),
    "recording now: " .. (p and p.debug and "on" or "off") .. ", item purchases " .. (p and p.traceItems and "on" or "off"),
    "recorded events: " .. Export.Events(sources),
    "last recorded failure: " .. lastFailure(sources.log),
  }
  local section = sections(out)
  section("Settings", function()
    local R, S = ns.Registry, ns.Settings
    local defaults = ns.defaults and ns.defaults.profile
    if not p then return { "  (not available)" } end
    local lines = {}
    for _, key in ipairs(R and R.Keys() or {}) do lines[#lines + 1] = ("  %s = %s"):format(key, tostring((R.Get(key, p)))) end
    local color = type(p.explanation) == "table" and ns.Style and ns.Style.Color(p.explanation.color)
    lines[#lines + 1] = "  explanation color: " .. (color and table.concat(color, ",", 1, 3) or "theme")
    lines[#lines + 1] = "  old toast position: " .. (type(p.toast) == "table" and type(p.toast.point) == "table" and "moved" or "default")
    if S then
      lines[#lines + 1] = ("  skip revision: %s"):format(S.SkipRevision(p) and tostring(S.SkipRevision(p)) or "newest")
      lines[#lines + 1] = ("  stop point: level %s mount"):format(tostring(S.StopAfter(p)))
      local tiers = S.PromptTiers(p)
      lines[#lines + 1] = ("  prompt tiers: defer=%s, deferLow=%s, info=%s"):format(
        tostring(tiers.defer), tostring(tiers.deferLow), tostring(tiers.info))
    end
    local words = knownWords()
    for _, key in ipairs(defaults and sortedKeys(defaults) or {}) do
      lines[#lines + 1] = ("  %s: %s"):format(key, effective(p[key], defaults[key], words))
    end
    return lines
  end)
  section("State", function()
    local lines, extra = {}, sources.presentation
    if type(extra) == "function" then extra = extra() end
    for _, l in ipairs(type(extra) == "table" and extra or {}) do lines[#lines + 1] = "  " .. tostring(l) end
    return lines
  end)
  section("Libraries", function() return libraryLines(env) end)
  return out
end

-- The short report.
function Export.Summary(sources)
  sources = sources or {}
  return private(table.concat(summary(sources), "\n"), sources)
end

-- The short report, then the details: savings, items, recorded events and what the client offers.
function Export.Build(sources)
  sources = sources or {}
  local out = summary(sources)
  local section = sections(out, true)
  section("Savings", function() return dumpTable(sources.ledger) end)
  section("Items", function()
    local r = sources.items
    if type(r) == "function" then r = r() end
    return dumpTable(r)
  end)
  section("Log", function() return logLines(sources.log) end)
  section("Probe", function()
    local p = sources.probe
    if type(p) == "function" then p = p() end
    if type(p) ~= "string" then return { "  (no probe report)" } end
    local lines = {}
    for l in (p .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = l end
    return lines
  end)
  return private(table.concat(out, "\n"), sources)
end

---------------------------------------------------------------------------
-- The window. A failure never sends the report or its contents to chat.
local window, factory, field, review

-- The text on screen, which is the text that is copied. Each version is built once for each review.
local function text()
  if not review then return "" end
  local build = review.details and "Build" or "Summary"
  review[build] = review[build] or Export[build](review.sources)
  return review[build]
end

local function build(lib)
  local L = ns.L
  local form
  local state = { description = " " }
  local function toggle(value)
    if not review then return end
    review.details = value == true
    window.Refresh()
    window.scroll:SetVerticalScroll(0)
    field.SelectAll()
  end
  window = assert(lib.NewWindow({
    title = L["Don't Do That debug report"], width = 640, height = 460,
    style = ns.Style and ns.Style.Window(), closeStyle = lib.NewGlyph and "glyph" or nil,
    actions = { { title = L["Select all"], run = function() field.SelectAll() end } },
    status = function() return L["Press Ctrl+A to select everything, then Ctrl+C to copy."] end,
    render = function(body, width, _, available)
      if not form then
        form = assert(lib.NewForm(body, {
          { description = L["Read this report before you share it. It never has the names of your characters or profiles."] },
          { kind = "check", title = L["Include recorded details"],
            help = L["Adds the recorded events, your savings, your items and what the game offers the addon."],
            get = function() return review ~= nil and review.details end, set = toggle },
          state,
        }))
        form.frame:SetPoint("TOPLEFT")
        field = assert(lib.NewMultiline(body, { mode = "history", get = text, escape = function() Export.Close() end }))
      end
      local events = review and Export.Events(review.sources) or 0
      state.description = review and review.details and L["Shown: summary and details. Recorded events: %d."]:format(events)
        or L["Shown: summary only. Recorded events: %d."]:format(events)
      local top = form.Refresh(width) + 8
      field.frame:ClearAllPoints()
      field.frame:SetPoint("TOPLEFT", 0, -top)
      return top + assert(field.Refresh(width, nil, math.max(available - top, 80)))
    end,
    closed = function()
      review = nil
      if field then field.edit:ClearFocus(); field.Refresh(field.frame:GetWidth()) end
    end,
  }))
  factory = lib.NewWindow
end

function Export.Close()
  if not (window and review) then return false end
  window.Close()
  return true
end

-- sources: only for a report that was asked for by name (/ddt probe). It opens with the details.
function Export.Show(sources)
  local L = ns.L
  local ok, shown = pcall(function()
    local lib = ns.LTTProvider and ns.LTTProvider(17, "NewWindow", "NewForm", "NewMultiline")
    if not lib then return false end
    Export.Close()
    if factory ~= lib.NewWindow then window, field = nil, nil; build(lib) end
    local all = Export.sourceProvider and Export.sourceProvider() or {}
    for k, v in pairs(sources or {}) do all[k] = v end
    -- A copy, so lines recorded while the window is open change neither the text nor the count.
    for _, key in ipairs({ "log", "trace" }) do
      local copy = {}
      for i, entry in ipairs(type(all[key]) == "table" and all[key] or {}) do copy[i] = entry end
      all[key] = copy
    end
    review = { sources = all, details = sources ~= nil }
    window.Open(_G.GetCurrentKeyBoardFocus and _G.GetCurrentKeyBoardFocus())
    return field.SelectAll()
  end)
  if ok and shown then
    if ns.Log then ns.Log.Add("report: shared copy opened") end
    return true
  end
  pcall(Export.Close)
  review = nil
  if ns.Chat then ns.Chat(L["Could not open the report. Try /ddt log again."]) end
  return false
end
