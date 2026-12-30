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
ct.test("a muted addon shows no toast, no banner and no sound", function(ctx)
  local ns = ctx.ns
  local handle = assert(ns.LTTProvider(21).NoticeSettings("DDT test settings", { saved = {} }))
  ctx.ok(handle.SetAddon("DontDoThat", { muted = true }))
  local plays, banners = 0, 0
  _G.PlaySound = function() plays = plays + 1; return true end
  ns.AlertBanner.Show = function() banners = banners + 1; return true end
  local events, observer = watch(ctx)
  ctx.ok(ns.Alert.Trigger(v, "one", ns.Prompt.AlertSettings()))
  ctx.advance(.1)
  ctx.eq(names(events), "muted:save_gold")
  ctx.eq(plays, 0); ctx.eq(banners, 0)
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
  ctx.eq(ctx.ns.db.profile.alert.style, "toast")
  local events, observer = watch(ctx)
  ctx.ok(ctx.ns.Alert.Trigger(v, "one", ctx.ns.Prompt.AlertSettings()))
  ctx.advance(.1)
  ctx.eq(names(events), "shown:save_gold")
  observer.Release()
end)

-- covers: Warning style upgrade marker
ct.test("a player who chose the center warning keeps it, with its sound and no notice", {
  savedVariables = saved({ Raid = { alert = { style = "warning" } } }, "Raid"),
}, function(ctx)
  local ns = ctx.ns
  local plays, banners, show = 0, 0, ns.AlertBanner.Show
  _G.PlaySound = function() plays = plays + 1; return true end
  ns.AlertBanner.Show = function(...) banners = banners + 1; return show(...) end
  local events, observer = watch(ctx)
  ctx.ok(ns.Alert.Trigger(v, "one", ns.Prompt.AlertSettings()))
  ctx.advance(.1)
  ctx.eq(names(events), ""); ctx.eq(banners, 1); ctx.eq(plays, 1)
  observer.Release()
  ctx.reload()
  ctx.eq(ctx.ns.db.profile.alert.style, "warning", "kept after a reload")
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
  savedVariables = saved({ Raid = { toast = styled() }, Other = {} }, "Raid"),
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
  savedVariables = saved({ Raid = { toast = styled() }, Other = {} }, "Raid"),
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

-- covers: Settings landmarks
ct.test("an existing player keeps black, and a chosen theme for each profile", {
  savedVariables = saved({ Raid = {}, Other = {} }, "Raid"),
}, function(ctx)
  local ns = ctx.ns
  local themes = assert(ns.Style.Themes())
  ctx.eq(themes.Selected(), "black"); ctx.eq(themes.Joined(), false, "the shared theme is off")
  ctx.eq(themes.choices[1].title, "Classic", "no library name")
  for _, id in ipairs({ "theme", "notices", "warnings" }) do ctx.ok(ns.Options.Open(id), id) end
  ctx.ok(themes.Select("frostguard")); ctx.ok(themes.SetLook({ scale = 1.2, opacity = .7 }))
  ctx.advance(1)
  local painted, refresh = 0, ns.InfoBubble.RefreshAppearance
  ns.InfoBubble.RefreshAppearance = function() painted = painted + 1; return refresh() end
  ns.db:SetProfile("Other")
  ctx.advance(1)
  ctx.ok(painted > 0, "open windows take the other profile's theme")
  ns.InfoBubble.RefreshAppearance = refresh
  ctx.eq(themes.Selected(), "black", "the other profile"); ctx.eq(themes.Look().scale, nil)
  ns.db:SetProfile("Raid")
  ctx.reload()
  themes = ctx.ns.Style.Themes()
  ctx.eq(themes.Selected(), "frostguard"); near(ctx, themes.Look().scale, 1.2, "size"); near(ctx, themes.Look().opacity, .7, "opacity")
  ctx.ns.Settings.ResetAll(); ctx.ns.Style.RefreshTheme()
  ctx.reload()
  ctx.eq(ctx.ns.Style.Themes().Selected(), "classic", "a reset gives the new look and stays"); ctx.eq(ctx.ns.Style.Themes().Look().scale, nil)
end)

-- covers: Settings landmarks
ct.test("the explanation takes theme colors but keeps its own size and opacity", function(ctx)
  local ns = ctx.ns
  local themes, lib, style = ns.Style.Themes(), ns.LTTProvider(17), nil
  ctx.ok(themes.SetLook({ scale = 1.4, opacity = .5 }))
  local cfg = ns.db.profile.explanation
  cfg.scale, cfg.bgAlpha, cfg.textAlpha = 80, 40, 60
  local make = lib.NewPanel
  lib.NewPanel = function(parent, rgb, s) style = s; return make(parent, rgb, s) end
  ctx.ok(ns.InfoBubble.ShowSample({ tier = "info", name = "Frostbolt", reason = "x" }, nil, "Sample"))
  lib.NewPanel = make
  ctx.ok(style, "themed"); ctx.eq(style.look, nil, "no look of the Theme tab")
  local pin = _G.DontDoThatExplanation
  local fill = pin.layers.fill
  -- What is drawn on the sample that stays open: the color of the fill, and the explanation's own size and opacity.
  local function drawn(rgb, note)
    ctx.ok(pin:IsShown() and pin.layers.fill == fill and fill:IsShown(), note .. " same sample")
    for i = 1, 3 do near(ctx, fill.calls.SetColorTexture[i], rgb[i], note .. " color " .. i) end
    near(ctx, fill:GetAlpha(), .4, note .. " background opacity")
    near(ctx, pin.status.frame:GetAlpha(), .6, note .. " text opacity")
    near(ctx, pin:GetScale(), .8, note .. " own size")
  end
  drawn({ .055, .059, .067 }, "Classic")
  ctx.ok(themes.Select("frostguard")); ctx.advance(1)
  drawn({ 0x2e / 255, 0x34 / 255, 0x40 / 255 }, "Frostguard")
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

-- covers: Opaque Settings background
ct.test("a new player starts with Classic at 100%, also in the explanation", function(ctx)
  local ns = ctx.ns
  local themes, look = ns.Style.Themes(), ns.Options.ExplanationLook()
  ctx.eq(themes.Selected(), "classic"); ctx.eq(themes.Look().scale, nil); ctx.eq(themes.Look().opacity, nil)
  ctx.eq(ns.db.profile.explanation.color, nil)
  ctx.same({ look.get("scale"), look.get("opacity"), look.get("textOpacity") }, { 1, 1, 1 })
  near(ctx, look.get("color")[1], .055, "the theme's color")
  ctx.ok(themes.Select("black")); ctx.advance(1)
  ctx.eq(look.get("color")[1], 0, "follows the theme")
  ctx.ok(themes.Select("classic"))
  ctx.reload()
  ctx.eq(ctx.ns.Style.Themes().Selected(), "classic", "not taken for an old player later")
  ctx.eq(ctx.ns.db.profile.explanation.color, nil)
end)

-- covers: Opaque Settings background
ct.test("an existing player keeps the black windows and explanation, and a new or reset profile starts with Classic", {
  savedVariables = saved({}, "Default"),
}, function(ctx)
  local ns = ctx.ns
  ctx.eq(ns.Style.Themes().Selected(), "black"); ctx.same(ns.db.profile.explanation.color, { 0, 0, 0 })
  ctx.reload(); ns = ctx.ns
  ctx.eq(ns.Style.Themes().Selected(), "black", "kept"); ctx.same(ns.db.profile.explanation.color, { 0, 0, 0 })
  ns.db:SetProfile("Fresh")
  ctx.eq(ns.Style.Themes().Selected(), "classic", "a new profile"); ctx.eq(ns.db.profile.explanation.color, nil)
  ns.db:SetProfile("Default")
  ns.db:ResetProfile()
  ctx.reload(); ns = ctx.ns
  ctx.eq(ns.Style.Themes().Selected(), "classic", "a reset stays"); ctx.eq(ns.db.profile.explanation.color, nil)
end)

-- covers: Opaque Settings background
ct.test("the theme of all compatible addons reaches this addon before its settings open", function(ctx)
  local ns, look, id = ctx.ns, {}, "classic"
  local other = assert(ns.LTTProvider(21).NewThemes({ id = "Other addon", saved = {}, look = function() return look end,
    get = function() return id end, set = function(v) id = v; return true end }))
  ctx.ok(other.SelectShared("frostguard"))
  ctx.advance(1)
  ctx.ok(ns.db.sv.sharedTheme, "joined at login")
  ctx.eq(ns.Style.Themes().Selected(), "frostguard", "a new player follows it")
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
