# Skip revisions: how they are built

`tools/build-skip-revisions.py` writes `DontDoThat/Data/SkipRevisions.lua`. Run it from the project root:

    python3 -I tools/build-skip-revisions.py            # rebuild the data
    python3 -I tools/build-skip-revisions.py --report   # also write tools/.cache/skip-revision/skip-review.html

It needs `luajit` and, the first time, network access. Everything it downloads goes to the gitignored `tools/.cache`
and is treated as untrusted data (the scripts only read it as text).

## Inputs

| Input | Where it comes from |
|---|---|
| Spell effects, durations, cooldowns for one Forever build | wago.tools tables `SpellEffect`, `SpellMisc`, `SpellDuration`, `SpellCooldowns`, cached as `tools/.cache/<Table>-<build>.csv`; `--build` picks the build (default `1.60.1.70862`) |
| Ranks, levels, family IDs, rotations, tags | the addon's own files, resolved by running `Model/SpellData.lua` under LuaJIT (`dump_rules.lua`), so IDs match what the addon uses |
| Trainer prices | `Data/SpellData.lua` (seen at a trainer) and `Data/TrainerPrices.lua` (Wowhead list); a rank with neither is priced from its level and marked "estimated" |
| What Wowhead says | 19 Wowhead Classic leveling guide pages, cached in `tools/.cache/wowhead-guides/`, reduced to their "Spells to Buy" sections |
| Revision 1 | `revision1.json`, the skip list as it was before revisions existed (frozen; do not edit) |

## What the review does

For every ranked spell of every class and spec, and every rank after the first:

