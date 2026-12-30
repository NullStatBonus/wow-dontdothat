# Don't Do That

## Documentation

When player-visible behavior, a setting, or a command changes, update the supporting docs in the same change.

- Keep `README.md` focused as a short player landing page (headline features, install, essential commands, and links to guides).
- Document settings and setup presets in `docs/settings.md`, slash commands and `/ddt set` keys in `docs/commands.md`, and "Good to know" limits, edge cases, and bug-reporting steps in `docs/faq.md`.
- Keep the shared documentation style across the addon suite: `# <Addon> — <Page>` H1, banner image, bold `·`-separated nav bar (`Overview`, `Settings & Setup`, `Commands`, `FAQ & Troubleshooting`, `Changelog`, with the current page bold and unlinked), `---` divider, and sentence-case H2/H3 headings. Keep `docs/listing.md` in the `# Store listing` (`## Fields` table + `## Description`) format.
- Update the CurseForge/Wago text in `docs/listing.md`. Update its summary when the headline behavior changes.
- Update `docs/test-plan.md` with the relevant manual checks, or the CheckThat plan that covers them. Keep section numbers unique and in order.
- Document every new setting in `docs/settings.md` and include its value in the debug report.
- Keep the report’s settings summary current in `DontDoThat/Debug/Export.lua` (`Export.Build`).

## Addon UX

Before changing a screen, audit the current player task, failure states and cues worth keeping. Review an interactive HTML example with representative data and get owner approval before changing visuals. Use public LibThatThat controls for addon presentation. Keep data, decisions and protected actions in the host. Request missing reusable capabilities upstream.

Separate sound playback from warning previews. Open Tuning directly in Advanced and keep Classes and Debug reachable. Test a trainer warning, a canceled purchase and a recycled exception row. A stale press must never affect a replacement item.

Keep Home first, then feature pages, optional Advanced, Profiles and About. Use the shared Profiles page. Match the active profile label to its header without changing stored keys. Group distinct tasks with quiet ruled headings. Fit controls to labels, place related actions left to right and wrap when needed. Keep icon actions unboxed unless explicitly requested. Test the affected flows at narrow and wide sizes on Era and Forever. Start with `tests/ct/test_ltt.lua`, `tests/ct/test_profiles.lua` and `tests/ct/test_surfaces.lua`.

Maintainers with a local `wow-addon-ux` checkout can consult **Other addons, Advanced and Power tools** in `guide/index.html` and run `python3 "${WOW_ADDON_UX:-$HOME/projects/wow-addon-ux}/check.py" DontDoThat` from this repository for Settings changes. This is optional. Keep all required guidance and tests here. Never require that checkout for builds, CI or review. Capture cross-addon decisions there when available and carry each approved rule into the affected host tests.

## Testing

