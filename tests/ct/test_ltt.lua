local ct = ...

-- covers: Class spell ledger
ct.test("class ledger keeps decisions inline, scoped and searchable", function(ctx)
  local ns = ctx.ns
  local lib = ns.LTTProvider(15)
  local list, drawer, controls, specs = nil, nil, {}, {}
  local cells={}
  local makeList, makeDrawer, makeControl = lib.NewList, lib.NewDrawer, lib.NewControl
  lib.NewList = function(...) list=assert(makeList(...)); return list end
  lib.NewDrawer = function(...) drawer=assert(makeDrawer(...)); return drawer end
  lib.NewControl = function(parent, item)
    local c=assert(makeControl(parent,item))
    if item.title=="Details" or item.kind=="check" and not item.title then
      cells[parent]=cells[parent] or {}
      cells[parent][item.title=="Details" and "details" or "warn"]=c
    end
    if item.kind=="search" or item.kind=="tabs" then controls[item.kind]=c end
    if item.title then controls[item.title]=c end
    if item.title=="Spec" then specs[#specs+1]=c end
    return c
  end
  ctx.slash("/ddt settings classes")
  local w=ns.Options.Window()
  ctx.ok(list and list.frame:IsVisible() and not w.status,"LTT spell ledger mounted")
  local function choose(name,key)
    local field=controls[name]
    if name=="Spec" then
      local visible=0
      for _,picker in ipairs(specs) do
        if picker.frame:IsVisible() then field=picker; visible=visible+1 end
      end
      ctx.eq(visible,1,"only the active class spec menu is visible")
    end
    field.buttons[1]:Click()
    for _,b in ipairs(field.menu.buttons) do
      if b:IsShown() and b.title:GetText():find(key,1,true) then b:Click(); return end
    end
    error("missing choice "..key)
  end
  local classes=ns.Rules.ListClasses()
  ctx.eq(#classes,9,"every class available")
  for _,id in ipairs(classes) do
    choose("Class",id:sub(1,1)..id:sub(2):lower())
    ctx.ok(list.Anchor() and not w.status, "rows for "..id)
    controls["Class rules"].buttons[1]:Click()
    ctx.ok(drawer.frame:IsVisible(),"rules open for "..id)
    drawer.back:Click()
  end
  choose("Class","Mage")
  local search=controls.search.inputs.value
  local function find(text)
    search:SetText(text)
    search:GetScript("OnTextChanged")(search,true)
  end
  find("Frost Nova")
  local button=list.buttons[1]
  ctx.eq(button.boundRow.name,"Frost Nova","search hit")
  ctx.eq(button.boundRow.ranks,"2, 3, 4","combined ranks")
  ctx.ok(cells[button].warn.frame:IsVisible(),"inline switch")
  cells[button].warn.control:Click()
  ctx.ok(ns.Settings.RulesFor("MAGE").offAbilities[122],"all ranks muted")
  ctx.ok(not ns.Settings.RulesFor("HUNTER").offAbilities[122],"other class unaffected")
  cells[button].details.buttons[1]:Click()
  ctx.ok(drawer.frame:IsVisible(),"reason drawer")
  drawer.back:Click()
  ctx.eq(search:GetText(),"Frost Nova","return keeps search")
  controls["Warnings off only"].buttons[1]:Click()
  cells[button].warn.control:Click()
  ctx.eq(list.Anchor(),nil,"unmuted row leaves filtered list")
  controls["Warnings off only"].buttons[1]:Click()
  controls.tabs.buttons[5]:Click()
  ctx.ok(not cells[button].warn.frame:IsShown(),"worth buying is read only")
  find("no such spell")
  ctx.eq(list.Anchor(),nil,"empty list")
  controls.search.plus:Click()
  ctx.ok(list.Anchor(),"clear search")
  controls.tabs.buttons[2]:Click()
  find("Fire Ward")
  ctx.eq(button.boundRow.name,"Fire Ward","visible button now belongs to a different spell")
  cells[button].warn.control:Click()
  ctx.ok(not ns.Settings.RulesFor("MAGE").offAbilities[122],"recycled row leaves Frost Nova alone")
  ctx.ok(ns.Settings.RulesFor("MAGE").offAbilities[button.boundRow.spell],"current row changed")
  cells[button].warn.control:Click()
  controls.search.plus:Click()
  controls["Spell · grouped"].buttons[1]:Click()
  for _,size in ipairs({{340,270},{580,460},{940,690}}) do
    w.frame:SetSize(unpack(size))
    w.Refresh()
    ctx.ok(not w.status and list.frame:IsVisible(),"resize keeps the ledger")
    ctx.ok(cells[button].warn.frame:IsVisible() and cells[button].details.frame:IsVisible(),"action controls visible")
  end
  controls["Class rules"].buttons[1]:Click()
  ctx.ok(drawer.frame:IsVisible(),"class choices and estimates")
  drawer.back:Click()
  choose("Spec","Fire")
  ctx.ok(ns.Settings.SpecOverride("MAGE",ns.Rules.GetClass("MAGE")),"registered spec override")
  find("Frost Nova")
  cells[button].details.buttons[1]:Click()
  ctx.slash("/ddt testsettings on")
  w.Refresh()
  ctx.ok(not drawer.frame:IsShown(),"profile change discards old detail actions")
  ctx.eq(search:GetText(),"","fresh search for new scope")
  ctx.ok(controls["Restore my settings"].frame:IsVisible(),"temporary profile escape")
  controls["Restore my settings"].buttons[1]:Click()
  ctx.eq(ctx.entry("testsettings"),"off","restored profile")
  w.Select("home")
  ctx.ok(not drawer.frame:IsShown() and not search:HasFocus(),"no stale input")
  w.Close()
  lib.NewList,lib.NewDrawer,lib.NewControl=makeList,makeDrawer,makeControl
end)

-- covers: Settings landmarks
ct.test("Tuning opens from Advanced, direct navigation and chat", function(ctx)
  local ns = ctx.ns
  local ui = ns.LTTProvider(14)
  local create = ui.NewForm
  local field = ui.NewFieldRow
  ui.NewFieldRow = function(parent, options)
    -- Native FontString:SetText rejects the function the offline client accepts.
    assert(options.help == nil or type(options.help) == "string", "unresolved help text")
    return field(parent,options)
  end
  local tabs, revision, groups
  local control, root = ui.NewControl, ns.Options.Root
  ns.Options.Root = function()
    local options = root()
    groups=options.args.advanced.args
    return options
  end
  ns.Options.Rebuild()
  ui.NewControl = function(parent,item)
    local c=assert(control(parent,item))
    if item.kind=="tabs" and item.tabStyle=="underline" then tabs=c end
    return c
  end
  ui.NewForm = function(parent, items, ...)
    local form = assert(create(parent,items,...))
    for i,item in ipairs(items) do
      if item.title=="Which skip list should be used?" then revision=form.rows[i] end
    end
    return form
  end
  ctx.slash("/ddt settings advanced")
  local w = ns.Options.Window()
  ctx.ok(tabs and tabs.frame:IsVisible(),"Advanced has quiet tabs")
  local b=tabs.buttons
  ctx.eq(b[1].title:GetText(),"Tuning")
  ctx.eq(b[2].title:GetText(),"Classes ("..#ns.Rules.ListClasses()..")")
  ctx.eq(b[3].title:GetText(),"Debug")
  ctx.eq(w.id,"advanced","Tuning belongs to Advanced")
  ctx.ok(revision and revision.frame:IsVisible() and not w.status,"Tuning form visible on entry")
  w.frame:SetSize(940,690)
  ctx.ok(w.Refresh())
  ctx.eq(revision.frame:GetParent():GetWidth(),600,"nested Tuning form keeps the host width")
  ctx.click(b[2])
  ctx.ok(not revision.frame:IsVisible() and not w.status,"Classes replaces Tuning")
  ctx.click(b[3])
  ctx.ok(b[3].mark:IsShown() and not w.status,"Debug opens directly from Classes")
  ctx.slash("/ddt settings advanced")
  ctx.ok(revision.frame:IsVisible() and b[1].mark:IsShown(),"Advanced returns to Tuning")
  groups.debug.disabled=function() return true end
  groups.classes.hidden=true
  w.Refresh()
  ctx.eq(b[2].title:GetText(),"Debug")
  ctx.ok(not b[2]:IsEnabled() and not b[3]:IsVisible(),"hidden and disabled destinations respected")
  groups.debug.disabled,groups.classes.hidden=nil,nil
  w.Refresh()
  ctx.slash("/ddt settings classes")
  ctx.ok(b[2].mark:IsShown() and not w.status,"exact Classes link")
  ctx.slash("/ddt settings debug")
  ctx.ok(b[3].mark:IsShown() and not w.status,"exact Debug link")
  w.Select("home")
  ns.Options.Open("tuning")
  ctx.ok(revision.frame:IsVisible() and not w.status,"direct route")
  w.Close()
  ctx.slash("/ddt settings tuning")
  ctx.ok(w.frame:IsShown() and revision.frame:IsVisible(),"Tuning slash route")
  ui.NewForm,ui.NewFieldRow,ui.NewControl,ns.Options.Root=create,field,control,root
  w.Close()
end)

-- covers: Settings landmarks
ct.test("shared forms preserve exceptions, reset cancellation and class recovery", function(ctx)
  local ns = ctx.ns
  local lib = ns.LTTProvider(14)
  local newList = lib.NewList
  local create, confirm = lib.NewForm, lib.NewConfirmation
  local buttons, fields, question, summary = {}, {}
  lib.NewForm = function(parent, items, ...)
    local form = assert(create(parent,items,...))
    for i,item in ipairs(items) do
      if item.actions then buttons[item.actions[1].title] = form.rows[i].buttons[1] end
      if item.title then fields[item.title] = form.rows[i] end
    end
    return form
  end
  lib.NewConfirmation = function(...)
    question = assert(confirm(...))
    local open=question.Open
    question.Open=function(o) summary=o.summary; return open(o) end
    return question
  end
  ns.db.profile.minPrice = 1234
  ns.db.char.allowedItems={[119]={name="Example"}}
  ctx.slash("/ddt")
  local w = ns.Options.Window()
  buttons["Reset all settings"]:Click()
  ctx.ok(question.frame:IsShown(),"reset requires a choice")
  ctx.ok(summary:find(ns.db:GetCurrentProfile(),1,true) and summary:find("Always Allow",1,true),"reset scope")
  question.cancel:Click()
  ctx.eq(ns.db.profile.minPrice,1234,"cancel keeps price")
  ctx.ok(ns.db.char.allowedItems[119],"cancel keeps exceptions")
  buttons["Reset all settings"]:Click()
  question.confirm:Click()
  ctx.eq(ns.db.profile.minPrice,ns.defaults.profile.minPrice,"accept defaults")
  ctx.eq(next(ns.db.char.allowedItems),nil,"accept clears current exceptions")
  lib.NewList = nil
  ns.Options.Open("classes")
  ctx.ok(w.status and w.status.frame:IsShown(),"missing capability reports retry")
  lib.NewList = newList
  ctx.ok(w.Retry(),"class renderer recovers")
  ctx.ok(ns.ItemGuard.Allow(117,"Test item",134400),"allow item")
  ns.Options.Rebuild()
  ns.Options.Open("watch")
  ctx.eq(w.Retry(),nil,"allowed item rendered")
  ctx.ok(fields.Duration,"duration field")
  local remove=buttons.Remove
  remove:GetScript("OnMouseDown")(remove,"LeftButton")
  ns.ItemGuard.Disallow(117)
  ctx.ok(ns.ItemGuard.Allow(118,"Another item",134400),"allow replacement")
  ns.Options.Rebuild()
  w.Refresh()
  ctx.eq(buttons.Remove,remove,"the same control now targets item 118")
  remove:Click()
  ctx.ok(ns.ItemGuard.Allowed(118),"release of a press on 117 cannot remove 118")
  remove:GetScript("OnMouseDown")(remove,"LeftButton")
  remove:Click()
  ctx.ok(not ns.ItemGuard.Allowed(118),"fresh click acts on current item")
  w.Refresh()
  ctx.eq(w.Retry(),nil,"empty list rendered")
  lib.NewForm,lib.NewConfirmation,lib.NewList = create,confirm,newList
  w.Close()
end)

-- covers: Settings landmarks
ct.test("slash settings render shared controls without Ace panes", function(ctx)
  local ns = ctx.ns
  local lib = ns.LTTProvider(14)
  local create, cards = lib.NewForm, lib.NewChoiceCards
  local forms, policy, price, enabled = {}, nil, nil, nil
  lib.NewForm = function(parent, items, ...)
    local form = assert(create(parent, items, ...))
    forms[#forms+1] = form
    for i, item in ipairs(items) do
      if item.kind == "money" then price = form.rows[i] end
      if item.title == ns.L["Turn on Don't Do That"] then enabled = form.rows[i] end
    end
    return form
  end
  lib.NewChoiceCards = function(...)
    local deck = assert(cards(...))
    policy = deck
    return deck
  end
  ctx.slash("/ddt")
  local w = ns.Options.Window()
  ctx.ok(w and w.id == "home" and not w.pane, "bare /ddt never mounts the Ace pane")
  ctx.ok(enabled and policy, "Home uses LTT check and policy cards")
  policy.buttons[1]:Click()
  ctx.eq(ns.Settings.Nudge(), "mark", "card changes real policy")
  enabled.labelButton:Click()
  ctx.eq(ns.db.profile.enabled, false, "shared checkbox updates profile")
  enabled.labelButton:Click()
  for _, id in ipairs({"watch","progress","advanced","tuning","debug"}) do
    local count = #forms
    ctx.ok(ns.Options.Open(id), id)
    if id=="tuning" then ctx.eq(#forms,count,"Advanced already mounted Tuning")
    else ctx.ok(#forms > count, id .. " uses a shared form") end
    ctx.ok(not w.pane, id .. " no pane")
    ctx.eq(w.Retry(),nil,id .. " rendered")
    if id == "watch" then
      ctx.ok(price and price.inputs.gold, "one shared price editor")
      ctx.ok(price.arrows and price.arrows.gold, "LTT coin steppers")
      price.inputs.gold:SetText("2")
      price.inputs.silver:SetText("3")
      price.inputs.copper:SetText("4")
      price.inputs.gold:GetScript("OnTextChanged")(price.inputs.gold,true)
      ctx.ok(price.Commit(),"commit threshold")
      ctx.eq(ns.db.profile.minPrice, 20304, "one exact threshold")
      for coin,unit in pairs({gold=10000,silver=100,copper=1}) do
        price.arrows[coin].up:Click()
        ctx.eq(ns.db.profile.minPrice,20304+unit,"step "..coin)
        local box=price.inputs[coin]
        box:GetScript("OnArrowPressed")(box,"DOWN")
        ctx.eq(ns.db.profile.minPrice,20304,"keyboard "..coin)
      end
      price.inputs.silver:SetText("100")
      price.inputs.silver:GetScript("OnTextChanged")(price.inputs.silver,true)
      ctx.ok(not price.Commit(),"reject invalid silver")
      ctx.eq(ns.db.profile.minPrice,20304,"invalid draft preserves price")
    end
  end
  lib.NewForm, lib.NewChoiceCards = create, cards
  ctx.ok(ns.Options.Open("profiles") and w.profiles and not w.pane, "shared Profiles")
  w.Close()
end)

-- covers: Settings landmarks
ct.test("slash settings report failed construction without standalone Ace", function(ctx)
  local ns = ctx.ns
  local lib = ns.LTTProvider(14)
  local w = ns.Options.Window()
  local create = w.Open
  w.Open = function() error("unavailable") end
  local count = #ctx.said()
  ctx.slash("/ddt")
  w.Open = create
  ctx.ok(not LibStub("AceConfigDialog-3.0",true), "no standalone Ace")
  ctx.eq(#ctx.said(),count+1,"explain failure once")
  ctx.ok(ns.Options.Open("home"), "retry works")
  ns.Options.Window().Close()
end)

-- covers: Local visual contract
ct.test("shared settings use the embedded library and mount the shared profile manager", function(ctx)
  local ns = ctx.ns
  local lib, minor = ns.LTTProvider(14, "NewSettingsWindow", "NewCopyWindow")
  ctx.ok(minor >= 20, "the bundled provider, or a newer one from another addon")
  ctx.ok(lib, "library active")
  ns.Log.SetEnabled(true)
  ctx.eq(ns.Options.Root().args.profiles, nil, "no registered profile controls")
  ctx.ok(ns.Options.Open("profiles"), "profiles open")
  local w = ns.Options.Window()
  ctx.ok(w and w.frame:IsShown(), "LTT frame visible")
  ctx.eq(w.id, "profiles", "profiles page")
  ctx.ok(w.profiles and not w.pane, "shared profile controls")
  ctx.ok(ns.Options.Open("home"))
  ctx.modifier("alt",true)
  for _,id in ipairs({"watch","progress","appearance","advanced","profiles","about","home"}) do
    ctx.key(w.frame,"DOWN")
    ctx.eq(w.id,id,"next page in settings")
  end
  ctx.modifier("alt",false)
  for _, id in ipairs({"home","watch","progress","appearance","warnings","explanations","sound","advanced","classes","tuning","debug","about"}) do
    ctx.ok(ns.Options.Open(id), id)
    ctx.eq(ns.Options.Window(), w, "window reused")
    ctx.eq(w.id, ns.Options.PATHS[id][1], "route")
    ctx.eq(w.Retry(), nil, "no recovery screen on " .. id)
  end
  w.Close()
end)

-- covers: Debug log
ct.test("debug has one reply, bounded stamped history and no technical chat", function(ctx)
  local ns = ctx.ns
  local n = #ctx.said()
  ns.addon:HandleSlash("debug on")
  ns.Log.SetMax(2)
  ns.Log.Add("items: first")
  ns.Log.Add("items: second")
  ctx.eq(#ctx.said(), n+1, "one acknowledgement")
  ctx.ok(ctx.said()[n+1]:find("[Don't Do That]",1,true), "shared prefix")
  ctx.eq(ns.Log.Count(),2,"bound")
  local e=ns.Log.Entries()[2]
  ctx.ok(type(e.t)=="number" and e.msg:match("^%d%d:%d%d:%d%d %[DontDoThat%] %[%u+%] %[%w+%] items: second$"),"structured line")
  ns.addon:HandleSlash("debug off")
  ns.Log.Add("items: ignored")
  ctx.eq(#ctx.said(),n+2,"one off reply")
  ctx.ok(ns.Log.Entries()[2].msg:match("debug log turned off$"), "off marker last")
end)

-- covers: Matched diagnostic window
ct.test("shared report uses a fresh redacted snapshot and releases on close", function(ctx)
  local ns=ctx.ns
  ns.db:SetProfile("Private|Profile")
  ns.addon:HandleSlash("debug on")
  ns.Log.Add("profile copied from Secret")
  ns.addon:HandleSlash("export")
  ctx.ok(ns.Export.Close(), "shared report opened")
  local text=ns.Export.Build(ns.Export.sourceProvider())
  ctx.ok(not text:find("Private",1,true) and not text:find("Secret",1,true),"private labels removed")
  local _,active=LibStub("LibThatThat-1.0")
  ctx.ok(text:find("LibThatThat-1.0 embedded=20 active="..active,1,true),"pins")
end)

-- covers: Confirmation before proceeding
ct.test("shared trainer question preserves one decision and dismisses once", function(ctx)
  local pop = ctx.ns.ConfirmPopup
  local accepted, declined = 0, 0
  local function ask()
    return pop.Ask({tier="defer",name="Frost Nova",reason="Wait",cost=100},
      function() accepted=accepted+1 end, function() declined=declined+1 end, nil, true)
  end
  ctx.ok(ask(), "shown")
  ctx.ok(pop.trainer and pop.trainer.frame:IsShown(), "shared confirmation")
  local _, why = ask()
  ctx.eq(why, "busy", "second blocked")
  pop.Close()
  pop.Close()
  ctx.eq(accepted, 0, "no purchase")
  ctx.eq(declined, 1, "one decline")
end)

-- covers: Local visual contract
ct.test("shared live warnings and samples keep separate state", function(ctx)
  local toast = ctx.ns.Toast
  local v = {tier="defer",name="Frost Nova",reason="Wait",cost=100}
  ctx.ok(toast.ShowSample(v), "sample")
  ctx.ok(toast.sample and toast.sample.rows[1]:IsShown(), "shared sample")
  ctx.ok(toast.Show(v), "warning")
  ctx.ok(toast.queue and toast.queue.stack.rows[1]:IsShown(), "live queue")
  toast.HideSample()
  ctx.ok(toast.queue.stack.rows[1]:IsShown(), "live survives")
end)

-- covers: Settings landmarks
ct.test("widget bindings use the host sliders, cards, status and sound preview", function(ctx)
  local ns = ctx.ns
  local lib = ns.LTTProvider(14)
  local seen, original, fields, actions = {}, {}, {}, {}
  for _, key in ipairs({"NewStatus","NewAppearanceEditor","NewChoiceCards","NewNotificationPreview",
      "NewSoundPicker","NewToastStack","NewFieldRow","NewForm"}) do
    original[key] = lib[key]
    lib[key] = function(parent, options, ...)
      local widget, why = original[key](parent,options,...)
      if widget then
        seen[key] = widget
        if key=="NewFieldRow" and options.title then fields[options.title]=widget end
        if key=="NewForm" then
          for i,item in ipairs(options) do
            if item.actions then actions[item.actions[1].title]=widget.rows[i].buttons[1] end
          end
        end
      end
      return widget, why
    end
  end
  local p = ns.db.profile
  local plays = 0
  ns.Alert.PlaySound = function(_, settings)
    plays=plays+1
    ctx.eq(settings.alertChannel,"Dialog","saved channel used")
    return true
  end
  ctx.ok(ns.Options.Open("sound"))
  local w=ns.Options.Window()
  ctx.eq(w.id,"appearance")
  ctx.ok(w.tabs and #w.tabs.buttons==3 and not w.HasPage("warnings"))
  local picker=seen.NewSoundPicker
  ctx.ok(picker and not seen.NewNotificationPreview,"Sound only mounts the audio picker")
  ctx.ok(not fields.Example and not seen.NewToastStack,"no visual sample on Sound")
  picker.channel.options.set("Dialog")
  ctx.click(picker.play)
  ctx.eq(plays,1,"one requested sound")
  local cue=p.alert.sound
  picker.sound.options.set("silent")
  ctx.eq(p.alerts,false,"Silent saved")
  ctx.eq(p.alert.sound,cue,"Silent preserves previous sound")
  ctx.eq(picker.play:IsEnabled(),false,"Silent disables Play")
  ctx.ok(p.alert.banner,"visual setting independent")
  ctx.click(w.tabs.buttons[1])
  local stack, editor, cards = seen.NewToastStack, seen.NewAppearanceEditor, seen.NewChoiceCards
  ctx.ok(stack and editor and cards and seen.NewStatus,"warning controls mounted")
  ctx.ok(fields["Seconds between warnings for the same thing"],"shared cooldown on Warnings")
  local choice = fields.Example
  ctx.ok(stack.rows[1].message:GetText():find("Frost Nova",1,true),"first example")
  ctx.click(choice.control)
  ctx.click(choice.menu.buttons[2])
  ctx.ok(stack.rows[1].message:GetText():find("Portal: Stormwind",1,true),"inline sample changed")
  ctx.ok(not actions["Show sample"]:IsVisible(),"inline preview needs no duplicate action")
  local warning
  ns.AlertBanner.ShowSample=function(_,name) warning=name end
  ctx.click(cards.buttons[2])
  ctx.eq(p.alert.style,"warning","warning style")
  ctx.ok(not editor.frame:IsShown() and not actions.Move:IsVisible(),"toast settings hidden")
  ctx.click(actions["Show sample"])
  ctx.ok(warning and warning:find("Portal: Stormwind",1,true),"same centered warning")
  ctx.eq(plays,1,"visual examples are silent")
  ctx.slash("/ddt set appearance.warning-style toast")
  ctx.ok(editor.frame:IsShown(),"slash changes refresh the open style")
  ctx.ok(ns.Options.Open("sound"))
  ctx.eq(picker.sound.options.get(),"silent","saved Silent after reopening")
  ctx.slash("/ddt set alerts on")
  ctx.ok(picker.play:IsEnabled(),"slash resumes the saved cue")
  ctx.eq(plays,1,"settings changes do not play sound")
  ctx.eq(next(ns.Alert.state.last),nil,"cooldown untouched")
  ctx.ok(ns.Options.Open("explanations"))
  for key, fn in pairs(original) do lib[key] = fn end
  ns.Options.Window().Close()
end)

-- covers: Isolated shared samples
ct.test("shared movement and colors follow the active profile", function(ctx)
  local ns = ctx.ns
  local t = ns.Toast
  local settings = ns.db.profile.toast
  settings.color, settings.iconAlpha, settings.textAlpha = {.2, .3, .4}, 20, 65
  local look = t.Appearance()
  ctx.eq(look.icon, .2, "independent icon opacity")
  ctx.eq(look.color[2], .3, "background")
  ctx.ok(t.StartMove(), "move starts")
  ctx.ok(t.moveStack and t.moveStack.rows[1]:IsShown(), "move stack")
  t.CancelMove()
  ctx.eq(settings.point, nil, "cancel keeps position")
end)

-- covers: Local visual contract
ct.test("missing LTT capability keeps launchers inert and retries without standalone Ace", function(ctx)
  local ns = ctx.ns
  local lib = ns.LTTProvider(14)
  local constructor = lib.NewSettingsWindow
  lib.NewSettingsWindow = nil
  ctx.eq(ns.LTTProvider(14,"NewSettingsWindow"),nil,"no stale method")
  ctx.eq(ns.Options.Open("profiles"), false, "no standalone dialog")
  ctx.ok(ns.Options.PanelTables().DontDoThat_parent.args.open, "only a launcher remains")
  lib.NewSettingsWindow = constructor
  ctx.ok(ns.Options.Open("profiles"), "shared window restored")
  ns.Options.Window().Close()
end)

-- covers: Isolated shared samples
ct.test("sample questions and explanation use separate shared windows", function(ctx)
  local ns = ctx.ns
  ns.Demo.Preview("prompt")
  ctx.ok(ns.Demo.question and ns.Demo.question.frame:IsShown(), "sample prompt visible")
  ns.Demo.Preview("explanation")
  ctx.ok(not ns.Demo.question.frame:IsShown(), "old sample dismissed")
  ctx.ok(ns.InfoBubble.IsSampleShown(), "explanation visible")
  ns.Demo.Interrupt()
  ctx.ok(not ns.InfoBubble.IsSampleShown(), "sample cleared")
end)

-- covers: Settings landmarks
ct.test("Blizzard launcher opens the registered shared page and Retry recovers a failed mount", function(ctx)
  local ns = ctx.ns
  local lib = ns.LTTProvider(14)
  local original = lib.NewAppearanceEditor
  lib.NewAppearanceEditor = function() error("synthetic mount failure") end
  ns.Log.SetEnabled(true)
  local panels = ns.Options.PanelTables()
  panels.DontDoThat_appearance.args.open.func()
  local w = ns.Options.Window()
  ctx.eq(w.id,"appearance","launcher")
  ns.Options.Open("warnings")
  lib.NewAppearanceEditor = original
  ctx.ok(w.Retry(), "retry recovers")
  ctx.eq(w.Retry(), nil, "retry no longer needed")
  w.Close()
end)

-- covers: Isolated shared samples
ct.test("standard notices share width and reset only the anchor", function(ctx)
  local ns = ctx.ns
  local cfg, toast = ns.db.profile.toast, ns.Toast
  local v = {tier="defer", name="Frost Nova", reason="Keep the first rank.", cost=5000}
  ctx.slash("/ddt preview toast")
  local host = toast.sample.rows[1]:GetParent()
  ctx.eq(host:GetWidth(), 280, "same width as KeepThat and Closest Vendor")
  ctx.eq(host:GetHeight(), toast.sample.height, "preview bounds")
  ctx.eq(select(5,host:GetPoint()), -288, "fresh default")
  cfg.point = {point="TOP",relPoint="TOP",x=12,y=-160}
  cfg.scale = 150
  toast.Refresh()
  ctx.eq(select(5,host:GetPoint()), -160, "explicit old position preserved")
  ctx.eq(host:GetHeight(), toast.sample.height, "rescaled sample")
  toast.Show(v)
  local row = toast.queue.stack.rows[1]
  ctx.eq(row:GetWidth()*row:GetScale(),280,"live width")
  toast.ResetPosition()
  ctx.eq(cfg.scale,150,"reset keeps scale")
  ctx.eq(cfg.point,nil,"reset removes only manual position")
  ctx.eq(select(5,host:GetPoint()),-288,"visible notice reset immediately")
  toast.StartMove()
  local mover=toast.moveStack.rows[1]
  ctx.eq(mover:GetWidth()*mover:GetScale(),280,"move width")
  toast.CancelMove()
end)

-- covers: Local visual contract
ct.test("bundled tracker only takes keys during deliberate navigation", function(ctx)
  local lib = ctx.ns.LTTProvider(15, "NewTracker")
  local tracker = lib.NewTracker(UIParent, {search=false,
    items=function() return {{id="bags",title="Bag space"}} end})
  ctx.ok(tracker.Refresh(280,140), "visible list")
  local function idle()
    ctx.eq(tracker.frame:GetScript("OnKeyDown"),nil,"no idle keyboard handler")
  end
  idle()
  ctx.ok(tracker.Focus(1), "deliberate focus")
  ctx.key(tracker.frame,"ESCAPE")
  idle()
  ctx.slash("/ddt settings warnings")
  ctx.slash("/ddt log")
  ctx.ns.Export.Close()
  ctx.ns.Options.Window().Close()
  idle()
  ctx.ok(tracker.Focus(1),"can focus again")
  tracker.frame:Hide()
  idle()
end)

-- covers: Toast content
ct.test("scaled toast measures wrapped text before fitting, without rewriting settings", function(ctx)
  local ns = ctx.ns
  local cfg = ns.db.profile.toast
  for _, size in ipairs({{1280,900},{940,540},{580,420}}) do
    UIParent:SetSize(unpack(size))
    for _, scale in ipairs({50,100,200}) do
      cfg.scale = scale
      local v = ns.Demo.Samples().skip
      v.reason = v.reason .. " " .. v.reason
      ns.Toast.ShowSample(v)
      local stack = ns.Toast.sample
      local row = stack.rows[1]
      local parent = row:GetParent()
      local _,_,_,_,dy = parent:GetPoint()
      ctx.eq(row:GetWidth()*row:GetScale(),280,"constant width")
      ctx.eq(parent:GetHeight(),stack.height,"full wrapped height")
      ctx.eq(cfg.point,nil,"no position write")
      ctx.ok(-dy+stack.height<=size[2]+.01,"bottom visible")
      io.write(("height=%d scale=%d top=%.1f bottom=%.1f\n"):format(size[2],scale,-dy,-dy+stack.height))
    end
  end
end)

-- The color a texture was last given, from the fake client's record of the call.
local function fillColor(texture)
  local c = texture.calls.SetColorTexture
  return table.concat({c[1],c[2],c[3],c[4]}, ",")
end

-- covers: Opaque Settings background
ct.test("the Always Allow list is solid black like the Settings window", function(ctx)
  ctx.ok(ctx.ns.ItemGuard.Allow(2589, "Item"))
  ctx.ns.Options.Rebuild()
  local ui, panels = ctx.ns.LTTProvider(17), {}
  local make = ui.NewPanel
  ui.NewPanel = function(...)
    local frame, layers = make(...)
    panels[#panels+1] = {frame=frame, fill=layers.fill}
    return frame, layers
  end
  ctx.slash("/ddt settings watch")
  ui.NewPanel = make
  local visible = 0
  for _, panel in ipairs(panels) do
    if panel.frame:IsVisible() then
      visible = visible + 1
      ctx.eq(fillColor(panel.fill), "0,0,0,1", "panel "..visible)
    end
  end
  ctx.ok(visible > 0, "the list was shown")
end)

-- covers: Opaque Settings background
ct.test("every filled panel, menu and question in Settings is solid black", function(ctx)
  ctx.ns.Options.Rebuild()
  local ui, panels, drawers = ctx.ns.LTTProvider(18), {}, 0
  local make, makeDrawer = ui.NewPanel, ui.NewDrawer
  ui.NewPanel = function(...)
    local frame, layers = make(...)
    if frame then panels[#panels+1] = {frame=frame, fill=layers.fill, page=ctx.ns.Options.Window() and ctx.ns.Options.Window().id} end
    return frame, layers
  end
  ui.NewDrawer = function(...) drawers = drawers+1; return makeDrawer(...) end
  for _, id in ipairs({"home","watch","progress","warnings","explanations","sound","tuning","debug","classes","profiles","about"}) do
    ctx.ok(ctx.ns.Options.Open(id), id)
  end
  local w = ctx.ns.Options.Window()
  local before = #panels
  ctx.ok(ctx.ns.Log.AskClear("Clear it?", function() end, nil, w.frame), "question opened")
  ui.NewPanel, ui.NewDrawer = make, makeDrawer
  ctx.eq(drawers, 1, "the Classes drawer was built")
  ctx.ok(#panels > before, "the question was built")
  -- LibThatThat draws the notification preview card with this fixed fill (NullStatBonus/wow-libthatthat#89).
  local preview = "0.063,0.071,0.086,1"
  local bad = {}
  for i, panel in ipairs(panels) do
    if panel.fill:IsShown() and fillColor(panel.fill) ~= "0,0,0,1" and fillColor(panel.fill) ~= preview then
      bad[#bad+1] = i.."@"..tostring(panel.page).."="..fillColor(panel.fill)
    end
  end
  ctx.eq(table.concat(bad," "), "", "panels that are not black")
  w.Close()
end)

-- covers: Shared window content
-- covers: Opaque Settings background
ct.test("Advanced uses one title when navigation changes on resize", function(ctx)
  ctx.slash("/ddt settings advanced")
  local w=ctx.ns.Options.Window()
  for _,size in ipairs({{940,690},{340,690},{940,370},{940,690}}) do
    w.frame:SetSize(unpack(size))
    ctx.ok(w.Refresh())
    ctx.eq(w.id,"advanced")
    ctx.eq(w.surface.fill:GetAlpha(),1,"Settings stays opaque")
    ctx.eq(fillColor(w.surface.fill),"0,0,0,1","Settings stays black")
    local titles=0
    if w.picker and w.picker.frame:IsVisible() then
      ctx.eq(w.picker.buttons[1].title:GetText(),"Advanced")
      titles=1
    end
    for _,region in ipairs({w.frame:GetRegions()}) do
      if region.GetText and region:IsVisible() and region:GetText()=="Advanced" then titles=titles+1 end
    end
    ctx.eq(titles,1,"one page title at "..table.concat(size,"x"))
  end
  w.Close()
end)

-- covers: Shared window content
ct.test("log text fills the report window and shares its scroll area", function(ctx)
  local ns,ui=ctx.ns,ctx.ns.LTTProvider(17)
  local window,field
  local makeWindow,makeField=ui.NewWindow,ui.NewMultiline
  ui.NewWindow=function(...) window=assert(makeWindow(...)); return window end
  ui.NewMultiline=function(...) field=assert(makeField(...)); return field end
  local report="Short report"
  ns.Export.Build=function() return report end
  ctx.slash("/ddt log")
  ui.NewWindow,ui.NewMultiline=makeWindow,makeField
  for _,height in ipairs({450,600}) do
    window.frame:SetHeight(height)
    window.Refresh()
    ctx.eq(field.frame:GetHeight(),window.scroll:GetHeight(),"report fills usable height")
    ctx.eq(field.edit:GetText(),report)
    ctx.ok(field.edit:HasFocus())
  end
  report=string.rep("Detail\n",160)
  ctx.ok(ns.Export.Show())
  ctx.ok(window.body:GetHeight()>window.scroll:GetHeight() and not field.scroll)
  ctx.eq(field.edit:GetText(),report)
  ctx.ok(ns.Export.Close())
end)


-- covers: Alerts toggle
ct.test("warning channels keep old muted profiles quiet and preserve new independent choices", {
  savedVariables={DontDoThatDB={profiles={
    Default={styleMarked=true}, Quiet={alerts=false,styleMarked=true,alert={channel="Dialog"}}
  }}}
}, function(ctx)
  local db=ctx.ns.db
  ctx.eq(db.sv.profiles.Quiet.alert.banner,nil,"inactive profile untouched")
  db:CopyProfile("Quiet")
  ctx.eq(db.profile.alerts,false,"copied mute")
  ctx.eq(db.profile.alert.banner,false,"copy keeps visual off")
  ctx.eq(db.sv.profiles.Quiet.alert.banner,nil,"source untouched")
  db:SetProfile("Quiet")
  ctx.eq(db.profile.alert.banner,false,"migration on activation")
  ctx.slash("/ddt set appearance.message on")
  ctx.reload()
  db=ctx.ns.db
  ctx.eq(db.profile.alerts,false,"sound still off")
  ctx.eq(db.profile.alert.banner,true,"visual opt-in survives reload")
  ctx.eq(db.profile.alert.channel,"Dialog","route retained")
end)

-- covers: Milestones and help content
ct.test("About lists every provider without a toggle", function(ctx)
  local ns=ctx.ns
  local ui=ns.LTTProvider(17)
  local make,about=ui.NewAbout
  ui.NewAbout=function(...)
    about=assert(make(...))
    return about
  end
  ns.Options.Open("about")
  ui.NewAbout=make
  ctx.ok(about)
  ctx.eq(about.toggle,nil)
  ctx.eq(about.form.rows[3].title:GetText(),"Getting started")
  ctx.eq(about.cells[0][1]:GetText(),"Library")
  for i,pin in ipairs(ns.LibThatThatPins) do
    ctx.eq(about.cells[i][1]:GetText(),pin.major)
    ctx.eq(about.cells[i][2]:GetText(),tostring(pin.minor))
    local _,active=LibStub(pin.major)
    ctx.eq(about.cells[i][4]:GetText(),active==pin.minor and "Matching" or "Newer")
  end
end)
