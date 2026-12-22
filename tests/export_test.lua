local H = require("harness")

local function load()
  local ns = { version = "0.1.0", L = setmetatable({}, { __index = function(_, k) return k end }) }
  H.load("DontDoThat/Model/Settings.lua", ns)
  H.load("DontDoThat/Core/Registry.lua", ns)
  H.load("DontDoThat/Debug/Export.lua", ns)
  return ns.Export,ns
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
  truthy(text:find("  alerts:\n    sound = true", 1, true))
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
  local text = E.Build({ settings = cyc, probe = function() error("bad probe") end, env = {} })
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

test("report lists the presentation settings", function()
  local E = load()
  local text = E.Build({ settings = { alert = { style = "warning", chat = false }, toast = { scale = 80 }, explanation = { bgAlpha = 30 } },
    presentation = { "sample: toast active" }, profileName = "Default", env = {} })
  truthy(text:find("== Presentation ==", 1, true))
  truthy(text:find("warning style: warning", 1, true))
  truthy(text:find("chat record: off", 1, true))
  truthy(text:find("toast: background nil, text nil, scale 80", 1, true) == nil)
  truthy(text:find("toast: background 100, text 100, scale 80", 1, true))
  falsy(text:find("active profile: Default", 1, true))
  truthy(text:find("scope: settings shared", 1, true))
  truthy(text:find("toast position: default", 1, true))
  truthy(text:find("explanation: background 30", 1, true))
  truthy(text:find("sample: toast active", 1, true))
end)

test("copy failure never sends the report to chat, even on an exception",function()
  local E,ns=load()
  local printed={}
  ns.Chat=function(s) printed[#printed+1]=s end
  ns.LTTProvider=function() return {NewCopyWindow=function() error("private marker") end} end
  falsy(E.Show({log={{msg="private marker"}}}))
  eq(printed,{"Could not open the report. Try /ddt log again."})
end)

test("reopen reuses the native copy controller with a fresh snapshot",function()
  local E,ns=load()
  local shown,closed,created={},0,0
  local function make(gui,options)
    eq(gui,nil)
    truthy(options.native)
    created=created+1
    return {Show=function(_,_,text) shown[#shown+1]=text; return true end,
      Close=function() closed=closed+1; return true end}
  end
  ns.LTTProvider=function() return {NewCopyWindow=make} end
  truthy(E.Show({settings={alerts=false},env={}}))
  truthy(E.Show({settings={alerts=true},env={}}))
  truthy(E.Close())
  truthy(shown[1]~=shown[2]);eq(created,1);eq(closed,1)
end)

-- The Rules block: every profile default shows with its effective value, saved or not.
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

test("build: the Rules block lists every profile default with defaults applied", function()
  local ns = loadWithDefaults()
  local text = ns.Export.Build({ settings = { tuning = { skipRevision = 2 }, minPrice = 5000 }, env = {} })
  local rules = text:match("== Rules ==\n(.-)\n\n== ")
  truthy(rules, text)
  local n = 0
  for key in pairs(ns.defaults.profile) do
    n = n + 1
    truthy(rules:find("\n  " .. key .. ": ", 1, true) or rules:find("^  " .. key .. ": "), "missing profile default: " .. key)
  end
  truthy(n > 10)
  truthy(rules:find("minPrice: 5000", 1, true)); truthy(rules:find("blockingConfirmations: true", 1, true))
  truthy(rules:find("skip revision: 2", 1, true)); truthy(rules:find("stop point: level 60", 1, true))
  truthy(rules:find("nudge level: ask", 1, true)); truthy(rules:find("prompt tiers: defer=true, deferLow=false, info=false", 1, true))
  truthy(rules:find("what to watch: spells=true, professions=true, shopping=true", 1, true))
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
