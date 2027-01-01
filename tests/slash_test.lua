package.path = "./tests/?.lua;" .. package.path
local H = require("harness")

local function fresh(profile)
  local ns = { version = "9.9.9", build = "1" }
  local said = {}
  ns.addon = { Print = function(_, m) said[#said + 1] = m end, RegisterChatCommand = function() end, db = { profile = profile or {}, global = {}, char = {} } }
  H.load("DontDoThat/Model/Settings.lua", ns)
  H.load("DontDoThat/Core/Registry.lua", ns)
  H.load("DontDoThat/Intercepts/Adapter.lua", ns)
  H.load("DontDoThat/Core/Slash.lua", ns)
  return ns, said, function(s) ns.addon:HandleSlash(s) end
end

local function joined(said) return table.concat(said, "\n") end

test("slash: bare and settings open pages, unknown page lists choices", function()
  local ns, said, run = fresh()
  local opened = {}
  ns.Options = { Open = function(k) opened[#opened + 1] = k end }
  run(""); run("settings"); run("settings Sound"); run("settings nowhere"); run("settings sound extra")
  eq(opened, { "home", "home", "sound" })
  truthy(joined(said):find("Pages: home, watch", 1, true))
  truthy(joined(said):find("usage: /ddt settings", 1, true))
end)

test("slash: set acknowledges once, refreshes, and keeps names' case out of it", function()
  local ns, said, run = fresh()
  local refreshed = 0
  ns.Options = { Refresh = function() refreshed = refreshed + 1 end }
  ns.InfoBubble = { RefreshAppearance = function() refreshed = refreshed + 1 end }
  run("SET Appearance.Explanation.Scale 150")
  eq(#said, 1); eq(ns.addon.db.profile.explanation.scale, 150); eq(refreshed, 2)
  run("set nudge mark"); eq(ns.Settings.Nudge(ns.addon.db.profile), "mark")
end)

test("slash: invalid set and surplus words change nothing", function()
  local ns, said, run = fresh()
  run("set appearance.explanation.scale 500"); run("set nudge custom"); run("set nudge ask extra"); run("set nudge")
  run("get a b"); run("settings"); run("demo now"); run("debug on extra")
  eq(next(ns.addon.db.profile), nil)
  truthy(#said >= 7)
end)

test("slash: get reads, lists keys", function()
  local ns, said, run = fresh({ alert = { cooldown = 7 } })
  run("get alert.cooldown"); eq(said[1], "alert.cooldown = 7")
  run("get"); eq(#said, 1 + #ns.Registry.Keys())
  for i, key in ipairs(ns.Registry.Keys()) do eq(said[i + 1], key .. " = " .. ns.Registry.Get(key, ns.addon.db.profile)) end
  run("get bogus"); eq(said[#said], "Unknown setting. Type /ddt get.")
  run("set bogus 1"); eq(said[#said], "Unknown setting. Type /ddt get.")
  run("set alert.cooldown 99"); eq(said[#said], "Wrong value. alert.cooldown takes a whole number from 1 to 30.")
  run("set alert.cooldown 5"); eq(said[#said], "alert.cooldown = 5")
  ns.Toast = { SharedAnswer = function() return "All compatible addons use this value for their notices." end }
  run("set alert.cooldown 6"); eq(said[#said - 1], "alert.cooldown = 6"); eq(said[#said], "All compatible addons use this value for their notices.")
end)

test("slash: an unknown command and debug on or off use the common replies", function()
  local ns, said, run = fresh({})
  run("bogus"); run("debug on"); run("debug off")
  eq(said, { "Unknown command. Type /ddt help.", "Debug recording is on. Type /ddt log to see the report.", "Debug recording is off." })
end)

test("slash: status summary and topics, help topics, errors", function()
  local ns, said, run = fresh({})
  run("status"); eq(#said, 4)
  said = {}
  local _, s2, run2 = fresh({ warnings = false })
  run2("status nudge"); truthy(joined(s2):find("custom", 1, true)); eq(#s2, 2)
  run2("status sound"); truthy(s2[3]:find("channel Master", 1, true))
  run2("status bogus"); truthy(s2[4]:find("Topics: nudge, warnings, explanations, sound", 1, true))
  run2("help rules"); run2("help appearance"); run2("help diagnostics")
  run2("help bogus"); truthy(s2[#s2]:find("Topics: appearance, rules, diagnostics", 1, true))
  local ns2, s3 = fresh()
  H.load("DontDoThat/Options/Options.lua", ns2)
  ns2.addon:HandleSlash("help")
  local want = {}
  for _, rows in ipairs({ ns2.Options.AboutCommands(), ns2.Options.AboutTopics() }) do
    for _, row in ipairs(rows) do want[#want + 1] = row[1] .. "  " .. row[2]; truthy(#row[2] <= 60, row[2]) end
  end
  eq(s3, want, "help prints the CLI tab"); eq(#s3, 15)
end)

test("slash: demo and preview route; no kind lists them", function()
  local ns, said, run = fresh()
  local got = {}
  ns.Demo = { Run = function() got[#got + 1] = "run" end, Preview = function(k) got[#got + 1] = k end }
  run("demo"); run("preview Toast"); run("preview"); run("preview zzz"); run("preview warning")
  eq(got, { "run", "toast" })
  truthy(joined(said):find("toast, mark, tooltip, explanation, prompt", 1, true))
  eq(said[#said], "Warnings are always toasts now. Nothing was changed.")
  for _, line in ipairs({ "get appearance.warning-style", "set appearance.warning-style warning" }) do
    local before = #said
    run(line)
    eq({ #said - before, said[#said] }, { 1, "Warnings are always toasts now. Nothing was changed." }, line)
  end
end)

test("slash: log and export are the same; clear and log clear both ask first", function()
  local ns, said, run = fresh()
  local shown, cleared, answer = 0, 0
  ns.Export = { Show = function() shown = shown + 1 end }
  ns.Log = { ClearAll = function() cleared = cleared + 1 end }
  ns.Log.AskClear = function(_,yes,no) answer={yes=yes,no=no}; return true end
  run("log"); run("export"); eq(shown, 2)
  run("clear"); truthy(answer, "the old spelling asks too"); eq(cleared, 0)
  run("log clear"); eq(cleared, 0, "asks first")
  answer.no(); eq(cleared, 0, "cancel clears nothing"); eq(said, {}, "and says nothing")
  run("log clear"); answer.yes(); eq(cleared, 1); eq(said, { "Recording cleared." })
  run("clear"); answer.yes(); eq(cleared, 2)
  ns.Log.AskClear = function() return false end
  run("log clear"); eq(cleared, 2)
  truthy(joined(said):find("The log was kept",1,true))
  run("log purge"); run("export now"); eq(shown, 2)
end)

test("slash: log clear leaves an open purchase question alone", function()
  local ns, said, run = fresh()
  local declined = 0
  ns.Log = { ClearAll = function() end }
  ns.ConfirmPopup = { Show = function() declined = declined + 1; return true end }
  local asked=false
  ns.Log.AskClear=function() asked=true; return false end
  run("log clear")
  truthy(asked)
  eq(declined, 0, "shared popup untouched")
end)

test("slash: set runs the same refresh as the settings control", function()
  local ns, said, run = fresh()
  local calls = {}
  ns.Options = { Apply = function() calls[#calls + 1] = "apply" end, Refresh = function() calls[#calls + 1] = "options" end }
  ns.InfoBubble = { RefreshAppearance = function() calls[#calls + 1] = "bubble" end }
  run("set watch.spells off")
  truthy(table.concat(calls, ","):find("apply", 1, true))
  calls = {}
  run("set appearance.explanation.scale 150")
  truthy(table.concat(calls, ","):find("bubble", 1, true)); eq(ns.addon.db.profile.explanation.scale, 150)
end)

test("slash: get and status are read-only", function()
  local ns, said, run = fresh({})
  for _, k in ipairs(ns.Registry.Keys()) do run("get " .. k) end
  run("status")
  eq(next(ns.addon.db.profile), nil, "no tables created by reading")
end)
