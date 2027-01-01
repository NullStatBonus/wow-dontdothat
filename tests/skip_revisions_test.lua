package.path = "./tests/?.lua;" .. package.path
local H = require("harness")

-- Skip revisions: the frozen revision 1, the shape of revision 2, and how the engine uses a revision.

local ns = {}
H.loadSpellTables(ns)
H.load("DontDoThat/Rules/Schema.lua", ns)
H.load("DontDoThat/Rules/Engine.lua", ns)
local CLASSES = { DRUID = "Druid", HUNTER = "Hunter", MAGE = "Mage", PALADIN = "Paladin", PRIEST = "Priest", ROGUE = "Rogue",
  SHAMAN = "Shaman", WARLOCK = "Warlock", WARRIOR = "Warrior" }
for _, file in pairs(CLASSES) do H.load("DontDoThat/Rules/Data/" .. file .. ".lua", ns) end

-- The skip list as it was before revisions existed (every class's skipRanks, by English name).
local BEFORE_REVISIONS = {
  DRUID = {
    ["Rejuvenation"] = { 11 },
  },
  HUNTER = {
    ["Disengage"] = { 2, 3 },
    ["Freezing Trap"] = { 2, 3 },
    ["Great Stamina"] = { 5, 7, 9 },
    ["Mend Pet"] = { 6 },
    ["Natural Armor"] = { 6, 8, 10 },
    ["Raptor Strike"] = { 5, 6, 8 },
    ["Wing Clip"] = { 2, 3 },
  },
  MAGE = {
    ["Conjure Food"] = { 7 },
    ["Frostbolt"] = { 11 },
    ["Pyroblast"] = { 2 },
  },
  PALADIN = {
    ["Hammer of Justice"] = { 2, 3, 4 },
  },
  PRIEST = {
    ["Inner Fire"] = { 6 },
    ["Power Word: Shield"] = { 10 },
    ["Psychic Scream"] = { 2, 3, 4 },
    ["Renew"] = { 10 },
  },
  ROGUE = {
    ["Backstab"] = { 9 },
    ["Eviscerate"] = { 9 },
    ["Gouge"] = { 2, 3, 4, 5 },
    ["Kick"] = { 2, 3, 4 },
  },
  SHAMAN = {
    ["Frost Shock"] = { 2, 3, 4 },
    ["Healing Wave"] = { 10 },
    ["Rockbiter Weapon"] = { 5, 6, 7 },
    ["Strength of Earth Totem"] = { 5 },
  },
  WARRIOR = {
    ["Cleave"] = { 2, 3, 4, 5 },
    ["Heroic Strike"] = { 9 },
    ["Intercept"] = { 2, 3 },
    ["Mocking Blow"] = { 2, 3, 4, 5 },
    ["Overpower"] = { 2, 3, 4 },
    ["Pummel"] = { 2 },
    ["Rend"] = { 5, 6, 7 },
    ["Shield Bash"] = { 2, 3 },
    ["Slam"] = { 2, 3, 4, 5 },
    ["Thunder Clap"] = { 2, 3, 4, 5, 6 },
  },
}

local function entriesFor(class, rev, name, rank)
  local data = ns.Rules.GetClass(class)
  return ns.Rules.SkipEntries(data, rev, H.fid(ns, class, name), rank)
end

local function verdict(class, spec, name, rank, rules, milestone)
  local profile = { class = class, level = 25, plausibleSpecs = spec and { spec } or {}, rules = rules or {},
    milestone = milestone or { current = 40, state = "active" } }
  return ns.Rules.Evaluate(profile, { kind = "spell", name = name, familyId = H.fid(ns, class, name), rank = rank })
end

test("revision 1 is the skip list from before revisions existed, exactly", function()
  for class in pairs(CLASSES) do
    local data = ns.Rules.GetClass(class)
    local expected = {}
    for name, ranks in pairs(BEFORE_REVISIONS[class] or {}) do expected[H.fid(ns, class, name)] = ranks end
    eq(H.skipRanks(data, 1), expected, class)
  end
end)

test("revision 1 flags exactly those ranks for every spec, with a reason that is true", function()
  for class, byName in pairs(BEFORE_REVISIONS) do
    local specs = {}
    for key in pairs(ns.Rules.GetClass(class).specs) do specs[#specs + 1] = key end
    for name, ranks in pairs(byName) do
      for _, rank in ipairs(ranks) do
        for _, spec in ipairs(specs) do
          local v = verdict(class, spec, name, rank, { skipRevision = 1 })
          eq(v.source, "skipRank", class .. " " .. name .. " r" .. rank .. " " .. spec)
          eq(v.tier, "defer")
          truthy(v.reason ~= "Only a small upgrade over the rank before it.", "the old generic reason is not used")
        end
      end
    end
  end
end)

test("each revision builds on the one before it and revision 4 is the newest", function()
  eq(ns.Rules.SkipRevisionNumbers(), { 1, 2, 3, 4 })
  eq(ns.Rules.NewestRevision(), 4)
  for class in pairs(CLASSES) do eq(ns.Rules.GetClass(class).skipRevisionNumbers, { 1, 2, 3, 4 }, class) end
end)

test("revision choice: the newest unless the player picked one that exists", function()
  eq(ns.Rules.ResolveRevision(nil), 4)
  eq(ns.Rules.ResolveRevision(1), 1)
  eq(ns.Rules.ResolveRevision(2), 2)
  eq(ns.Rules.ResolveRevision(3), 3)
  eq(ns.Rules.ResolveRevision(4), 4)
  eq(ns.Rules.ResolveRevision(9), 4, "unknown revision falls back to the newest")
  eq(ns.Rules.ResolveRevision("two"), 4)
end)

test("the same rank is judged by the revision in use", function()
  -- Frost Shock rank 2: skipped by revision 1, bought on Wowhead's word in revision 2? (the guide says only rank 1.)
  eq(verdict("SHAMAN", "ELEM", "Frost Shock", 2, { skipRevision = 1 }).source, "skipRank")
  -- Mage: Frost Nova rank 2 is not in revision 1, and the guide says to buy only the first rank in revision 2.
  eq(verdict("MAGE", "FROST", "Frost Nova", 2, { skipRevision = 1 }).source ~= "skipRank", true)
  local v2 = verdict("MAGE", "FROST", "Frost Nova", 2, { skipRevision = 3 })
  eq(v2.source, "skipRank")
  eq(v2.tier, "defer")
  eq(v2.reason, "The leveling guide says to buy only the first rank of this spell.")
  eq(verdict("MAGE", "FROST", "Frost Nova", 2, { skipRevision = 2 }).source, "skipRank")
end)

test("rank 1 is never skipped in any revision", function()
  for class in pairs(CLASSES) do
    local data = ns.Rules.GetClass(class)
    for rev, flat in pairs(data.skipRevisions) do
      for family, ranks in pairs(flat) do
        for rank, entries in pairs(ranks) do
          if #entries > 0 then truthy(rank >= 2, class .. " rev " .. rev .. " family " .. family .. " skips rank " .. rank) end
        end
      end
    end
  end
end)

test("every revision: every skipped rank is a real rank of a real family, with a known source and reason", function()
  for class in pairs(CLASSES) do
    local data = ns.Rules.GetClass(class)
    local have = {}
    for _, row in ipairs(ns.SpellData.Rows(class)) do
      local family = ns.SpellData.FamilyOfId(class, row.id)
      if row.rank then have[family] = have[family] or {}; have[family][row.rank] = true end
    end
    for rev, flat in pairs(data.skipRevisions) do
      for family, ranks in pairs(flat) do
        for rank, entries in pairs(ranks) do
          for _, entry in ipairs(entries) do
            truthy(have[family] and have[family][rank], class .. " rev " .. rev .. " family " .. family .. " has no rank " .. rank)
            truthy(ns.Rules.SkipSource(entry.source), "a sentence for the source " .. tostring(entry.source))
            truthy(ns.Rules.SkipReason(entry.reason), "a sentence for the reason")
          end
        end
      end
    end
  end
end)

test("every reason kind renders a plain sentence, with its numbers filled in", function()
  eq(ns.Rules.SkipReason({ kind = "guideFirstRankOnly" }), "The leveling guide says to buy only the first rank of this spell.")
  eq(ns.Rules.SkipReason({ kind = "guideSkipEntirely" }), "The leveling guide says this spell is not worth buying while leveling.")
  eq(ns.Rules.SkipReason({ kind = "guideUpToRank", n = 4 }), "The leveling guide says to buy this spell only up to rank 4.")
  eq(ns.Rules.SkipReason({ kind = "guideNotTrained" }), "The leveling guide does not buy this rank while leveling.")
  eq(ns.Rules.SkipReason({ kind = "guideUselessAfter", n = 10 }), "The leveling guide says this spell is not worth upgrading after level 10.")
  eq(ns.Rules.SkipReason({ kind = "noGain" }), "Adds nothing over the rank before it.")
  eq(ns.Rules.SkipReason({ kind = "smallStep", pct = 12 }), "Only 12% stronger than the rank before it, for a spell you only use now and then.")
  eq(ns.Rules.SkipReason({ kind = "notWorthPrice", pct = 8 }), "Only 8% stronger than the rank before it, which does not repay its price.")
  eq(ns.Rules.SkipReason({ kind = "waitForMount" }), "This rank can wait until you have your level 60 mount.")
  eq(ns.Rules.SkipReason({ kind = "legacy" }), "An earlier version of this list judged this rank a small upgrade.")
  for kind in pairs(ns.Rules.SKIP_REASON_KINDS) do
    local reason = { kind = kind, n = 4, pct = 9 }
    truthy(not ns.Rules.SkipReason(reason):find("%%[ds]"), kind .. " has no unfilled placeholder")
  end
  eq(ns.Rules.SkipSource("guide"), "From the Wowhead leveling guide.")
  eq(ns.Rules.SkipSource("guideForever"), "From the Wowhead leveling guide for WoW Forever.")
  eq(ns.Rules.SkipSource("guideMethod"), "From the Method leveling guide for WoW Forever.")
  eq(ns.Rules.SkipSource("computed"), "Computed from the game data.")
  eq(ns.Rules.SkipSource("legacy"), "From the earlier skip list.")
end)

test("the reason a player sees is the one the revision records for that rank", function()
  -- Warrior Heroic Strike rank 9 is a revision 1 skip the Wowhead guides back ("up to rank 4").
  local v = verdict("WARRIOR", "ARMS", "Heroic Strike", 9, { skipRevision = 1 })
  eq(v.reason, "The leveling guide says to buy this spell only up to rank 4.")
  eq(verdict("WARRIOR", "ARMS", "Overpower", 3, { skipRevision = 1 }).reason, "The leveling guide says to buy only the first rank of this spell.")
  -- A revision 1 skip no guide matches says only what revision 1 recorded.
  eq(verdict("HUNTER", "BM", "Wing Clip", 2, { skipRevision = 1 }).reason, "An earlier version of this list judged this rank a small upgrade.")
end)

test("skips are per spec: every plausible spec must skip the rank", function()
  local checked = 0
  for class in pairs(CLASSES) do
    local data = ns.Rules.GetClass(class)
    local all = {}
    for key in pairs(data.specs) do all[#all + 1] = key end
    table.sort(all)
    for family, ranks in pairs(data.skipRevisions[ns.Rules.NewestRevision()]) do
      for rank, entries in pairs(ranks) do
        local covered = {}
        for _, e in ipairs(entries) do for _, key in ipairs(e.specs or all) do covered[key] = true end end
        local outside
        for _, key in ipairs(all) do if not covered[key] then outside = key end end
        if #entries > 0 and outside then
          local inside
          for key in pairs(covered) do inside = key end
          local function flagged(specs)
            local v = ns.Rules.Evaluate({ class = class, level = 25, plausibleSpecs = specs, rules = {}, milestone = { current = 40, state = "active" } },
              { kind = "spell", name = "x", familyId = family, rank = rank })
            return v.source == "skipRank"
          end
          truthy(flagged({ inside }), class .. " " .. family .. " r" .. rank .. " for a covered spec")
          falsy(flagged({ outside }), class .. " " .. family .. " r" .. rank .. " for a spec that buys it")
          falsy(flagged({ inside, outside }), class .. " " .. family .. " r" .. rank .. " when one plausible spec buys it")
          checked = checked + 1
        end
      end
    end
  end
  truthy(checked > 10, "found partial-spec skips to check: " .. checked)
end)

test("an undecided spec means every spec is plausible, so a rank only some specs skip is not flagged", function()
  local data = ns.Rules.GetClass("WARRIOR")
  local seen = false
  for family, ranks in pairs(data.skipRevisions[ns.Rules.NewestRevision()]) do
    for rank, entries in pairs(ranks) do
      for _, e in ipairs(entries) do
        if e.specs and #e.specs < 3 then
          local v = ns.Rules.Evaluate({ class = "WARRIOR", level = 25, plausibleSpecs = {}, rules = {}, milestone = { current = 40, state = "active" } },
            { kind = "spell", name = "x", familyId = family, rank = rank })
          falsy(v.source == "skipRank" and #entries == 1, "r" .. rank)
          seen = true
        end
      end
    end
  end
end)

test("level 60 ranks: a first rank is bought, a utility later rank waits, and the mount ends the wait", function()
  local waits, firsts = 0, 0
  for class in pairs(CLASSES) do
    local data = ns.Rules.GetClass(class)
    for family, ranks in pairs(data.skipRevisions[ns.Rules.NewestRevision()]) do
      for rank, entries in pairs(ranks) do
        local level60
        for _, row in ipairs(ns.SpellData.Rows(class)) do
          if ns.SpellData.FamilyOfId(class, row.id) == family and row.rank == rank then level60 = row.level == 60 end
        end
        if level60 and #entries > 0 then
          local allWait = true
          for _, e in ipairs(entries) do if e.reason.kind ~= "waitForMount" then allWait = false end end
          for _, e in ipairs(entries) do
            truthy(e.reason.kind == "waitForMount" or e.source == "guide" or e.source == "guideForever" or e.source == "guideMethod" or e.source == "legacy", class .. " " .. family .. " r" .. rank .. " " .. e.reason.kind)
            if e.reason.kind == "waitForMount" then
              waits = waits + 1
              local profile = { class = class, level = 60, plausibleSpecs = {}, rules = {}, milestone = { current = 60, state = "active" } }
              local v = ns.Rules.Evaluate(profile, { kind = "spell", name = "x", familyId = family, rank = rank })
              if v.source == "skipRank" and allWait then
                eq(v.reason, "This rank can wait until you have your level 60 mount.")
                profile.milestone = { current = nil, state = "finished" }
                eq(ns.Rules.Evaluate(profile, { kind = "spell", name = "x", familyId = family, rank = rank }).tier, "keep", "no skip once the mount is bought")
              end
            end
          end
        end
      end
    end
    -- the first rank of a spell that unlocks at 60 is never listed
    local first = {}
    for _, row in ipairs(ns.SpellData.Rows(class)) do
      if row.rank then
        local family = ns.SpellData.FamilyOfId(class, row.id)
        if not first[family] or row.rank < first[family].rank then first[family] = row end
      end
    end
    for family, row in pairs(first) do
      if row.level >= 60 then
        firsts = firsts + 1
        for rev = 1, 2 do eq(#ns.Rules.SkipEntries(data, rev, family, row.rank), 0, class .. " family " .. family) end
      end
    end
  end
  truthy(waits > 0, "some level 60 ranks wait for the mount")
end)

test("a skip ends when the milestone is over, and the stop-after-40 choice ends it at the first mount", function()
  local v = ns.Rules.Evaluate({ class = "WARRIOR", level = 25, plausibleSpecs = { "ARMS" }, rules = { skipRevision = 1 },
    milestone = { current = nil, state = "finished" } }, { kind = "spell", name = "x", familyId = H.fid(ns, "WARRIOR", "Rend"), rank = 5 })
  eq(v.tier, "keep")
  H.load("DontDoThat/Model/Milestones.lua", ns)
  eq(ns.Milestones.State(true, false, nil, 40).state, "finished")
  eq(ns.Milestones.State(true, false, nil, 60).state, "active")
end)

test("switches keep working under every revision", function()
  for _, rev in ipairs({ 1, 2 }) do
    local family = H.fid(ns, "WARRIOR", "Rend")
    local off = { skipRevision = rev, offAbilities = { [family] = true } }
    eq(verdict("WARRIOR", "ARMS", "Rend", 5, off).source, "disabled", "ability off, revision " .. rev)
    local kind = { skipRevision = rev, offKinds = { skipRank = true } }
    truthy(verdict("WARRIOR", "ARMS", "Rend", 5, kind).source ~= "skipRank", "kind off, revision " .. rev)
  end
  eq(verdict("WARRIOR", "ARMS", "Rend", 5, { skipRevision = 1 }).source, "skipRank")
  eq(verdict("WARRIOR", "FURY", "Rend", 5, {}).source, "skipRank")
end)

test("a revision's own skips do not leak into another spell's ranks", function()
  eq(#entriesFor("WARRIOR", 2, "Rend", 4), 0, "rank 4 is within the guide's limit")
  eq(#entriesFor("WARRIOR", 2, "Rend", 5), 1)
  eq(verdict("WARRIOR", "ARMS", "Rend", 4, {}).source ~= "skipRank", true)
end)

-- Revision 3: the WoW Forever leveling guides of Wowhead and Method, decided per spec. It builds on revision 2, so a
-- rank the guides do not mention keeps revision 2's skip. Rank 1 is never skipped (a test above covers every revision).

test("revision 3: each spec follows its own Forever guide, so one spell can be skipped for one spec and bought for another", function()
  -- Wowhead's Shadow Priest guide says the Holy school spells can be skipped; no guide says that for Holy or Discipline.
  local shadow = verdict("PRIEST", "SHADOW", "Smite", 2, { skipRevision = 3 })
  eq(shadow.source, "skipRank")
  eq(shadow.reason, "The leveling guide says to buy only the first rank of this spell.")
  eq(verdict("PRIEST", "SHADOW", "Smite", 2, { skipRevision = 2 }).source ~= "skipRank", true, "revision 2 bought it")
  truthy(verdict("PRIEST", "HOLY", "Smite", 2, { skipRevision = 3 }).source ~= "skipRank", "Holy keeps buying Smite")
  -- revision 2 skipped Revenge for every warrior spec; Wowhead's Forever Protection guide trains all six ranks.
  eq(verdict("WARRIOR", "PROT", "Revenge", 2, { skipRevision = 2 }).source, "skipRank")
  truthy(verdict("WARRIOR", "PROT", "Revenge", 2, { skipRevision = 3 }).source ~= "skipRank", "revision 3 buys it for Protection")
  eq(verdict("WARRIOR", "FURY", "Revenge", 2, { skipRevision = 3 }).source, "skipRank", "a spec the guide does not cover keeps revision 2")
end)

test("revision 3: a skip names the guide it came from", function()
  local forever = entriesFor("PRIEST", 3, "Smite", 2)
  eq(#forever, 1)
  eq(forever[1].source, "guideForever")
  eq(ns.Rules.SkipSource(forever[1].source), "From the Wowhead leveling guide for WoW Forever.")
  local method = entriesFor("HUNTER", 3, "Raptor Strike", 3)
  eq(#method, 1)
  eq(method[1].source, "guideMethod")
  eq(method[1].reason, { kind = "guideUselessAfter", n = 10 })
  eq(method[1].specs, { "BM", "MM" }, "Method's guide is Beast Mastery, so Survival keeps revision 2")
  eq(ns.Rules.SkipSource(method[1].source), "From the Method leveling guide for WoW Forever.")
end)

test("revision 3: a spell that stops being worth upgrading past a level is skipped from the first later rank", function()
  local rows = ns.SpellData.Rows("HUNTER")
  local levels = {}
  for _, row in ipairs(rows) do
    if ns.SpellData.FamilyOfId("HUNTER", row.id) == H.fid(ns, "HUNTER", "Raptor Strike") then levels[row.rank] = row.level end
  end
  for rank, level in pairs(levels) do
    if rank >= 2 then
      local v = verdict("HUNTER", "BM", "Raptor Strike", rank, { skipRevision = 3 })
      if level > 10 then
        eq(v.source, "skipRank", "rank " .. rank .. " unlocks at " .. level)
        eq(v.reason, "The leveling guide says this spell is not worth upgrading after level 10.")
      end
    end
  end
  truthy(verdict("HUNTER", "BM", "Raptor Strike", 2, { skipRevision = 3 }).source ~= "skipRank", "rank 2 comes before level 10")
end)

test("revision 3: ranks the guides do not mention keep revision 2's skip, and revision 2 itself is unchanged", function()
  eq(verdict("MAGE", "FROST", "Frost Nova", 2, { skipRevision = 3 }).source, "skipRank", "carried over from revision 2")
  eq(verdict("MAGE", "FROST", "Frost Nova", 2, { skipRevision = 2 }).source, "skipRank")
  local two = entriesFor("WARRIOR", 2, "Revenge", 2)
  eq(two[1].source, "guide", "revision 2 still names the Classic guide for the ranks it decided")
  eq(two[1].reason.kind, "guideFirstRankOnly")
end)

-- Revision 4: guide statements revision 3 missed or that changed since. Computed skips keep their weight.

local function tierOf(class, spec, name, rank, revision)
  local v = verdict(class, spec, name, rank, revision and { skipRevision = revision })
  return v.source == "skipRank" and v.tier or "bought"
end

test("revision 4: Method's Hunter rule buys the listed spells for every Hunter spec", function()
  for _, spec in ipairs({ "BM", "MM", "SV" }) do
    for name, ranks in pairs({ ["Aspect of the Hawk"] = { 6 }, ["Freezing Trap"] = { 2, 3 }, ["Great Stamina"] = { 5, 7, 9, 10 },
      ["Natural Armor"] = { 6, 8, 10 }, ["Growl"] = { 7 } }) do
      for _, rank in ipairs(ranks) do eq(tierOf("HUNTER", spec, name, rank), "bought", spec .. " " .. name .. " r" .. rank) end
    end
  end
  for _, rank in ipairs({ 4, 6 }) do
    eq(tierOf("HUNTER", "SV", "Mend Pet", rank), "bought")
    truthy(tierOf("HUNTER", "SV", "Mend Pet", rank, 3) ~= "bought", "revision 3 skipped it")
  end
end)

test("revision 4: Arcane Shot after level 25 is not worth it yet, never save your gold", function()
  for _, spec in ipairs({ "BM", "MM", "SV" }) do
    for rank = 2, 3 do eq(tierOf("HUNTER", spec, "Arcane Shot", rank), "bought", spec .. " r" .. rank) end
    for rank = 4, 8 do
      local v = verdict("HUNTER", spec, "Arcane Shot", rank)
      eq(v.source, "skipRank", spec .. " r" .. rank)
      eq(v.tier, "deferLow")
      eq(v.reason, "The leveling guide says this spell is not worth upgrading after level 25.")
      eq(tierOf("HUNTER", spec, "Arcane Shot", rank, 3), "bought")
    end
  end
  eq(entriesFor("HUNTER", 4, "Arcane Shot", 4)[1].source, "guideMethod")
end)

test("revision 4: Method's Mage rule applies to Frost only", function()
  for name, ranks in pairs({ ["Arcane Missiles"] = { 4, 6, 7, 8 }, ["Flamestrike"] = { 5, 6 }, ["Ice Lance"] = { 2, 3, 5, 6 },
    ["Polymorph"] = { 4 }, ["Conjure Food"] = { 7 }, ["Frost Nova"] = { 2, 3, 4 } }) do
    for _, rank in ipairs(ranks) do
      eq(tierOf("MAGE", "FROST", name, rank), "bought", name .. " r" .. rank)
      for _, spec in ipairs({ "ARCANE", "FIRE" }) do
        eq(tierOf("MAGE", spec, name, rank) == "bought", tierOf("MAGE", spec, name, rank, 3) == "bought", spec .. " " .. name .. " r" .. rank)
      end
    end
  end
end)

test("revision 4: the Wowhead pages that changed are followed", function()
  for name, ranks in pairs({ ["Heroic Strike"] = { 5, 9 }, ["Rend"] = { 5, 7 }, ["Cleave"] = { 2, 5 }, ["Overpower"] = { 2, 4 }, ["Sunder Armor"] = { 5 } }) do
    for _, rank in ipairs(ranks) do eq(tierOf("WARRIOR", "ARMS", name, rank), "bought", "Arms " .. name .. " r" .. rank) end
  end
  for rank = 5, 7 do
    eq(tierOf("WARRIOR", "FURY", "Rend", rank), "defer")
    eq(tierOf("WARRIOR", "FURY", "Rend", rank, 3), "bought")
  end
  eq(verdict("WARRIOR", "FURY", "Rend", 5).reason, "The leveling guide says to buy this spell only up to rank 4.")
  for _, spec in ipairs({ "ASSN", "COMBAT", "SUBT" }) do
    eq(tierOf("ROGUE", spec, "Gouge", 3), "bought", spec)
    truthy(tierOf("ROGUE", spec, "Gouge", 3, 3) ~= "bought", spec)
  end
  eq(tierOf("ROGUE", "SUBT", "Garrote", 4), "bought")
end)

test("revision 4: a computed skip says save your gold and asks by default, like a guide skip", function()
  local computed, soft = 0, 0
  for class in pairs(CLASSES) do
    local data = ns.Rules.GetClass(class)
    for spec in pairs(data.specs) do
      for family, ranks in pairs(data.skipRevisions[4]) do
        for rank, entries in pairs(ranks) do
          local entry = ns.Rules.SkipEntryFor(entries, { spec })
          if entry then
            local v = ns.Rules.Evaluate({ class = class, level = 25, plausibleSpecs = { spec }, rules = {}, milestone = { current = 40, state = "active" } },
              { kind = "spell", name = "x", familyId = family, rank = rank })
            local where = class .. " " .. spec .. " " .. family .. " r" .. rank
            eq(v.tier, entry.tier or "defer", where)
            if entry.source == "computed" then eq(v.tier, "defer", where); computed = computed + 1 end
            if entry.tier then eq(entry.source, "guideMethod", where .. ": only a guide words a skip softly"); soft = soft + 1 end
          end
        end
      end
    end
  end
  truthy(computed > 100 and soft > 0, computed .. " computed, " .. soft .. " soft")
end)

test("revision 4: when the plausible specs disagree on the wording, the softer one is used", function()
  local firm = { source = "computed", reason = { kind = "noGain" }, specs = { "A" } }
  local soft = { source = "guideMethod", reason = { kind = "guideUselessAfter", n = 25 }, specs = { "B" }, tier = "deferLow" }
  eq(ns.Rules.SkipEntryFor({ firm, soft }, { "A", "B" }), soft)
  eq(ns.Rules.SkipEntryFor({ firm, soft }, { "A" }), firm)
end)

-- Revisions 1 to 3 shipped. A fingerprint of each class's flattened entries makes any change to them fail here.
local function fingerprint(class, rev)
  local flat = ns.Rules.GetClass(class).skipRevisions[rev]
  local lines = {}
  for family, ranks in pairs(flat) do
    for rank, entries in pairs(ranks) do
      local parts = {}
      for _, e in ipairs(entries) do
        parts[#parts + 1] = table.concat({ e.source, e.reason.kind, tostring(e.reason.n or e.reason.pct or ""), e.specs and table.concat(e.specs, ",") or "*" }, ":")
      end
      table.sort(parts)
      lines[#lines + 1] = family .. "/" .. rank .. "=" .. table.concat(parts, ";")
    end
  end
  table.sort(lines)
  local h = 0
  for _, l in ipairs(lines) do
    for i = 1, #l do h = (h * 31 + l:byte(i)) % 4294967296 end
    h = (h * 31 + 10) % 4294967296
  end
  return #lines .. ":" .. h
end

local SHIPPED = {
  ["DRUID1"] = "1:2473248944",
  ["DRUID2"] = "51:3085958783",
  ["HUNTER1"] = "16:1361573298",
  ["HUNTER2"] = "31:3532029528",
  ["MAGE1"] = "3:3264238552",
  ["MAGE2"] = "42:460093006",
  ["PALADIN1"] = "3:179478455",
  ["PALADIN2"] = "42:1532385342",
  ["PRIEST1"] = "6:4025238094",
  ["PRIEST2"] = "24:279785861",
  ["ROGUE1"] = "9:2410625752",
  ["ROGUE2"] = "38:2646061423",
  ["SHAMAN1"] = "8:3345725539",
  ["SHAMAN2"] = "26:822157159",
  ["WARLOCK1"] = "0:0",
  ["WARLOCK2"] = "23:671323422",
  ["WARRIOR1"] = "29:1640296187",
  ["WARRIOR2"] = "44:3398056669",
  ["DRUID3"] = "63:1253283795",
  ["HUNTER3"] = "32:1156070628",
  ["MAGE3"] = "42:460093006",
  ["PALADIN3"] = "60:3693658547",
  ["PRIEST3"] = "42:247518329",
  ["ROGUE3"] = "50:1324320862",
  ["SHAMAN3"] = "26:822157159",
  ["WARLOCK3"] = "26:2086760003",
  ["WARRIOR3"] = "44:2525568448",
}

test("revisions 1 to 3 are exactly what shipped", function()
  for class in pairs(CLASSES) do
    for _, rev in ipairs({ 1, 2, 3 }) do
      eq(fingerprint(class, rev), SHIPPED[class .. rev], class .. " revision " .. rev)
    end
  end
end)
