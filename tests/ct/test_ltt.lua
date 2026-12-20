local ct = ...

-- covers: Local visual contract
ct.test("shared settings use the embedded library and preserve the registered profile manager", function(ctx)
  local ns = ctx.ns
  local lib, minor = ns.LTTProvider(14, "NewSettingsWindow", "NewCopyWindow")
  ctx.eq(minor, 15, "bundled provider")
  ctx.ok(lib, "library active")
  ns.Log.SetEnabled(true)
  local before = ns.Options.Profiles().args.manage
  ctx.ok(ns.Options.Open("profiles"), "profiles open")
  local w = ns.Options.Window()
  ctx.ok(w and w.frame:IsShown(), "LTT frame visible")
  ctx.eq(w.id, "profiles", "profiles page")
  ctx.ok(before == ns.Options.Profiles().args.manage, "same registered profile controls")
  for _, id in ipairs({"home","watch","progress","appearance","warnings","explanations","sound","advanced","classes","tuning","debug","about"}) do
    ctx.ok(ns.Options.Open(id), id)
    ctx.eq(ns.Options.Window(), w, "window reused")
    ctx.eq(w.id, id == "advanced" and "advancedSettings" or id, "route")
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
  ctx.ok(text:find("LibThatThat-1.0 embedded=15 active=15",1,true),"pins")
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
  local seen, original = {}, {}
  for _, key in ipairs({"NewStatus","NewAppearanceEditor","NewChoiceCards","NewNotificationPreview","NewSoundPicker"}) do
    original[key] = lib[key]
    lib[key] = function(...)
      local widget, why = original[key](...)
      if widget then seen[key] = (seen[key] or 0) + 1 end
      return widget, why
    end
  end
  local p = ns.db.profile
  local scale = p.toast.scale
  for _, id in ipairs({"warnings","explanations","sound"}) do
    ctx.ok(ns.Options.Open(id), id)
  end
  for key, fn in pairs(original) do lib[key] = fn end
  ctx.eq(seen.NewAppearanceEditor, 2, "both appearance editors mounted")
  ctx.ok(seen.NewChoiceCards and seen.NewNotificationPreview and seen.NewSoundPicker and seen.NewStatus, "mounted")
  ctx.eq(p.toast.scale, scale, "no navigation write")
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
ct.test("missing LTT capability keeps the registered fallback available", function(ctx)
  local ns = ctx.ns
  local lib = ns.LTTProvider(14)
  local constructor = lib.NewSettingsWindow
  lib.NewSettingsWindow = nil
  ctx.eq(ns.LTTProvider(14,"NewSettingsWindow"),nil,"no stale method")
  ctx.ok(ns.Options.Open("profiles"),"Ace fallback")
  LibStub("AceConfigDialog-3.0"):Close("DontDoThat")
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
