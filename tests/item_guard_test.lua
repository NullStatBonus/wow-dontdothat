package.path = "./tests/?.lua;" .. package.path
local H = require("harness")

-- The guard with only the files it needs, so these tests do not depend on rule data.
local function guard()
  local ns = {}
  for _, f in ipairs({ "Model/ItemCategory.lua", "Model/ItemWarning.lua", "Model/Ledger.lua", "Intercepts/Adapter.lua", "Intercepts/ItemGuard.lua" }) do
    H.load("DontDoThat/" .. f, ns)
  end
  local logs = {}
  ns.Log = { Add = function(fmt, ...) logs[#logs + 1] = fmt:format(...) end }
  ns.Prompt = { Say = function() end, AlertSettings = function() return {} end, SoundOnly = function(s) return s end,
    BannerInstead = function() end }
  ns.Alert = { Trigger = function() return true end }
  local shown = {}
  ns.ConfirmPopup = { Ask = function(_, yes, no, allow) shown.yes, shown.no, shown.allow = yes, no, allow; return true end }
  ns.db = { profile = { enabled = true, blockingConfirmations = true, minPrice = 100, itemModes = { armor = "both" } },
    char = { ledger = ns.Ledger.NewState() }, global = {} }
  _G.GetItemInfoInstant = function() return 1, "Armor", "Plate", "INVTYPE_CHEST", 0, 4, 4 end
  _G.GetMoney, _G.GetTime = nil, nil
  local clock, money = 100, 100000
  _G.GetTime = function() return clock end
  _G.GetMoney = function() return money end
  local env = { advance = function(dt) clock = clock + dt end, setMoney = function(m) money = m end }
  return ns, shown, logs, env
end

local function cleanup() _G.GetItemInfoInstant, _G.GetMoney, _G.GetTime = nil, nil, nil end

test("an accepted buyout counts as spent only when the money drops", function()
  local ns, shown, logs, env = guard()
  ns.ItemGuard.Run("ah", "Plate Chest", "link", 5000, function() end, false)
  shown.yes()
  eq(ns.db.char.ledger.spentAgainst, 0, "nothing counted before the money moves")
  env.setMoney(95000)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 5000)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 5000, "counted once")
  local found
  for _, l in ipairs(logs) do if l:find("spent 5000 counted", 1, true) then found = true end end
  truthy(found)
  cleanup()
end)

test("a purchase that fails does not count: no money drop within the window", function()
  local ns, shown, logs, env = guard()
  ns.ItemGuard.Run("vendor", "Plate Chest", "link", 5000, function() end)
  shown.yes()
  env.advance(10)
  env.setMoney(1)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 0)
  local found
  for _, l in ipairs(logs) do if l:find("expired", 1, true) then found = true end end
  truthy(found)
  cleanup()
end)

test("the spend counts the smaller of the price and the money drop", function()
  local ns, shown, _, env = guard()
  ns.ItemGuard.Run("vendor", "Plate Chest", "link", 5000, function() end)
  shown.yes()
  env.setMoney(100000 - 9000) -- another gold loss happened at the same time
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 5000)
  ns.ItemGuard.Run("vendor", "Plate Chest", "link", 5000, function() end)
  shown.yes()
  env.setMoney(91000 - 2000)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 7000)
  cleanup()
end)

test("an auction bid never counts as spent", function()
  local ns, shown, logs, env = guard()
  ns.ItemGuard.Run("ah", "Plate Chest", "link", 5000, function() end, true)
  shown.yes()
  env.setMoney(95000)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 0)
  local found
  for _, l in ipairs(logs) do if l:find("bid of 5000 is not counted", 1, true) then found = true end end
  truthy(found)
  cleanup()
end)

test("the alert-only path also counts a real spend", function()
  local ns, _, _, env = guard()
  ns.db.profile.blockingConfirmations = false
  ns.ItemGuard.Run("vendor", "Plate Chest", "link", 5000, function() end)
  env.setMoney(95000)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 5000)
  cleanup()
end)

test("a dropped purchase (proceed returns false) is not noted as a spend", function()
  local ns, shown, _, env = guard()
  ns.ItemGuard.Run("ah", "Plate Chest", "link", 5000, function() return false end)
  shown.yes()
  env.setMoney(95000)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 0)
  cleanup()
end)