- Cover each new behavior with a focused test. Confirm it fails for the intended reason before the fix and passes after it. If the code already exists, temporarily break the behavior to confirm the test catches it.
- Plain Lua logic gets a luajit unit test in `tests/`. Behavior that needs the whole addon (load order, events, saved variables across a reload, combat, both clients) gets a CheckThat `ct test` in `tests/ct/test_<area>.lua`. `make test` runs them when CheckThat is found (CI fetches a pinned commit). Run them alone with `make test-ct`, or `ct test DontDoThat --tests tests/ct` with `--name` or `--client era|forever`. Mocks come from a recording (`{ recording = "..." }`, `--recordings`) when one exists. Start each ct test with a `-- covers: <Requirement name>` comment.
- During edits, run only affected tests. Once behavior and output formats settle, run the affected callers together and each affected end-to-end workflow once. Reuse passing results until a relevant input changes or a failure needs investigation.
- For client comparisons, select the UI sources explicitly and confirm which providers loaded on Era and Forever. Check exit codes and fresh outputs. Keep timed benchmarks separate from competing workloads.
- If `make test` skips CheckThat, report the unit result and keep integration pending until `make test-ct` on both clients and `make plan` pass. Count those checks when supplied by `make integration`. Keep `make check` for packaging and versions.
- Defer a required local check to CI only when a push hook confirms a single non-release feature branch and the target requires a PR with that check on the current merge candidate. Keep local checks for direct pushes to `main`, releases, tags and any unconfirmed or mixed destination.
- For UI changes, check the affected flow on Classic Era and WoW Forever with CheckThat `--confidence`.
- Keep owner approval for new visual designs. Save live-only checks for the playtest. Follow Testing by development stage.
- Keep manual checks short and few. Give each check one player action, then a `Check:` line that states the expected result in words a player understands. Put the log line or saved variable that proves it on a separate `Log:` line for the reviewer. Never ask the player to read or interpret a log line. Log a distinct line for each behavior the check verifies.
- Give only essential setup before the action, but name everything the check depends on: a profession, an installed addon, and turning on debug logging followed by `/reload`. Avoid old versions, disabled addons, and staged characters or items.
- Verify the result from debug logs or saved variables wherever possible. Add missing evidence in the same change.
- Keep raw saved variables and debug output out of Git. Anonymize any fixture derived from them.
- In-game checks live in CheckThat plans under `plans/`; `docs/test-plan.md` points there. All CheckThat calls sit in `DontDoThat/CheckThat.lua`, which reaches CheckThat only through `Adapter.checkThat()` with each call guarded and in `pcall`, so the addon works with CheckThat missing or old. An entry reads state only and writes no log line. Log lines, entries and the test-settings record are listed in `docs/contracts.md`. When a CheckThat run needs the player's settings out of the way, it uses `/ddt testsettings` (a temporary AceDB profile that is never saved).
- Prefer checks the player can complete through ordinary play.
- Read the player’s copied saved variables in `../shared-addon-resources/saved` under `Account/<account>/SavedVariables/` before asking for more in-game steps.
- When simple reproduction is impractical, cover the case with automated tests, use real bundled libraries where it matters, and say which case they cover.

## Backlog

- Track deferred work and future ideas as GitHub issues (`gh issue create`), not in repo files. When a change or review defers something, open the issue in the same session and name it in the change's `design.md` (Non-Goals) when there is one.
- Issue text describes the gap, the code involved and a possible approach; no personal names.
- Check open issues (`gh issue list`) before proposing new work.

## Conventions

- Route game API calls through an adapter. For intercepts, use `DontDoThat/Intercepts/Adapter.lua`. Keep behavior logic free of WoW globals so it runs under LuaJIT with a fake adapter where needed.
- Use a complete English literal as the key for each player-facing sentence, as in `L["The whole English sentence"]`. Cover dynamically assembled keys with a test that rejects them. See `docs/localization.md` for translation rules and the English-only debug output convention.
- Choose game API code paths by checking whether the function exists, never by the client's name.
- Persistent visuals default to a pure black background, with a user-selectable color. Draw no fill, border, or texture at zero opacity. Keep text and icons dimmable and avoid bright fixed-position fills.
- For each new UI control or screen, check Blizzard UI source and popular addons for an established pattern. Use a standard control when available. If a custom control is necessary, keep the standard fallback where the custom control is unavailable.

## CheckThat

CheckThat integration: doc 9, api 5, plan 5, offline 9, ctx 8

- To update the integration, start at https://raw.githubusercontent.com/NullStatBonus/wow-checkthat/main/docs/agent-integration.md. Follow the contract from the same release tag or review commit as the toolkit.
- Before any change to the CheckThat integration file, a plan or a ct test, fetch that file and compare its ct-integration block with the stamp above. If any number there is higher, follow its Procedure first.
- All CheckThat calls live in DontDoThat/CheckThat.lua (the integration file, kept under this name) and are guarded; the addon works without CheckThat.
- plans/dontdothat.yaml is the plan of record, with plans/dontdothat.purchases.yaml for purchases. Update a plan in the same change as any log line, fact or entry it checks. Never rename a step id.
- Before handing a plan to a tester, run the Verify commands of that file on each plan (`make plan` runs them, with `ct lines --strict`). Use the CheckThat commit pinned in `.github/workflows/ci.yml` for the level 11 offline checks. Keep the release workflow on the same commit.

## OpenSpec, Git, and releases

