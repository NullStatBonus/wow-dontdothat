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

-- A swatch draft belongs to one profile and never enters SavedVariables.
local draft = {}
function S.Background(surface)
  local p = S.Profile()
  local d = draft[surface]
  local rgb = d and d.owner == p and d.color or p and p[surface] and p[surface].color
  if type(rgb) ~= "table" then return {0,0,0} end
  for i = 1, 3 do
    if type(rgb[i]) ~= "number" or not (rgb[i] >= 0 and rgb[i] <= 1) then return {0,0,0} end
  end
  return rgb
end

function S.PreviewColor(surface, value, done)
  if done then draft[surface] = nil
  else draft[surface] = {owner = S.Profile(), color = value} end
  if surface == "toast" then ns.Toast.Refresh() else ns.InfoBubble.RefreshAppearance() end
end