test("the blocked-action watcher also matches UNKNOWN()", function()
  local ns = guard()
  local handlers = {}
  local target = { RegisterEvent = function(_, event, fn) handlers[event] = fn end }
  ns.ItemGuard.Watch(target)
  truthy(handlers.PLAYER_MONEY)
  handlers.ADDON_ACTION_BLOCKED("ADDON_ACTION_BLOCKED", "OtherAddon", "UNKNOWN()")
  eq(ns.ItemGuard.DisabledReason(), nil)
  handlers.ADDON_ACTION_BLOCKED("ADDON_ACTION_BLOCKED", "DontDoThat", "UNKNOWN()")
  eq(ns.ItemGuard.DisabledReason(), nil, "an UNKNOWN() block outside our purchase call is not ours (a reset, beast training)")
  ns.ItemGuard.Run("vendor", "Plate Chest", "link", 5000, function()
    handlers.ADDON_ACTION_BLOCKED("ADDON_ACTION_BLOCKED", "DontDoThat", "UNKNOWN()")
  end)
  eq(ns.ItemGuard.DisabledReason(), nil, "the question is still waiting")
  ns.ItemGuard.Reset()
  ns.db.profile.blockingConfirmations = false
  ns.ItemGuard.Run("vendor", "Plate Chest", "link", 5000, function()
    handlers.ADDON_ACTION_BLOCKED("ADDON_ACTION_BLOCKED", "DontDoThat", "UNKNOWN()")
  end)
  eq(ns.ItemGuard.DisabledReason(), "blocked: UNKNOWN()")
  ns.db.profile.blockingConfirmations = true
  ns.ItemGuard.Reset()
  handlers.ADDON_ACTION_FORBIDDEN("ADDON_ACTION_FORBIDDEN", "DontDoThat", "BuyMerchantItem")
  eq(ns.ItemGuard.DisabledReason(), "blocked: BuyMerchantItem")
  ns.ItemGuard.Reset()
  handlers.ADDON_ACTION_FORBIDDEN("ADDON_ACTION_FORBIDDEN", "DontDoThat", "SomethingElse")
  eq(ns.ItemGuard.DisabledReason(), nil)
  cleanup()
end)

test("several purchases close together are all counted as the money drops", function()
  local ns, shown, logs, env = guard()
  ns.db.profile.blockingConfirmations = false
  for _ = 1, 3 do ns.ItemGuard.Run("vendor", "Plate Chest", "link", 5000, function() end) end
  env.setMoney(95000)
  ns.ItemGuard.OnMoney()
  env.setMoney(85000)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 15000)
  env.setMoney(80000)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 15000, "no more than the prices")
  cleanup()
end)

test("a bid's money debit does not settle an earlier purchase that failed", function()
  local ns, shown, _, env = guard()
  ns.ItemGuard.Run("vendor", "Plate Chest", "link", 5000, function() end)
  shown.yes()
  ns.ItemGuard.Run("ah", "Plate Chest", "link", 5000, function() end, true)
  shown.yes()
  env.setMoney(95000) -- only the bid took gold
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 0)
  cleanup()
end)

test("a purchase and a bid together count the purchase once", function()
  local ns, shown, _, env = guard()
  ns.ItemGuard.Run("vendor", "Plate Chest", "link", 5000, function() end)
  shown.yes()
  ns.ItemGuard.Run("ah", "Plate Chest", "link", 3000, function() end, true)
  shown.yes()
  env.setMoney(100000 - 8000)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 5000)
  cleanup()
end)

test("each pending purchase keeps its own deadline", function()
  local ns, shown, logs, env = guard()
  ns.ItemGuard.Run("vendor", "Plate Chest", "link", 5000, function() end)
  shown.yes()
  env.advance(4)
  ns.ItemGuard.Run("vendor", "Plate Chest", "link", 7000, function() end)
  shown.yes()
  env.advance(2) -- the first is 6s old, the second 2s old
  env.setMoney(100000 - 7000)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 7000, "the expired first purchase is not counted")
  local found
  for _, l in ipairs(logs) do if l == "items: pending spend of 5000 expired, not counted" then found = true end end
  truthy(found)
  cleanup()
end)

local CHEST = "|cffffffff|Hitem:2589::::::::20:::::|h[Zzz]|h|r"
local OTHER = "|cffffffff|Hitem:2590::::::::20:::::|h[Zzz]|h|r"

