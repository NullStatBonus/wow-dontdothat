local addonName, ns = ...

-- Frame helpers for the addon's own surfaces. Every game call is guarded: a missing font object, template or
-- API falls back to something plainer and never stops a warning or a purchase safeguard.
local S = {}
ns.Style = S

local function call(obj, method, ...)
  if obj and obj[method] then return pcall(obj[method], obj, ...) end
end
S.call = call

-- Adds or removes a named frame from the game's Escape list. Returns false when the client has none.
function S.SetEscape(frame, on)
  local list = _G.UISpecialFrames
  local ok, name = call(frame, "GetName")
  if not ok or type(name) ~= "string" or type(list) ~= "table" then return false end
  for i = #list, 1, -1 do
    if list[i] == name then table.remove(list, i) end
  end
  if on then list[#list + 1] = name end
  return true
end

-- The profile table a surface reads its look from, or nil outside a loaded profile (tests, early load).
function S.Profile()
  return ns.db and ns.db.profile
end

-- The theme of the Settings window (LibThatThat minor 21), or nil when the library has none. Classic is the
-- default, and Black is the addon's own theme. The addon's own purchase questions follow it too.
local themes
function S.Themes()
  if themes or not (ns.db and ns.db.sv) then return themes end
  local lib = ns.LTTProvider and ns.LTTProvider(21, "NewThemes")
  if not lib then return nil end
  local L = ns.L
  local made, why = lib.NewThemes({
    id = ns.name, addon = L["Don't Do That"], saved = ns.db.sv, strings = { classic = L["Classic"] },
    look = function()
      local p = S.Profile()
      if type(p.look) ~= "table" then p.look = {} end
      return p.look
    end,
    get = function() return S.Profile().theme end,
    set = function(id) S.Profile().theme = id; return true end,
    applied = function() if ns.InfoBubble then ns.InfoBubble.RefreshAppearance() end end,
    themes = { { id = "black", title = L["Black"], style = { ["surface.panel.fill"] = { 0, 0, 0 } } } },
  })
  if not made and ns.Log then ns.Log.Add("theme: unavailable: %s", tostring(why)) end
  themes = type(made) == "table" and type(made.SettingsTab) == "function" and made or nil
  return themes
end

-- The style of a window outside Settings, or nil without themes.
function S.Window()
  local controller = S.Themes()
  return controller and controller.Style()
end

-- After the profile changed or was reset. Open windows take its theme.
function S.RefreshTheme() if themes then themes.Refresh() end end

-- rgb when it is a color, else nil.
function S.Color(rgb)
  if type(rgb) ~= "table" then return nil end
  for i = 1, 3 do
    if type(rgb[i]) ~= "number" or not (rgb[i] >= 0 and rgb[i] <= 1) then return nil end
  end
  return rgb
end

-- The background of one of the addon's own surfaces: the player's color, else the color of the theme.
local CLASSIC = { .055, .059, .067 }
function S.Background(surface)
  local p = S.Profile()
  local own = S.Color(p and p[surface] and p[surface].color)
  if own then return own end
  local controller = S.Themes()
  if not controller then return { 0, 0, 0 } end
  local style = controller.Style({ look = false })
  return S.Color(style["surface.panel.fill"]) or S.Color(style.surface) or CLASSIC
end
