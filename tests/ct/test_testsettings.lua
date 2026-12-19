local ct = ...

-- covers: Test settings use a temporary profile
-- covers: The run owns test settings
-- covers: Test settings never strand the player
-- Test settings put the player's profile aside, survive a reload while a CheckThat run is open, and give the profile back
-- when there is no open run.
local function say(ctx, text) ctx.ns.addon:HandleSlash(text) end
local function own(price) return { DontDoThatDB = { profileKeys = { ["Tester - Realm"] = "Raid" }, profiles = { Raid = { minPrice = price } } } } end

ct.test("testsettings on uses the defaults and keeps the player's profile", { savedVariables = own(777) }, function(ctx)
  say(ctx, "testsettings on")
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "DDT test", "temporary profile")
  ctx.eq(ctx.ns.db.profile.minPrice, ctx.ns.defaults.profile.minPrice, "defaults, not the player's price")
  ctx.eq(ctx.entry("testsettings"), "on", "entry")
  ctx.eq(ctx.ns.db.sv.profiles.Raid.minPrice, 777, "the own profile is untouched")
end)

ct.test("with no open run the next login restores the player's profile", { savedVariables = own(777) }, function(ctx)
  say(ctx, "testsettings on")
  ctx.reload()
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Raid", "own profile")
  ctx.eq(ctx.ns.db.profile.minPrice, 777, "the player's settings")
  ctx.eq(ctx.ns.db.char.testSettings, nil, "record gone")
  ctx.eq(rawget(ctx.ns.db.profiles, "DDT test"), nil, "temporary profile removed")
  ctx.eq(ctx.entry("testsettings"), "off", "entry")
end)

ct.test("off restores the profile at once", { savedVariables = own(777) }, function(ctx)
  say(ctx, "testsettings on")
  say(ctx, "testsettings off")
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Raid", "own profile")
  ctx.eq(ctx.ns.db.profile.minPrice, 777, "the player's settings")
  ctx.eq(ctx.entry("testsettings"), "off", "entry")
end)

ct.test("without CheckThat the next login restores the profile", { savedVariables = own(777), checkThat = "missing" }, function(ctx)
  say(ctx, "testsettings on")
  ctx.reload()
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Raid", "own profile")
  ctx.eq(ctx.ns.db.profile.minPrice, 777, "the player's settings")
end)

ct.test("a run turns test settings on, a reload keeps them, and the run end restores the profile", { savedVariables = own(777) }, function(ctx)
  ctx.run("start", { plan = "Plan" })
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "DDT test", "on at run start")
  ctx.reload()
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "DDT test", "still on after a reload with the run open")
  ctx.eq(ctx.entry("testsettings"), "on", "entry after the reload")
  ctx.run("end")
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Raid", "own profile after the run")
  ctx.eq(ctx.ns.db.profile.minPrice, 777, "the player's settings")
end)

ct.test("a run that is deleted restores the profile", { savedVariables = own(777) }, function(ctx)
  say(ctx, "debug on")
  ctx.run("start", { plan = "Plan" })
  ctx.run("end", { reason = "deleted" })
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Raid", "own profile")
  ctx.eq(ctx.ns.db.profile.minPrice, 777, "the player's settings")
  ctx.eq(rawget(ctx.ns.db.profiles, "DDT test"), nil, "temporary profile removed")
  local found
  for _, e in ipairs(ctx.ns.Log.Entries()) do found = found or e.msg:match("test settings: run ended: deleted$") end
  ctx.ok(found, "the end reason is logged")
end)

ct.test("a run that replaces another keeps test settings on", { savedVariables = own(777) }, function(ctx)
  ctx.run("start", { plan = "One", runId = "r1" })
  ctx.run("start", { plan = "Two", runId = "r2" })
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "DDT test", "still on")
  ctx.eq(ctx.ns.db.char.testSettings.runId, "r2", "the new run owns the record")
  ctx.run("end")
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Raid", "own profile after the last run")
end)

ct.test("a run that ends before the next login leaves the profile restored", { savedVariables = own(777) }, function(ctx)
  ctx.run("start", { plan = "Plan" })
  ctx.run("end")
  ctx.reload()
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Raid", "own profile")
  ctx.eq(ctx.ns.db.profile.minPrice, 777, "the player's settings")
  ctx.eq(ctx.ns.db.char.testSettings, nil, "record gone")
end)

-- covers: The run owns test settings
-- covers: Test settings never strand the player
-- CheckThat contract doc 6, rule "Test settings never outlive a run" (CheckThat agent-integration.md, Tests). DontDoThat's names: the saved variable is DontDoThatDB, the
-- settings table is the player's own AceDB profile (DontDoThatDB.profiles.Raid here), the run marker is
-- db.char.testSettings.runId, and the copy put aside is that own profile itself: the run switches to the temporary
-- profile "DDT test" and never writes to the own one. Per-character records (db.char) are data and stay.
local KEY = "Tester - Realm"
local function mine() -- the player's settings, not the defaults
  return { minPrice = 777, alert = { sound = "none", cooldown = 9 }, toast = { scale = 80, point = { point = "TOP", relPoint = "TOP", x = 10, y = -90 } } }