test("allowed items: add, query, remove and list by name", function()
  local ns = guard()
  falsy(ns.ItemGuard.Allowed(2589))
  truthy(ns.ItemGuard.Allow(2589, "Plate Chest", 134))
  truthy(ns.ItemGuard.Allow(10050, "Mageweave Bag", 135))
  truthy(ns.ItemGuard.Allowed(2589))
  falsy(ns.ItemGuard.Allow(nil, "No ID"), "an item without an ID is never saved")
  local list = ns.ItemGuard.AllowedList()
  eq(#list, 2)
  eq(list[1].name, "Mageweave Bag")
  eq(list[2].id, 2589)
  eq(list[2].icon, 134)
  ns.ItemGuard.Disallow(2589)
  falsy(ns.ItemGuard.Allowed(2589))
  ns.db.char = nil
  falsy(ns.ItemGuard.Allowed(10050), "no character data means nothing is allowed")
  eq(#ns.ItemGuard.AllowedList(), 0)
  cleanup()
end)

test("an allowed item is not flagged, other items of its category still are", function()
  local ns, shown, logs = guard()
  ns.ItemGuard.Allow(2589, "Plate Chest")
  local info = ns.ItemGuard.Inspect("vendor", CHEST, 5000)
  falsy(info.flagged)
  eq(info.why, "allowed")
  truthy(ns.ItemGuard.Inspect("ah", OTHER, 5000).flagged)
  local bought = false
  ns.ItemGuard.Run("ah", "Plate Chest", CHEST, 5000, function() bought = true end)
  truthy(bought, "bought without a question")
  falsy(shown.yes)
  local found
  for _, l in ipairs(logs) do if l:find("-> passed through: allowed", 1, true) then found = true end end
  truthy(found)
  cleanup()
end)

test("an allowed item gets no tooltip line", function()
  local ns = guard()
  local lines = 0
  ns.TooltipAugment = { Augment = function() lines = lines + 1 end }
  ns.ItemGuard.Tooltip({}, "vendor", "Plate Chest", CHEST, 5000)
  eq(lines, 1, "flagged before it is allowed")
  ns.ItemGuard.Allow(2589, "Plate Chest")
  ns.ItemGuard.Tooltip({}, "vendor", "Plate Chest", CHEST, 5000)
  eq(lines, 1)
  cleanup()
end)

test("Always Allow buys, saves the item and counts nothing", function()
  local ns, shown, logs, env = guard()
  local bought, rebuilt = 0, 0
  ns.Options = { Rebuild = function() rebuilt = rebuilt + 1 end }
  ns.ItemGuard.Run("vendor", "Plate Chest", CHEST, 5000, function() bought = bought + 1 end)
  truthy(shown.allow, "the question offers Always Allow")
  shown.allow()
  eq(bought, 1)
  eq(rebuilt, 1)
  truthy(ns.ItemGuard.Allowed(2589))
  env.setMoney(95000)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 0, "not spent against the rules")
  eq(ns.db.char.ledger.itemsAvoided or 0, 0, "not avoided")
  local found
  for _, l in ipairs(logs) do if l == "items: always allowed 2589 Plate Chest" then found = true end end
  truthy(found)
  eq(ns.db.global.itemTrace, nil, "no saved trace while recording is off")
  shown.allow = nil
  ns.ItemGuard.Run("vendor", "Plate Chest", CHEST, 5000, function() bought = bought + 1 end)
  eq(bought, 2, "the next purchase is not asked about")
  falsy(shown.allow)
  cleanup()
end)

test("an item without an ID in its link gets no Always Allow", function()
  local ns, shown = guard()
  ns.ItemGuard.Run("vendor", "Plate Chest", "link", 5000, function() end)
  truthy(shown.yes)
  falsy(shown.allow)
  cleanup()
end)

test("an allowed purchase never settles an earlier purchase that failed", function()
  local ns, shown, logs, env = guard()
  ns.ItemGuard.Run("vendor", "Plate Chest", OTHER, 5000, function() end)
  shown.yes() -- accepted, but no money leaves yet (it may have failed)
  ns.ItemGuard.Run("vendor", "Plate Chest", CHEST, 1000, function() end)
  shown.allow()
  env.setMoney(99000) -- only the allowed purchase took gold
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 0)
  ns.ItemGuard.Run("vendor", "Plate Chest", OTHER, 5000, function() end)
  shown.yes()
  ns.ItemGuard.Run("vendor", "Plate Chest", CHEST, 1000, function() end) -- already allowed: no question
  env.setMoney(98000)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 0, "a repeat purchase is not counted either")
  local found
  for _, l in ipairs(logs) do if l == "items: allowed purchase of 1000 is not counted as spent" then found = true end end
  truthy(found)
  cleanup()
