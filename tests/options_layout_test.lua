package.path = "./tests/?.lua;" .. package.path
local H = require("harness")

-- Settings landmarks, the game's Settings window registration and the Appearance tabs.

local function fresh(profile)
  local ns = { version = "0.1.0" }
  for _, f in ipairs({ "UI/Helpers.lua", "Data/Sounds.lua", "Data/SpellData.lua", "Data/RuleSpells.lua", "Data/SkipRevisions.lua", "Data/TalentData.lua", "Model/SpellData.lua", "Rules/Schema.lua", "Rules/Engine.lua",
    "Rules/Data/Hunter.lua", "Rules/Data/Warrior.lua", "Rules/Data/Mage.lua", "Data/TrainerPrices.lua",
    "Model/Ledger.lua", "Model/Savings.lua", "Model/Milestones.lua", "Model/Settings.lua", "Model/SkipRevision.lua", "Model/ItemCategory.lua", "Options/Options.lua" }) do
    H.load("DontDoThat/" .. f, ns)
  end
  ns.db = { profile = profile or {} }
  return ns
end

local function stubShared(ns, unavailable)
  local rec = {tables={},notified={},windows=0,launches=0}
  local registry = {
    Register=function(name,source)
      if rec.tables[name] and rec.tables[name]~=source then return false end
      rec.tables[name]=source
      return true
    end,
    Notify=function(name) rec.notified[#rec.notified+1]=name;return true end,
  }
  local lib = {
    NewSettingsRegistry=function() return registry end,
    NewSettingsWindow=function(host)
      truthy(host.native)
      rec.windows=rec.windows+1
      rec.scope=host.scope
      rec.host=host
      return {Open=function(id) rec.selected=id; return true end}
    end,
    NewProfilesPage=function() return {id="profiles"} end,
    NewTabbedPage=function(page) rec.appearance=page; return page end,
    NewSettingsLauncher=function(_,o)
      rec.launches=rec.launches+1
      if unavailable then return nil,"unavailable" end
      rec.launch=o
      return {}
    end,
  }
  ns.Options.ClassLedger=function() return function() end end
  ns.LTTProvider=function() return lib end
  return rec
end

local function sortedArgs(group)
  local list = {}
  -- The test-settings banner (an inline group at order 0, shown only while the mode is on) is not page content.
  for key, w in pairs(group.args or {}) do if key ~= "testBanner" then list[#list + 1] = { key = key, w = w } end end
  table.sort(list, function(a, b) return a.w.order < b.w.order end)
  return list
end

-- Any class group (the large tree) anywhere under a group.
local function hasClassTree(group)
  for key, child in pairs(group.args or {}) do
    if key == "HUNTER" or key == "WARRIOR" or key == "MAGE" then return true end
    if child.type == "group" and hasClassTree(child) then return true end
  end
  return false
end

test("the six landmarks are in order, and Appearance has Warnings, Explanations and Sound tabs", function()
  local ns = fresh({})
  local root = ns.Options.Root()
  local order = {}
  for _, entry in ipairs(sortedArgs(root)) do if entry.w.type == "group" then order[#order + 1] = entry.key end end
  eq(order, { "home", "watch", "progress", "appearance", "advanced", "about" })
  local appearance = root.args.appearance
  eq(appearance.childGroups, "tab")
  local tabs = {}
  for _, entry in ipairs(sortedArgs(appearance)) do if entry.w.type == "group" then tabs[#tabs + 1] = entry.key end end
  eq(tabs, { "warnings", "explanations", "sound" })
  local advanced = {}
  for _, entry in ipairs(sortedArgs(root.args.advanced)) do if entry.w.type == "group" then advanced[#advanced + 1] = entry.key end end
  eq(advanced, { "tuning", "classes", "debug" })
  truthy(hasClassTree(root.args.advanced), "the /ddt window keeps the class tree")
  truthy(root.args.advanced.args.scope.name:find("shared by your whole account", 1, true), "Advanced explains where settings are kept")
end)

test("every page and tab states its purpose first, with nonnegative orders", function()
  local ns = fresh({})
  local function check(group, path)
    local list = sortedArgs(group)
    for _, entry in ipairs(list) do truthy(entry.w.order >= 0, path .. "." .. entry.key .. " has a negative order") end
    if group.args.intro then
      local first
      for _, entry in ipairs(list) do if entry.key ~= "title" and entry.key ~= "testBanner" then first = entry.key; break end end
      eq(first, "intro", path .. " starts with its introduction")
    end
    for key, child in pairs(group.args) do
      if child.type == "group" and not path:find("classes", 1, true) then check(child, path .. "." .. key) end
    end
  end
  local root = ns.Options.Root()
  for _, key in ipairs({ "home", "watch", "progress", "appearance", "advanced" }) do
    truthy(root.args[key].args.intro, key .. " has an introduction")
    check(root.args[key], key)
  end
  for _, tab in ipairs({ "warnings", "explanations", "sound" }) do truthy(root.args.appearance.args[tab].args.intro, tab .. " tab has an introduction") end
  local about = sortedArgs(root.args.about)
  eq(about[1].key, "title"); eq(about[2].key, "version"); eq(about[3].key, "purpose")
  eq(about[1].w.fontSize, "large")
  truthy(about[2].w.name:find("|cff9d9d9d", 1, true), "the version is muted")
end)

test("about lists each command on its own row, log as the report command", function()
  local ns = fresh({})
  local about = ns.Options.About().args
  local rows = {}
  for key, w in pairs(about) do if type(w.name) == "string" and w.name:find("/ddt ", 1, true) then rows[#rows + 1] = w.name end end
  truthy(#rows >= 6, "one row per command")
  local joined = table.concat(rows, "\n")
  truthy(joined:find("/ddt log", 1, true))
  for _, row in ipairs(rows) do
    if row:find("/ddt export", 1, true) then falsy(row:find("\226\128\162", 1, true), "export is only a note, not a command row") end
  end
end)

test("slash command opens Home even when Game Settings registration is unavailable",function()
  local ns = fresh({})
  local rec = stubShared(ns,true)
  local addon={}
  truthy(ns.Options.Register(addon))
  truthy(addon:OpenOptions())
  eq(rec.selected,"home")
  eq(rec.windows,1)
end)

test("Profiles failure at login keeps Home and all launcher targets",function()
  for _,factory in ipairs({false,function() error("provider unavailable") end}) do
    local ns=fresh({})
    local rec=stubShared(ns)
    local ui=ns.LTTProvider()
    ui.NewProfilesPage=factory or nil
    local make=ui.NewSettingsWindow
    ui.NewSettingsWindow=function(host)
      for _,page in ipairs(host.pages) do
        if page.id=="profiles" then rec.placeholder=page.title end
      end
      return make(host)
    end
    truthy(ns.Options.Register({}))
    truthy(ns.Options.Open("home"))
    eq(rec.placeholder,"Profiles")
    eq(#rec.launch.categories,7)
    eq(rec.windows,1)
  end
end)

test("Settings labels the active profile independently of chat", function()
  local ns = fresh()
  H.load("DontDoThat/Model/TestSettings.lua", ns)
  local name = "Default"
  ns.db.GetCurrentProfile = function() return name end
  local rec = stubShared(ns)
  truthy(ns.Options.Register({}))
  eq(rec.host.formLayout,{headings="rule",actions="flow",maxWidth=600})
  eq(rec.host.personalProfiles,true)
  eq(rec.scope(), "Profile: Default")
  name = nil
  eq(rec.scope(), "Profile: Unavailable")
  name = "a|cffff0000b"
  eq(rec.scope(), "Profile: a||cffff0000b")
  eq(ns.TestSettings.Line("login",ns.db), "Profile in use: a||cffff0000b (your own).")
  ns.L["Profile: %s"] = "Profil %s"
  local window = ns.Options.Window()
  local captions = {}
  window.Refresh = function() captions[#captions+1] = rec.scope() end
  name = ns.TestSettings.PROFILE
  ns.Options.Refresh(true)
  name = "Raid"
  ns.Options.Refresh(true)
  eq(captions, {"Test settings", "Profil Raid"})
  window.form = {} -- An open form already subscribes to the registry.
  ns.Options.Refresh(true)
  eq(#captions, 2)
end)

test("root and six children only launch the single settings window",function()
  local ns=fresh({})
  local rec=stubShared(ns)
  truthy(ns.Options.Register({}))
  local titles={"Don't Do That","What to watch","Progress","Appearance","Advanced","Profiles","About"}
  local keys={"parent","watch","progress","appearance","advanced","profiles","about"}
  eq(#rec.launch.categories,#keys)
  for i,c in ipairs(rec.launch.categories) do
    eq(c.title,titles[i])
    eq(c.key,"DontDoThat_"..keys[i])
    local args=rec.tables[c.key].args
    eq(next(args),"open")
    eq(next(args,"open"),nil)
    args.open.func()
    eq(rec.selected,c.id)
    truthy(rec.launch.open(c.id))
    eq(rec.selected,c.id)
  end
  eq(rec.windows,1)
end)

test("the advanced launcher preserves all deep links without a second tree",function()
  local ns=fresh({})
  local rec=stubShared(ns)
  ns.Options.Register({})
  for key in pairs(ns.Options.PATHS) do
    truthy(ns.Options.Open(key))
    eq(rec.selected,ns.Options.PATHS[key][1])
    if rec.selected=="appearance" then eq(rec.appearance.get(),ns.Options.PATHS[key][2] or "warnings") end
  end
  truthy(ns.Options.Open("unknown"))
  eq(rec.selected,"home")
end)

test("registry factories refresh and launchers register once",function()
  local ns=fresh({})
  local rec=stubShared(ns)
  truthy(ns.Options.Register({}))
  truthy(ns.Options.Register({}))
  eq(rec.launches,1)
  local old=rec.tables.DontDoThat()
  truthy(ns.Options.Rebuild())
  truthy(old~=rec.tables.DontDoThat())
  eq(#rec.notified,8)
  for _,name in ipairs(rec.notified) do truthy(rec.tables[name]) end
end)

test("warnings tab: toast controls hide under Warning and keep their values", function()
  local ns = fresh({ toast = { bgAlpha = 40, textAlpha = 80, scale = 150 } })
  local calls = {}
  ns.Demo = { Preview = function(kind) calls[#calls + 1] = "preview " .. kind end }
  ns.Toast = { StartMove = function() calls[#calls + 1] = "move" end, ResetPosition = function() calls[#calls + 1] = "reset" end,
    Refresh = function() calls[#calls + 1] = "refresh" end }
  local w = ns.Options.Warnings().args
  eq(w.style.get(), "toast")
  for _, key in ipairs({ "toastBg", "toastText", "toastScale", "move", "resetPosition" }) do falsy(w[key].hidden(), key .. " shown for Toast") end
  truthy(w.warningLook.hidden())
  eq(w.toastBg.get(), 40); eq(w.toastText.get(), 80); eq(w.toastScale.get(), 150)
  eq({ w.toastBg.min, w.toastBg.max, w.toastScale.min, w.toastScale.max }, { 0, 100, 50, 200 })
  w.toastBg.set(nil, 0)
  eq(ns.db.profile.toast.bgAlpha, 0)
  w.preview.func(); w.move.func(); w.resetPosition.func()
  eq(calls, { "refresh", "preview toast", "move", "reset" })
  eq(ns.db.profile.toast, { bgAlpha = 0, textAlpha = 80, scale = 150 }, "Reset position changes no saved value here")
  w.style.set(nil, "warning")
  eq(ns.db.profile.alert.style, "warning")
  for _, key in ipairs({ "toastBg", "toastText", "toastScale", "move", "resetPosition" }) do truthy(w[key].hidden(), key .. " hidden for Warning") end
  falsy(w.warningLook.hidden(), "Warning explains why")
  falsy(w.preview.hidden, "preview stays")
  calls = {}
  w.preview.func()
  eq(calls, { "preview warning" })
  w.style.set(nil, "toast")
  eq(w.toastText.get(), 80, "values survive the switch")
end)

test("warnings tab: chat record toggle, disabled only when the addon is off", function()
  local ns = fresh({ alerts = false })
  local w = ns.Options.Warnings().args
  truthy(w.chat.get())
  falsy(w.chat.disabled(), "not tied to the warning sound switch")
  truthy(w.messagesOff.hidden(), "sound off does not mute visuals")
  ns.db.profile.alert = {banner=false}
  falsy(w.messagesOff.hidden(), "explains that messages are off")
  w.chat.set(nil, false)
  eq(ns.db.profile.alert.chat, false)
  ns.db.profile.enabled = false
  truthy(w.chat.disabled())
  ns.db.profile.enabled, ns.db.profile.alert.banner = true, true
  truthy(w.messagesOff.hidden())
end)

test("explanations tab: three sliders for the pinned explanation and a preview", function()
  local ns = fresh({})
  local previewed
  ns.Demo = { Preview = function(kind) previewed = kind end }
  local e = ns.Options.Explanations().args
  eq(e.explanationBg.get(), 100); eq(e.explanationText.get(), 100); eq(e.explanationScale.get(), 100)
  e.explanationScale.set(nil, 125)
  eq(ns.db.profile.explanation.scale, 125)
  e.preview.func()
  eq(previewed, "explanation")
  eq(e.move, nil, "a pinned explanation stays by its mark, so it has no Move")
end)

test("appearance buttons are safe when their screens are not loaded", function()
  local ns = fresh({})
  local w, e = ns.Options.Warnings().args, ns.Options.Explanations().args
  w.preview.func(); w.move.func(); w.resetPosition.func(); w.toastScale.set(nil, 120); e.preview.func()
  eq(ns.db.profile.toast.scale, 120)
end)

test("controls use compact widths; text and checkboxes use the full row", function()
  local ns = fresh({})
  local function check(group, path)
    for key, w in pairs(group.args or {}) do
      if w.type == "group" then check(w, path .. "." .. key)
      elseif w.type == "range" or (w.type == "select" and w.style ~= "radio") then
        truthy(w.width ~= "full", path .. "." .. key .. " is a full-width " .. w.type)
      elseif w.type == "description" or w.type == "toggle" then
        eq(w.width, "full", path .. "." .. key)
      end
    end
  end
  local root = ns.Options.Root()
  for _, key in ipairs({ "home", "appearance", "advanced" }) do
    local g = root.args[key]
    if key == "advanced" then g = { args = { tuning = g.args.tuning, debug = g.args.debug } } end
    check(g, key)
  end
end)