end
local function copy(t)
  if type(t) ~= "table" then return t end
  local c = {}
  for k, v in pairs(t) do c[k] = copy(v) end
  return c
end
local function players() return { DontDoThatDB = { profileKeys = { [KEY] = "Raid" }, profiles = { Raid = mine() } } } end
-- What a run that ended while the addon was off leaves behind: the record and the temporary profile with a change.
-- An alt with the same settings and no leftovers is the control: a login gives it what the player's own settings
-- look like after the migrations every login runs.
local function left(run, key)
  return { DontDoThatDB = {
    profileKeys = { [KEY] = key or "Raid", ["Alt - Realm"] = "Control" },
    profiles = { Raid = mine(), Control = mine(), ["DDT test"] = { minPrice = 2, alert = { cooldown = 1 } } },
    char = { [KEY] = { testSettings = { profile = "Raid", runId = run } } },
  } }
end
local function control(ctx)
  local got = copy(ctx.ns.db.sv.profiles.Raid)
  ctx.reload({ character = { name = "Alt", realm = "Realm" } })
  return got, copy(ctx.ns.db.sv.profiles.Control)
end
local function restored(ctx, want)
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Raid", "the player's own profile is in use")
  if want then ctx.same(ctx.ns.db.sv.profiles.Raid, want, "the player's own settings, whole table") end
  ctx.eq(ctx.ns.db.char.testSettings, nil, "no run marker")
  ctx.eq(rawget(ctx.ns.db.sv.profiles, "DDT test"), nil, "temporary profile removed")
  ctx.eq(ctx.ns.TestSettings.IsOn(ctx.ns.db), false, "test settings off")
end

for _, reason in ipairs({ "ended", "replaced", "deleted" }) do
  ct.test("the run end gives the player's settings back: " .. reason, { savedVariables = players() }, function(ctx)
    local before = copy(ctx.ns.db.sv.profiles.Raid)
    ctx.run("start", { plan = "Test plan", runId = "r1" })
    ctx.eq(ctx.ns.db.char.testSettings.runId, "r1", "run marker")
    ctx.ns.db.profile.minPrice = 99 -- a change during the run is dropped
    ctx.ns.db.profile.alert.cooldown = 1
    ctx.reload() -- CheckThat sends start again: the copy put aside stays the player's
    ctx.eq(ctx.ns.db:GetCurrentProfile(), "DDT test", "still on after the reload")
    ctx.eq(ctx.ns.db.char.testSettings.profile, "Raid", "the copy put aside is still the player's")
    ctx.run("end", { reason = reason })
    restored(ctx, before)
    ctx.reload()
    restored(ctx, before)
  end)
end

ct.test("a login with no run open gives back what a run left", { savedVariables = left("r1") }, function(ctx)
  restored(ctx)
  local got, want = control(ctx)
  ctx.same(got, want, "the player's own settings, whole table")
end)

ct.test("a login with no run open gives back what a run left before the game saved", { savedVariables = left("r1", "DDT test") }, function(ctx)
  restored(ctx)
  local got, want = control(ctx)
  ctx.same(got, want, "the player's own settings, whole table")
end)

ct.test("a login without CheckThat gives back what a run left", { checkThat = "missing", savedVariables = left("r1") }, function(ctx)
  restored(ctx)
  local got, want = control(ctx)
  ctx.same(got, want, "the player's own settings, whole table")
end)

ct.test("a CheckThat without the run hook gives back what a run left", { checkThat = { api = 2 }, savedVariables = left("r1") }, function(ctx)
  restored(ctx)
  local got, want = control(ctx)
  ctx.same(got, want, "the player's own settings, whole table")
end)

-- The contract keeps hand test settings on across a login. DontDoThat's own design (requirement "Test settings never
-- strand the player") keeps them for the session and ends them at the next login, as left(nil) shows. A run that starts
-- while they are on takes them over (the run marker), and its end gives the player's settings back.
ct.test("test settings turned on by hand stay on for the session", { checkThat = "missing", savedVariables = players() }, function(ctx)
  local before = copy(ctx.ns.db.sv.profiles.Raid)
  say(ctx, "testsettings on")
  ctx.ns.db.profile.minPrice = 2
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "DDT test", "test settings kept")
  ctx.eq(ctx.ns.db.char.testSettings.runId, nil, "no run marker")
  ctx.eq(ctx.ns.db.profile.minPrice, 2, "the change made by hand is kept")
  ctx.reload()
  restored(ctx, before)
end)

ct.test("test settings turned on by hand end at the next login, as DontDoThat designs", { checkThat = "missing", savedVariables = left(nil) }, function(ctx)
  restored(ctx)
  local got, want = control(ctx)
  ctx.same(got, want, "the player's own settings, whole table")
end)
