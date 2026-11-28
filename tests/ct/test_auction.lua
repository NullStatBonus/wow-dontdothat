local ct = ...

-- covers: Debug off by default
-- Forever only: the retail-style commodity purchase, totalled from the recorded quote and run through the real item guard.
-- The question is a StaticPopup that the fake client cannot show yet, so the answer is not clicked here.
local function quote(i) return { recording = "C_AuctionHouse.GetCommoditySearchResultInfo(2589," .. i .. ")" } end

ct.test("a commodity purchase is totalled from the quote and flagged", { clients = { "forever" }, mocks = {
  ["C_AuctionHouse.GetNumCommoditySearchResults"] = { { recording = "C_AuctionHouse.GetNumCommoditySearchResults(2589)" } },
  ["C_AuctionHouse.GetCommoditySearchResultInfo"] = { quote(1), quote(2), quote(3) },
  ["C_Item.GetItemInfoInstant"] = { returns = { 2589, "Armor", "Cloth", "INVTYPE_CHEST", 132793, 4, 1 } },
} }, function(ctx)
  ctx.ns.db.profile.minPrice = 1
  ctx.ns.Log.SetEnabled(true)
  C_AuctionHouse.ConfirmCommoditiesPurchase(2589, 2)
  local out = {}
  for _, e in ipairs(ctx.ns.Log.Entries()) do out[#out + 1] = e.msg end
  local text = table.concat(out, "\n")
  ctx.ok(text:find("items: ah nil total=52 category=armor -> flagged", 1, true), text)
end)
