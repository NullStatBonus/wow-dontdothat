local ct = ...

-- covers: Debug off by default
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
