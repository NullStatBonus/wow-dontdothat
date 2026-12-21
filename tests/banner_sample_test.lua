local H = require("harness")
local F = require("fakeframes")

test("warning banner: recommendation in words; HideSample never hides a real warning", function()
  local restore=F.install()
  local label,message
  local ui={NewStatus=function(parent)
    return {frame=parent,Render=function(_,_,title,text)
      label,message=title,text
      return 52
    end}
  end}
  UIParent.GetWidth=function() return 920 end
  local ns={LTTProvider=function() return ui end}
  H.load("DontDoThat/UI/Helpers.lua",ns)
  H.load("DontDoThat/UI/AlertBanner.lua",ns)
  local v={tier="deferLow",cost=100,reason="Why."}
  truthy(ns.AlertBanner.ShowSample(v,"Sample"))
  local f=F.frames[1]
  truthy(f:IsShown())
  eq(label,"Not worth buying yet")
  truthy(ns.AlertBanner.HideSample()); falsy(f:IsShown())
  ns.AlertBanner.ShowSample(v,"Sample")
  ns.AlertBanner.Show(v,"Real")
  falsy(ns.AlertBanner.HideSample()); truthy(f:IsShown())
  eq(message,"Real costs 1s.\nWhy.")
  ns.AlertBanner.ShowSample(v,"Sample")
  eq(message,"Real costs 1s.\nWhy.")
  restore()
end)

test("a failed toast uses one status without replaying chat or sound",function()
  local ns={}
  H.load("DontDoThat/UI/Alert.lua",ns)
  local count=0
  ns.AlertBanner={Show=function() count=count+1;return true end}
  ns.Toast={Show=function() return true end}
  truthy(ns.Alert.ShowVisual({}, "X"))
  eq(count,0)
  ns.Toast.Show=function() return false end
  truthy(ns.Alert.ShowVisual({}, "X"))
  eq(count,1)
end)
