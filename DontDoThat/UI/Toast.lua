local _, ns = ...
local L = ns.L

-- The small warning. It goes to the shared notices of LibThatThat (minor 21), which own its look, place and stack.
-- The player changes those on the Notices tab. This file decides what it says and how urgent it is.
-- The addon's old toast stays only for a library without shared notices. A muted notice never falls back to it.
local Toast = {}
ns.Toast = Toast

local WIDTH, HOLD, FADE = 280, 2.5, 1.5
local DEFAULT_POINT = { point = "TOP", relPoint = "TOP", x = 0, y = -288 }
local LIVE, SAMPLE = "warning", "sample"
-- Stable names for listeners. "low" would wait until combat ends, so nothing here is below normal.
local KINDS = {
  defer = { type = "save_gold", urgency = "high" },
  deferLow = { type = "not_yet", urgency = "normal" },
  info = { type = "optional", urgency = "normal" },
}
local OTHER = { type = "warning", urgency = "normal" }

local notices -- the shared notices handle
local live = false -- a real warning is on screen or on its way there
local host, queue, current -- the old toast

local function log(...) if ns.Log then ns.Log.Add(...) end end

local function savedPoint(p)
  p = p and type(p.toast) == "table" and p.toast.point
  if type(p) == "table" and type(p.point) == "string" and type(p.x) == "number" and type(p.y) == "number" then return p end
end

local ENDED = { expired = true, cancelled = true, muted = true, skipped = true }
local function notify(event, record)
  if record.key ~= LIVE then return end
  if event == "shown" then live = true elseif ENDED[event] then live = false end
  log("notice: %s %s", tostring(event), tostring(record.type))
end

-- The look the player gave the old toast, as shared notices take it, or nil when they changed nothing. It is the whole
-- look: a value left out would come from the look of all notices.
local function oldLook(c)
  if type(c) ~= "table" then return nil end
  local look = ns.UIHelpers.Appearance(c)
  local icon = ns.UIHelpers.Percent(c.iconAlpha, 0, 100, look.text * 100) / 100 -- the text setting also dimmed the icon
  local rgb = ns.Style.Color(c.color) or { 0, 0, 0 }
  if look.scale == 1 and look.bg == 1 and look.text == 1 and icon == 1 and rgb[1] + rgb[2] + rgb[3] == 0 then return nil end
  return { scale = look.scale, opacity = look.bg, textOpacity = look.text, iconOpacity = icon, color = { rgb[1], rgb[2], rgb[3] } }
end

-- Hands the old toast's place and look to shared notices, once for each profile (LibThatThat keeps the marks).
local function migrate(profile)
  local old = oldLook(profile.toast)
  local p = savedPoint(profile) or old and DEFAULT_POINT -- a changed look also keeps the place it was seen at
  if p then
    local lib = ns.LTTProvider(21, "CapturePosition")
    local ok, spot = pcall(function()
      host = host or CreateFrame("Frame", nil, UIParent)
      host:SetSize(WIDTH, 56)
      host:ClearAllPoints()
      host:SetPoint(p.point, UIParent, type(p.relPoint) == "string" and p.relPoint or p.point, p.x, p.y)
      return lib.CapturePosition(host, UIParent, "TOP")
    end)
    if not (ok and spot) then return log("notice: old place and look not read") end -- tried again at the next login
    old = old or {}
    old.point, old.x, old.y = spot.point, spot.x, spot.y
  end
  local done, why = notices.Migrate(old)
  if done then log("notice: old place and look %s", old and "kept" or "not set")
  elseif done == nil then log("notice: old place and look refused: %s", tostring(why)) end
end

local function temporary(db) return ns.TestSettings and db:GetCurrentProfile() == ns.TestSettings.PROFILE end

-- Joins shared notices, or follows a profile switch. Temporary test settings leave no mark in the saved data.
function Toast.SyncProfile(db)
  local scope = db:GetCurrentProfile()
  if notices then
    notices.SetScope(scope)
  else
    local lib = ns.LTTProvider and ns.LTTProvider(21, "RegisterNotices")
    if not lib then return end
    local why
    notices, why = lib.RegisterNotices(ns.name, {
      title = L["Don't Do That"], icon = "Interface\\AddOns\\DontDoThat\\Media\\icon",
      saved = db.sv, category = "money", scope = scope, notify = notify,
    })
    if why then log("notice: joined with %s", tostring(why)) end
    if not notices then return end
  end
  if not temporary(db) then migrate(db.profile) end
end

-- The notice choices follow a copied, reset or deleted profile. Test settings never save any.
function Toast.ProfileCopied(db, from)
  if not notices or temporary(db) then return end
  local ok, why = notices.CopyScope(from)
  if not ok then return log("notice: profile not copied: %s", tostring(why)) end
  migrate(db.profile)
end

function Toast.ProfileReset(db)
  if not notices or temporary(db) then return end
  notices.ForgetScope()
  notices.Migrate(nil)
end

function Toast.ProfileDeleted(name) if notices then notices.ForgetScope(name) end end

-- The shared notices handle, or nil when the library has none.
function Toast.Notices() return notices end

