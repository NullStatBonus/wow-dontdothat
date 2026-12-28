local ct=...

-- covers: Isolated shared samples
ct.test("pinned trainer text, samples and recycled rows keep independent ownership", function(ctx)
  local ns=ctx.ns
  local ui=ns.LTTProvider(17)
  local button,close,control,closer=nil,nil,ui.NewControl,ui.NewCloseButton
  ui.NewControl=function(parent,o)
    local v=assert(control(parent,o))
    if o.title=="(i)" then button=v end
    return v
  end
  ui.NewCloseButton=function(parent,o) close=closer(parent,o);return close end
  local b=ns.InfoBubble
  local sample=ns.Demo.Samples().skip
  local owner=b.Create(UIParent,sample)
  ctx.ok(owner)
  local function escaped()
    for _,name in ipairs(UISpecialFrames) do if name=="DontDoThatExplanation" then return true end end
  end
  local cfg=ns.db.profile.explanation
  cfg.bgAlpha,cfg.textAlpha,cfg.scale=0,60,150
  ctx.ok(b.ShowSample(sample,nil,"Sample"))
  local pin=DontDoThatExplanation
  ctx.ok(pin:IsShown() and b.IsSampleShown() and not escaped())
  ctx.ok(pin.status.message:GetText():find("Sample",1,true))
  ctx.ok(b.DismissSample())
  ctx.ok(not pin:IsShown())
  b.ShowSample(sample)
  button.buttons[1]:Click()
  ctx.ok(pin:IsShown() and escaped() and not b.IsSampleShown())
  ctx.ok(pin.status.message:GetText():find("Frost Nova",1,true))
  ctx.ok(pin.status.message:GetText():find("50s",1,true))
  ctx.ok(not pin.layers.fill:IsShown() and pin.status.frame:GetAlpha()==.6)
  ctx.eq(pin:GetScale(),1.5)
  ctx.ok(not b.ShowSample(sample))
  ctx.ok(not b.DismissSample())
  cfg.bgAlpha=100
  b.RefreshAppearance()
  ctx.ok(pin.layers.fill:IsShown())
  local h=pin:GetHeight()
  button.buttons[1]:Click()
  ctx.ok(not pin:IsShown() and not escaped())
  local long=ns.Demo.Samples().skip
  long.reason=long.reason:rep(8)
  b.Refresh(owner,long)
  button.buttons[1]:Click()
  ctx.ok(pin:GetHeight()>h)
  close:Click()
  ctx.ok(not pin:IsShown())
  button.buttons[1]:Click()
  b.Refresh(owner,nil)
  ctx.ok(not pin:IsShown(),"a recycled row cannot leave an outdated question")
  ui.NewControl,ui.NewCloseButton=control,closer
end)

-- covers: Settings landmarks
ct.test("registered item field takes one focused link, submits once and drops old drafts",function(ctx)
  local ns=ctx.ns
  local writes,allow=0,ns.ItemGuard.AllowText
  ns.ItemGuard.AllowText=function(...) writes=writes+1;return allow(...) end
  local link="|cffffffff|Hitem:2589::::::::|h[Linen Cloth]|h|r"
  ctx.ok(ns.Options.Open("watch"))
  local w=ns.Options.Window()
  local field=w.form.Field("allowedAdd")
  ctx.ok(field)
  ctx.ok(not field.InsertLink(link),"no focus")
  ctx.ok(field.Focus())
  ctx.ok(field.InsertLink(link))
  ctx.eq(writes,0)
  ctx.ok(field.Commit())
  ctx.eq(writes,1)
  ctx.ok(ns.ItemGuard.Allowed(2589))
  field.Blur()
  ctx.advance(.02)
  ctx.ok(not field.Commit())
  ctx.eq(writes,1)
  field.Focus()
  ctx.ok(field.InsertLink("|Hitem:118|h[Test]|h"))
  ns.Options.Open("home")
  ctx.ok(not field.InsertLink(link))
  ctx.eq(writes,1)
  ns.Options.Open("watch")
  ctx.ok(not w.form.Field("allowedAdd").Commit())
  ctx.eq(writes,1)
  ns.ItemGuard.AllowText=allow
end)

