local ct = ...

-- covers: CheckThat is optional
-- covers: Entries report addon state
-- A new character's startup on each client. The entries answer the same way the release-gate plan expects.
ct.test("a new character starts with test settings off, no mount marked and no item allowed", function(ctx)
  ctx.eq(ctx.entry("testsettings"), "off", "testsettings")
  ctx.eq(ctx.entry("setting", "marks"), "none", "marks")
  ctx.eq(ctx.entry("setting", "allowed"), 0, "allowed")
  ctx.eq(ctx.entry("setting", "nonsense"), nil, "unknown setting")
end)

ct.test("CheckThat there at load: the integration works and an entry call writes no log line", function(ctx)
  ctx.eq(ctx.ns.CheckThat.Status(), "working", "status")
  ctx.ns.Log.SetEnabled(true)
  local before = #ctx.ns.Log.Entries()
  ctx.entry("version"); ctx.entry("testsettings"); ctx.entry("setting", "marks")
  ctx.eq(#ctx.ns.Log.Entries(), before, "log lines written by entry calls")
end)

ct.test("CheckThat loads after the addon: the integration still works", { checkThat = "late" }, function(ctx)
  ctx.eq(ctx.ns.CheckThat.Status(), "working", "status")
  ctx.eq(ctx.entry("testsettings"), "off", "testsettings")
end)

ct.test("no CheckThat: nothing is registered and the status says so", { checkThat = "missing" }, function(ctx)
  ctx.eq(ctx.ns.CheckThat.Status(), "not detected", "status")
  ctx.eq(ctx.entry("testsettings"), nil, "entry")
end)

ct.test("entries report the version, the settings and the test-settings state", function(ctx)
  ctx.ns.Log.SetEnabled(true)
  local major, minor, patch = ctx.ns.version:match("^(%d+)%.(%d+)%.(%d+)")
  ctx.eq(ctx.entry("version"), major * 10000 + minor * 100 + patch, "version")
  ctx.eq(ctx.entry("setting", "nudge"), ctx.ns.Registry.Get("nudge", ctx.ns.db.profile), "nudge")
  local before = #ctx.ns.Log.Entries()
  ctx.ns.addon:HandleSlash("testsettings on")
  ctx.eq(ctx.entry("testsettings"), "on", "testsettings on")
  ctx.eq(#ctx.ns.Log.Entries() - before, 1, "only the test-settings line; the entry calls wrote nothing")
end)

-- covers: Report shows the saved-data version
-- The version stamp: an upgrade keeps the earlier version, a downgrade keeps the data.
ct.test("each load stamps the version and an upgrade keeps the earlier one", { savedVariables = { DontDoThatDB = { global = { version = "0.0.1" } } } }, function(ctx)
  local g = ctx.ns.db.global
  ctx.eq(g.version, ctx.ns.version, "version")
  ctx.eq(g.previousVersion, "0.0.1", "earlier version")
  local src = ctx.ns.Export.sourceProvider(); src.env = {}; src.probe = nil
  ctx.ok(ctx.ns.Export.Build(src):find("saved data version: " .. ctx.ns.version .. " (earlier: 0.0.1)", 1, true), "report")
  ctx.reload()
  ctx.eq(ctx.ns.db.global.previousVersion, "0.0.1", "kept after a reload")
end)

ct.test("a first load has no earlier version", function(ctx)
  ctx.eq(ctx.ns.db.global.version, ctx.ns.version, "version")
  ctx.eq(ctx.ns.db.global.previousVersion, nil, "earlier version")
end)

ct.test("a save from a newer build keeps its data", { savedVariables = { DontDoThatDB = { global = { version = "99.0.0" }, profiles = { Default = { minPrice = 321 } } } } }, function(ctx)
  ctx.eq(ctx.ns.db.profile.minPrice, 321, "data")
  ctx.eq(ctx.ns.db.global.previousVersion, "99.0.0", "earlier version")
end)

-- covers: Slash commands declared to CheckThat
-- A spy stands in for CheckThat.Commands while fn runs. CT.commands is the registration's once-flag, cleared first.
local function withCommands(ctx, spy, fn)
  local real = CheckThat.Commands
  CheckThat.Commands = spy
  ctx.ns.CheckThat.commands = nil
  local ok, err = pcall(fn, ctx.ns.CheckThat)
  CheckThat.Commands = real
  if not ok then error(err, 0) end
end
local function lines(ctx, text)
  local n = 0
  for _, e in ipairs(ctx.ns.Log.Entries()) do if e.msg:sub(-#text) == text then n = n + 1 end end
  return n
end

ct.test("the addon declares /ddt and /dontdothat to CheckThat", function(ctx)
  local got
  withCommands(ctx, function(addon, list) got = { addon = addon, list = list }; return true end, function(CT)
    ctx.ok(CT.RegisterCommands(), "stored")
  end)
  ctx.eq(got.addon, "DontDoThat", "addon")
  ctx.same(got.list, { "/ddt", "/dontdothat" }, "prefixes")
end)

ct.test("a call CheckThat takes writes no line, and a second call does not declare again", function(ctx)
  ctx.ns.Log.SetEnabled(true)
  local before, calls = #ctx.ns.Log.Entries(), 0
  withCommands(ctx, function() calls = calls + 1; return true end, function(CT)
    CT.RegisterCommands(); CT.RegisterCommands()
  end)
  ctx.eq(calls, 1, "calls")
  ctx.eq(#ctx.ns.Log.Entries(), before, "log lines written")
end)

ct.test("a CheckThat without Commands (api 3) still registers the entries and the run hook", { checkThat = { api = 3 } }, function(ctx)
  local CT = ctx.ns.CheckThat
  ctx.eq(CT.Status(), "working", "status")
  ctx.eq(CT.runHook, true, "run hook")
  ctx.eq(CT.commands, nil, "nothing declared")
  ctx.eq(ctx.entry("testsettings"), "off", "entry answers")
end)

-- covers: CheckThat is optional
ct.test("a CheckThat without OnRun and ActiveRun (api 2) loads and leaves test settings off", { checkThat = { api = 2 } }, function(ctx)
  local CT = ctx.ns.CheckThat
  ctx.eq(CT.Status(), "working", "status")
  ctx.eq(CT.runHook, false, "no run hook")
  ctx.eq(CT.RunOpen(), false, "no run open")
  ctx.eq(ctx.entry("testsettings"), "off", "test settings")
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Default", "profile")
end)

ct.test("a refused declaration logs one line and a second call neither declares nor logs again", function(ctx)
  ctx.ns.Log.SetEnabled(true)
  local calls = 0
  withCommands(ctx, function() calls = calls + 1; return false end, function(CT)
    ctx.eq(CT.RegisterCommands(), false, "first")
    ctx.eq(CT.RegisterCommands(), false, "second")
  end)
  ctx.eq(calls, 1, "calls")
  ctx.eq(lines(ctx, "checkthat: commands refused"), 1, "refused lines")
end)

ct.test("a raising Commands turns the integration off and the addon keeps working", function(ctx)
  withCommands(ctx, function() error("boom") end, function(CT) ctx.eq(CT.RegisterCommands(), false, "result") end)
  ctx.ok(ctx.ns.CheckThat.Status():find("^failed: Commands"), "status")
  ctx.ns.addon:HandleSlash("debug on")
  ctx.ok(ctx.ns.Log.IsEnabled(), "/ddt still works")
end)

ct.test("no CheckThat: declaring commands does nothing", { checkThat = "missing" }, function(ctx)
  ctx.eq(ctx.ns.CheckThat.RegisterCommands(), false, "result")
end)
