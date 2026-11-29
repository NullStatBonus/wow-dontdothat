local ct = ...

-- covers: CheckThat is optional, Entries report addon state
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
