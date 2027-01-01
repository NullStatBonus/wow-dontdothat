local H = require("harness")

local function load()
  local ns = { version = "0.1.0", L = setmetatable({}, { __index = function(_, k) return k end }) }
  H.load("DontDoThat/Model/Settings.lua", ns)
  H.load("DontDoThat/Core/Registry.lua", ns)
  H.load("DontDoThat/Debug/Export.lua", ns)
  return ns.Export,ns
end

-- With the real defaults, every one of them shows with its effective value, saved or not.
local function loadWithDefaults()
  local ns = { version = "0.1.0", L = setmetatable({}, { __index = function(_, k) return k end }) }
  _G.LibStub = function() return setmetatable({}, { __index = function() return function() return {} end end }) end
  local stubbed = { CreateFrame = function() return {} end }
  for k, v in pairs(stubbed) do _G[k] = v end
  H.load("DontDoThat/Core/Addon.lua", ns)
  _G.LibStub = nil; _G.CreateFrame = nil
  H.load("DontDoThat/Model/Settings.lua", ns)
  H.load("DontDoThat/Core/Registry.lua", ns)
  H.load("DontDoThat/Debug/Export.lua", ns)
  return ns
end

test("build includes every section", function()
  local E = load()
  local text = E.Build({
    settings = { alerts = { sound = true }, debug = false },
    ledger = { verified = 100, projected = 250 },
    log = { { t = 0, msg = "blocked Arcane Shot r2" } },
    probe = "== Probe ==\nline",
    env = { LibStub = { libs = { ["AceAddon-3.0"] = {} }, minors = { ["AceAddon-3.0"] = 13 } } },
  })
  truthy(text:find("addon version: 0.1.0", 1, true))
  truthy(text:find("== Settings ==", 1, true))
  falsy(text:find("sound = true", 1, true), "saved settings are never dumped raw")
  truthy(text:find("projected = 250", 1, true))
  truthy(text:find("blocked Arcane Shot r2", 1, true))
  truthy(text:find("AceAddon-3.0 (minor 13)", 1, true))
  truthy(text:find("== Probe ==\n== Probe ==\nline", 1, true))
end)

test("build tolerates missing sources and LibStub", function()
  local E = load()
  local text = E.Build({ env = {} })
  truthy(text:find("LibStub not present", 1, true))
  truthy(text:find("(not available)", 1, true))
  truthy(text:find("(no probe report)", 1, true))
  truthy(E.Build() ~= nil)
end)

test("build isolates a failing probe function and survives cycles", function()
  local E = load()
  local cyc = {}
  cyc.self = cyc
  local text = E.Build({ ledger = cyc, probe = function() error("bad probe") end, env = {} })
  truthy(text:find("<...>", 1, true))
  truthy(text:find("FAILED", 1, true))
  truthy(text:find("== Libraries ==", 1, true))
end)

test("build output is deterministic", function()
  local E = load()
  local s = { settings = { b = 1, a = 2, c = { z = 1, y = 2 } }, env = {} }
  eq(E.Build(s), E.Build(s))
end)

test("show without WoW globals does not raise", function()
  local E = load()
  falsy(E.Show({env={}}),"missing provider reports failure")
end)

test("the summary states each setting by its key and where settings are kept", function()
  local E = load()
  local text = E.Summary({ settings = { alert = { chat = false }, toast = { scale = 80 }, explanation = { bgAlpha = 30 } },
    presentation = { "samples showing: true" }, profileName = "Default", env = {} })
  truthy(text:find("appearance.chat = off", 1, true), text)
  truthy(text:find("appearance.toast.scale = ", 1, true))
  truthy(text:find("appearance.explanation.background-opacity = 30", 1, true))
  falsy(text:find("Default", 1, true), "the profile is not named")
  truthy(text:find("scope: settings shared", 1, true))
  truthy(text:find("old toast position: default", 1, true))
  truthy(text:find("samples showing: true", 1, true))
end)

