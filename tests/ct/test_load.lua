local ct = ...

-- covers: Debug off by default
-- The whole addon in TOC order over its shipped libraries. ct test has fired ADDON_LOADED and PLAYER_LOGIN before the test runs.
ct.test("the addon loads and sets up its modules", function(ctx)
  for _, name in ipairs({ "addon", "db", "Adapter", "Settings", "Ledger", "Log" }) do
    ctx.ok(ctx.ns[name], "ns." .. name)
  end
end)

ct.test("/ddt is registered", function(ctx)
  local found
  for k, v in pairs(_G) do
    if type(k) == "string" and k:match("^SLASH_.+%d$") and v == "/ddt" then found = k:gsub("^SLASH_", ""):gsub("%d+$", "") end
  end
  ctx.ok(found, "/ddt command")
  ctx.ok(SlashCmdList[found], "its handler")
end)

ct.test("a fresh account gets the default database", function(ctx)
  ctx.ok(ctx.ns.db.profile, "profile")
  ctx.eq(ctx.ns.db.profile.tuning.stopAfter, 60, "default stop-after")
  ctx.eq(ctx.ns.db.profile.debug, false, "debug off")
end)

ct.test("deliberate failure", function(ctx) ctx.eq(1, 2, "red") end)
