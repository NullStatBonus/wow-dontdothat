-- A vendor window from the "gear:" recordings of each client (CheckThat tools/recordings), and a bought-item class.
-- The recordings hold no item class, so GetItemInfoInstant is hand-written: every row is armor, which the default settings
-- warn about at a vendor.
return function(ct)
local forever = ct.client == "forever"
local function rows(fn, prefix)
  local t = {}
  for i = 1, 3 do t[#t + 1] = { recording = prefix .. fn .. "(" .. i .. ")" } end
  return t
end
local M = { price = forever and 54 or 1739 } -- row 1's recorded price in copper
local instant = { returns = { forever and 2589 or 3371, "Armor", "Cloth", "INVTYPE_CHEST", 132793, 4, 1 } }
M.mocks = {
  GetMerchantNumItems = { { recording = "gear:GetMerchantNumItems()" } },
  GetMerchantItemLink = rows("GetMerchantItemLink", "gear:"),
  GetMoney = { returns = { 1000000 } },
}
if forever then
  M.mocks["C_MerchantFrame.GetItemInfo"] = rows("C_MerchantFrame.GetItemInfo", "gear:")
  M.mocks.GetMerchantItemID = rows("GetMerchantItemID", "gear:")
  M.mocks["C_Item.GetItemInfoInstant"] = instant
else
  M.mocks.GetMerchantItemInfo = rows("GetMerchantItemInfo", "gear:")
  M.mocks.GetItemInfoInstant = instant
end
return M
end
