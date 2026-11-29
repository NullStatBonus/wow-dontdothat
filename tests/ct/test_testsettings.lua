local ct = ...

-- covers: Test settings use a temporary profile, The run owns test settings, Test settings never strand the player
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
  for _, e in ipairs(ctx.ns.Log.Entries()) do found = found or e.msg == "test settings: run ended: deleted" end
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