-- covers: Debug log
ct.test("shared clear prompts protect both scopes through Escape, stale and busy approvals",function(ctx)
  local ns=ctx.ns
  local ui=ns.LTTProvider(17)
  local make,form=ui.NewConfirmation,ui.NewForm
  local q,clear,clearItems,opened
  ui.NewConfirmation=function(...)
    q=assert(make(...))
    local open=q.Open
    q.Open=function(o) opened=o; return open(o) end
    return q
  end
  ui.NewForm=function(parent,items,...)
    local result=assert(form(parent,items,...))
    for i,item in ipairs(items) do
      if item.actions and item.actions[1].title=="Clear recording" then clear=result.rows[i].buttons[1] end
      if item.actions and item.actions[1].title=="Clear purchase record" then clearItems=result.rows[i].buttons[1] end
    end
    return result
  end
  ns.db.global.itemTrace={{outcome="held"}}
  ns.Log.SetEnabled(true)
  ns.Log.Add("proof")
  ctx.slash("/ddt log clear")
  ctx.ok(q and q.frame:IsShown(),"question visible")
  ctx.eq(opened.title,"Clear the recording?"); ctx.eq(opened.confirmTitle,"Clear recording")
  local lib=LibStub("LibThatThat-1.0")
  ctx.ok(lib.styleThemes[lib.styles[q.frame]],"the question follows the theme")
  q.frame:GetScript("OnKeyDown")(q.frame,"ESCAPE")
  ctx.ok(ns.Log.Count()>0)
  ctx.slash("/ddt log clear")
  ns.db:SetProfile("Other")
  ctx.ok(not q.frame:IsShown(),"stale prompt dismissed")
  q.confirm:Click()
  ctx.ok(ns.Log.Count()>0)
  ctx.slash("/ddt log clear")
  q.confirm:Click()
  ctx.eq(ns.Log.Count(),0)
  ns.Log.SetEnabled(true)
  ns.Log.Add("proof")
  ctx.slash("/ddt clear")
  ctx.ok(ns.Log.Count()>0 and q.frame:IsShown(),"the old spelling asks too")
  q.confirm:Click()
  ctx.eq(ns.Log.Count(),0)
  ctx.eq(#ns.db.global.itemTrace,1)
  ns.Options.Open("debug")
  ctx.ok(clear and clear:IsVisible(),"clear action available")
  ns.Log.SetEnabled(true)
  ns.Log.Add("proof")
  clear:Click()
  ctx.ok(q.frame:IsShown())
  ctx.slash("/ddt log clear")
  ctx.ok(q.frame:IsShown(),"busy prompt preserved")
  q.cancel:Click()
  ctx.ok(ns.Log.Count()>0)
  ctx.eq(#ns.db.global.itemTrace,1)
  clear:Click()
  ns.Options.Open("tuning")
  ctx.ok(not q.frame:IsShown(),"switching tabs closes the previous question")
  q.confirm:Click()
  ctx.eq(#ns.db.global.itemTrace,1,"a stale approval cannot clear a report")
  ns.Options.Open("debug")
  clear:Click()
  q.confirm:Click()
  ctx.eq(ns.Log.Count(),0)
  ctx.eq(#ns.db.global.itemTrace,1,"Clear recording keeps the purchase record")
  ns.Log.Add("later")
  q.confirm:Click()
  ctx.eq(ns.Log.Count(),1)
  clearItems:Click()
  ctx.eq(opened.title,"Clear the purchase record?"); ctx.eq(opened.confirmTitle,"Clear purchase record")
  q.cancel:Click()
  ctx.eq(#ns.db.global.itemTrace,1,"Cancel keeps it")
  clearItems:Click()
  q.confirm:Click()
  ctx.eq(#ns.db.global.itemTrace,0)
  ctx.eq(ns.Log.Count(),1,"Clear purchase record keeps the recording")
  ui.NewConfirmation,ui.NewForm=make,form
end)

-- covers: Confirmation before proceeding
ct.test("busy clear and refused confirmation never dispatch a required purchase",function(ctx)
  local ns=ctx.ns
  local ui=ns.LTTProvider(17)
  local make=ui.NewConfirmation
  local blocker=make(UIParent)
  ctx.ok(blocker.Open({title="Other",summary="Other",label="Warning",reason="Question",
    confirmTitle="Continue",confirm=function() end}))
  local replies=0
  local function reply() replies=replies+1 end
  local verdict=ns.Demo.Samples().skip
  local ok,why=ns.ConfirmPopup.Ask(verdict,reply,reply,reply)
  ctx.ok(ok)
  ctx.eq(why,"busy")
  ctx.ok(blocker.frame:IsShown())
  blocker.Close()
  ctx.eq(replies,0)
  local p=ns.ConfirmPopup
  ctx.ok(p.Ask(verdict,reply,reply,reply))
  p.item.buttons[2]:Click()
  ctx.ok(p.review.frame:IsShown())
  p.review.buttons[2]:Click()
  ctx.ok(p.item.frame:IsShown())
  ctx.eq(replies,0)
  p.item.buttons[2]:Click()
  ns.db:SetProfile("New")
  ctx.ok(not p.review.frame:IsShown())
  p.review.buttons[3]:Click()
  ctx.eq(replies,0)
end)

-- covers: Shared window content
ct.test("every window closes with the shared glyph in the same place, and an older library keeps its own", function(ctx)
  local ns = ctx.ns
  local ui = ns.LTTProvider(21)
  local made, styles = {}, {}
  for _, name in ipairs({ "NewWindow", "NewCopyWindow", "NewCloseButton" }) do
    local make = ui[name]
    ui[name] = function(a, b)
      local v = assert(make(a, b))
      made[name], styles[name] = v, (name == "NewWindow" and a or b).closeStyle or "none"
      return v
    end
  end
  local function placed(name, close, frame)
    ctx.eq(close.glyph and close.glyph.name, "close", name)
    ctx.eq(close:GetWidth(), 24, name); ctx.eq(close:GetHeight(), 24, name)
    ctx.ok(math.abs(frame:GetRight() - close:GetRight() - 4) < .5 and math.abs(frame:GetTop() - close:GetTop() - 4) < .5, name .. " place")
  end
  ctx.ok(ns.Options.Open("home"))
  placed("settings", ns.Options.Window().close, ns.Options.Window().frame) -- built at login
  ns.Options.Window().Close()
  local nothing = function() end
  ctx.ok(ns.ConfirmPopup.Show("Costs 50s.", nothing, nothing, nothing))
  placed("question", made.NewWindow.close, made.NewWindow.frame)
  ns.ConfirmPopup.Close()
  ctx.ok(ns.InfoBubble.ShowSample(ns.Demo.Samples().skip))
  placed("explanation", made.NewCloseButton, _G.DontDoThatExplanation)
  ns.InfoBubble.Dismiss()
  ctx.ok(ns.Export.Show())
  placed("report", made.NewWindow.close, made.NewWindow.frame)
  ns.Export.Close()
  ctx.eq(styles.NewCopyWindow, "glyph")
  ctx.reload(); ns = ctx.ns
  ui = ns.LTTProvider(21)
  ui.NewGlyph = nil -- minor 20 refuses a close style it does not know
  for _, name in ipairs({ "NewWindow", "NewCopyWindow", "NewCloseButton" }) do
    local make = ui[name]
    ui[name] = function(a, b)
      ctx.eq((name == "NewWindow" and a or b).closeStyle, nil, name .. " without glyphs")
      return make(a, b)
    end
  end
  ctx.ok(ns.Options.Open("home")); ns.Options.Window().Close()
  ctx.ok(ns.ConfirmPopup.Show("Costs 50s.", nothing, nothing, nothing)); ns.ConfirmPopup.Close()
  ctx.ok(ns.InfoBubble.ShowSample(ns.Demo.Samples().skip)); ns.InfoBubble.Dismiss()
  ctx.ok(ns.Export.Show()); ns.Export.Close()
end)
