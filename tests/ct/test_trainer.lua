local ct = ...
local T = require("trainer_mocks")(ct)

-- covers: Confirmation before proceeding
-- The recorded class trainer, read through the real rule engine. Only the trainer rows are recorded; the Train button is
-- Blizzard's own frame, which the fake client does not have, so the click itself stays in tests/trainer_confirm_test.lua.
local function open(ctx)
  ctx.fire("TRAINER_SHOW")
  ctx.fire("TRAINER_UPDATE")
end

ct.test("a marked spell gets the question when its tier is on, an unmarked one never does", { mocks = T.mocks }, function(ctx)
  open(ctx)
  local Confirm = ctx.ns.TrainerConfirm
  ctx.eq(Confirm.Decide(_G, T.marked), nil, "a low-priority spell is not asked about by default")
  ctx.ns.db.profile.tuning.promptTiers.deferLow = true
  local verdict = Confirm.Decide(_G, T.marked)
  ctx.ok(verdict, "the marked spell is asked about")
  ctx.eq(verdict.name, T.markedName, "name")
  ctx.eq(verdict.tier, "deferLow", "tier")
  ctx.eq(Confirm.Decide(_G, T.kept), nil, "a spell the guides keep is not asked about")
end)

ct.test("a trainer the client hides still gets the question, and its list is not saved", { mocks = T.mocks }, function(ctx)
  require("hidden_npc")(ctx)
  open(ctx)
  ctx.ns.db.profile.tuning.promptTiers.deferLow = true
  ctx.eq(ctx.ns.Adapter.IsBeastTraining(_G), false, "an NPC, not beast training")
  ctx.ok(ctx.ns.TrainerConfirm.Decide(_G, T.marked), "the marked spell is asked about")
  local computed = ctx.ns.TrainerOverlay.Compute(_G)
  ctx.ns.Tally.ObserveLive(_G, computed.trainer)
  ctx.eq(next(ctx.ns.db.char.catalog), nil, "nothing is saved for an unknown trainer")
end)
