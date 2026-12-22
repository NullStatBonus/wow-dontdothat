local ct = ...

-- covers: Auction house purchase prompt
-- Forever only: the retail-style commodity purchase, totalled from the recorded quote and run through the real item guard.
local function quote(i) return { recording = "C_AuctionHouse.GetCommoditySearchResultInfo(2589," .. i .. ")" } end

ct.test("a commodity purchase is totalled from the quote and flagged", { clients = { "forever" }, mocks = {
  ["C_AuctionHouse.GetNumCommoditySearchResults"] = { { recording = "C_AuctionHouse.GetNumCommoditySearchResults(2589)" } },
  ["C_AuctionHouse.GetCommoditySearchResultInfo"] = { quote(1), quote(2), quote(3) },
  ["C_Item.GetItemInfoInstant"] = { returns = { 2589, "Armor", "Cloth", "INVTYPE_CHEST", 132793, 4, 1 } },
  ["C_Item.GetItemInfo"] = { returns = { "Linen Cloth", "|cffffffff|Hitem:2589::::::::|h[Linen Cloth]|h|r" } },
} }, function(ctx)
  ctx.ns.db.profile.minPrice = 1
  ctx.ns.Log.SetEnabled(true)
  local lib = ctx.ns.LTTProvider(17)
  local status, make = nil, lib.NewStatus
  lib.NewStatus = function(...)
    local rendered = make(...)
    status = status or rendered
    return rendered
  end
  C_AuctionHouse.ConfirmCommoditiesPurchase(2589, 2)
  lib.NewStatus = make
  local out = {}
  for _, e in ipairs(ctx.ns.Log.Entries()) do out[#out + 1] = e.msg end
  local text = table.concat(out, "\n")
  ctx.ok(text:find("items: ah Linen Cloth total=52 category=armor -> flagged", 1, true), text)
  local f = ctx.ns.ConfirmPopup.item
  ctx.ok(f and f.frame:IsShown(), "the question is on screen")
  local q = status.message:GetText()
  ctx.ok(q:find("Linen Cloth", 1, true), q)
  ctx.ok(not text:find("purchase call made", 1, true), "nothing is bought while the question is open")
end)
