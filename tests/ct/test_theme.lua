local ct = ...

-- The theme of the settings and of the explanation. Apart from test_notices.lua: ct test stops a file after 300 seconds on one client.
local KEY = "Tester - Realm"
local function saved(profiles, using) return { DontDoThatDB = { profileKeys = { [KEY] = using }, profiles = profiles } } end
local function near(ctx, got, want, note) ctx.ok(type(got) == "number" and math.abs(got - want) < .001, note .. ": " .. tostring(got)) end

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

-- covers: Questions follow the theme
ct.test("purchase, trainer and sample questions take the chosen theme, also after a theme or profile change", {
  savedVariables = saved({ Raid = {}, Other = { theme = "frostguard" } }, "Raid"),
}, function(ctx)
  local ns = ctx.ns
  local pop, themes = ns.ConfirmPopup, ns.Style.Themes()
  local function nothing() end
  local BLACK, FROST = { 0, 0, 0 }, { 0x2e / 255, 0x34 / 255, 0x40 / 255 }
  local lib, fills = ns.LTTProvider(17), {}
  local make = lib.NewPanel
  lib.NewPanel = function(...)
    local frame, layers = make(...)
    if frame then fills[frame] = layers.fill end
    return frame, layers
  end
  local function drawn(view, rgb, note)
    ctx.ok(view.frame:IsShown(), note .. " shown")
    local fill = view.surface and view.surface.fill or fills[view.frame]
    for i = 1, 3 do near(ctx, fill.calls.SetColorTexture[i], rgb[i], note .. " color " .. i) end
  end
  local function all(rgb, note)
    ctx.ok(pop.Show("Buy it?", nothing, nothing, nil, { title = "Frost Nova" })); ctx.advance(1)
    drawn(pop.trainer, rgb, note .. " trainer"); pop.Close()
    ctx.ok(pop.Show("Buy it?", nothing, nothing, nothing)); ctx.advance(1)
    drawn(pop.item, rgb, note .. " vendor")
    pop.item.buttons[2]:Click(); ctx.advance(1)
    drawn(pop.review, rgb, note .. " exception"); pop.Close()
    ns.Demo.Preview("prompt"); ctx.advance(1)
    drawn(ns.Demo.question, rgb, note .. " sample"); ns.Demo.End()
  end
  all(BLACK, "Black")
  ctx.ok(pop.Show("Buy it?", nothing, nothing, nil, { title = "Frost Nova" }))
  ctx.ok(themes.Select("frostguard")); ctx.advance(1)
  drawn(pop.trainer, FROST, "open while the theme changes"); pop.Close()
  ctx.ok(themes.Select("black")); ctx.advance(1)
  all(BLACK, "Black again")
  ns.db:SetProfile("Other"); ctx.advance(1)
  all(FROST, "the other profile")
  lib.NewPanel = make
end)
