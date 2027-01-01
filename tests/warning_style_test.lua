local H = require("harness")

-- Runs the real bundled AceDB so the logout cleanup (which strips values equal to their defaults) is exercised.
local logout
local function loadAce()
  _G.LibStub = nil
  _G.GetRealmName = function() return "Realm" end
  _G.UnitName = function() return "Hero" end
  _G.UnitNameUnmodified = function() return "Hero" end
  _G.RegionalUniqueNamesEnabled = function() return false end
  _G.strlenutf8 = function(s) return #s end
  _G.UnitClass = function() return "Warrior", "WARRIOR" end
  _G.UnitRace = function() return "Human", "Human" end
  _G.UnitFactionGroup = function() return "Alliance" end
  _G.GetLocale = function() return "enUS" end
  _G.GetCurrentRegion = function() return 1 end
  _G.GetCurrentRegionName = function() return "US" end
  _G.CreateFrame = function()
    return { RegisterEvent = function() end, SetScript = function(_, _, fn) logout = fn end }
  end
  for _, f in ipairs({ "LibStub/LibStub.lua", "CallbackHandler-1.0/CallbackHandler-1.0.lua", "AceDB-3.0/AceDB-3.0.lua" }) do
    assert(loadfile("DontDoThat/Libs/" .. f))()
  end
  return _G.LibStub("AceDB-3.0")
end

local function cleanup()
  for _, k in ipairs({ "LibStub", "GetRealmName", "UnitName", "UnitNameUnmodified", "RegionalUniqueNamesEnabled", "strlenutf8", "UnitClass", "UnitRace", "UnitFactionGroup",
      "GetLocale", "GetCurrentRegion", "GetCurrentRegionName", "CreateFrame", "DontDoThatDB" }) do _G[k] = nil end
end

local defaults = { profile = { alerts = true, alert = { banner = true, chat = true, cooldown = 3 } } }

-- One login as Core/Addon.lua does it. Returns ns.
local function login()
  local ns = {}
  H.load("DontDoThat/Model/Settings.lua", ns)
  local AceDB = loadAce()
  ns.Settings.DropStyle(_G.DontDoThatDB)
  ns.db = AceDB:New("DontDoThatDB", defaults, true)
  ns.Settings.ReadyProfile(ns.db.profile)
  return ns
end

local function relog()
  logout(nil, "PLAYER_LOGOUT")
  return login()
end

test("toasts only: every saved profile loses the old style and keeps its other choices", function()
  _G.DontDoThatDB = { profileKeys = { ["Hero - Realm"] = "Default" }, profiles = {
    Default = { alerts = false, alert = { banner = false, style = "warning", sound = "murloc" } },
    Idle = { alert = { style = "warning", channel = "Music", cooldown = 9 }, toast = { scale = 80 } },
    Old = { alert = { chat = false } } } }
  local ns = login()
  eq(ns.db.profile.alert.style, nil)
  eq(ns.db.profile.alerts, false); eq(ns.db.profile.alert.banner, false); eq(ns.db.profile.alert.sound, "murloc")
  eq(_G.DontDoThatDB.profiles.Idle, { alert = { channel = "Music", cooldown = 9 }, toast = { scale = 80 }, styleMarked = true }, "not in use")
  eq(_G.DontDoThatDB.profiles.Old, { alert = { chat = false }, styleMarked = true }, "an older version would show toasts too")
  ns.db:SetProfile("Mine")
  ns.db:CopyProfile("Idle")
  eq(ns.db.profile.alert.style, nil, "a copy"); eq(ns.db.profile.alert.cooldown, 9)
  ns = relog()
  eq(ns.db.profile.alert.style, nil)
  cleanup()
end)

test("toasts only: new players, used profiles without data and damaged alert entries load cleanly", function()
  _G.DontDoThatDB = nil
  eq(login().db.profile.styleMarked, true)
  _G.DontDoThatDB = { profileKeys = { ["Hero - Realm"] = "Default" }, profiles = { Default = { alert = true }, Broken = 7 } }
  local ns = login()
  eq(ns.db.profile.alert.cooldown, 3, "defaults filled in")
  ns.Settings.ResetAll(ns.db.profile)
  eq(ns.db.profile.styleMarked, true, "kept by a reset")
  cleanup()
end)

test("reset all: warnings work at once, AceDB still saves only changed values, and a relog reads the defaults", function()
  _G.DontDoThatDB = nil
  local full = { profile = { alerts = true, minPrice = 100, alert = { cooldown = 3 },
    itemModes = { armor = "both", bags = "ah" } } }
  local saved = defaults
  defaults = full
  local ns = login()
  H.load("DontDoThat/Model/ItemWarning.lua", ns)
  ns.defaults = full
  local p = ns.db.profile
  p.itemModes.armor = "off"; p.minPrice = 5000; p.professionAsked = { [2575] = true }
  ns.Settings.ResetAll(p)
  eq(p.itemModes.armor, "both"); eq(p.itemModes.bags, "ah"); eq(p.minPrice, 100); eq(p.alert.cooldown, 3)
  truthy(ns.ItemWarning.Flagged(p.itemModes, "armor", "vendor", 200, p.minPrice), "2s of armor at a vendor is warned about")
  truthy(p.styleMarked); eq(p.professionAsked, { [2575] = true })
  logout(nil, "PLAYER_LOGOUT")
  local disk = _G.DontDoThatDB.profiles.Default
  eq(disk.itemModes, nil); eq(disk.minPrice, nil)
  eq(disk.professionAsked, { [2575] = true })
  ns = login()
  eq(ns.db.profile.itemModes.armor, "both"); eq(ns.db.profile.minPrice, 100)
  defaults = saved
  cleanup()
end)

test("warning channels: migrate only a muted active profile and keep later opt-in across logout", function()
  local other = {alerts=false,styleMarked=true}
  _G.DontDoThatDB = {profileKeys={["Hero - Realm"]="Default"},profiles={
    Default={alerts=false,styleMarked=true,alert={channel="Music",chat=true,style="warning"}}, Other=other}}
  local ns=login()
  local p=ns.db.profile
  eq(p.alerts,false); eq(p.alert.banner,false); eq(p.alert.channel,"Music")
  eq(p.alert.chat,true)
  eq(other,{alerts=false,styleMarked=true},"unrelated profile unchanged")
  p.alert.banner=true
  ns=relog()
  eq(ns.db.profile.alerts,false)
  truthy(ns.db.profile.alert.banner,"explicitly restored visual survives AceDB cleanup")
  cleanup()
end)

test("starting look: profiles from before the theme choice keep black, once", function()
  local ns = {}
  H.load("DontDoThat/Model/Settings.lua", ns)
  local raw = { profileKeys = { ["A - R"] = "Default", ["B - R"] = "Raid" },
    profiles = { Raid = { explanation = { scale = 120 } }, Mine = { theme = "frostguard", explanation = { color = { 1, 0, 0 } } } } }
  ns.Settings.KeepOldLook(raw)
  eq(raw.profiles.Default, { theme = "black", explanation = { color = { 0, 0, 0 } } }, "in use with only default values")
  eq(raw.profiles.Raid, { theme = "black", explanation = { scale = 120, color = { 0, 0, 0 } } })
  eq(raw.profiles.Mine, { theme = "frostguard", explanation = { color = { 1, 0, 0 } } }, "a saved choice stays")
  raw.profiles.New = {}
  ns.Settings.KeepOldLook(raw)
  eq(raw.profiles.New, {}, "a later profile starts with the new look")
  ns.Settings.KeepOldLook(nil) -- a new player
end)