test("the summary carries only known values; the recorded text waits for the details", function()
  local ns = loadWithDefaults()
  local sources = { env = {}, names = { "Zed Stone", "Zed", "My Raid" }, profileName = "My Raid",
    dataVersion = { current = "1.5.0", previous = "SECRET" }, settings = { debug = true, secretKey = "SECRET", theme = "SECRET", ruleOff = { abilities = { [122] = true, SECRET = true } } },
    ledger = { verified = 777123 }, checkThat = "failed: SECRET at line 3",
    log = { { t = 0, msg = "SECRET first" }, { t = 1, msg = "plan: FAILED: SECRET for Zed Stone in My Raid" } }, trace = { { name = "SECRET" } },
    presentation = function() error("SECRET state") end, probe = "SECRET probe", items = { x = "SECRET" } }
  local short = ns.Export.Summary(sources)
  falsy(short:find("SECRET", 1, true), short)
  falsy(short:find("777123", 1, true), "no savings")
  falsy(short:find("My Raid", 1, true)); falsy(short:find("Zed", 1, true))
  truthy(short:find("recording now: on, item purchases off", 1, true))
  truthy(short:find("recorded events: 3", 1, true))
  truthy(short:find("CheckThat: failed\n", 1, true))
  falsy(short:find("last recorded failure: none", 1, true), "the time of the failure")
  truthy(short:find("ruleOff: {abilities=2 set", 1, true), short)
  truthy(short:find("theme: other", 1, true))
  truthy(short:find("saved data version: 1.5.0 (earlier: unknown)", 1, true))
  local full = ns.Export.Build(sources)
  eq(full:sub(1, 200), short:sub(1, 200), "the details follow the same summary")
  truthy(full:find("777123", 1, true)); truthy(full:find("SECRET probe", 1, true))
  truthy(full:find("SECRET for [private] in [private]", 1, true), full)
  falsy(full:find("Zed", 1, true)); falsy(full:find("My Raid", 1, true))
end)

test("the private names are every character, realm and profile in the saved data", function()
  local _, ns = load()
  local got = {}
  for _, n in ipairs(ns.Settings.PrivateNames({ profileKeys = { ["Zed - Old Blanchy"] = "Only Here", ["Kim - "] = "Default" }, char = { ["Ann Lee"] = {} },
    profiles = { Default = {}, ["My Raid"] = {} } })) do got[n] = true end
  eq(got, { ["Only Here"] = true, ["Kim - "] = true, Kim = true, ["Zed - Old Blanchy"] = true, Zed = true, ["Old Blanchy"] = true, ["Ann Lee"] = true, Ann = true, Lee = true, ["My Raid"] = true })
  eq(ns.Settings.PrivateNames(nil), {})
end)

test("a name with a bar goes away in both spellings, and a purchase with a failing name is not a failure", function()
  local _, ns = load()
  local text = ns.Export.Build({ env = {}, names = { "a|b" }, log = { { t = 1, msg = "copied a||b and a|b" }, { t = 2, msg = "bought Failed Experiment" } } })
  falsy(text:find("a||b", 1, true)); falsy(text:find("a|b", 1, true))
  truthy(text:find("last recorded failure: none", 1, true), text)
end)