end)

test("Always Allow on a purchase that is dropped keeps the allow and says dropped", function()
  local ns, shown = guard()
  ns.db.profile.traceItems = true
  ns.ItemGuard.Run("vendor", nil, "|cffffffff|Hitem:2589::::::::20:::::|h[Chest From Link]|h|r", 5000, function() return false end)
  shown.allow()
  truthy(ns.ItemGuard.Allowed(2589))
  eq(ns.ItemGuard.AllowedList()[1].name, "Chest From Link", "a missing name comes from the link")
  local trace = ns.db.global.itemTrace
  eq(trace[#trace].outcome, "question shown, always allowed, dropped")
  cleanup()
end)

test("no Always Allow when the character data is missing", function()
  local ns, shown = guard()
  ns.db.char = nil
  ns.ItemGuard.Run("vendor", "Plate Chest", CHEST, 5000, function() end)
  truthy(shown.yes)
  falsy(shown.allow)
  cleanup()
end)

test("every purchase call writes one line: made for a pass-through and an accepted purchase, dropped when the call dropped it", function()
  local ns, shown, logs = guard()
  ns.ItemGuard.Run("vendor", "Cheap", "link", 5, function() end) -- below the minimum price, passes through
  eq(logs[#logs], "items: purchase call made")
  ns.ItemGuard.Run("vendor", "Plate Chest", "link", 5000, function() end)
  shown.yes()
  eq(logs[#logs - 1] == "items: purchase call made" or logs[#logs] == "items: purchase call made", true)
  local before = #logs
  ns.ItemGuard.Run("ah", "Plate Chest", "link", 5000, function() return false end)
  shown.yes()
  local dropped
  for i = before + 1, #logs do if logs[i] == "items: purchase call dropped" then dropped = true end end
  truthy(dropped, "a dropped purchase is logged as dropped")
  cleanup()
end)

test("a declined question writes no purchase-call line", function()
  local ns, shown, logs = guard()
  ns.ItemGuard.Run("vendor", "Plate Chest", "link", 5000, function() end)
  shown.no()
  for _, l in ipairs(logs) do falsy(l:find("purchase call", 1, true), l) end
  cleanup()
end)

-- Allowed items with a price limit and an end time. The question's verdict is kept, so its text can be read.
local function limited()
  local ns, shown, logs, env = guard()
  H.load("DontDoThat/UI/Helpers.lua", ns)
  local ask = ns.ConfirmPopup.Ask
  ns.ConfirmPopup.Ask = function(verdict, ...) shown.reason = verdict.reason; return ask(verdict, ...) end
  local clock = 1000000
  _G.GetServerTime = function() return clock end
  env.pass = function(s) clock = clock + s end
  env.buy = function(total, quantity, isBid, result)
    shown.yes, shown.no, shown.allow, shown.reason = nil, nil, nil, nil
    ns.ItemGuard.Run("vendor", "Plate Chest", CHEST, total, function() return result end, isBid, quantity)
    return shown.yes ~= nil
  end
  return ns, shown, logs, env
end
local function done() cleanup(); _G.GetServerTime = nil end

test("price limit: asked again only above twice the unit price, and the question names both prices", function()
  local ns, shown, _, env = limited()
  truthy(env.buy(3000, 1)); shown.allow()
  eq(ns.ItemGuard.AllowedInfo(2589).price, nil)
  env.setMoney(97000); ns.ItemGuard.OnMoney()
  eq(ns.ItemGuard.AllowedInfo(2589).price, 3000)
  falsy(env.buy(6000, 1), "exactly twice")
  falsy(env.buy(60000, 20), "a stack at the same unit price")
  falsy(env.buy(60000, nil), "unknown quantity: no limit")
  truthy(env.buy(50000, 1), "a price jump")
  truthy(shown.reason:find("When you allowed this item, this would have cost 30s. Now it costs 5g.", 1, true), shown.reason)
  ns.db.profile.itemModes.armor = "ah"
  falsy(env.buy(50000, 1), "a category that is not watched here")
  done()
end)

test("price limit: Accept keeps the price and counts, Cancel counts as avoided, Always Allow takes the new price", function()
  local ns, shown, _, env = limited()
  ns.ItemGuard.Allow(2589, "Plate Chest", nil, 3000)
  env.buy(50000, 1); shown.yes()
  env.setMoney(50000); ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 50000)
  eq(ns.ItemGuard.AllowedInfo(2589).price, 3000)
  env.buy(50000, 1); shown.no()
  eq(ns.db.char.ledger.itemsAvoided, 1)
  env.buy(50000, 1); shown.allow()
  eq(ns.ItemGuard.AllowedInfo(2589).price, 3000)
  env.setMoney(0); ns.ItemGuard.OnMoney()
  eq(ns.ItemGuard.AllowedInfo(2589).price, 50000)
  falsy(env.buy(50000, 1))
  done()
end)

test("price limit: the banner and the vendor tooltip name both prices too", function()
  local ns, _, _, env = limited()
  ns.ItemGuard.Allow(2589, "Plate Chest", nil, 3000)
  local banner, tip
  ns.db.profile.blockingConfirmations = false
  ns.Alert.Trigger = function(v) banner = v.reason; return true end
  env.buy(50000, 1)
  ns.TooltipAugment = { Augment = function(_, v) tip = v.reason end }
  ns.ItemGuard.Tooltip({}, "vendor", "Plate Chest", CHEST, 50000, 1)
  truthy(banner:find("would have cost 30s", 1, true))
  truthy(tip:find("would have cost 30s", 1, true))
  done()
end)

test("an item allowed before prices were saved stays allowed and takes its price from the next purchase made", function()
  local ns, _, logs, env = limited()
  ns.db.char.allowedItems = { [2589] = { name = "Plate Chest", icon = 134 } }
  falsy(env.buy(100, 1, true), "a bid")
  env.setMoney(99900); ns.ItemGuard.OnMoney()
  eq(ns.ItemGuard.AllowedInfo(2589).price, nil, "a bid sets no price")
  falsy(env.buy(3000, 1, false, false), "a dropped purchase")
  eq(ns.ItemGuard.AllowedInfo(2589).price, nil, "a dropped purchase sets no price")
  falsy(env.buy(60000, 20))
  eq(ns.ItemGuard.AllowedInfo(2589).price, nil, "no payment yet")
  env.setMoney(39900); ns.ItemGuard.OnMoney()
  eq(ns.ItemGuard.AllowedInfo(2589).price, 3000)
  eq(logs[#logs], "items: price limit for 2589 set from 3000 each")
  truthy(env.buy(50000, 1), "the limit applies from then on")
  done()
end)

test("an allowed item without a price takes it from a purchase made while Shopping is off", function()
  local ns, _, _, env = limited()
  ns.ItemGuard.Allow(2589, "Plate Chest")
  ns.db.profile.watch = { shopping = false }
  falsy(env.buy(3000, 1))
  env.setMoney(97000); ns.ItemGuard.OnMoney()
  ns.db.profile.watch.shopping = true
  truthy(env.buy(50000, 1))
  done()
end)

test("allowed for 24 hours: ends on time, reading writes nothing, and login removes it", function()
  local ns, _, _, env = limited()
  ns.ItemGuard.Allow(2589, "Plate Chest", nil, 3000)
  ns.ItemGuard.SetTimed(2589, true)
  eq(ns.ItemGuard.AllowedInfo(2589).hoursLeft, 24)
  env.pass(24 * 3600 - 1)
  falsy(env.buy(3000, 1), "one second before the end")
  env.pass(1)
  truthy(env.buy(3000, 1), "at the end")
  eq(#ns.ItemGuard.AllowedList(), 0)
  truthy(ns.db.char.allowedItems[2589], "reading the list removes nothing")
  ns.ItemGuard.Allow(10050, "Mageweave Bag")
  ns.ItemGuard.PruneAllowed()
  eq(ns.db.char.allowedItems[2589], nil)
  truthy(ns.db.char.allowedItems[10050], "an item allowed always is kept")
  ns.ItemGuard.SetTimed(10050, true)
  ns.ItemGuard.SetTimed(10050, false)
  env.pass(48 * 3600)
  truthy(ns.ItemGuard.Allowed(10050), "back to always")
  done()
end)

test("allow from settings: a link or an item ID, never other text, and an allowed item keeps its price", function()
  local ns, _, logs = limited()
  _G.GetItemInfoInstant = function(id) if id == 2589 or id == 10050 then return id, "Armor", "Plate", "INVTYPE_CHEST", 134, 4, 4 end end
  truthy(ns.ItemGuard.AllowText(CHEST))
  eq(logs[#logs], "items: always allowed 2589 Zzz")
  eq(ns.ItemGuard.AllowedInfo(2589).icon, 134)
  truthy(ns.ItemGuard.AllowText(" 10050 "))
  eq(ns.ItemGuard.AllowedInfo(10050).name, "10050", "the ID stands in until the game has loaded the name")
  _G.GetItemInfo = function() return "Mageweave Bag" end
  eq(ns.ItemGuard.AllowedInfo(10050).name, "Mageweave Bag")
  _G.GetItemInfo = nil
  for _, bad in ipairs({ "", "Mageweave Bag", "999999" }) do falsy(ns.ItemGuard.AllowText(bad), bad) end
  eq(#ns.ItemGuard.AllowedList(), 2)
  ns.ItemGuard.Allow(2589, "Zzz", 134, 3000)
  truthy(ns.ItemGuard.AllowText(CHEST))
  eq(ns.ItemGuard.AllowedInfo(2589).price, 3000)
  done()
end)

test("price limit: a unit price below one copper is not rounded, and exactly twice is never over", function()
  local ns, shown, _, env = limited()
  env.buy(300, 200); shown.allow() -- 1.5 copper each
  env.setMoney(99700); ns.ItemGuard.OnMoney()
  eq(ns.ItemGuard.AllowedInfo(2589).price, 2, "rounded up when shown")
  falsy(env.buy(600, 200))
  truthy(env.buy(750, 200), "2.5 times the price")
  truthy(shown.reason:find("would have cost 3s. Now it costs 7s 50c.", 1, true), shown.reason)
  for quantity = 1, 200 do
    ns.ItemGuard.Allow(2589, "Plate Chest", nil, 100 / quantity)
    falsy(env.buy(200, quantity), "twice the price of " .. quantity)
  end
  done()
end)

test("Always Allow on a price question allows the item always, also when it was allowed for 24 hours", function()
  local ns, shown, _, env = limited()
  ns.ItemGuard.Allow(2589, "Plate Chest", nil, 3000)
  ns.ItemGuard.SetTimed(2589, true)
  env.buy(50000, 1); shown.allow()
  eq(ns.ItemGuard.AllowedInfo(2589).hoursLeft, nil)
  done()
end)

-- covers: Allowed items without a price
test("an unpaid allow expires and a removed allow cannot set its replacement's price", function()
  local ns, shown, _, env = limited()
  env.buy(5000, 1); shown.allow()
  env.advance(6)
  env.setMoney(95000); ns.ItemGuard.OnMoney()
  eq(ns.ItemGuard.AllowedInfo(2589).price, nil, "late payment")
  env.buy(3000, 1)
  ns.ItemGuard.Disallow(2589)
  ns.ItemGuard.Allow(2589, "Plate Chest")
  env.setMoney(92000); ns.ItemGuard.OnMoney()
  eq(ns.ItemGuard.AllowedInfo(2589).price, nil, "entry replaced")
  env.buy(2000, 1, true)
  env.setMoney(90000); ns.ItemGuard.OnMoney()
  eq(ns.ItemGuard.AllowedInfo(2589).price, nil, "bid")
  done()
end)

test("a failed expensive attempt does not set the price of a cheaper retry", function()
  local ns, shown, _, env = limited()
  ns.ItemGuard.Allow(2589, "Plate Chest")
  env.buy(9000, 1)
  env.buy(3000, 2)
  env.setMoney(97000); ns.ItemGuard.OnMoney()
  eq(ns.ItemGuard.AllowedInfo(2589).price, 1500)
  eq(ns.db.char.ledger.spentAgainst, 0)
  ns.ItemGuard.Run("vendor", "Other", OTHER, 5000, function() end, false, 1)
  shown.yes()
  env.setMoney(92000); ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 5000, "the failed retry no longer reserves gold")
  done()
end)

test("one debit settles the allowed price and only counts the other purchase", function()
  local ns, shown, _, env = limited()
  env.buy(3000, 2); shown.allow()
  ns.ItemGuard.Run("vendor", "Other", OTHER, 5000, function() end, false, 1)
  shown.yes()
  env.setMoney(92000); ns.ItemGuard.OnMoney()
  eq(ns.ItemGuard.AllowedInfo(2589).price, 1500)
  eq(ns.db.char.ledger.spentAgainst, 5000)
  done()
end)

test("a partial debit never sets a price or pays for an earlier failed purchase", function()
  local ns, shown, _, env = limited()
  ns.ItemGuard.Run("vendor", "Other", OTHER, 5000, function() end, false, 1)
  shown.yes()
  env.buy(3000, 2); shown.allow()
  env.setMoney(99000); ns.ItemGuard.OnMoney()
  eq(ns.ItemGuard.AllowedInfo(2589).price, nil)
  eq(ns.db.char.ledger.spentAgainst, 0)
  done()
end)

test("an ambiguous debit cannot teach a price for another item", function()
  local ns, shown, _, env = limited()
  env.buy(3000, 2); shown.allow()
  ns.ItemGuard.Run("vendor", "Other", OTHER, 3000, function() end, false, 1)
  shown.allow()
  env.setMoney(97000); ns.ItemGuard.OnMoney()
  eq(ns.ItemGuard.AllowedInfo(2589).price, nil)
  eq(ns.ItemGuard.AllowedInfo(2590).price, nil)
  done()
end)

test("vendor bundle revalidation rejects both choices before changing the allow or ledger", function()
  local ns, shown = limited()
  H.load("DontDoThat/Intercepts/Merchant.lua", ns)
  local bundle, calls = 5, 0
  local env = {
    GetMerchantItemInfo = function() return "Plate Chest", 0, 500, bundle end,
    GetMerchantItemLink = function() return CHEST end,
    BuyMerchantItem = function() calls = calls + 1 end,
  }
  ns.Merchant.Install(env)
  for _, choice in ipairs({"yes","allow"}) do
    bundle = 5
    env.BuyMerchantItem(1,10)
    bundle = 1
    shown[choice]()
    eq(calls,0,"changed bundle")
    falsy(ns.ItemGuard.Allowed(2589))
    eq(ns.db.char.ledger.spentAgainst,0)
  end
  bundle = 5
  env.BuyMerchantItem(1,10)
  shown.allow()
  eq(calls,1)
  truthy(ns.ItemGuard.Allowed(2589))
  done()
end)

test("a purchase the game refuses under a local name switches to warnings and counts nothing", function()
  local ns, shown, logs, env = guard()
  local handlers = {}
  ns.ItemGuard.Watch({ RegisterEvent = function(_, event, fn) handlers[event] = fn end })
  ns.ItemGuard.Run("ah", "Quiver", "link", 5000, function()
    handlers.ADDON_ACTION_BLOCKED("ADDON_ACTION_BLOCKED", "DontDoThat", "bid()")
  end, false)
  eq(shown.allow, nil, "no exception at the auction house")
  shown.yes()
  eq(ns.ItemGuard.DisabledReason(), "blocked: bid()")
  eq(logs[#logs], "items: purchase call refused by the game")
  env.setMoney(95000)
  ns.ItemGuard.OnMoney()
  eq(ns.db.char.ledger.spentAgainst, 0)
  shown.yes = nil
  ns.ItemGuard.Run("ah", "Quiver", "link", 5000, function() end, false)
  eq(shown.yes, nil, "later purchases only warn")
  cleanup()
end)

test("a refused purchase call by another name outside our call is not ours", function()
  local ns = guard()
  local handlers = {}
  ns.ItemGuard.Watch({ RegisterEvent = function(_, event, fn) handlers[event] = fn end })
  handlers.ADDON_ACTION_BLOCKED("ADDON_ACTION_BLOCKED", "DontDoThat", "bid()")
  eq(ns.ItemGuard.DisabledReason(), nil)
  cleanup()
end)
