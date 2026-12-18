-- Mocks for a class trainer window, from the "class:" recordings of each client (CheckThat tools/recordings). The recorded
-- trainer is a Hunter on Era and a Mage on Forever.
return function(ct)
local M = {}
M.forever = ct.client == "forever"

local IDS = { 10, 2, 3, 4, 5, 6, 7, 8, 9 }
local function rows(fn)
  local t = {}
  for _, i in ipairs(IDS) do t[#t + 1] = { recording = "class:" .. fn .. "(" .. i .. ")" } end
  -- Rows outside the recorded sample have no service info.
  if fn == "GetTrainerServiceInfo" then t[#t + 1] = { returns = {} } end
  return t
end

M.mocks = {
  GetNumTrainerServices = { { recording = "class:GetNumTrainerServices()" } },
  GetTrainerServiceInfo = rows("GetTrainerServiceInfo"),
  GetTrainerServiceCost = rows("GetTrainerServiceCost"),
  GetTrainerServiceLevelReq = rows("GetTrainerServiceLevelReq"),
  GetTrainerServiceSkillReq = rows("GetTrainerServiceSkillReq"),
  IsTradeskillTrainer = { { recording = "class:IsTradeskillTrainer()" } },
  GetTrainerServiceTypeFilter = { { recording = "class:GetTrainerServiceTypeFilter(available)" },
    { recording = "class:GetTrainerServiceTypeFilter(unavailable)" }, { recording = "class:GetTrainerServiceTypeFilter(used)" } },
  -- A class trainer has an NPC identity. Without one the addon detects beast training.
  UnitGUID = { { args = { "npc" }, returns = { "Creature-0-0-0-0-1-1" } }, { args = { "pet" }, returns = {} } },
  UnitClass = { returns = M.forever and { "Mage", "MAGE" } or { "Hunter", "HUNTER" } },
  UnitLevel = { returns = { 30 } },
}
-- A spell the skip list marks ("deferLow") and one it keeps, as service indexes in the recorded window.
M.marked, M.kept = M.forever and 2 or 3, M.forever and 3 or 2
M.markedName = M.forever and "Dampen Magic" or "Eagle Eye"
return M
end
