# Contributing

Thanks for helping. Don't Do That is a WoW Classic addon (Lua) that warns players off gold they should save for their level 40 and level 60 mounts.

## Ways to help

- **Report a bug.** Turn on Debug > Record what the addon sees, do the thing that went wrong, then Show the report, copy it (Ctrl+A, Ctrl+C) and attach it with a short description and your client (Classic Era or Forever).
- **Correct the data.** A spell tier, a skipped rank or a price that looks wrong is a real bug. Open an issue or a pull request with a source: an expert leveling guide (Wowhead, Icy Veins) for tiers and ranks, a trainer capture (`/ddt log`) for prices.
- **Fix or build something.** For anything bigger than a small fix, open an issue first so we agree on the approach before you write it.

## Setup

1. Clone the repository and link or copy `DontDoThat/` into your AddOns folder (`_classic_era_` or `_forever_` for Forever).
2. Install [LuaJIT](https://luajit.org) and Python 3. Choose the command for the check you need from the repository root.

   ```
   make test                      # LuaJIT tests, Python tests, and ct test when CheckThat (ct) is found
   luajit tests/run.lua savings   # tests whose file name contains "savings"
   make check                     # TOC, embeds and version checks; CI and the release workflow run the same
   make plan                      # check the in-game test plans with the installed CheckThat tools (ct)
   ```

3. In game, `/reload` after a change, and `/console scriptErrors 1` so errors show as popups. `docs/test-plan.md` lists what to check by hand.

## Test scope

During development use `make test-fast FOCUS=savings_test.lua` for a single Lua file or `ct test DontDoThat --tests tests/ct --client both --name "part of a case name"` for affected behavior.
`make ci` runs unit and static checks plus startup from staged tracked files on Era and Forever. Pushes to main and pull requests run these checks.

Once work is complete, record the tested commit and results in the PR. Keep required local checks. Count matching PR checks once. Run `make integration` for the full client suite and plans if both are missing, or just `make test-ct` or `make plan` for the gap. A matching manual CI run covers both. Reserve `make test-full` for standalone verification and `make verify-release` for release tags.

## How changes are made

Behavior is specified in `openspec/specs/`. A change to behavior goes through an OpenSpec change under `openspec/changes/` (proposal, design, spec deltas, tasks), is implemented against its tasks, and is archived when done. Archiving applies the deltas to the main specs and bumps the version. Bug fixes that restore specified behavior can skip the proposal; add a test that fails without the fix.

For a UI change, include the player task, an interactive example and evidence for the affected behavior. The [local UX guidance and test paths](AGENTS.md#addon-ux) are sufficient for contributing.

## Code

- **Match the surrounding code**: naming, comment density and idiom. Keep changes small and focused.
- The project rules for docs, tests and code are in [AGENTS.md](AGENTS.md). In short:
- **Keep the game out of the logic.** `DontDoThat/Rules/` and `DontDoThat/Model/` are plain Lua with no client calls, so they can be tested. All client API reads go through `DontDoThat/Intercepts/Adapter.lua`, wrapped in `pcall`, so a missing or changed function degrades to "no data" instead of an error.
- **Write tests** for every behavior change in `tests/` (one `*_test.lua` per area). Whole-addon behavior goes in `tests/ct/` and runs with `make test-ct`; install CheckThat's tools first (`make install-skill BIN_DIR=$HOME/bin` in the CheckThat repo). New rule data needs the per-class tests to pass: every spell family must be classified.
- **Settings pages** are built with the shared `newPage` builder in `DontDoThat/Options/Options.lua`. Use its helpers for spacing, notes and amounts so every page looks the same.
- **New files** go in both TOC files (`DontDoThat_Vanilla.toc` and `DontDoThat_Camelot.toc`) in the same order. `tools/check-tocs-match.sh` fails if they differ.
- **Plain language.** Player-facing text has no internal terms (tier, tag, rotation, override).

## Raise the CheckThat pin

CI and the release workflow check out CheckThat at the commit in `ref:` of `.github/workflows/ci.yml` and `release.yml` (a commit, because CheckThat tags a release only when addon code changes). Move the pin in both files when this repo needs a newer `ct test` or fake-client feature. Verify both clients and plans with the proposed pin. Count matching results once. For a standalone run, put that CheckThat commit's `tools/ct.py` on your machine, run `python3 <path>/tools/ct.py setup --ui-source` once to download Blizzard's own UI code, and run `make test-ct plan CT="python3 <path>/tools/ct.py"`. Manual CI and release workflows run the level 11 offline foundation checks on Era and Forever and replay both plans.

## Data

- Translations: see `docs/localization.md`. Player-facing text is written `L["English sentence"]`; a language is one file in `DontDoThat/Locales/`.
- Class rule data in `DontDoThat/Rules/Data/` follows `docs/rules-data.md`. For Mage, Warlock, Priest, Druid, Shaman, Rogue and Warrior the files are **generated**: edit the plan in `tools/class_plans/<class>.py` and run `python3 tools/scaffold_class_rules.py <CLASS>`. Hunter and Paladin are edited by hand.
- `DontDoThat/Data/SpellData.lua` and `DontDoThat/Data/TrainerPrices.lua` are **generated** by `tools/build-spell-data.py` and `tools/fetch-trainer-prices.py`. Re-run the tool instead of editing them.
- **Spell tiers and guide-backed rank skips come from expert guides (Wowhead, Method, Icy Veins);** ranks not covered by a guide use the cost/benefit pipeline in `tools/skip-revision/` (see `tools/skip-revision/README.md`). Cite the guide in the plan or the pull request when adding or overriding a guide decision.
- Treat downloaded data as untrusted: keep it out of the repository, and run Python that reads it with `python3 -I`.

## Versions and releases

- Versioning and the `CHANGELOG.md` format follow the rules in [AGENTS.md](AGENTS.md) (OpenSpec, Git, and releases). `make check` fails when the TOC version has no changelog section.
- Releases are tagged `vX.Y.Z` on the commit that carries the bump; see `docs/publishing.md`. Maintainers publish.

## Commits and pull requests

- One logical change per commit. Subject line in the imperative, under about 70 characters; name the new version in a release commit, for example `Add Paladin support (v0.7.0)`.
- In the pull request, say what changed, why, and how you tested it (tests, and what you checked in game). Include screenshots for anything on a settings page.
- Before opening a PR, confirm focused tests and required local checks passed and you have not committed secrets, captures (`debug.txt`) or screenshots.
- Be kind in reviews. Disagree about the change, not the person.

## License

By contributing you agree that your contribution is licensed under the project's license (see `LICENSE`).
