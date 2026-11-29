local ct = ...

-- covers: Character data survives a character-key change
-- A character saved under "Name - Realm" is found again after a reload, and a second reload changes nothing.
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

-- WoW Forever with regional names: the key is "Name Surname", and a character saved under "Name - Realm" moves to it.
local function regional(sv)
  return { clients = { "forever" }, savedVariables = sv, mocks = {
    RegionalUniqueNamesEnabled = { returns = { true } },
    UnitNameUnmodified = { returns = { "Tester", "Surname" } },
  } }
end

ct.test("Forever regional names: data saved under the old key moves to Name Surname and a second reload changes nothing", regional(saved()), function(ctx)
  for load = 1, 3 do
    local db = ctx.ns.db
    ctx.eq(db.keys.char, "Tester Surname", "char key, load " .. load)
    ctx.eq(db.char.ledger.saved, 1234, "savings, load " .. load)
    ctx.eq(db.char.costCache["spell:1"], 100, "prices, load " .. load)
    ctx.eq(db:GetCurrentProfile(), "Alt", "profile choice, load " .. load)
    ctx.eq(db.profile.alerts, false, "profile data, load " .. load)
    ctx.eq(DontDoThatDB.char[OLD], nil, "old key gone, load " .. load)
    ctx.eq(DontDoThatDB.profileKeys[OLD], nil, "old profile key gone, load " .. load)
    if load < 3 then ctx.reload() end
  end
end)

ct.test("Forever regional names: a profile picked after the move stays after a reload", regional(saved()), function(ctx)
  ctx.ns.db:SetProfile("Default")
  ctx.reload()
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Default", "profile")
end)

ct.test("Forever regional names: a fresh install uses Name Surname and the default profile", regional({ DontDoThatDB = {} }), function(ctx)
  ctx.eq(ctx.ns.db.keys.char, "Tester Surname", "char key")
  ctx.eq(ctx.ns.db:GetCurrentProfile(), "Default", "profile")
  ctx.ns.db.char.ledger.saved = 5
  ctx.reload()
  ctx.eq(ctx.ns.db.keys.char, "Tester Surname", "char key after a reload")
  ctx.eq(ctx.ns.db.char.ledger.saved, 5, "savings after a reload")
end)
