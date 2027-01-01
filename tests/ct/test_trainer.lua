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

-- covers: A computed skip has full weight
-- Dash rank 2 is skipped by the addon's own review only. No guide names it.
local dash = { GetNumTrainerServices = { returns = { 1 } },
  GetTrainerServiceInfo = { returns = T.forever and { "Dash", "available", 132120, 46, "Rank 2", "" } or { "Dash", "Rank 2", "available" } },
  GetTrainerServiceCost = { returns = { 30000, 0, 0 } }, GetTrainerServiceLevelReq = { returns = { 46 } },
  IsTradeskillTrainer = { returns = { false } }, UnitGUID = T.mocks.UnitGUID,
  UnitClass = { returns = { "Druid", "DRUID" } }, UnitLevel = { returns = { 46 } } }
ct.test("a computed skip asks with default settings, and Cancel buys nothing", { mocks = dash }, function(ctx)
  open(ctx)
  local ns = ctx.ns
  local entry = ns.Rules.SkipEntries(ns.Rules.GetClass("DRUID"), 4, 1850, 2)[1]
  ctx.eq(entry.source, "computed", "no guide behind it")
  local verdict = ns.TrainerConfirm.Decide(_G, 1)
  ctx.ok(verdict, "it is asked about")
  ctx.eq(verdict.tier, "defer", "save your gold")
  local bought = 0
  ns.TrainerConfirm.Decide = function() return verdict, 1 end -- the fake client has no selected row
  ns.TrainerConfirm.Handle(_G, function() bought = bought + 1 end, nil)
  local question = ns.ConfirmPopup.trainer.frame
  ctx.ok(question:IsShown(), "the question is open")
  if not (ctx.capture and ctx.capture("computed.question")) then ns.ConfirmPopup.Close() end
  ctx.ok(not question:IsShown(), "Cancel closes it")
  ctx.eq(bought, 0, "nothing was bought")
end)
