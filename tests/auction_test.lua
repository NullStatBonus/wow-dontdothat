local H = require("harness")

local function setup(env, runs)
  local ns = {}
  ns.ItemGuard = {
    Trace = function() end,
    Run = function(surface, name, link, total, proceed, isBid)
      runs[#runs + 1] = { name = name, link = link, total = total, isBid = isBid, proceed = proceed }
      return proceed()
    end,
  }
  H.load("DontDoThat/Intercepts/Auction.lua", ns)
  ns.Auction.Install(env)
  return ns
end

-- name, texture, count, quality, canUse, level, levelColHeader, minBid, minIncrement, buyoutPrice, ..., owner (14th)
local function legacy(rows)
  local env = { bought = {} }
  env.GetAuctionItemInfo = function(_, i)
    local r = rows[i]
    if not r then return nil end
    return r.name, 0, r.count or 1, 1, true, 1, "", 100, 10, r.buyout, 0, nil, nil, r.owner
  end
  env.GetAuctionItemLink = function(_, i) return rows[i] and rows[i].link end
  env.PlaceAuctionBid = function(t, i, amount) env.bought[#env.bought + 1] = { t, i, amount } end
  return env
end

test("legacy bids from the Bids tab are guarded, own auctions are not", function()
  local runs = {}
  local env = legacy({ { name = "A", link = "|Hitem:1|h[A]|h", buyout = 500, owner = "X" } })
  local ns = setup(env, runs)
  local logs = {}
  ns.Log = { Add = function(fmt, ...) logs[#logs + 1] = fmt:format(...) end }
  env.PlaceAuctionBid("bidder", 1, 500)
  eq(#runs, 1)
  eq(logs[#logs], "items: auction bidder 1 checked (500)", "the Bids tab has its own log line")
  ns.Log = nil
  env.PlaceAuctionBid("owner", 1, 500)
  eq(#runs, 1)
  env.PlaceAuctionBid("list", 1, 500)
  eq(#runs, 2)
end)

test("legacy: a buyout is not a bid, a lower amount is", function()
  local runs = {}
  local env = legacy({ { name = "A", link = "|Hitem:1|h[A]|h", buyout = 500, owner = "X" },
    { name = "B", link = "|Hitem:2|h[B]|h", buyout = 0, owner = "X" } })
  setup(env, runs)
  env.PlaceAuctionBid("list", 1, 500)
  eq(runs[1].isBid, false)
  env.PlaceAuctionBid("list", 1, 300)
  eq(runs[2].isBid, true)
  env.PlaceAuctionBid("list", 2, 300)
  eq(runs[3].isBid, true, "no buyout price: always a bid")
end)

test("legacy: accepting after the list changed drops the purchase", function()
  local rows = { { name = "A", link = "|Hitem:1|h[A]|h", buyout = 500, owner = "X" } }
  local env = legacy(rows)
  local runs = {}
  local ns = setup(env, runs)
  ns.ItemGuard.Run = function(surface, name, link, total, proceed, isBid) runs[#runs + 1] = { proceed = proceed } end
  env.PlaceAuctionBid("list", 1, 500)
  rows[1] = { name = "B", link = "|Hitem:2|h[B]|h", buyout = 500, owner = "X" } -- the list was searched again
  eq(runs[1].proceed(), false)
  eq(#env.bought, 0)
  rows[1] = { name = "A", link = "|Hitem:1|h[A]|h", buyout = 500, owner = "X" }
  runs[1].proceed()
  eq(#env.bought, 1)
end)

test("legacy: a different seller or buyout at the same index drops the purchase", function()
  local rows = { { name = "A", link = "|Hitem:1|h[A]|h", buyout = 500, owner = "X" } }
  local env = legacy(rows)
  local runs = {}
  local ns = setup(env, runs)
  ns.ItemGuard.Run = function(_, _, _, _, proceed) runs[#runs + 1] = { proceed = proceed } end
  env.PlaceAuctionBid("list", 1, 500)
  rows[1].owner = "Y"
  eq(runs[1].proceed(), false)
  rows[1].owner = "X"; rows[1].buyout = 900
  eq(runs[1].proceed(), false)
  eq(#env.bought, 0)
end)

test("legacy: a seller name that loads late does not drop the purchase", function()
  local rows = { { name = "A", link = "|Hitem:1|h[A]|h", buyout = 500, owner = nil } }
  local env = legacy(rows)
  local runs = {}
  local ns = setup(env, runs)
  ns.ItemGuard.Run = function(_, _, _, _, proceed) runs[#runs + 1] = { proceed = proceed } end
  env.PlaceAuctionBid("list", 1, 500)
  rows[1].owner = "X"
  runs[1].proceed()
  eq(#env.bought, 1)
end)

test("modern PlaceBid: accepting after the auction changed drops the purchase", function()
  local info = { itemLink = "|Hitem:1|h[A]|h", buyoutAmount = 500 }
  local placed = {}
  local env = { C_AuctionHouse = { GetAuctionInfoByID = function() return info end,
    PlaceBid = function(id, amount) placed[#placed + 1] = { id, amount } end } }
  local runs = {}
  local ns = setup(env, runs)
  ns.ItemGuard.Run = function(_, _, _, _, proceed, isBid) runs[#runs + 1] = { proceed = proceed, isBid = isBid } end
  env.C_AuctionHouse.PlaceBid(7, 500)
  eq(runs[1].isBid, false)
  env.C_AuctionHouse.PlaceBid(7, 200)
  eq(runs[2].isBid, true)
  info = { itemLink = "|Hitem:2|h[B]|h", buyoutAmount = 500 }
  eq(runs[1].proceed(), false)
  eq(#placed, 0)
  info = { itemLink = "|Hitem:1|h[A]|h", buyoutAmount = 500 }
  runs[1].proceed()
  eq(#placed, 1)
end)

test("legacy: a different stack size at the same index drops the purchase", function()
  local rows = { { name = "A", link = "|Hitem:1|h[A]|h", buyout = 500, owner = "X", count = 20 } }
  local env = legacy(rows)
  local runs = {}
  for _, listType in ipairs({ "list", "bidder" }) do
    local ns = setup(env, runs)
    ns.ItemGuard.Run = function(_, _, _, _, proceed) runs[#runs + 1] = { proceed = proceed } end
    env.PlaceAuctionBid(listType, 1, 500)
    rows[1].count = 1 -- a sort put a 1-stack at the same price here
    eq(runs[#runs].proceed(), false, listType)
    eq(#env.bought, 0)
    rows[1].count = 20
    runs[#runs].proceed()
    eq(#env.bought, 1)
    env.bought = {}
    ns.Auction.Reset(); env.PlaceAuctionBid = function(t, i, a) env.bought[#env.bought + 1] = { t, i, a } end
  end
end)

test("modern PlaceBid: a changed quantity drops the purchase", function()
  local info = { itemLink = "|Hitem:1|h[A]|h", buyoutAmount = 500, quantity = 20 }
  local placed = {}
  local env = { C_AuctionHouse = { GetAuctionInfoByID = function() return info end,
    PlaceBid = function(id, amount) placed[#placed + 1] = { id, amount } end } }
  local runs = {}
  local ns = setup(env, runs)
  ns.ItemGuard.Run = function(_, _, _, _, proceed) runs[#runs + 1] = { proceed = proceed } end
  env.C_AuctionHouse.PlaceBid(7, 500)
  info = { itemLink = "|Hitem:1|h[A]|h", buyoutAmount = 500, quantity = 1 }
  eq(runs[1].proceed(), false)
  eq(#placed, 0)
end)

test("the guard gets the quantity from the Era row, the Forever auction and the Forever commodity", function()
  local got
  local function watch(ns) ns.ItemGuard.Run = function(_, _, _, _, _, _, quantity) got = quantity end end
  local env = legacy({ { name = "A", link = "|Hitem:1|h[A]|h", buyout = 500, owner = "X", count = 20 } })
  watch(setup(env, {}))
  env.PlaceAuctionBid("list", 1, 500); eq(got, 20)
  local modern = { C_AuctionHouse = { PlaceBid = function() end, ConfirmCommoditiesPurchase = function() end,
    GetAuctionInfoByID = function() return { itemLink = "|Hitem:1|h[A]|h", buyoutAmount = 500 } end, -- no quantity field in the game
    GetNumCommoditySearchResults = function() return 1 end,
    GetCommoditySearchResultInfo = function() return { quantity = 50, unitPrice = 10 } end } }
  local ns = setup(modern, {})
  ns.Adapter = { ReadItemInfo = function() return "A" end }
  watch(ns)
  modern.C_AuctionHouse.PlaceBid(7, 500); eq(got, 1)
  modern.C_AuctionHouse.ConfirmCommoditiesPurchase(1, 5); eq(got, 5)
  got = nil
  modern.C_AuctionHouse.ConfirmCommoditiesPurchase(1, 80)
  eq(got, nil, "an incomplete quote never enters the guard")
end)

-- covers: Complete commodity quotes
test("incomplete and empty quotes pass through once, complete quotes total multiple rows", function()
  local runs, calls, count = {}, 0, 1
  local api = {
    ConfirmCommoditiesPurchase = function(id, quantity, arg)
      eq(id, 1); eq(quantity, 10); eq(arg, "extra")
      calls = calls + 1
    end,
    GetNumCommoditySearchResults = function() return count end,
    GetCommoditySearchResultInfo = function(_, i)
      return { quantity = i == 1 and 2 or 8, unitPrice = i * 10 }
    end,
  }
  local ns = setup({ C_AuctionHouse = api }, runs)
  ns.Adapter = { ReadItemInfo = function() return "A" end }
  api.ConfirmCommoditiesPurchase(1, 10, "extra")
  eq(#runs, 0); eq(calls, 1)
  count = 0
  api.ConfirmCommoditiesPurchase(1, 10, "extra")
  eq(#runs, 0); eq(calls, 2)
  count = 2
  api.ConfirmCommoditiesPurchase(1, 10, "extra")
  eq(#runs, 1); eq(runs[1].total, 180); eq(calls, 3)
end)

test("commodity question requires a still-complete quote at the same price",function()
  local price,qty,check=10,10
  local api={
    ConfirmCommoditiesPurchase=function() error("not approved") end,
    GetNumCommoditySearchResults=function() return 1 end,
    GetCommoditySearchResultInfo=function() return {quantity=qty,unitPrice=price} end,
  }
  local ns=setup({C_AuctionHouse=api},{})
  ns.Adapter={ReadItemInfo=function() return "A" end}
  ns.ItemGuard.Run=function(_,_,_,_,_,_,_,current) check=current end
  api.ConfirmCommoditiesPurchase(1,10)
  truthy(check())
  price=11
  falsy(check())
  price,qty=10,9
  falsy(check())
end)
