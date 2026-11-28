local ct = ...
local M = require("merchant_mocks")(ct)

-- covers: Debug off by default
-- The recorded vendor window and the real item guard. The question itself is a StaticPopup, which the fake client does not
-- draw ("popup: could not be shown"), so the click-through stays in tests/item_guard_test.lua; these tests check the decision.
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