- Follow the matching workflow under `.claude/skills/`. The archive procedure is in `.claude/skills/openspec-archive-change/SKILL.md` (`/opsx:archive` in Claude Code).
- Bump the version once per OpenSpec change when its specs are applied to `openspec/specs/` during sync or archive. If `/opsx:sync` already set the version, keep it at archive.
- Set the same `## Version:` in `DontDoThat/DontDoThat_Vanilla.toc` and `DontDoThat/DontDoThat_Camelot.toc`. These are the only files that hard-code the addon version.
- Before 1.0, bump minor for a new capability or player-visible feature and patch for a fix or modification to existing behavior. From 1.0 onward, follow semantic versioning. Breaking saved settings or data requires a major bump from 1.0 onward.
- Archive before committing, pushing, or opening a PR for the change. Keep the code, synced specs, archive, version bump, and matching `## X.Y.Z` changelog section in the same commit. Name the new version in the commit message. A change still active in `openspec/changes/` is ineligible for commit.
- Write `CHANGELOG.md` at archive. Order entries by `New:`, `Changed:`, `Fixed:`, and `Removed:`. Bold the main item. For each fix, say what players saw before. Write one short line per entry in ASD-STE100 Simplified Technical English. Use active voice, simple tenses, common words, one fact per sentence, and at most 20 words per sentence. Describe what players see. Put settings-page, debug-report, and implementation details in `docs/settings.md` or `docs/faq.md`.
- To publish, tag the archive commit `vX.Y.Z`, matching the TOC version, and push the tag as described in `docs/publishing.md`.

## Completion summary

- Start the final message of a finished change, review or investigation with a summary of at most five sentences, in ASD-STE100 Simplified Technical English.
- Give the result, how you verified it, the main risk, what stays open and what the author must decide. Skip what does not apply.
- Put any full report or draft after the summary, uncut.

## Jev judgments

- When the evidence leaves a cause unclear (plan or addon fault, addon or fake client drift), ask a Jev tool if one is available, at any point in the work.
- Report the answer with its probability. Below 0.8, the cause is unknown: look for more evidence or say so. For a "no", use 1 minus the "yes" probability.
- Tests, log lines and `ct.py` results outrank Jev.
- Send only the excerpt the question needs, without character names. Never send API keys, whole saved variables files or evidence folders.
- Never call Jev from an addon's code, tests, tools or build scripts. Their results stay deterministic.

## Testing by development stage

- **During development, run FOCUSED tests only.** Use `make test-fast FOCUS=...` or the smallest relevant test command. Exercise affected player flows on both simulated clients. Do not run exhaustive suites on intermediate edits, saves, pushes or playtest installs.
- When the code is complete, use CT Visual in a browser to test the affected warning or purchase controls on Era and Forever.
  Verify the changed state, clipping, overlap and expected interaction. HIGH confidence never waives this.
  Fix defects and recheck affected cases. Missing, failed or incomplete browser checks block playtesting.
- After direct and visual checks pass, prepare the final build for an authorized install on both clients.
- `make ci` covers units, package checks and startup smoke. Keep the live foundation and applicable purchase checks.
- After owner playtest approval, open the PR. Account for the full suite once per piece of work.
  PR CI runs `make ci`. After required local checks, run only missing integration work
  on the test host over SSH. Use `make integration` when both `make test-ct` and `make plan`
  are missing, or just the missing target. Manual CI covers both. Never mirror an active run.
  Reserve `make test-full` for a required standalone run without equivalent coverage or an explicit request.
- Record the commit, results and any skips in the PR. Before a broad run, name the missing
  gate or explicit request. Rejoin pending jobs. Reuse passing results only for matching
  inputs and pins where allowed. Keep independent local requirements and push safeguards.
- Do not repeat the full suite for pushes, merges or fixes. Confirm the selected cases ran,
  preserve the exit status and recheck only failed or affected cases before returning to CI.
  Profile a timeout at the original limit. Preserve assertions, coverage and timeouts unless approved.
  Get fresh playtest approval for player-facing fixes.
  When the full result and required CI are green, ask for separate merge approval.
- For work with no playable changes, keep the applicable checks and approvals. Skip the game install and playtest.
- Before a release tag, require a passing `make verify-release` record for the exact clean commit.
  Reuse a valid record. Join an active run. Otherwise run it once. A missing or failed result blocks the tag.
  A playtest, PR or merge alone never requires release verification.