test("a window failure never sends the report to chat, even on an exception",function()
  local E,ns=load()
  local printed={}
  ns.Chat=function(s) printed[#printed+1]=s end
  ns.LTTProvider=function() return {NewWindow=function() error("private marker") end} end
  falsy(E.Show({log={{msg="private marker"}}}))
  eq(printed,{"Could not open the report. Try /ddt log again."})
end)

test("the settings list every profile default with defaults applied", function()
  local ns = loadWithDefaults()
  local text = ns.Export.Build({ settings = { tuning = { skipRevision = 2 }, minPrice = 5000 }, env = {} })
  local rules = text:match("== Settings ==\n(.-)\n\n== ")
  truthy(rules, text)
  local n = 0
  for key in pairs(ns.defaults.profile) do
    n = n + 1
    truthy(rules:find("\n  " .. key .. ": ", 1, true) or rules:find("^  " .. key .. ": "), "missing profile default: " .. key)
  end
  truthy(n > 10)
  truthy(rules:find("minPrice: 5000", 1, true)); truthy(rules:find("blockingConfirmations: true", 1, true))
  truthy(rules:find("skip revision: 2", 1, true)); truthy(rules:find("stop point: level 60", 1, true))
  truthy(rules:find("prompt tiers: defer=true, deferLow=false, info=false", 1, true))
  truthy(rules:find("watch: {professions=true, shopping=true, spells=true}", 1, true))
  truthy(rules:find("itemModes: {ammo=ah", 1, true))
end)

test("report lists this character's allowed items by ID and name, or none", function()
  local ns = { version = "0.1.0", L = setmetatable({}, { __index = function(_, k) return k end }) }
  for _, f in ipairs({ "UI/Helpers.lua", "Model/Settings.lua", "Core/Registry.lua", "Debug/Export.lua", "Intercepts/ItemGuard.lua" }) do
    H.load("DontDoThat/" .. f, ns)
  end
  ns.db = { profile = {}, char = { allowedItems = {} }, global = {} }
  truthy(ns.Export.Build({ items = ns.ItemGuard.Report({}), env = {} }):find("allowedItems = none", 1, true))
  ns.ItemGuard.Allow(10050, "Mageweave Bag")
  local text = ns.Export.Build({ items = ns.ItemGuard.Report({}), settings = {}, env = {} })
  truthy(text:find("10050 Mageweave Bag", 1, true), text)
  ns.Adapter = { ReadClock = function() return 1000 end }
  ns.ItemGuard.Allow(10050, "Mageweave Bag", nil, 8000)
  ns.ItemGuard.SetTimed(10050, true)
  eq(ns.ItemGuard.AllowedReport()[1], "10050 Mageweave Bag, 80s each, ends in 24h")
  truthy(text:find("allowed items per character", 1, true))
end)

test("report shows the test-settings state, no profile names and the CheckThat status", function()
  local ns = { version = "0.1.0", L = setmetatable({}, { __index = function(_, k) return k end }) }
  for _, f in ipairs({ "UI/Helpers.lua", "Model/Settings.lua", "Core/Registry.lua", "Debug/Export.lua" }) do H.load("DontDoThat/" .. f, ns) end
  ns.db = { profile = {}, char = {}, global = {} }
  local off = ns.Export.Build({ settings = {}, env = {}, profileName = "Raid", checkThat = "not detected" })
  falsy(off:find("Raid", 1, true))
  truthy(off:find("test settings: off", 1, true))
  truthy(off:find("CheckThat: not detected", 1, true))
  local on = ns.Export.Build({ settings = {}, env = {}, profileName = "DDT test", testSettings = "Raid", checkThat = "working" })
  falsy(on:find("DDT test", 1, true))
  falsy(on:find("Raid", 1, true))
  truthy(on:find("test settings: on", 1, true), on)
  truthy(on:find("CheckThat: working", 1, true))
end)

test("report shows the version that wrote the saved data and the one before it", function()
  local ns = { version = "0.1.0", L = setmetatable({}, { __index = function(_, k) return k end }) }
  for _, f in ipairs({ "UI/Helpers.lua", "Model/Settings.lua", "Core/Registry.lua", "Debug/Export.lua" }) do H.load("DontDoThat/" .. f, ns) end
  ns.db = { profile = {}, char = {}, global = {} }
  truthy(ns.Export.Build({ settings = {}, env = {}, dataVersion = { current = "1.0.0", previous = "0.14.0" } }):find("saved data version: 1.0.0 (earlier: 0.14.0)", 1, true))
  truthy(ns.Export.Build({ settings = {}, env = {}, dataVersion = { current = "1.0.0" } }):find("saved data version: 1.0.0\n", 1, true))
  truthy(ns.Export.Build({ settings = {}, env = {} }):find("saved data version: unknown", 1, true))
end)

test("known profile labels cannot survive in old log, diagnostics or probe text", function()
  local text = load().Build({env={},profileName="A||B-Frost",testSettings="Secret.One",
    probe="A|B-Frost", log={{t=1,msg="test settings: FAILED: Secret.One"},{t=2,msg="old A||B-Frost"}}})
  falsy(text:find("Frost",1,true))
  falsy(text:find("Secret.One",1,true))
end)
