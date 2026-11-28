local ct = ...

-- covers: Debug off by default
-- A character saved under "Name - Realm" is found again after a reload, and a second reload changes nothing.
-- Not here: the Forever key "Name Surname". AceDB 40 reads Enum.GameRule when RegionalUniqueNamesEnabled is true, and the
-- fake Forever client has no Enum.GameRule (a mock cannot add a table), so that case stays in tests/char_key_migration_test.lua.
local OLD = "Tester - Realm"

local function saved()
  return { DontDoThatDB = {
    char = { [OLD] = { ledger = { saved = 1234 }, costCache = { ["spell:1"] = 100 } } },
    profileKeys = { [OLD] = "Alt" },
    profiles = { Alt = { alerts = false } },
  } }
end

ct.test("a character keeps its data across a reload, and a second reload changes nothing", { savedVariables = saved() }, function(ctx)
  for load = 1, 3 do
    local db = ctx.ns.db
    ctx.eq(db.keys.char, OLD, "char key, load " .. load)
    ctx.eq(db.char.ledger.saved, 1234, "savings, load " .. load)
    ctx.eq(db.char.costCache["spell:1"], 100, "prices, load " .. load)
    ctx.eq(db:GetCurrentProfile(), "Alt", "profile choice, load " .. load)
    ctx.eq(db.profile.alerts, false, "profile data, load " .. load)
    if load < 3 then ctx.reload() end
  end
end)

ct.test("a profile picked by the player stays after a reload", { savedVariables = saved() }, function(ctx)
  ctx.ns.db:SetProfile("Default")
  ctx.reload()
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Default", "profile")
  ctx.eq(ctx.ns.db.char.ledger.saved, 1234, "savings")
end)

ct.test("a fresh install loads and keeps the default profile", { savedVariables = { DontDoThatDB = {} } }, function(ctx)
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Default", "profile")
  ctx.eq(type(ctx.ns.db.char.ledger), "table", "ledger")
end)
