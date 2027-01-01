local ct = ...

-- The addon's warnings as shared notices, through the real library.
local function watch(ctx)
  local events = {}
  local observer = assert(ctx.ns.LTTProvider(21).ObserveNotices("DDT test listener", function(event, record)
    if record.source == "DontDoThat" then record.event = event; events[#events + 1] = record end
  end))
  return events, observer
end
local function names(events)
  local out = {}
  for _, r in ipairs(events) do out[#out + 1] = r.event .. ":" .. r.type end
  return table.concat(out, " ")
end
local v = { tier = "defer", name = "Frost Nova", reason = "Wait", cost = 5000 }
local KEY = "Tester - Realm"
local function saved(profiles, using) return { DontDoThatDB = { profileKeys = { [KEY] = using }, profiles = profiles } } end
local function scope(ctx, name) return ctx.ns.db.sv.notices.scopes[name] end
-- The player turns on "Show in its own group".
local function ownGroup(ctx)
  local handle = assert(ctx.ns.LTTProvider(21).NoticeSettings("DDT own group", { saved = {} }))
  ctx.ok(handle.SetAddon("DontDoThat", { detached = true }), "own group")
  handle.Release()
end

-- covers: Toast content
-- covers: Presentation-only routing
ct.test("a warning shows one shared notice with one sound, in and out of combat", function(ctx)
  local ns = ctx.ns
  local played = {}
  _G.PlaySound = function(id, channel) played[#played + 1] = tostring(id) .. channel; return true end
  local events, observer = watch(ctx)
  local settings = ns.Prompt.AlertSettings()
  ctx.ok(ns.Alert.Trigger(v, "one", settings), "warned")
  ctx.advance(.1)
  ctx.eq(names(events), "shown:save_gold")
  ctx.eq(events[1].title, "Frost Nova  Save your gold")
  ctx.ok(events[1].detail:find("Costs 50s.", 1, true), "price")
  ctx.eq(events[1].category, "money"); ctx.eq(events[1].urgency, "high"); ctx.eq(events[1].temporary, nil)
  ctx.eq(#played, 1, "one sound")
  ctx.advance(5)
  ctx.eq(events[#events].event, "expired")
  ctx.combat(true)
  ctx.eq(InCombatLockdown(), true, "in combat")
  ctx.ok(ns.Alert.Trigger({ tier = "info", name = "Slow Fall", cost = 600 }, "two", settings, 1e6) == false, "info is not a warning here")
  ctx.ok(ns.Alert.Trigger(v, "three", settings), "warned in combat")
  ctx.advance(.1)
  ctx.eq(InCombatLockdown(), true, "still in combat")
  ctx.eq(names(events), "shown:save_gold expired:save_gold shown:save_gold", "not held until combat ends")
  ctx.eq(#played, 2)
  ctx.combat(false)
  ctx.eq(InCombatLockdown(), false, "out of combat")
  observer.Release()
end)

-- covers: Isolated shared samples
ct.test("a sample is temporary and gives way to a real warning", function(ctx)
  local ns = ctx.ns
  local events, observer = watch(ctx)
  ctx.slash("/ddt preview toast")
  ctx.advance(.1)
  ctx.eq(names(events), "shown:sample"); ctx.eq(events[1].temporary, true)
  ctx.ok(ns.Alert.Trigger(v, "real", ns.Prompt.AlertSettings()))
  ctx.advance(.1)
  ctx.eq(names(events), "shown:sample cancelled:sample shown:save_gold")
  ctx.ok(not ns.Toast.ShowSample(v), "a sample cannot cover a real warning")
  ctx.advance(5)
  ctx.ok(ns.Toast.ShowSample(v), "free again")
  observer.Release()
end)

-- covers: Toast positioning and appearance
ct.test("a muted addon shows no toast and makes no sound", function(ctx)
  local ns = ctx.ns
  local handle = assert(ns.LTTProvider(21).NoticeSettings("DDT test settings", { saved = {} }))
  ctx.ok(handle.SetAddon("DontDoThat", { muted = true }))
  local plays = 0
  _G.PlaySound = function() plays = plays + 1; return true end
  local events, observer = watch(ctx)
  ctx.ok(ns.Alert.Trigger(v, "one", ns.Prompt.AlertSettings()))
  ctx.advance(.1)
  ctx.eq(names(events), "muted:save_gold")
  ctx.eq(plays, 0)
  observer.Release(); handle.Release()
end)

-- covers: Toast positioning and appearance
ct.test("a moved toast joins the shared stack, and its place returns in its own group", {
  savedVariables = saved({ Raid = { toast = { bgAlpha = 30, textAlpha = 60, iconAlpha = 70, scale = 150, color = { .2, .3, .4 },
    point = { point = "TOP", relPoint = "TOP", x = 40, y = -160 } } }, Other = {} }, "Raid"),
}, function(ctx)
  local ns = ctx.ns
  local own = scope(ctx, "Raid")
  ctx.eq(own.detached, nil); ctx.eq(ns.Toast.Status(), "joined, shared stack")
  ownGroup(ctx)
  ctx.eq(own.detached, true); ctx.eq(own.own.point, "TOP")
  ctx.ok(math.abs(own.own.x - 40) < .01 and math.abs(own.own.y + 160) < .01, "same place")
  ctx.eq(ns.Toast.Status(), "joined, own place")
  ns.db:SetProfile("Other")
  ctx.eq(scope(ctx, "Other").migrated, true); ctx.eq(scope(ctx, "Other").detached, nil, "never moved: the shared stack")
  ctx.eq(ns.Toast.Status(), "joined, shared stack")
  ns.db:SetProfile("Raid")
  own.own.x = 99 -- the player's later choice
  ctx.reload()
  ctx.eq(scope(ctx, "Raid").own.x, 99, "the old place is not read again")
  ctx.same(ctx.ns.db.sv.profiles.Raid.toast, { bgAlpha = 30, textAlpha = 60, iconAlpha = 70, scale = 150, color = { .2, .3, .4 },
    point = { point = "TOP", relPoint = "TOP", x = 40, y = -160 } }, "the old look and place stay saved")
end)

-- covers: Toast positioning and appearance
ct.test("temporary test settings leave no notice settings behind", function(ctx)
  local ns = ctx.ns
  local own = ns.db:GetCurrentProfile()
  ns.db.profile.minPrice = 777
  ownGroup(ctx)
  ctx.ok(ns.Toast.Notices().SetLook({ scale = 1.2 }))
  ctx.slash("/ddt testsettings on")
  ctx.eq(ns.db:GetCurrentProfile(), "DDT test", "temporary profile in use")
  ctx.eq(ns.db.profile.minPrice, ns.defaults.profile.minPrice, "with the defaults")
  ctx.eq(scope(ctx, "DDT test"), nil, "nothing saved during test settings")
  ctx.slash("/ddt testsettings off")
  ctx.eq(ns.db:GetCurrentProfile(), own, "own profile")
  ctx.eq(ns.db.profile.minPrice, 777, "own setting")
  ctx.eq(scope(ctx, "DDT test"), nil, "nothing saved on the way out")
  ctx.eq(scope(ctx, own).detached, true, "own group")
  ctx.eq(ns.Toast.Notices().Look().scale, 1.2, "own notice size")
  local events, observer = watch(ctx)
  ctx.ok(ns.Alert.Trigger(v, "one", ns.Prompt.AlertSettings()))
  ctx.advance(.1)
  ctx.eq(names(events), "shown:save_gold", "notices still work")
  observer.Release()
end)

-- covers: Warning style choice
ct.test("a new player gets toasts", function(ctx)
  ctx.eq(ctx.ns.db.profile.alert.style, nil)
  local events, observer = watch(ctx)
  ctx.ok(ctx.ns.Alert.Trigger(v, "one", ctx.ns.Prompt.AlertSettings()))
  ctx.advance(.1)
  ctx.eq(names(events), "shown:save_gold")
  observer.Release()
end)

-- covers: Warning style upgrade marker
ct.test("a player who chose the center warning gets toasts, in every profile, and keeps the rest", {
  savedVariables = saved({ Raid = { alert = { style = "warning", cooldown = 9 } }, Other = { alert = { style = "warning", channel = "Music" } } }, "Raid"),
}, function(ctx)
  local ns = ctx.ns
  local events, observer = watch(ctx)
  ctx.ok(ns.Alert.Trigger(v, "one", ns.Prompt.AlertSettings()))
  ctx.advance(.1)
  ctx.eq(names(events), "shown:save_gold")
  ctx.eq(ns.db.profile.alert.style, nil); ctx.eq(ns.db.profile.alert.cooldown, 9)
  observer.Release()
  ns.db:SetProfile("Other")
  ctx.eq(ns.db.profile.alert.style, nil); ctx.eq(ns.db.profile.alert.channel, "Music")
  ctx.reload()
  ctx.eq(ctx.ns.db.profile.alert.style, nil, "after a reload")
end)

-- covers: Warning sound with notices
ct.test("another addon's more urgent silent notice cannot take the warning sound, and quick purchases make one sound", function(ctx)
  local ns = ctx.ns
  local plays = 0
  _G.PlaySound = function() plays = plays + 1; return true end
  local other = assert(ns.LTTProvider(21).RegisterNotices("Other addon", { title = "Other", saved = {} }))
  ctx.ok(other.Send({ type = "boss", key = "boss", urgency = "emergency", title = "Boss" }))
  local settings = ns.Prompt.AlertSettings()
  ctx.ok(ns.Alert.Trigger(v, "one", settings))
  ctx.eq(plays, 1, "at once, before any notice shows")
  ctx.ok(ns.Alert.Trigger(v, "two", settings))
  ctx.advance(.1)
  ctx.eq(plays, 1, "one sound in the time between repeats")
  ctx.advance(3)
  ctx.ok(ns.Alert.Trigger(v, "three", settings))
  ctx.eq(plays, 2)
end)

-- The look a profile from before shared notices can have.
local function styled() return { bgAlpha = 30, textAlpha = 60, iconAlpha = 70, scale = 150, color = { .2, .3, .4 } } end
local function near(ctx, got, want, note) ctx.ok(type(got) == "number" and math.abs(got - want) < .001, note .. ": " .. tostring(got)) end
local function looks(ctx, note)
  local look = ctx.ns.Toast.Notices().Look()
  near(ctx, look.scale, 1.5, note .. " scale"); near(ctx, look.opacity, .3, note .. " opacity")
  near(ctx, look.textOpacity, .6, note .. " text"); near(ctx, look.iconOpacity, .7, note .. " icon")
  near(ctx, look.color[2], .3, note .. " color")
end

-- covers: Toast positioning and appearance
ct.test("an old toast look returns in the addon's own group, and survives a reload and a profile switch", {
  savedVariables = saved({ Raid = { toast = styled() }, Other = {} }, "Raid"),
}, function(ctx)
  local ns = ctx.ns
  local other = assert(ns.LTTProvider(21).RegisterNotices("Other addon", { title = "Other", saved = {} }))
  near(ctx, ns.Toast.Notices().Look().scale, 1, "after the update, the look of all notices")
  ownGroup(ctx)
  looks(ctx, "own group")
  near(ctx, other.Look().scale, 1, "another addon")
  ns.db:SetProfile("Other")
  near(ctx, ns.Toast.Notices().Look().scale, 1, "a profile without changes")
  ns.db:SetProfile("Raid")
  looks(ctx, "back")
  ctx.reload()
  looks(ctx, "after a reload")
  ctx.same(ctx.ns.db.sv.profiles.Raid.toast, styled(), "the old values stay saved")
end)

-- covers: Toast positioning and appearance
ct.test("a reset look stays reset after a reload", {
  savedVariables = saved({ Raid = { toast = styled() } }, "Raid"),
}, function(ctx)
  ownGroup(ctx)
  ctx.ns.Toast.ResetLook()
  near(ctx, ctx.ns.Toast.Notices().Look().scale, 1, "reset")
  ctx.reload()
  near(ctx, ctx.ns.Toast.Notices().Look().scale, 1, "after a reload")
  ctx.eq(ctx.ns.db.sv.profiles.Raid.toast.scale, 150, "the old value is not deleted")
end)

-- covers: Toast positioning and appearance
ct.test("the old commands read and change the shared look in percent", {
  savedVariables = saved({ Raid = { toast = styled() } }, "Raid"),
}, function(ctx)
  local R, p = ctx.ns.Registry, ctx.ns.db.profile
  ctx.eq(R.Get("appearance.toast.scale", p), "100", "the shared look")
  ownGroup(ctx)
  ctx.eq(R.Get("appearance.toast.scale", p), "150"); ctx.eq(R.Get("appearance.toast.background-opacity", p), "30")
  ctx.eq(R.Get("appearance.toast.text-opacity", p), "60")
  ctx.slash("/ddt set appearance.toast.scale 80")
  near(ctx, ctx.ns.Toast.Notices().Look().scale, .8, "set")
  ctx.reload()
  ctx.eq(ctx.ns.Registry.Get("appearance.toast.scale", ctx.ns.db.profile), "80", "kept")
end)

-- covers: Toast positioning and appearance
ct.test("one changed value keeps the whole old look and place", {
  savedVariables = saved({ Raid = { toast = { scale = 150 } } }, "Raid"),
}, function(ctx)
  ownGroup(ctx)
  local look, own = ctx.ns.Toast.Notices().Look(), scope(ctx, "Raid").own
  near(ctx, look.scale, 1.5, "size"); near(ctx, look.opacity, 1, "background"); near(ctx, look.textOpacity, 1, "text")
  ctx.eq(own.point, "TOP"); near(ctx, own.x, 0, "x"); near(ctx, own.y, -288, "y")
end)

-- covers: Toast positioning and appearance
ct.test("notice choices follow a copied, reset and deleted profile", {
  savedVariables = saved({ Raid = { toast = styled() }, Old = { toast = { scale = 80 } }, Other = {} }, "Raid"),
}, function(ctx)
  local db = ctx.ns.db
  local function look() return ctx.ns.Toast.Notices().Look() end
  ownGroup(ctx)
  ctx.ok(ctx.ns.Toast.Notices().SetLook({ scale = 1.2 }))
  db:SetProfile("Other")
  db:CopyProfile("Raid")
  near(ctx, look().scale, 1.2, "the later choice is copied"); near(ctx, look().opacity, .3, "with the rest")
  ctx.reload(); db = ctx.ns.db
  near(ctx, look().scale, 1.2, "copy after a reload")
  db:CopyProfile("Old")
  ctx.eq(ctx.ns.Toast.Status(), "joined, shared stack")
  ownGroup(ctx)
  near(ctx, look().scale, .8, "a profile not used since the update"); near(ctx, look().opacity, 1, "whole old look")
  db:ResetProfile()
  near(ctx, look().scale, 1, "reset"); ctx.eq(ctx.ns.Toast.Status(), "joined, shared stack")
  ctx.reload(); db = ctx.ns.db
  near(ctx, look().scale, 1, "reset after a reload")
  db:SetProfile("Raid")
  near(ctx, look().scale, 1.2, "the source profile is untouched")
  db:DeleteProfile("Other")
  ctx.eq(scope(ctx, "Other"), nil, "deleted")
  ctx.ok(scope(ctx, "Raid"))
end)

-- covers: Toast positioning and appearance
ct.test("a toast command says when it changes the notices of all addons", {
  savedVariables = saved({ Raid = { toast = styled() }, Other = {} }, "Raid"),
}, function(ctx)
  local said, print = {}, _G.DEFAULT_CHAT_FRAME.AddMessage
  _G.DEFAULT_CHAT_FRAME.AddMessage = function(self, text, ...) said[#said + 1] = tostring(text); return print(self, text, ...) end
  ownGroup(ctx)
  ctx.slash("/ddt set appearance.toast.scale 120")
  ctx.ok(table.concat(said, "\n"):find("appearance.toast.scale = 120", 1, true), "own group")
  ctx.ok(not table.concat(said, "\n"):find("All compatible", 1, true), "no word about other addons")
  ctx.ns.db:SetProfile("Other")
  ctx.slash("/ddt set appearance.toast.scale 120")
  ctx.ok(table.concat(said, "\n"):find("All compatible addons use this value for their notices.", 1, true), table.concat(said, "\n"))
end)

-- covers: Toast positioning and appearance
ct.test("the size commands reach from 25 to 250 percent", function(ctx)
  local ns = ctx.ns
  for _, size in ipairs({ 25, 250 }) do
    ctx.slash("/ddt set appearance.toast.scale " .. size)
    near(ctx, ns.Toast.Notices().Look().scale, size / 100, "toast")
    ctx.slash("/ddt set appearance.explanation.scale " .. size)
    ctx.ok(ns.InfoBubble.ShowSample({ tier = "info", name = "Frostbolt", reason = "x" }, nil, "Sample"))
    near(ctx, _G.DontDoThatExplanation:GetScale(), size / 100, "explanation")
    ns.InfoBubble.Dismiss()
  end
  for _, size in ipairs({ 24, 251 }) do
    ctx.slash("/ddt set appearance.toast.scale " .. size)
    near(ctx, ns.Toast.Notices().Look().scale, 2.5, "refused " .. size)
  end
end)
