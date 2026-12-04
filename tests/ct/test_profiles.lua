local ct = ...

-- covers: Debug recording stays on when the profile changes
-- Reset profile and Copy from (the Profiles page) call these AceDB methods.
local saved = { savedVariables = { DontDoThatDB = {
  profileKeys = { ["Tester - Realm"] = "Raid" },
  profiles = { Raid = { minPrice = 777 }, ["a|cffff0000b"] = { minPrice = 555 } },
} } }

local function record(ctx)
  ctx.ns.addon:HandleSlash("debug on")
  ctx.ns.db.profile.traceItems = true
end

local function logged(ctx, msg)
  for _, e in ipairs(ctx.ns.Log.Entries()) do if e.msg == msg then return true end end
  return false
end

local function recording(ctx, on)
  ctx.eq(ctx.ns.db.profile.debug, on, "Record debug information")
  ctx.eq(ctx.ns.db.profile.traceItems, on, "Record item purchases")
  ctx.eq(ctx.ns.Log.IsEnabled(), on, "the log")
end

ct.test("Reset profile keeps debug recording on and logs the reset", saved, function(ctx)
  record(ctx)
  ctx.ns.db:ResetProfile()
  ctx.eq(ctx.ns.db.profile.minPrice, ctx.ns.defaults.profile.minPrice, "the settings are reset")
  recording(ctx, true)
  ctx.ok(logged(ctx, "profile reset"), "log line")
end)

ct.test("Copy from keeps debug recording on and logs the source", saved, function(ctx)
  record(ctx)
  ctx.ns.db:CopyProfile("a|cffff0000b")
  ctx.eq(ctx.ns.db.profile.minPrice, 555, "the settings are copied")
  recording(ctx, true)
  ctx.ok(logged(ctx, "profile copied from a||cffff0000b"), "log line, with the bar escaped")
end)

ct.test("Copy from a profile that records does not turn recording on", saved, function(ctx)
  local source = ctx.ns.db.profiles["a|cffff0000b"]
  source.debug, source.traceItems = true, true
  ctx.ns.db:CopyProfile("a|cffff0000b")
  recording(ctx, false)
end)

ct.test("a database reset does not bring back the recording of an earlier switch", saved, function(ctx)
  record(ctx)
  ctx.ns.db:SetProfile("Other")
  recording(ctx, true)
  ctx.ns.db:ResetDB()
  recording(ctx, false)
end)

ct.test("the debug report shows a bar in a profile name as typed", saved, function(ctx)
  ctx.ns.db:SetProfile("a|cffff0000b")
  local src = ctx.ns.Export.sourceProvider(); src.env = {}; src.probe = nil
  ctx.ok(ctx.ns.Export.Build(src):find("active profile: a||cffff0000b", 1, true), "report")
end)
