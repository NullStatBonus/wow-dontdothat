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
    NewFormPage=function(page) if page.id=="warnings" then rec.warnings=page end; page.render=function() return 1 end; return page end,
    NewTabbedPage=function(page) rec[page.id]=page; return page end,
    NewSettingsLauncher=function(_,o)
      rec.launches=rec.launches+1
      if unavailable then return nil,"unavailable" end
      rec.launch=o
      return {}
    end,
  }
  ns.Options.ClassLedger=function() return function() end end
  ns.Demo = ns.Demo or {Samples=function() return {skip={name="A"},defer={name="B"}} end,Interrupt=function() end}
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
  truthy(root.args.advanced.args.scope.name:find("share one settings profile", 1, true), "Advanced explains where settings are kept")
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
  eq(rec.host.closeStyle,nil,"an older library refuses a close style it does not know")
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

test("a library without the shared tabs keeps the toast's own size and opacity",function()
  local ns=fresh({})
  local rec=stubShared(ns)
  local set
  ns.Toast={Percent=function(field) return field=="scale" and 150 or 100 end,SetPercent=function(field,v) set={field,v} end}
  truthy(ns.Options.Register({}))
  local found={}
  for _,item in ipairs(rec.warnings.items) do if item.title then found[item.title]=item end end
  eq(found.Size.get(),150); truthy(found["Background opacity"] and found["Text opacity"])
  found.Size.set(80)
  eq(set,{"scale",80})
  truthy(found.Size.visible())
  ns.db.profile.alert={style="warning"}
  falsy(found.Size.visible(),"the large warning has no size")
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

test("notices tab: the style choice keeps the old toast settings and has no look settings of its own", function()
  local ns = fresh({ toast = { bgAlpha = 40, textAlpha = 80, scale = 150 } })
  local w = ns.Options.Warnings().args
  eq(w.style.get(), "toast")
  for _, key in ipairs({ "toastBg", "toastText", "toastScale", "move", "resetPosition", "preview" }) do eq(w[key], nil, key) end
  w.style.set(nil, "warning")
  eq(ns.db.profile.alert.style, "warning")
  eq(ns.db.profile.toast, { bgAlpha = 40, textAlpha = 80, scale = 150 }, "the old look is kept")
end)

test("every page has a help line of at most 100 characters", function()
  local ns = fresh({})
  local rec = stubShared(ns)
  truthy(ns.Options.Register({}))
  truthy(ns.Options.Open("home"))
  local seen = 0
  for _, page in ipairs(rec.host.pages) do
    if page.id ~= "profiles" then
      seen = seen + 1
      truthy(type(page.help) == "string" and #page.help <= 100, page.id .. ": " .. tostring(page.help))
    end
  end
  eq(seen, 6)
end)

-- The number of sentences: a period, question mark or exclamation mark before a space, a line break or the end.
local function sentences(text)
  text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
  return select(2, (text .. " "):gsub("[.?!]+[\"')]*%s+", ""))
end

test("settings standard: Home and Tuning explain each row in one sentence and each section in two at most", function()
  local ns = fresh({})
  eq(sentences(ns.Options.Home().args.intro.name), 1)
  truthy(#ns.Options.Home().args.intro.name <= 100)
  ns.Context = { Profile = function() return { class = "WARRIOR", rules = {} } end }
  for _, worth in ipairs({ false, 0, 1010000 }) do
    ns.Savings = worth and { Worth = function() return worth end } or nil
    ns.Options.Rebuild()
    local seen = 0
    for key, item in pairs(ns.Options.Tuning().args) do
      if (item.type == "toggle" or item.type == "select") and item.desc then
        local desc = type(item.desc) == "function" and item.desc() or item.desc
        seen = seen + 1
        eq(sentences(desc), 1, key .. ": " .. desc)
      end
    end
    eq(seen, 8)
  end
  truthy(sentences(ns.Options.Advanced().args.scope.name) <= 2)
  truthy(sentences(ns.Options.Debug().args.recordingHelp.name) <= 2)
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

test("explanations tab: the look uses shared units and keeps the saved percentages", function()
  local ns = fresh({ explanation = { bgAlpha = 40, textAlpha = 80, scale = 150, color = { .1, .2, .3 } } })
  ns.Style = { Background = function(name) return ns.db.profile[name].color or "theme" end }
  local look = ns.Options.ExplanationLook()
  eq({ look.get("opacity"), look.get("textOpacity"), look.get("scale") }, { .4, .8, 1.5 })
  eq(look.get("color"), { .1, .2, .3 })
  truthy(look.set("scale", 1.25)); truthy(look.set("color", { 1, 0, 0 }))
  eq(ns.db.profile.explanation, { bgAlpha = 40, textAlpha = 80, scale = 125, color = { 1, 0, 0 } })
  look.defaults()
  eq(ns.db.profile.explanation, { bgAlpha = 100, textAlpha = 100, scale = 100 })
  eq(look.get("color"), "theme", "no color of its own")
  ns = fresh({})
  eq(ns.Options.ExplanationLook().get("scale"), 1)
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
