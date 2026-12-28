local ct = ...
local M = require("merchant_mocks")(ct)

-- covers: Vendor purchase prompt
-- covers: Always Allowed items
-- The recorded vendor window, the real item guard and its question (shared item decision).
local function lines(ctx)
  local out = {}
  for _, e in ipairs(ctx.ns.Log.Entries()) do out[#out + 1] = e.msg end
  return table.concat(out, "\n")
end

local function buy(ctx, minPrice)
  ctx.ns.db.profile.minPrice = minPrice
  ctx.ns.Log.SetEnabled(true)
  ctx.fire("MERCHANT_SHOW")
  BuyMerchantItem(1, 1)
  return lines(ctx)
end

local function itemId() return tonumber(GetMerchantItemLink(1):match("item:(%d+)")) end

ct.test("a vendor purchase of armor is flagged", { mocks = M.mocks }, function(ctx)
  ctx.ok(buy(ctx, 1):find("category=armor -> flagged", 1, true), "flagged")
end)

ct.test("a purchase under the minimum price is not flagged", { mocks = M.mocks }, function(ctx)
  ctx.ok(buy(ctx, 100000000):find("passed through: below minimum price", 1, true), "below the minimum")
end)

ct.test("an allowed item is not flagged, and stays allowed after a reload", { mocks = M.mocks }, function(ctx)
  ctx.fire("MERCHANT_SHOW")
  ctx.ok(ctx.ns.ItemGuard.Allow(itemId(), "Item", nil), "allow")
  ctx.ok(buy(ctx, 1):find("passed through: allowed", 1, true), "allowed")
  ctx.reload()
  ctx.ok(ctx.ns.ItemGuard.Allowed(itemId()), "still allowed after the reload")
end)

local function ask(ctx)
  buy(ctx, 1)
  local f = ctx.ns.ConfirmPopup.item
  ctx.ok(f and f.frame:IsShown(), "the question is on screen")
  ctx.ok(not lines(ctx):find("purchase call made", 1, true), "nothing is bought while the question is open")
  return f
end

ct.test("Accept buys the item", { mocks = M.mocks }, function(ctx)
  ask(ctx).buttons[3]:Click()
  ctx.ok(lines(ctx):find("purchase call made", 1, true), "bought")
  ctx.ok(not ctx.ns.ConfirmPopup.item.frame:IsShown(), "the question closed")
end)

ct.test("a vendor the client hides still gets the question, and Accept buys the item", { mocks = M.mocks }, function(ctx)
  require("hidden_npc")(ctx)
  ctx.eq(ctx.ns.Adapter.ReadNpcId(_G), nil, "no identity")
  ask(ctx).buttons[3]:Click()
  ctx.ok(lines(ctx):find("purchase call made", 1, true), "bought")
end)

ct.test("Cancel buys nothing and counts the spend as avoided", { mocks = M.mocks }, function(ctx)
  ask(ctx).buttons[1]:Click()
  local text = lines(ctx)
  ctx.ok(text:find("popup: cancel", 1, true), "declined")
  ctx.ok(not text:find("purchase call made", 1, true), "not bought")
  local l = ctx.ns.db.char.ledger
  ctx.eq(l.itemsAvoided, 1, "counted as avoided")
  ctx.eq(l.itemsAvoidedCopper, M.price, "avoided copper")
  ctx.reload()
  ctx.eq(ctx.ns.db.char.ledger.itemsAvoided, 1, "kept after a reload")
end)

ct.test("Always Allow buys, saves the item and keeps it after a reload", { mocks = M.mocks }, function(ctx)
  ask(ctx).buttons[2]:Click()
  ctx.ok(not lines(ctx):find("purchase call made",1,true),"review is not approval")
  ctx.ns.ConfirmPopup.review.buttons[3]:Click()
  ctx.ok(lines(ctx):find("purchase call made", 1, true), "bought")
  ctx.ok(ctx.ns.ItemGuard.Allowed(itemId()), "allowed")
  ctx.reload()
  ctx.ok(ctx.ns.ItemGuard.Allowed(itemId()), "still allowed after the reload")
end)

-- covers: Allowed for 24 hours
ct.test("an item whose 24 hours are over is not counted, and the next login removes it", function(ctx)
  ctx.ns.ItemGuard.Allow(2589, "Item")
  ctx.eq(ctx.entry("setting", "allowed"), 1, "counted")
  ctx.ns.db.char.allowedItems[2589].expires = 1
  ctx.eq(ctx.entry("setting", "allowed"), 0, "not counted after its time")
  ctx.reload()
  ctx.eq(ctx.ns.db.char.allowedItems[2589], nil, "removed")
end)

-- covers: Price limit on allowed items
ct.test("an item allowed at a much lower price is asked about again after a reload", { mocks = M.mocks }, function(ctx)
  ctx.fire("MERCHANT_SHOW")
  ctx.ok(ctx.ns.ItemGuard.Allow(itemId(), "Item", nil, 1), "allowed at 1 copper")
  ctx.reload()
  ctx.character({ money = 1000000 })
  ask(ctx).buttons[2]:Click()
  ctx.ok(not lines(ctx):find("purchase call made",1,true),"review is not approval")
  ctx.ns.ConfirmPopup.review.buttons[3]:Click()
  ctx.eq(ctx.ns.ItemGuard.AllowedInfo(itemId()).price, 1, "an attempt keeps the previous price")
  ctx.character({ money = 1000000 - M.price })
  ctx.eq(ctx.ns.ItemGuard.AllowedInfo(itemId()).price, M.price, "Always Allow takes the new price")
end)

ct.test("in combat the question still shows and Accept still buys", { mocks = M.mocks }, function(ctx)
  ctx.combat(true)
  ask(ctx).buttons[3]:Click()
  ctx.ok(lines(ctx):find("purchase call made", 1, true), "bought in combat")
end)

-- covers: Vendor purchase prompt
ct.test("a closed merchant expires a pending exception without counting a saving",{mocks=M.mocks},function(ctx)
  local p=ctx.ns.ConfirmPopup
  ask(ctx).buttons[2]:Click()
  ctx.ok(p.review.frame:IsShown())
  ctx.fire("MERCHANT_CLOSED")
  ctx.ok(not p.review.frame:IsShown())
  p.review.buttons[3]:Click()
  ctx.ok(not lines(ctx):find("purchase call made",1,true))
  ctx.ok(not ctx.ns.ItemGuard.Allowed(itemId()))
  ctx.eq(ctx.ns.db.char.ledger.itemsAvoided,0)
end)
