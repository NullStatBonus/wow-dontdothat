local H = require("harness")
local F = require("fakeframes")

local v={tier="defer",cost=12345,costIsEstimate=true,reason="Rank 3 is barely better than rank 2."}
local function fresh(cfg)
  local ns={name="DontDoThat",db={profile={toast=cfg}}}
  for _,file in ipairs({"Helpers","Style","Toast"}) do H.load("DontDoThat/UI/"..file..".lua",ns) end
  return ns
end

-- Shared notices as LibThatThat minor 21 answers them.
local function joined(ns,profile,answer)
  local bus={sent={},cancelled={},migrated={},scopes={}}
  local lib={
    CapturePosition=function() return {point="TOP",x=7,y=-9} end,
    RegisterNotices=function(id,o)
      bus.id,bus.options=id,o
      return {
        Send=function(n) bus.sent[#bus.sent+1]=n;if answer then return answer(n) end;return true end,
        Cancel=function(key) bus.cancelled[#bus.cancelled+1]=key or "all";return true end,
        SetScope=function(s) bus.scopes[#bus.scopes+1]=s;return true end,
        Migrate=function(old) bus.migrated[#bus.migrated+1]=old or "none";return true end,
        Look=function() return bus.look or {scale=1,opacity=.85} end,
        SetLook=function(fields,all) bus.set={fields,all};return true end,
      }
    end,
  }
  ns.LTTProvider=function() return lib end
  bus.db={sv={},profile=profile or {},GetCurrentProfile=function() return bus.scope or "Raid" end}
  ns.Toast.SyncProfile(bus.db)
  return bus
end

test("notice text: name and advice, then price and earn-back time",function()
  local ns=fresh()
  ns.EarnBack={Line=function(cost) return cost and "Earn it back." end}
  local c=ns.UIHelpers.NoticeContent(v,"Frostbolt")
  eq(c.title,"Frostbolt  Save your gold")
  eq(c.detail,"Costs about 1g 23s 45c. Earn it back.")
  c=ns.UIHelpers.NoticeContent({tier="info",cost=100},"Slow Fall")
  eq(c.title,"Slow Fall  Optional"); eq(c.detail,"Costs 1s. Earn it back.")
  c=ns.UIHelpers.NoticeContent({tier="defer",reason="Why."},"Thing")
  eq(c.detail,"Why.","no price is invented")
  c=ns.UIHelpers.NoticeContent({name="Frostbolt",tier="defer",cost=100},"Sample: Frostbolt",true)
  eq(c.title,"Frostbolt  Save your gold"); eq(c.detail,"Sample: Costs 1s. Earn it back.")
  eq(ns.UIHelpers.NoticeContent(nil).title,"This purchase")
end)

test("toast: a warning is one shared notice with its kind, urgency and sound",function()
  local ns=fresh()
  local bus=joined(ns)
  eq(bus.id,"DontDoThat"); eq(bus.options.category,"money"); eq(bus.options.saved,bus.db.sv); eq(bus.options.scope,"Raid")
  local sound={id=7,channel="SFX"}
  truthy(ns.Toast.Show(v,"Frostbolt",sound))
  local n=bus.sent[1]
  eq({n.type,n.key,n.urgency,n.temporary},{"save_gold","warning","high"})
  eq(n.sound,sound)
  ns.Toast.Show({tier="deferLow",cost=1},"A"); ns.Toast.Show({tier="info",cost=1},"B"); ns.Toast.Show({cost=1},"C")
  eq({bus.sent[2].type,bus.sent[3].type,bus.sent[4].type},{"not_yet","optional","warning"})
  for i=2,4 do eq(bus.sent[i].urgency,"normal","never held in combat") end
  eq(bus.cancelled,{"all","all","all","all"},"the newest warning replaces the last")
end)

test("toast: a sample is temporary, silent and gives way to a real warning",function()
  local ns=fresh()
  local bus=joined(ns)
  truthy(ns.Toast.ShowSample(v,"Sample: X"))
  local n=bus.sent[1]
  eq({n.type,n.key,n.temporary},{"sample","sample",true}); eq(n.sound,nil)
  ns.Toast.HideSample()
  eq(bus.cancelled[#bus.cancelled],"sample")
  ns.Toast.Show(v,"Real")
  falsy(ns.Toast.ShowSample(v,"Sample: X"),"a real warning is on screen")
  bus.options.notify("expired",{key="warning",type="save_gold"})
  truthy(ns.Toast.ShowSample(v,"Sample: X"))
end)

test("toast: a muted notice counts as shown, a refused one does not",function()
  local ns=fresh()
  joined(ns,nil,function() return true,"muted" end)
  truthy(ns.Toast.Show(v,"Real"))
  truthy(ns.Toast.ShowSample(v,"X"),"nothing is on screen")
  ns=fresh()
  joined(ns,nil,function() return nil,"sound" end)
  falsy(ns.Toast.Show(v,"Real"))
end)

test("toast: the old place moves once for each profile, never for test settings",function()
  local restore=F.install()
  local ns=fresh()
  ns.TestSettings={PROFILE="DDT test"}
  local bus=joined(ns,{toast={point={point="TOP",relPoint="TOP",x=7,y=-9}}})
  eq(bus.migrated,{{point="TOP",x=7,y=-9}})
  bus.scope,bus.db.profile="Other",{}
  ns.Toast.SyncProfile(bus.db)
  eq(bus.scopes,{"Other"}); eq(bus.migrated[2],"none")
  bus.scope="DDT test"
  ns.Toast.SyncProfile(bus.db)
  eq(#bus.migrated,2,"no mark for the temporary profile")
  restore()
end)

test("toast: without shared notices the old toast shows and never plays the sound itself",function()
  local restore=F.install()
  local captured,options
  local ui={FitPosition=function() end,NewToastQueue=function(_,width,capacity,opts)
    eq(width,280);eq(capacity,1)
    options=opts
    return {
      Push=function(item) captured=item;opts.notify(item,"show");return true end,
      Refresh=function() return 72 end,
      Cancel=function() end,
    }
  end}
  local ns=fresh()
  ns.LTTProvider=function(minimum) if minimum<=20 then return ui end end
  ns.Toast.SyncProfile({GetCurrentProfile=function() return "Raid" end})
  falsy(ns.Toast.Notices())
  truthy(ns.Toast.Show(v,"Frostbolt"))
  eq(captured.title,"Frostbolt  Save your gold")
  eq(captured.subtitle,"Costs about 1g 23s 45c.")
  truthy(captured.accent)
  falsy(ns.Toast.ShowSample(v,"Sample"))
  options.notify(captured,"expire")
  truthy(ns.Toast.ShowSample(v,"Sample"))
  truthy(ns.Toast.Show(v,"Real"),"a real warning replaces a sample")
  eq(#F.frames,1,"one anchor")
  restore()
end)

test("toast: rejected and thrown presentation never creates an extra renderer",function()
  local restore=F.install()
  local ns=fresh()
  local attempts=0
  ns.LTTProvider=function()
    return {NewToastQueue=function()
      return {
        Push=function() attempts=attempts+1; if attempts==1 then return false end; error("failed") end,
        Cancel=function() end,
      }
    end}
  end
  falsy(ns.Toast.Show(v,"Real"))
  falsy(ns.Toast.Show(v,"Real"))
  eq(attempts,2)
  eq(#F.frames,1,"one unpainted anchor")
  restore()
end)

test("toast: the old look is read from the profile and invalid percentages fall back",function()
  local cfg={bgAlpha=0,textAlpha=40,iconAlpha=70,scale=150}
  local ns=fresh(cfg)
  local style=ns.Toast.Appearance()
  eq(style.background,0); eq(style.text,.4); eq(style.icon,.7); eq(style.scale,1.5)
  cfg.bgAlpha="x";cfg.scale=999;cfg.textAlpha=nil
  style=ns.Toast.Appearance()
  eq(style.background,1);eq(style.scale,1);eq(style.text,1)
end)

test("toast: a changed look moves whole, with its place, in shared units",function()
  local restore=F.install()
  local function moved(toast) return joined(fresh(),{toast=toast}).migrated[1] end
  local function whole(scale,opacity,text,icon,color)
    return {point="TOP",x=7,y=-9,scale=scale,opacity=opacity,textOpacity=text,iconOpacity=icon,color=color or {0,0,0}}
  end
  eq(moved({bgAlpha=100,textAlpha=100,scale=100}),"none")
  eq(moved({scale=150}),whole(1.5,1,1,1),"values at the old default go along")
  eq(moved({bgAlpha=30}),whole(1,.3,1,1))
  eq(moved({textAlpha=60}),whole(1,1,.6,.6),"the old text setting also dimmed the icon")
  eq(moved({textAlpha=60,iconAlpha=70,color={.2,.3,.4}}),whole(1,1,.6,.7,{.2,.3,.4}))
  eq(moved({bgAlpha="x",scale=999,color={2,0,0}}),"none","broken values count as unchanged")
  eq(moved({color={0,0,0}}),"none","black is the default")
  restore()
end)

test("toast: the command values keep their percent units, with and without shared notices",function()
  local ns=fresh()
  local bus=joined(ns)
  eq(ns.Toast.Percent("bgAlpha",{}),85); eq(ns.Toast.Percent("textAlpha",{}),100)
  ns.Toast.SetPercent("scale",150,{})
  eq(bus.set[1],{scale=1.5})
  ns.Toast.SetPercent("textAlpha",50,{})
  eq(bus.set[1],{textOpacity=.5,iconOpacity=.5})
  ns.Toast.SetPercent("textAlpha",50,{toast={iconAlpha=70}})
  eq(bus.set[1],{textOpacity=.5},"an icon value of its own stays")
  ns.Toast.ResetLook()
  eq(bus.set[2],false,"a reset never changes other addons")
  ns=fresh()
  local p={toast={scale=80}}
  eq(ns.Toast.Percent("scale",p),80); eq(ns.Toast.Percent("bgAlpha",p),100)
  ns.Toast.SetPercent("bgAlpha",40,p)
  eq(p.toast,{scale=80,bgAlpha=40})
end)
