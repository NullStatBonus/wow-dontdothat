package.path = "./tests/?.lua;" .. package.path
local H = require("harness")

local function fresh(class)
  local ns = { version = "0.1.0" }
  for _, f in ipairs({ "UI/Helpers.lua", "Data/Sounds.lua", "Data/SpellData.lua", "Data/RuleSpells.lua", "Data/SkipRevisions.lua", "Data/TalentData.lua", "Model/SpellData.lua", "Rules/Schema.lua", "Rules/Engine.lua", "Rules/Data/Hunter.lua",
    "Rules/Data/Paladin.lua", "Rules/Data/Warlock.lua", "Model/Milestones.lua", "Model/Settings.lua", "Model/ItemCategory.lua", "Intercepts/Adapter.lua", "Options/Options.lua" }) do
    H.load("DontDoThat/" .. f, ns)
  end
  ns.db = { profile = {} }
  ns.Context = { Profile = function() return { class = class, milestone = { current = 40, state = "active" } } end }
  return ns
end

local GOLD = 10000

test("targets: a class override replaces only the milestone it names", function()
  local ns = fresh("PALADIN")
  local paladin, hunter = ns.Milestones.For("PALADIN"), ns.Milestones.For("HUNTER")
  eq(paladin[40].riding + paladin[40].mount, 10 * GOLD)
  eq(paladin[60].riding + paladin[60].mount, 350 * GOLD, "the Charger quest fees")
  eq(hunter[40], ns.Milestones.Defaults[40]); eq(hunter[60], ns.Milestones.Defaults[60])
  eq(ns.Milestones.For(nil)[40], ns.Milestones.Defaults[40])
  eq(ns.Milestones.For("MAGE")[40], ns.Milestones.Defaults[40], "a class with no data gets the defaults")
end)

test("the milestone list shows the Paladin target and joke, and nothing extra for a Hunter", function()
  local ns = fresh("PALADIN")
  local paladin = ns.Options.MilestoneItems("PALADIN")
  truthy(paladin[1].detail:find("10g", 1, true) or paladin[1].detail:find("10 ", 1, true), paladin[1].detail)
  truthy(paladin[1].detail:find("The Light covers your first ride", 1, true))
  local hunter = ns.Options.MilestoneItems("HUNTER")
  falsy(hunter[1].detail:find("Light", 1, true))
  falsy(hunter[1].detail:find("10g", 1, true))
  truthy(paladin[2].detail:find("350g for an epic mount. No riding lesson is needed. Quest materials cost extra.", 1, true), paladin[2].detail)
  falsy(hunter[2].detail:find("Quest materials", 1, true))
end)

test("progress compares your gold with the Paladin target", function()
  local ns = fresh("PALADIN")
  local line = ns.Options.MilestoneProgress({ GetMoney = function() return 6 * GOLD end })
  truthy(line:find("60%%"), line)
  local enough = ns.Options.MilestoneProgress({ GetMoney = function() return 12 * GOLD end })
  truthy(enough:find("enough for your level 40 mount", 1, true), enough)
  local hunter = fresh("HUNTER")
  truthy(hunter.Options.MilestoneProgress({ GetMoney = function() return 6 * GOLD end }):find("6%%"))
end)

test("an edited class cost shows up in the list", function()
  local ns = fresh("PALADIN")
  ns.Rules.GetClass("PALADIN").milestones[40].riding = 3 * GOLD
  local detail = ns.Options.MilestoneItems("PALADIN")[1].detail
  truthy(detail:find("3g", 1, true) or detail:find("3 ", 1, true), detail)
end)

test("a Warlock's level 40 mount costs nothing and carries the Felsteed note; level 60 is the quest fees", function()
  local ns = fresh("WARLOCK")
  local targets = ns.Milestones.For("WARLOCK")
  eq(targets[40].riding + targets[40].mount, 0)
  eq(targets[60].riding + targets[60].mount, 406 * GOLD)
  local detail = ns.Options.MilestoneItems("WARLOCK")[1].detail
  truthy(detail:find("Your Felsteed is paid for in souls, not gold.", 1, true), detail)
  eq(ns.Options.MilestoneProgress({ GetMoney = function() return 5 * GOLD end }), nil, "no progress line for a free mount")
end)

test("Era progress uses the Era goal and shows the Honored discount", function()
  local ns = fresh("HUNTER")
  ns.Context.Profile = function() return { class = "HUNTER", milestone = { current = 60, state = "active" } } end
  local env = { GetMoney = function() return 450 * GOLD end,
    GetBuildInfo = function() return "1.15.9", "1", "", 11509 end,
    UnitRace = function() return "Human", "Human" end,
    GetFactionInfoByID = function() return "Stormwind", "", 6 end }
  local line = ns.Options.MilestoneProgress(env)
  truthy(line:find("900g", 1, true) or line:find("900 ", 1, true), line)
  truthy(line:find("50%", 1, true), line)
  truthy(line:find("10% off", 1, true), line)
  env.GetFactionInfoByID = function() return "Stormwind", "", 5 end
  line = ns.Options.MilestoneProgress(env)
  falsy(line:find("off", 1, true), line)
end)

test("the Era level 60 line has no riding lesson", function()
  local ns = fresh("HUNTER")
  local saved = ns.Milestones.Client
  ns.Milestones.Client = function() return "era" end
  local items = ns.Options.MilestoneItems("HUNTER")
  truthy(items[2].detail:find("No riding lesson", 1, true), items[2].detail)
  ns.Milestones.Client = saved
end)