- **Cost**: the trainer price divided by gold earned per hour at that level (`Data/GoldRates.lua`).
- **Benefit**: how much stronger the rank is than the rank the player would otherwise keep (damage, healing, absorb,
  buff strength or duration, read from the spell's effects), times how much of play the spell is used, times the hours
  spent before the next rank unlocks.
- A rank is bought when the benefit beats the cost, and the buys for one spell are chosen together, because skipping a
  rank changes the value of the next one.

Assumptions, all in `review.py`:

- **Hours per level**: about 1h per level from 1 to 19, 2.5h from 20 to 39, 3.6h from 40 to 49, 4.4h from 50 to 59
  (150 hours in all). This is a published estimate (LFCarry, quoted by kami-labs in November 2026), not a measurement;
  nobody has measured Forever yet.
- **Use**: a core rotation spell gets its share of its spec's core damage and healing, by rank power; a situational spell
  0.15, a tagged low-value one 0.02, anything else 0.05, a pet ability 0.15; a spell with a cooldown of 15 seconds or more
  counts as utility and is discounted by 90%.
- **Spell power**: 1.5 per level above 10, used only where an effect scales with it.
- A decision is run again with faster or slower leveling, richer or poorer gold and more or less use; one that changes
  is reported as unstable in the HTML report.

## How the decisions are combined (`build-skip-revisions.py`)

1. **Rank 1 of a spell is never skipped.** The lowest rank a spell has is always bought, even when it unlocks at 60.
2. **Wowhead decides where it has a view** (`guides.py`, `verdict.py`). Two kinds of statement are read: "you can train
   this at levels ..." lists, trusted only when their levels line up with Forever's ranks, and sentences quoted from the
   guides ("Only Rank 1 of Overpower ...", "Up to Rank 4 of Heroic Strike and Rend", "Always buy new ranks of ...").
3. **Level 60 ranks** with no Wowhead view: a later rank of a damage, healing, absorb, armor or other buff spell is
   bought; any other later rank is skipped with the reason "wait for the mount" (every skip ends when the level 60 mount
   is bought anyway).
4. Otherwise the computed review decides. Ranks it cannot score (no measurable effect in the game data) keep revision 1's
   entry, if it had one.

Revision 2 inherits revision 1 and lists only what differs, per spec set, with a source (`guide`, `computed` or `legacy`)
and a reason kind with its numbers. The reason sentences are in `Locales/enUS.lua`.

## Revision 3 (`revision3.py`, `revision3.json`)

Revision 3 inherits revision 2 and lists only the ranks whose decision changed for at least one spec. It is built from
statements in `revision3.json`: one per class, spec and spell, each with the guide page (Wowhead or Method for WoW
Forever) and the page's date. The guide text is read by hand, because the tables differ too much to parse. The saved
pages are in `tools/.cache/wowhead-forever-guides` and `tools/.cache/method-guides` (not in Git).

Operations: `all` (every rank is trained), `first` (only rank 1), `optfirst` (the guide calls the spell optional, so
ranks above 1 are skipped), `skip` (the named ranks), `up` (train up to a rank), `top` (a table that gives only the highest
rank to reach; it skips ranks above it and says nothing about the rest), `lv` (the levels to train at; `open` leaves ranks
above the last listed level at revision 2's decision), `after` (no ranks that unlock after a level). A statement marked
`optional` was read from an Optional table.

How a statement meets revision 2:

1. A Forever guide wins over a computed entry and over an entry from a Classic guide.
2. Each spec follows its own guide. One spell can be skipped for one spec and bought for another.
3. A rank missing from a "key spells" table is not a statement. Method's Priest table lists only key upgrades and says other ranks may be bought, so revision 3 takes from Method only explicit sentences (Raptor Strike loses its value after level 10).
4. A level list counts only when every level in it is a real rank level in Forever. Otherwise revision 2 stays.
5. An optional spell is skipped above rank 1. Rank 1 is never skipped.
6. A statement read from an Optional table, with any operation, is held when the spell is in the spec's core rotation (reported as "held").
7. Conditional advice about a core spell is held, not adopted.
8. A statement decides only the ranks it speaks about. `skip` and `top` leave the other ranks at revision 2's decision, and `top` at the highest rank says nothing. `all`, `first`, `optfirst`, `up` and an aligned `lv` list decide every rank.
9. A spell or spec with no statement keeps revision 2.
10. A table whose level lists mostly fail rule 4 is not trusted for the rows that happen to match. The Arms Warrior tables are left out.

`test_revision3.py` tests the rules above (`make test` runs it).

## Revision 4 (`revision4.py`, `revision4.json`)

Revision 4 inherits revision 3 and lists only the ranks whose entry changed for at least one spec. Its statements have
the same format and rules as revision 3's, applied in order, so a later statement replaces an earlier one for the ranks
it speaks about. It holds:

- Method's rule for Hunters (all three specs) and Frost Mages: upgrade the listed spells. Only listed spells count.
  Raptor Strike keeps revision 3's decision, and Arcane Shot ranks after level 25 are skipped with `"tier": "deferLow"`.
- The statements that changed on the Wowhead pages since revision 3: Arms (the level lists now match the ranks), Fury
  (Rend up to rank 4) and Rogue (Gouge, Kidney Shot and, for Subtlety, Garrote are now mandatory).

A statement may carry `"tier": "deferLow"`, shown as "not worth it yet". Every other skip, `computed` ones included,
says "save your gold" (`docs/rules-data.md`). Level 60 ranks that no guide covers keep "wait for the mount".

`build-skip-revisions.py` reads revisions 1 to 3 from the shipped `Data/SkipRevisions.lua`, since they shipped and the
rules data has moved since they were built, and splices revision 4 in. A rerun replaces revision 4 only.
`test_revision4.py` tests it. The report (`tools/.cache/skip-revision/revision4-report.json`) lists held statements,
ignored level lists and spells without ranks. `--rebuild-old` runs the whole old pipeline instead; do not commit its
output without checking revisions 1 to 3.

## Known gaps

- Wowhead covers Priest, Mage, Druid, Shaman and Warrior only; the others have no guide check.
- The Wowhead text for one Druid spell (Rejuvenation) lost its name; `guides.py` fills it in by hand.
- Game data gaps: some spells lack a rank (Holy Light rank 5, Bane of Agony rank 2) and some prices look wrong.
- About a quarter of ranks cannot be scored and are left as revision 1 had them.
- There is no rank statement for Balance Druid, Arcane Mage, Fire Mage and Restoration Shaman. The Icy Veins, Warcraft Tavern and Mobalytics guides were not read (issue #83).
