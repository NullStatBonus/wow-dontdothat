local ct = ...
local M = require("merchant_mocks")(ct)

-- covers: Vendor purchase prompt, Always Allowed items
-- The recorded vendor window, the real item guard and its question (a StaticPopup the fake client draws and answers).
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
  local f = StaticPopup_FindVisible("DONTDOTHAT_CONFIRM_ITEM")
  ctx.ok(f, "the question is on screen")
  ctx.ok(not lines(ctx):find("purchase call made", 1, true), "nothing is bought while the question is open")
  return f
end

ct.test("Accept buys the item", { mocks = M.mocks }, function(ctx)
  ask(ctx):GetButton1():Click()
  ctx.ok(lines(ctx):find("purchase call made", 1, true), "bought")
  ctx.ok(not StaticPopup_FindVisible("DONTDOTHAT_CONFIRM_ITEM"), "the question closed")
end)

ct.test("Cancel buys nothing and counts the spend as avoided", { mocks = M.mocks }, function(ctx)
  ask(ctx):GetButton2():Click()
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
  ask(ctx):GetButton3():Click()
  ctx.ok(lines(ctx):find("purchase call made", 1, true), "bought")
  ctx.ok(ctx.ns.ItemGuard.Allowed(itemId()), "allowed")
  ctx.reload()
  ctx.ok(ctx.ns.ItemGuard.Allowed(itemId()), "still allowed after the reload")
end)

ct.test("in combat the question still shows and Accept still buys", { mocks = M.mocks }, function(ctx)
  ctx.combat(true)
  ask(ctx):GetButton1():Click()
  ctx.ok(lines(ctx):find("purchase call made", 1, true), "bought in combat")
end)
