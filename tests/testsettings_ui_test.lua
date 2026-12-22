local H = require("harness")

-- Test settings in the settings pages (banner, Profiles page, Reset all), the slash command and the question popup,
-- over the real bundled AceDB, AceDBOptions and AceConfigRegistry.
local GLOBALS = { "LibStub", "GetRealmName", "UnitName", "UnitNameUnmodified", "RegionalUniqueNamesEnabled", "strlenutf8",
  "C_GameRules", "Enum", "UnitClass", "UnitRace", "UnitFactionGroup", "GetLocale", "GetCurrentRegion",
  "GetCurrentRegionName", "CreateFrame", "DontDoThatDB", "securecallfunction",
  "NORMAL_FONT_COLOR_CODE", "FONT_COLOR_CODE_CLOSE" }
local function cleanup() for _, k in ipairs(GLOBALS) do _G[k] = nil end end

local function session()
  _G.LibStub = nil
  _G.securecallfunction = function(f, ...) return f(...) end
  _G.GetRealmName = function() return "Realm" end
  _G.UnitName = function() return "Hero" end
  _G.UnitNameUnmodified = function() return "Hero" end
  _G.RegionalUniqueNamesEnabled = function() return false end
  _G.C_GameRules = { IsGameRuleActive = function() return false end }
  _G.Enum = { GameRule = { RPRuleset = 1, PvPRuleset = 2, HardcoreRuleset = 3 } }
  _G.strlenutf8 = function(s) return #s end
  _G.UnitClass = function() return "Warrior", "WARRIOR" end
  _G.UnitRace = function() return "Human", "Human" end
  _G.UnitFactionGroup = function() return "Alliance" end
  _G.GetLocale = function() return "enUS" end
  _G.GetCurrentRegion = function() return 1 end
  _G.GetCurrentRegionName = function() return "US" end
  _G.CreateFrame = function() return { RegisterEvent = function() end, SetScript = function() end } end
  for _, f in ipairs({ "LibStub/LibStub.lua", "CallbackHandler-1.0/CallbackHandler-1.0.lua", "AceDB-3.0/AceDB-3.0.lua",
    "AceConfig-3.0/AceConfigRegistry-3.0/AceConfigRegistry-3.0.lua" }) do
    assert(loadfile("DontDoThat/Libs/" .. f))()
  end
  local ns = { version = "0.1.0" }
  for _, f in ipairs({ "UI/Helpers.lua", "Data/Sounds.lua", "Data/SpellData.lua", "Data/RuleSpells.lua", "Data/SkipRevisions.lua", "Data/TalentData.lua", "Model/SpellData.lua", "Rules/Schema.lua", "Rules/Engine.lua",
    "Rules/Data/Hunter.lua", "Rules/Data/Warrior.lua", "Rules/Data/Mage.lua", "Data/TrainerPrices.lua",
    "Model/Ledger.lua", "Model/Savings.lua", "Model/Milestones.lua", "Model/Settings.lua", "Model/SkipRevision.lua", "Model/ItemCategory.lua",
    "Model/TestSettings.lua", "Options/Options.lua" }) do
    H.load("DontDoThat/" .. f, ns)
  end
  ns.db = _G.LibStub("AceDB-3.0"):New("DontDoThatDB", {
    profile = { alerts = true, minPrice = 100, debug = false, traceItems = false },
    char = { ledger = {}, allowedItems = {} },
  }, true)
  local said = {}
  local deps = { say = function(m) said[#said + 1] = m end, log = function() end, mark = function(p) p.styleMarked = true end,
    refresh = function() end, syncDebug = function() end }
  ns.addon = { TestSettingsDeps = function() return deps end }
  return ns, said
end

local function run(fn)
  _G.DontDoThatDB = nil
  local ok, err = pcall(fn)
  cleanup()
  if not ok then error(err, 0) end
end

local function hidden(group) local h = group.args.testBanner.hidden; return h() end

test("banner: every settings page has it, hidden until test settings are on", function() run(function()
  local ns = session()
  for _, page in ipairs(ns.Options.Pages()) do
    truthy(page.group.args.testBanner, page.key .. " has the banner")
    truthy(hidden(page.group), page.key .. " banner is hidden while the mode is off")
  end
  ns.TestSettings.On(ns.db, {})
  for _, page in ipairs(ns.Options.Pages()) do falsy(hidden(page.group), page.key .. " banner shows while on") end
end) end)

test("banner: says the profile is temporary and names the own profile as safe", function() run(function()
  local ns = session()
  ns.db:SetProfile("Raid")
  ns.TestSettings.On(ns.db, {})
  local banner = ns.Options.Home().args.testBanner
  local text = banner.args.text.name()
  truthy(text:find("temporary profile with default settings", 1, true), text)
  truthy(text:find("Your own profile Raid is safe and unchanged", 1, true), text)
  eq(banner.args.restore.name, "Restore my settings")
end) end)

test("banner: Restore my settings turns test settings off and says which profile is in use", function() run(function()
  local ns, said = session()
  ns.db:SetProfile("Raid")
  ns.TestSettings.On(ns.db, {})
  ns.Options.Home().args.testBanner.args.restore.func()
  eq(ns.TestSettings.IsOn(ns.db), false)
  eq(ns.db:GetCurrentProfile(), "Raid")
  eq(said, { "Test settings off. Profile in use: Raid (your own). The temporary profile is deleted." })
end) end)

test("profiles page: snapshots protect assigned and personal keys and keep raw names", function() run(function()
  local ns = session()
  local db, o = ns.db, ns.Options
  local raw = "a|cffff0000b"
  db.sv.profiles = { [raw]={minPrice=555}, ["Other - Realm"]={}, Raid={}, ["DDT test"]={} }
  db.sv.profileKeys["Alt - Realm"] = "Raid"
  db.sv.char = { ["Paused - Realm"]={testSettings={profile="Parked"}} }
  db.sv.profiles.Parked = {}
  local s = o.ReadProfiles()
  eq(s.character, "Hero - Realm")
  eq(s.deletable, {[raw]=true})
  eq(rawget(db,"char"), nil)
  eq(o.Root().args.profiles,nil)
  for _, name in ipairs({"DDT test","raid","Default","Hero - Realm","a|b","a\nb"," ",string.rep("a",51)}) do
    eq(o.ApplyProfile("create",name,s.active),false)
  end
  eq(o.ApplyProfile("switch","DDT test",s.active),false)
  eq(o.ApplyProfile("copy",raw,"stale"),false)
  truthy(o.ApplyProfile("copy",raw,s.active))
  eq(db.profile.minPrice,555)
  db.sv.profileKeys["Alt - Realm"] = raw
  eq(o.ApplyProfile("delete",raw,s.active),false)
  truthy(o.ApplyProfile("switch",raw,s.active))
  truthy(ns.TestSettings.Line("login", db):find("a||cffff0000b", 1, true))
  db.char.testSettings = {profile=raw}
  truthy(o.Home().args.testBanner.args.text.name():find("Your own profile a||cffff0000b is safe",1,true))
  eq(o.ReadProfiles(),nil)
  eq(o.ApplyProfile("reset",raw,raw),false)
  eq(db.profile.minPrice,555)
end) end)

test("profiles page: Restore accepts 50 UTF-8 characters", function() run(function()
  local ns = session()
  local name = string.rep("é",50)
  truthy(ns.TestSettings.ValidName(name))
  falsy(ns.TestSettings.ValidName(name.."x"))
  ns.db.char.testSettings = {profile=name}
  eq(ns.TestSettings.OwnProfile(ns.db),name)
end) end)

test("reset all: stale test marker and unknown profile protect real settings and exceptions", function() run(function()
  local ns = session()
  local db = ns.db
  ns.defaults={profile={minPrice=100}}
  db:SetProfile("Own|profile")
  db.profile.minPrice=321
  db.char.allowedItems[10050]={name="Mageweave Bag"}
  local reset=ns.Options.Home().args.resetAll
  truthy(reset.confirmText:find("Own||profile",1,true),"literal profile name")
  db.char.testSettings={profile="Own|profile"}
  reset.func()
  eq(db.profile.minPrice,321,"stale test marker blocks reset of real settings")
  truthy(db.char.allowedItems[10050])
  truthy(reset.disabled())
  db.char.testSettings=nil
  local current=db.GetCurrentProfile
  db.GetCurrentProfile=function() error("active profile unavailable") end
  reset.func()
  eq(db.profile.minPrice,321,"unknown scope")
  truthy(db.char.allowedItems[10050])
  truthy(reset.disabled())
  db.GetCurrentProfile=current
  db:SetProfile(ns.TestSettings.PROFILE)
  db.profile.minPrice=444
  reset=ns.Options.Home().args.resetAll
  falsy(reset.disabled())
  truthy(reset.confirmText:find("test settings",1,true),"temporary even without marker")
  reset.func()
  eq(db.profile.minPrice,100,"only temporary settings reset")
  truthy(db.char.allowedItems[10050])
  db:SetProfile("Own|profile")
  eq(db.profile.minPrice,321)
end) end)

test("reset all: keeps the player's Always Allow items while test settings are on, empties them otherwise", function() run(function()
  local ns = session()
  ns.db.char.allowedItems[10050] = { name = "Mageweave Bag" }
  local rebuild, toast = ns.Options.Rebuild, ns.Toast
  ns.Options.Rebuild, ns.Toast = function() end, nil
  ns.TestSettings.On(ns.db, {})
  local test = ns.Options.Home().args.resetAll
  truthy(test.confirmText:find("test settings",1,true))
  truthy(test.confirmText:find("Always Allow",1,true))
  test.func()
  truthy(ns.db.char.allowedItems[10050], "kept while on")
  ns.TestSettings.Off(ns.db, {})
  local normal = ns.Options.Home().args.resetAll
  truthy(normal.confirmText:find(ns.db:GetCurrentProfile(),1,true))
  truthy(normal.confirmText:find("Always Allow",1,true))
  normal.func()
  ns.Options.Rebuild, ns.Toast = rebuild, toast
  eq(next(ns.db.char.allowedItems), nil, "emptied when off")
end) end)

-- Slash command
local function slash()
  local ns = { version = "9.9.9", build = "1" }
  local said, calls = {}, {}
  ns.addon = { Print = function(_, m) said[#said + 1] = m end, RegisterChatCommand = function() end,
    db = { profile = {}, global = {}, char = {} },
    TestSettingsDeps = function() return { tag = "deps" } end }
  H.load("DontDoThat/Model/Settings.lua", ns)
  H.load("DontDoThat/Core/Registry.lua", ns)
  H.load("DontDoThat/Intercepts/Adapter.lua", ns)
  H.load("DontDoThat/Core/Slash.lua", ns)
  ns.TestSettings = { Command = function(db, deps, action) calls[#calls + 1] = { db = db, deps = deps, action = action } end }
  return ns, said, calls, function(s) ns.addon:HandleSlash(s) end
end

test("slash: testsettings on and off reach the controller with the addon's database", function()
  local ns, said, calls, run = slash()
  run("testsettings on"); run("TESTSETTINGS off")
  eq(#calls, 2); eq(calls[1].action, "on"); eq(calls[2].action, "off")
  eq(calls[1].db, ns.addon.db); eq(calls[1].deps.tag, "deps")
  eq(#said, 0)
end)

test("slash: testsettings with a wrong or missing word prints usage and changes nothing", function()
  local _, said, calls, run = slash()
  run("testsettings"); run("testsettings maybe"); run("testsettings on now")
  eq(#calls, 0)
  eq(#said, 3)
  truthy(said[1]:find("usage: /ddt testsettings on|off", 1, true))
end)

test("slash: the diagnostics help lists testsettings", function()
  local _, said, _, run = slash()
  run("help diagnostics")
  truthy(table.concat(said, "\n"):find("/ddt testsettings on|off", 1, true))
end)

-- The question popup
test("popup: Close answers the open question as declined and hides it", function()
  local ns = { L = setmetatable({}, { __index = function(_, k) return k end }) }
  local hidden, declined = 0,0
  ns.LTTProvider=function() return {NewConfirmation=function()
    return {Open=function() return true end, Close=function() hidden=hidden+1 end}
  end} end
  H.load("DontDoThat/UI/ConfirmPopup.lua", ns)
  eq(ns.ConfirmPopup.Close(), false, "nothing open")
  truthy(ns.ConfirmPopup.Show("Buy?", function() error("must not buy") end, function() declined = declined + 1 end))
  eq(ns.ConfirmPopup.Close(), true)
  eq(declined, 1)
  eq(hidden,1)
  eq(ns.ConfirmPopup.Close(), false, "answered once")
end)
