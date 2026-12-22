local H = require("harness")

-- Pinned styling, focus, tooltips, sample priority and close are exercised against the
-- actual bundled widgets in tests/ct/test_surfaces.lua.
test("missing explanation controls never create a fallback or steal a trainer click", function()
  local ns = {}
  H.load("DontDoThat/UI/Helpers.lua",ns)
  H.load("DontDoThat/UI/InfoBubble.lua",ns)
  local verdict = {tier="deferLow",reason="Wait",cost=500}
  falsy(ns.InfoBubble.Create({},verdict))
  falsy(ns.InfoBubble.ShowSample(verdict))
  falsy(ns.InfoBubble.IsSampleShown())
  ns.LTTProvider=function() error("broken provider") end
  falsy(ns.InfoBubble.Create({},verdict))
  falsy(ns.InfoBubble.ShowSample(verdict))
end)

test("the public trainer indicator receives the localized reason and the next row's cost", function()
  local options
  local lib={NewControl=function(_,o)
    options=o
    return {frame={},Resize=function() end,Refresh=function() end}
  end}
  local ns={LTTProvider=function() return lib end}
  H.load("DontDoThat/UI/Helpers.lua",ns)
  H.load("DontDoThat/UI/InfoBubble.lua",ns)
  local frame=ns.InfoBubble.Create({},{tier="deferLow",reason="Wait",cost=500})
  eq(options.title,"(i)")
  eq(options.emphasis,"plain")
  eq(options.tip,"Not worth buying yet\nWait\nCosts 5s")
  truthy(options.tip:find("Costs 5s",1,true))
  ns.InfoBubble.Refresh(frame,{tier="defer",reason="New reason",cost=10000})
  truthy(options.tip:find("New reason",1,true))
  truthy(options.tip:find("Costs 1g",1,true))
  falsy(options.tip:find("Wait",1,true))
end)
