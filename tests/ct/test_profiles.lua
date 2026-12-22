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
  for _, e in ipairs(ctx.ns.Log.Entries()) do if e.msg:sub(-#msg) == msg then return true end end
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

ct.test("Copy from keeps debug recording on and omits the source", saved, function(ctx)
  record(ctx)
  ctx.ns.db:CopyProfile("a|cffff0000b")
  ctx.eq(ctx.ns.db.profile.minPrice, 555, "the settings are copied")
  recording(ctx, true)
  ctx.ok(logged(ctx, "profile copied"), "private name omitted")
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

ct.test("the debug report removes names containing literal bars", saved, function(ctx)
  ctx.ns.db:SetProfile("a|cffff0000b")
  local src = ctx.ns.Export.sourceProvider(); src.env = {}; src.probe = nil
  ctx.ok(not ctx.ns.Export.Build(src):find("cffff0000b", 1, true), "report")
end)

local raw = "a|cffff0000b"
local function pick(control, name)
  control.buttons[1]:Click()
  for _, b in ipairs(control.menu.buttons) do
    if b:IsShown() and b.title:GetText():find(name,1,true) then b:Click(); return end
  end
  error("Missing choice "..name)
end

-- covers: Shared profile management
ct.test("shared profiles use one prompt and one raw operation across launchers", saved, function(ctx)
  local ns, db = ctx.ns, ctx.ns.db
  local writes,prompts = 0,0
  for _, method in ipairs({"SetProfile","ResetProfile","CopyProfile","DeleteProfile"}) do
    local original = db[method]
    db[method] = function(...) writes=writes+1; return original(...) end
  end
  db.char.ledger.saved, db.char.allowedItems[123] = 321, {name="Bag"}
  db.char.milestoneOverride = 40
  ctx.slash("/ddt settings profiles")
  local w = ns.Options.Window()
  local p = w.profiles
  ctx.ok(p and not w.pane)
  ns.Options.Open("home")
  ns.Options.PanelTables().DontDoThat_profiles.args.open.func()
  ctx.eq(w.id,"profiles")
  ns.Options.Open("home")
  ctx.slash("/dontdothat settings profiles")
  ctx.eq(w.id,"profiles")
  ctx.eq(w.profiles,p)
  local function sidebar(frame)
    for _, child in ipairs({frame:GetChildren()}) do
      if child.title and child.title.GetText and child.title:GetText()=="Profiles" then
        child:Click()
        return true
      end
      if sidebar(child) then return true end
    end
  end
  ns.Options.Open("home")
  ctx.ok(sidebar(w.frame),"Profiles sidebar link")
  ctx.eq(w.id,"profiles")
  ns.Options.Open("about")
  local alt = IsAltKeyDown
  IsAltKeyDown = function() return true end
  w.frame:GetScript("OnKeyDown")(w.frame,"UP")
  IsAltKeyDown = alt
  ctx.eq(w.id,"profiles")
  ns.Options.Open("home")
  w.frame:SetSize(340,420)
  w.Refresh()
  pick(w.picker,"Profiles")
  ctx.eq(w.id,"profiles")
  ctx.ok(not w.pane)
  local q = p.question
  local ask = q.Open
  q.Open = function(...) prompts=prompts+1; return ask(...) end
  local function accept(n)
    ctx.ok(q.frame:IsShown())
    ctx.eq(prompts,n)
    ctx.eq(writes,n-1)
    q.confirm:Click()
    q.confirm:Click()
    ctx.eq(writes,n)
  end
  pick(p.copy,"a||cffff0000b")
  accept(1)
  ctx.eq(db.profile.minPrice,555)
  ctx.eq(db.sv.profiles[raw].minPrice,555)
  p.reset.buttons[1]:Click()
  accept(2)
  ctx.ok(db.profile.minPrice~=555)
  pick(p.delete,"a||cffff0000b")
  accept(3)
  ctx.eq(db.sv.profiles[raw],nil)
  p.switch.buttons[1]:Click()
  accept(4)
  ctx.eq(db:GetCurrentProfile(),db.keys.char)
  ctx.eq(p.rows[1].title:GetText(),"Tester - Realm","personal profile label")
  pick(p.existing,"Raid")
  accept(5)
  ctx.eq(db:GetCurrentProfile(),"Raid")
  ctx.eq(p.rows[1].title:GetText(),"Raid","named profile label")
  p.input:SetText("  Trial  ")
  p.create.buttons[1]:Click()
  ctx.eq(db:GetCurrentProfile(),"Trial")
  ctx.eq(writes,6)
  ctx.eq(prompts,5)
  ctx.ok(not LibStub("AceConfigDialog-3.0",true))
  w.Close()
  ctx.reload()
  db = ctx.ns.db
  ctx.eq(db:GetCurrentProfile(),"Trial")
  ctx.eq(db.char.ledger.saved,321)
  ctx.eq(db.char.allowedItems[123].name,"Bag")
  ctx.eq(db.char.milestoneOverride,40)
end)

-- covers: Shared profile management
ct.test("shared profiles discard cancelled and stale changes and retain Home restore",saved,function(ctx)
  local ns, db = ctx.ns, ctx.ns.db
  local writes = 0
  local apply = ns.Options.ApplyProfile
  ns.Options.ApplyProfile = function(...) writes=writes+1; return apply(...) end
  ns.Options.Open("profiles")
  local w = ns.Options.Window()
  local p, q = w.profiles, w.profiles.question
  local function reset()
    p.reset.buttons[1]:Click()
    ctx.ok(q.frame:IsShown())
  end
  reset()
  q.cancel:Click()
  reset()
  q.frame:GetScript("OnKeyDown")(q.frame,"ESCAPE")
  reset()
  w.Close()
  q.confirm:Click()
  ns.Options.Open("profiles")
  p.input:SetFocus()
  ns.Options.Open("home")
  ctx.ok(not p.input:HasFocus())
  ns.Options.Open("profiles")
  reset()
  ns.Options.Open("home")
  q.confirm:Click()
  ns.Options.Open("profiles")
  pick(p.delete,"a||cffff0000b")
  db.sv.profileKeys["Other - Realm"] = raw
  q.confirm:Click()
  ctx.eq(db.sv.profiles[raw].minPrice,555)
  q.cancel:Click()
  w.Refresh()
  reset()
  ns.db = setmetatable({}, {__index=db})
  q.confirm:Click()
  ns.db = db
  w.Refresh()
  reset()
  db:SetProfile("Default")
  q.confirm:Click()
  db:SetProfile("Raid")
  w.Refresh()
  reset()
  ctx.slash("/ddt testsettings on")
  w.Refresh()
  q.confirm:Click()
  ctx.eq(writes,0)
  ctx.ok(not p.groups[1]:IsShown())
  ns.Options.Open("home")
  ns.Options.Home().args.testBanner.args.restore.func()
  ctx.eq(db:GetCurrentProfile(),"Raid")
  ctx.eq(db.profile.minPrice,777)
  w.Close()
end)

-- covers: Shared profile management
ct.test("shared profiles missing API keeps Home available and never opens Ace",function(ctx)
  local ns = ctx.ns
  local lib = ns.LTTProvider(16)
  local factory = lib.NewProfilesPage
  lib.NewProfilesPage = nil
  ctx.ok(ns.Options.Open("home"))
  ctx.eq(ns.Options.Open("profiles"),false)
  ns.Options.PanelTables().DontDoThat_profiles.args.open.func()
  ctx.eq(ns.Options.Window().id,"home")
  ctx.ok(not ns.Options.Window().pane)
  ctx.ok(not LibStub("AceConfigDialog-3.0",true))
  lib.NewProfilesPage = factory
  ctx.ok(ns.Options.Open("profiles"))
  ctx.ok(ns.Options.Window().profiles)
  ns.Options.Window().Close()
end)
