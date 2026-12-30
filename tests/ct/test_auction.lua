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
  C_AuctionHouse.ConfirmCommoditiesPurchase(2589, 2)
  local out = {}
  for _, e in ipairs(ctx.ns.Log.Entries()) do out[#out + 1] = e.msg end
  local text = table.concat(out, "\n")
  ctx.ok(text:find("items: ah Linen Cloth total=52 category=armor -> flagged", 1, true), text)
  local f = StaticPopup_FindVisible("DONTDOTHAT_CONFIRM_AUCTION")
  ctx.ok(f, "the question is on screen")
  local q = f:GetTextFontString():GetText()
  ctx.ok(q:find("Linen Cloth", 1, true), q)
  ctx.ok(not text:find("purchase call made", 1, true), "nothing is bought while the question is open")
end)

-- covers: Auction house purchase prompt
-- An item auction (not a commodity), answered on the game's own dialog.
local CHEST = "|cffffffff|Hitem:2589::::::::|h[Quiver]|h|r"
local item = { clients = { "forever" }, mocks = {
  ["C_AuctionHouse.GetAuctionInfoByID"] = { returns = { { itemLink = CHEST, buyoutAmount = 5000, quantity = 1 } } },
  ["C_AuctionHouse.PlaceBid"] = { returns = {} },
  ["C_Item.GetItemInfoInstant"] = { returns = { 2589, "Armor", "Cloth", "INVTYPE_CHEST", 132793, 4, 1 } },
} }
local function made(ctx)
  for _, e in ipairs(ctx.ns.Log.Entries()) do
    if e.msg:find("purchase call made", 1, true) then return true end
  end
  return false
end
local function bids(ctx) return ctx.mockCalls("C_AuctionHouse.PlaceBid") end
local function buyout(ctx)
  local before = bids(ctx)
  ctx.ns.db.profile.minPrice = 1
  ctx.ns.Log.SetEnabled(true)
  C_AuctionHouse.PlaceBid(7, 5000)
  local f = StaticPopup_FindVisible("DONTDOTHAT_CONFIRM_AUCTION")
  ctx.ok(f, "the game's dialog asks")
  ctx.ok(not made(ctx), "nothing is bought while the question is open")
  ctx.eq(bids(ctx), before, "no bid while the question is open")
  return f
end

ct.test("Accept on the auction question buys and closes it", item, function(ctx)
  local before = bids(ctx)
  buyout(ctx):GetButton1():Click()
  ctx.ok(made(ctx), "bought")
  ctx.eq(bids(ctx), before + 1, "exactly one bid")
  ctx.ok(not StaticPopup_FindVisible("DONTDOTHAT_CONFIRM_AUCTION"), "closed")
end)

ct.test("Cancel or a closed auction house buys nothing", item, function(ctx)
  local before = bids(ctx)
  buyout(ctx):GetButton2():Click()
  ctx.eq(bids(ctx), before, "no bid after Cancel")
  ctx.eq(ctx.ns.db.char.ledger.itemsAvoided, 1, "counted as avoided")
  buyout(ctx)
  ctx.fire("AUCTION_HOUSE_CLOSED")
  ctx.ok(not StaticPopup_FindVisible("DONTDOTHAT_CONFIRM_AUCTION"), "closed with the auction house")
  ctx.ok(not made(ctx), "nothing bought")
  ctx.eq(bids(ctx), before, "no bid after closing")
  ctx.eq(ctx.ns.db.char.ledger.itemsAvoided, 1, "closing is not declining")
end)