-- The toast's size and opacity in percent, for the appearance.toast commands. The old toast reads and writes the profile.
local FIELDS = { bgAlpha = "opacity", textAlpha = "textOpacity", scale = "scale" }
function Toast.Percent(field, p)
  local look = notices and notices.Look and notices.Look()
  if look then return math.floor((look[FIELDS[field]] or 1) * 100 + 0.5) end
  local v = type(p.toast) == "table" and p.toast[field]
  return type(v) == "number" and v or 100
end

function Toast.SetPercent(field, value, p)
  if notices and notices.SetLook then
    local look = { [FIELDS[field]] = value / 100 }
    -- The text key also dims the icon, unless the profile has an icon value of its own.
    if field == "textAlpha" and not (type(p.toast) == "table" and p.toast.iconAlpha ~= nil) then look.iconOpacity = look.textOpacity end
    return notices.SetLook(look)
  end
  if type(p.toast) ~= "table" then p.toast = {} end
  p.toast[field] = value
end

-- Clears this addon's own toast look. Its place, and the look of all notices, stay as they are.
function Toast.ResetLook()
  if notices and notices.SetLook then
    notices.SetLook({ scale = false, opacity = false, textOpacity = false, iconOpacity = false, color = false }, false)
  end
end

-- One line for the debug report.
function Toast.Status()
  if not notices then return "not joined" end
  return notices.Look().shared and "joined, shared stack" or "joined, own place"
end

-- The second chat line for an appearance.toast command that changed the notices of all addons, else nil.
function Toast.SharedAnswer(key)
  if notices and key:find("^appearance%.toast%.") and notices.Look().shared then
    return L["All compatible addons use this value for their notices."]
  end
end

-- The look of the old toast.
function Toast.Appearance()
  local p = ns.Style.Profile()
  local c = p and type(p.toast) == "table" and p.toast or {}
  local look = ns.UIHelpers.Appearance(c)
  return {background = look.bg, text = look.text, scale = look.scale,
    icon = ns.UIHelpers.Percent(c.iconAlpha, 0, 100, look.text * 100) / 100,
    color = ns.Style.Background("toast")}
end

local function showOld(content, sample)
  local ui = assert(ns.LTTProvider and ns.LTTProvider(17, "NewToastQueue"))
  if not queue then
    host = host or CreateFrame("Frame", nil, UIParent)
    host:SetWidth(WIDTH)
    queue = assert(ui.NewToastQueue(host, WIDTH, 1, {
      duration = HOLD + FADE, fade = FADE, appearance = Toast.Appearance, scope = ns.Style.Profile,
      notify = function(item, event)
        if event == "show" then current = item elseif item == current then current = nil end
        live = current ~= nil and not current.sample
      end,
    }))
  end
  queue.Cancel()
  assert(queue.Push({title = content.title, subtitle = content.detail, icon = content.icon, accent = content.color, sample = sample}))
  host:SetFrameStrata(sample and "TOOLTIP" or "HIGH")
  host:SetHeight(queue.Refresh())
  local p = savedPoint(ns.Style.Profile()) or ui.FitPosition(host, UIParent, DEFAULT_POINT) or DEFAULT_POINT
  host:ClearAllPoints()
  host:SetPoint(p.point, UIParent, p.relPoint or p.point, p.x, p.y)
  return true
end

local function showShared(verdict, content, sample)
  local kind = KINDS[type(verdict) == "table" and verdict.tier] or OTHER
  if sample then notices.Cancel(SAMPLE) else notices.Cancel() end -- the newest warning replaces the one on screen
  local ok, why = notices.Send({
    type = sample and "sample" or kind.type, key = sample and SAMPLE or LIVE, urgency = kind.urgency,
    title = content.title, detail = content.detail, image = content.icon,
    temporary = sample or nil,
  })
  if not sample then live = ok == true and why ~= "muted" end
  if not ok then log("notice: refused %s", tostring(why)) end
  return ok == true, why == "muted"
end

local function show(verdict, name, sample)
  if sample and live then return false end
  local content = ns.UIHelpers.NoticeContent(verdict, name, sample)
  local ok, shown, muted
  if notices then ok, shown, muted = pcall(showShared, verdict, content, sample)
  else ok, shown = pcall(showOld, content, sample) end
  if not ok then
    if not notices and queue then pcall(queue.Cancel) end
    log("visual: toast unavailable")
  end
  return ok and shown or false, ok and muted or false
end

-- With debug on, the log names who asked for each real toast (to find a stray caller).
local function traceCaller(name)
  if ns.Log and ns.db and ns.db.profile and ns.db.profile.debug and type(_G.debugstack) == "function" then
    pcall(ns.Log.Add, "visual: toast for %s from %s", tostring(name), ((_G.debugstack(3, 3, 0) or ""):gsub("\n", " | ")))
  end
end

-- Returns whether the notice was accepted, and whether the player muted this addon. UI/Alert.lua plays the sound.
function Toast.Show(verdict, name) traceCaller(name); return show(verdict, name, false) end

-- Same drawing as a real warning; touches no cooldown, chat or ledger. A real warning replaces it.
function Toast.ShowSample(verdict, name) return show(verdict, name, true) end

-- Ends a sample, never a real warning.
function Toast.HideSample()
  if notices then return notices.Cancel(SAMPLE) end
  if current and current.sample then queue.Cancel() end
end
