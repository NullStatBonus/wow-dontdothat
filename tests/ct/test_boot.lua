local ct = ...

-- covers: Chat names the profile in use
-- covers: Test settings never strand the player
-- covers: Report shows test settings
-- Profile, debug and saved-variable cases that used to run over a hand-built login (tests/checkthat_boot_test.lua).
local function say(ctx, text) ctx.ns.addon:HandleSlash(text) end
local function lines(ctx) local out = {} for _, e in ipairs(ctx.ns.Log.Entries()) do out[#out + 1] = e.msg end return out end
local function has(list, text) for _, l in ipairs(list) do if l:find(text, 1, true) then return true end end return false end
local function build(ctx)
  local src = ctx.ns.Export.sourceProvider(); src.env = {}; src.probe = nil
  return ctx.ns.Export.Build(src)
end
local function deepCopy(v)
  if type(v) ~= "table" then return v end
  local out = {}
  for k, x in pairs(v) do out[k] = deepCopy(x) end
  return out
end

ct.test("a normal login uses the own profile and nothing else changes", { checkThat = "missing" }, function(ctx)
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Default", "profile")
  ctx.eq(ctx.ns.CheckThat.Status(), "not detected", "status")
end)

ct.test("an open run keeps test settings and debug across a reload, and the run end turns them off", function(ctx)
  say(ctx, "debug on")
  ctx.run("start", { plan = "Plan" })
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "DDT test", "on")
  ctx.ok(ctx.ns.Log.IsEnabled(), "debug stays on")
  ctx.reload()
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "DDT test", "still on")
  ctx.ok(ctx.ns.Log.IsEnabled(), "debug is still on after the reload")
  local l = lines(ctx)
  ctx.ok(has(l, "test settings: on at login"), "login line")
  ctx.ok(has(l, "checkthat: entries registered: 4"), "entries line")
  ctx.ok(has(l, "checkthat: run hook registered"), "hook line")
  ctx.run("end")
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Default", "off")
end)

ct.test("a swap and a restore keep the alert style", function(ctx)
  ctx.ns.db.profile.alert.style = "toast"
  say(ctx, "testsettings on")
  say(ctx, "testsettings off")
  ctx.reload()
  ctx.eq(ctx.ns.db.profile.alert.style, "toast", "style")
end)

ct.test("the debug report names the profile in use, the test-settings state and the CheckThat status", function(ctx)
  local text = build(ctx)
  ctx.ok(text:find("active profile: Default", 1, true), "profile")
  ctx.ok(text:find("test settings: off", 1, true), "state off")
  ctx.ok(text:find("CheckThat: working", 1, true), "status")
  say(ctx, "testsettings on")
  text = build(ctx)
  ctx.ok(text:find("active profile: DDT test", 1, true), "temporary profile")
  ctx.ok(text:find("test settings: on (temporary profile in use; own profile Default)", 1, true), "state on")
end)

ct.test("a switch on the Profiles page keeps debug on and marks the new profile", function(ctx)
  say(ctx, "debug on")
  ctx.ns.db:SetProfile("Raid")
  ctx.ok(ctx.ns.Log.IsEnabled(), "debug stays on")
  ctx.ok(ctx.ns.db.profile.debug, "the new profile carries the debug flag")
  ctx.ok(ctx.ns.db.profile.styleMarked, "the new profile is marked, so a later load keeps its alert style")
end)

ct.test("a switch on the Profiles page prints one chat line", function(ctx)
  say(ctx, "debug on")
  local n = #ctx.said()
  ctx.ns.db:SetProfile("Raid")
  local said = ctx.said()
  ctx.eq(#said - n, 1, "one chat line for one switch")
  ctx.ok(said[#said]:find("Profile changed. Profile in use: Raid (your own).", 1, true), said[#said])
end)

ct.test("debug on writes its own line first, debug off its own last", function(ctx)
  say(ctx, "debug on")
  ctx.eq(ctx.ns.Log.Entries()[1].msg, "debug log turned on", "first")
  say(ctx, "debug off")
  local e = ctx.ns.Log.Entries()
  ctx.eq(e[#e].msg, "debug log turned off", "last")
end)

-- Saved variables from real players (names replaced, tables trimmed; tests/fixtures), logged in as one of their characters.
-- The Forever save uses regional keys, so it logs in as "Hero Two" with regional names on.
local replays = {
  { file = "saved_era.lua", key = "Hero A - Realm One", opts = { character = { name = "Hero A", realm = "Realm One" } } },
  { file = "saved_forever.lua", key = "Hero Two", opts = { clients = { "forever" }, mocks = {
    RegionalUniqueNamesEnabled = { returns = { true } },
    UnitNameUnmodified = { returns = { "Hero", "Two" } },
  } } },
}
for _, r in ipairs(replays) do
  local fixture = r.file
  r.opts.savedVariables = { DontDoThatDB = dofile("../tests/fixtures/" .. fixture) }
  ct.test("saved variables from " .. fixture .. " survive test settings on, off and a save", r.opts, function(ctx)
    local db = ctx.ns.db
    ctx.eq(db.keys.char, r.key, "character key")
    ctx.eq(db:GetCurrentProfile(), "Default", "profile")
    local profile, char = deepCopy(db.profile), deepCopy(db.char)
    ctx.ok(next(char.ledger) ~= nil or next(char.catalog) ~= nil, "the fixture loaded this character's data")
    say(ctx, "testsettings on")
    ctx.eq(db:GetCurrentProfile(), "DDT test", "on")
    ctx.same(db.char.allowedItems, char.allowedItems, "allowed items")
    say(ctx, "testsettings off")
    ctx.same(db.profile, profile, "the profile after on and off")
    local c2 = deepCopy(db.char); c2.testSettings = nil
    ctx.same(c2, char, "db.char after on and off")
    say(ctx, "testsettings on")
    ctx.reload()
    db = ctx.ns.db
    ctx.eq(db:GetCurrentProfile(), "Default", "restored")
    ctx.same(db.profile, profile, "the profile after a save with test settings on")
    local c3 = deepCopy(db.char); c3.testSettings = nil
    ctx.same(c3, char, "db.char after a save with test settings on")
    ctx.eq(db.profiles["DDT test"], nil, "temporary profile gone")
    for _, l in ipairs(ctx.said()) do ctx.ok(not l:find("Skip list revision", 1, true), l) end
  end)
end
