local ct = ...

-- covers: Isolated shared samples
ct.test("independent notice previews keep their default bounds", function(ctx)
  local host = NoticeHosts.DontDoThat
  if host then
    ctx.ok(host.LTTProvider(16,"NewProfilesPage"),"active shared provider")
    ctx.ok(host.Options.Open("profiles"),"Profiles opens across load orders")
    local w = host.Options.Window()
    ctx.ok(w.profiles and not w.pane,"shared Profiles")
    w.Close()
  end
  local commands = {KeepThat="/kt preview toast", ClosestVendor="/cvn preview notice", DontDoThat="/ddt preview toast"}
  local function preview()
    for _, name in ipairs(ctx.ns.order) do ctx.slash(commands[name]) end
  end
  local function measure(report)
    local frames = {}
    if NoticeHosts.ClosestVendor then frames.ClosestVendor = ClosestVendorSampleToast end
    for _, frame in ipairs({UIParent:GetChildren()}) do
      if frame:IsVisible() and frame:GetNumPoints() > 0 then
        local point,_,_,_,y = frame:GetPoint()
        if point=="TOP" and y==-140 and frame:GetWidth()==280 then frames.KeepThat=frame end
      end
    end
    local bounds = {}
    for _, name in ipairs(ctx.ns.order) do
      -- A joined addon has no frame of its own. LibThatThat places the shared stack.
      if name~="DontDoThat" then
      local f = assert(frames[name], name)
      assert(f:IsVisible() and f:GetHeight()>0, name)
      local k = f:GetEffectiveScale()/UIParent:GetEffectiveScale()
      -- CheckThat 1.5 fixes UIParent's screen rectangle at load. Project each
      -- measured TOP offset into the new size instead of assuming a new origin.
      local point,_,relative,dx = f:GetPoint()
      ctx.eq(point, "TOP", name.." anchor")
      ctx.eq(relative, "TOP", name.." parent anchor")
      local y = UIParent:GetTop()-f:GetTop()*k
      local w,h = f:GetWidth()*k, f:GetHeight()*k
      local x = (UIParent:GetWidth()-w)/2 + dx*k
      ctx.eq(w,280,name.." standard width")
      assert(x>=0 and y>=0 and x+w<=UIParent:GetWidth()+0.1 and y+h<=UIParent:GetHeight()+0.1,
        name.." outside screen: "..x..","..y.." "..w.."x"..h)
      if report then
        local pin = NoticeHosts[name].LibThatThatPins[1]
        io.write(("%s pin=%d active=%d rect=%.1f,%.1f %.1fx%.1f\n"):format(
          name,pin.minor,select(2,LibStub:GetLibrary("LibThatThat-1.0")),x,y,w,h))
      end
      bounds[#bounds+1]={name=name,top=y,bottom=y+h}
      end
    end
    table.sort(bounds,function(a,b) return a.top<b.top end)
    for i=2,#bounds do
      local a,b=bounds[i-1],bounds[i]
      assert(b.top>=a.bottom, a.name.." ends at "..a.bottom..", "..b.name.." starts at "..b.top)
    end
  end
  local function check()
    local shown = 0
    local observer = host and assert(host.LTTProvider(21).ObserveNotices("DDT notice test "..tostring({}), function(event,record)
      if event=="shown" and record.source=="DontDoThat" and record.temporary then shown=shown+1 end
    end))
    ctx.advance(.1)
    shown = 0 -- drop the history, which arrives on the next update
    preview()
    measure()
    ctx.advance(.10)
    measure()
    ctx.advance(.15)
    measure(true)
    if observer then ctx.eq(shown,1,"one shared sample"); observer.Release() end
    ctx.advance(5)
  end
  UIParent:SetSize(1280,900)
  check()
  UIParent:SetSize(940,540)
  check()
  UIParent:SetSize(580,420)
  check()
  ctx.reload()
  host = NoticeHosts.DontDoThat
  check()
end)
