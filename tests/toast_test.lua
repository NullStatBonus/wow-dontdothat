local H = require("harness")
local F = require("fakeframes")

local function fresh(cfg)
  local ns={db={profile={toast=cfg}}}
  for _,file in ipairs({"Helpers","Style","Toast"}) do H.load("DontDoThat/UI/"..file..".lua",ns) end
  return ns
end
local v={tier="defer",cost=12345,costIsEstimate=true,reason="Rank 3 is barely better than rank 2."}

test("toast: text, accent and estimated cost share one queue item",function()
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
  ns.LTTProvider=function() return ui end
  truthy(ns.Toast.Show(v,"Frostbolt"))
  eq(captured.title,"Save your gold  Frostbolt costs about 1g 23s 45c.")
  eq(captured.subtitle,v.reason)
  truthy(captured.accent)
  falsy(ns.Toast.ShowSample(v,"Sample"))
  options.notify(captured,"expire")
  truthy(ns.Toast.Show({reason="short"},"Thing"))
  eq(captured.title,"Thing")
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

test("toast: profile appearance remains independent and invalid percentages fall back",function()
  local cfg={bgAlpha=0,textAlpha=40,iconAlpha=70,scale=150}
  local ns=fresh(cfg)
  local style=ns.Toast.Appearance()
  eq(style.background,0); eq(style.text,.4); eq(style.icon,.7); eq(style.scale,1.5)
  cfg.bgAlpha="x";cfg.scale=999;cfg.textAlpha=nil
  style=ns.Toast.Appearance()
  eq(style.background,1);eq(style.scale,1);eq(style.text,1)
  ns.db=nil
  falsy(ns.Toast.StartMove())
  ns.Toast.ResetPosition()
end)
