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

-- covers: Isolated shared samples
ct.test("warning during Move cancels the draft, outranks samples and expires", function(ctx)
  local ns=ctx.ns
  local t,v=ns.Toast,ns.Demo.Samples().skip
  local cfg=ns.db.profile.toast
  cfg.bgAlpha,cfg.textAlpha,cfg.scale=0,0,120
  ctx.ok(t.StartMove())
  local mover=DontDoThatToast
  ctx.ok(mover:IsShown() and mover:IsMouseEnabled() and mover:IsKeyboardEnabled())
  ctx.eq(mover:GetFrameStrata(),"TOOLTIP")
  ctx.ok(t.moveStack.rows[1]:IsShown())
  ctx.ok(not t.ShowSample(v))
  mover:GetScript("OnKeyDown")(mover,"W")
  ctx.ok(t.IsMoving())
  mover:ClearAllPoints()
  mover:SetPoint("CENTER",UIParent,"CENTER",40,-20)
  ctx.ok(t.FinishMove())
  ctx.eq(cfg.point.x,40)
  ctx.eq(cfg.point.y,-20)
  ctx.eq(cfg.scale,120)
  ctx.eq(cfg.bgAlpha,0)
  ctx.ok(not mover:IsShown() and not mover:IsKeyboardEnabled() and not mover:GetScript("OnKeyDown"))
  cfg.textAlpha,cfg.bgAlpha=70,80
  ctx.ok(t.StartMove())
  ctx.ok(t.Show(v))
  ctx.ok(not t.IsMoving())
  local live=t.queue.stack.rows[1]
  ctx.ok(live:IsShown() and not t.ShowSample(v))
  ctx.ok(not t.HideSample())
  cfg.scale=150
  t.Refresh()
  ctx.eq(select(4,live:GetParent():GetPoint()),40)
  ctx.eq(select(5,live:GetParent():GetPoint()),-20)
  ctx.advance(5)
  ctx.ok(not live:IsShown())
  ctx.ok(t.ShowSample(v))
  ctx.ok(t.HideSample())
end)

-- covers: Isolated shared samples
ct.test("Escape, hide, combat and profile changes discard a tentative Move",function(ctx)
  local ns=ctx.ns
  local t,cfg=ns.Toast,ns.db.profile.toast
  cfg.point={point="TOP",relPoint="TOP",x=5,y=-50}
  local function drag()
    ctx.ok(t.StartMove())
    local m=DontDoThatToast
    m:ClearAllPoints()
    m:SetPoint("CENTER",UIParent,"CENTER",99,99)
    return m
  end
  local function unchanged()
    ctx.ok(not t.IsMoving() and not DontDoThatToast:IsKeyboardEnabled())
    ctx.eq(cfg.point.x,5);ctx.eq(cfg.point.y,-50)
  end
  local m=drag()
  m:GetScript("OnKeyDown")(m,"ESCAPE")
  ctx.advance(.05)
  unchanged()
  drag():Hide()
  unchanged()
  drag()
  ctx.fire("PLAYER_REGEN_DISABLED")
  unchanged()
  ctx.fire("PLAYER_REGEN_ENABLED")
  drag()
  ns.db:SetProfile("Other")
  unchanged()
  ctx.eq(ns.db.profile.toast.point,nil)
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
  local q,clear
  ui.NewConfirmation=function(...)
    q=assert(make(...))
    return q
  end
  ui.NewForm=function(parent,items,...)
    local result=assert(form(parent,items,...))
    for i,item in ipairs(items) do
      if item.actions and item.actions[1].title=="Clear the recording" then clear=result.rows[i].buttons[1] end
    end
    return result
  end
  ns.db.global.itemTrace={{outcome="held"}}
  ns.Log.SetEnabled(true)
  ns.Log.Add("proof")
  ctx.slash("/ddt log clear")
  ctx.ok(q and q.frame:IsShown(),"question visible")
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
  ctx.eq(#ns.db.global.itemTrace,0)
  ns.Log.Add("later")
  q.confirm:Click()
  ctx.eq(ns.Log.Count(),1)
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

-- covers: Isolated shared samples
ct.test("a failed Move constructor leaves an inert anchor and retries in place",function(ctx)
  local ns=ctx.ns
  local lib=ns.LTTProvider(17)
  local make=lib.NewForm
  lib.NewForm=function() error("unavailable") end
  ctx.ok(not ns.Toast.StartMove())
  local mover=DontDoThatToast
  ctx.ok(not mover:IsShown() and not mover:IsMouseEnabled() and not mover:IsKeyboardEnabled())
  lib.NewForm=make
  ctx.ok(ns.Toast.StartMove())
  ctx.eq(DontDoThatToast,mover)
  ctx.ok(mover:IsVisible() and mover:IsKeyboardEnabled())
  local render=ns.Toast.moveStack.Render
  ns.Toast.moveStack.Render=function() error("renderer unavailable") end
  ns.Toast.CancelMove()
  ctx.ok(not mover:IsShown() and not mover:IsMouseEnabled() and not mover:IsKeyboardEnabled())
  ns.Toast.moveStack.Render=render
  ctx.ok(ns.Toast.StartMove())
  ns.Toast.CancelMove()
end)
