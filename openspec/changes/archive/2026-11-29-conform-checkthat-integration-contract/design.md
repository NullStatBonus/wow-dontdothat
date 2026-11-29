## Context

Contract: https://raw.githubusercontent.com/NullStatBonus/wow-checkthat/main/docs/agent-integration.md (doc 5). The addon already has the bridge (`CheckThat.lua`), entries, run hook, the version and no-error plan steps, and `ct test` cases for `late` and `missing`.

## Goals / Non-Goals

**Goals:**
- Match the contract numbers and write the stamp.
- Test the older-CheckThat cases with `{ api = n }`.

**Non-Goals:**
- The remaining `ct test` ports (#90–#93, tracker #94).
- Renaming `CheckThat.lua`, removing the `pcall` wrappers or the pinned CI clone. The contract allows the addon's own design.
- `OptionalDeps` and plan `commands:`. Both are optional in the contract. `commands:` would raise each plan's `needs` to CheckThat 1.0.0 and needs the author's consent.

## Decisions

1. **Commands in the same pass.** `CT.RegisterCommands()` sits beside `RegisterEntries` and `RegisterRunHook` in `CT.Start`. It checks `type(t.Commands) == "function"`, uses `pcall`, and sends `CT.COMMANDS`. A raise calls `CT.Fail`; a `false` logs once (`CT.commands` is the once-flag). A missing function is silent.
2. **Retire the PR 72 plan.** It served one PR and breaks the plan rules. The purchases plan never chooses Always Allow, so coverage comes from `tests/ct/test_merchant.lua`, the Remove and reset unit tests in `tests/options_test.lua`, and the manual checks in `docs/test-plan.md`.
3. **Offline level 7.** It passes 20 of 20. The fake client now reads the TOC version, so the offline version step became a hook (`plans/dontdothat.offline.lua`) that compares the entry with `ns.version`.
4. **Root-relative offline paths.** `offline.toc`, `tocs` and `hooks` start at the repository root, and `make plan` passes `--addons .`, so the block runs on any clone.
5. **CI pin.** CheckThat `c7630d8` (doc 5). Its `ct lines` finds format-string lines whose value the same file quotes, so `--strict` passes (CheckThat#343, closing #102).
6. **Stamp last.** Written after the gate. Every Verify command passes.
7. **Version.** Bump patch once at archive in both TOCs and both plans. No player-visible change, so decide the CHANGELOG wording at archive.

## Risks / Trade-offs

- A newer CheckThat pin may change fake-client behavior. The full suite passes on `c7630d8`.
- Retiring the PR 72 plan drops its in-game vendor Always Allow steps; the fake-client test and unit tests remain.
