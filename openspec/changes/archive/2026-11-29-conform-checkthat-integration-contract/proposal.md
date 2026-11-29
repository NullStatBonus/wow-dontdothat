## Why

CheckThat publishes an integration contract for coding agents (now doc 5, api 4, plan 4, offline 7, ctx 1). DontDoThat meets most of it but carries no stamp, so an agent cannot tell which contract it meets. Issue #101 lists the gaps.

## What Changes

- Add an `AGENTS.md` `## CheckThat` section: the stamp `doc 5, api 4, plan 4, offline 7, ctx 1`, the contract pointer, and the "compare the stamp before CheckThat work" bullet.
- Declare `/ddt` and `/dontdothat` through `CheckThat.Commands` (guarded, in `pcall`, a `false` logged once). No plan `commands:` key: it raises a plan's `needs` to CheckThat 1.0.0 and the contract makes it optional.
- Add `ct test` cases for an older CheckThat: `{ api = 3 }` (no `Commands`) and `{ api = 2 }` (no `OnRun`, `ActiveRun`).
- Plans: the no-Lua-error steps use `contains: "[DontDoThat]"`; offline TOC and hook paths start at the repository root; offline level 7; `make plan` passes `--addons .`.
- Retire `plans/dontdothat-pr72.yaml`: it served PR #72 only and breaks the plan rules.
- `.gitignore` ignores `evidence/` and `.ct.env`. Correct the stale load-order comment in `tests/checkthat_boot_test.lua`.
- `make plan` runs `ct lines --strict` with no `|| true`: CheckThat `c7630d8` finds the format-string lines, so both plans pass.
- Raise the CI and release CheckThat pin to `c7630d8`.
- No `## OptionalDeps: CheckThat`: the contract adds it only when the addon needs the global while its files load, and registration at `PLAYER_LOGIN` does not.
- No player-visible change.

## Capabilities

### New Capabilities

### Modified Capabilities
- `checkthat-integration`: the addon declares its slash commands to CheckThat, and works with a CheckThat that lacks `Commands`, `OnRun` or `ActiveRun`.

## Impact

`DontDoThat/CheckThat.lua`, `plans/*.yaml`, `plans/dontdothat.offline.lua`, `Makefile`, `.gitignore`, `.github/workflows/*.yml`, `AGENTS.md`, `docs/contracts.md`, `docs/test-plan.md`, `tests/ct/test_startup.lua`, `tests/checkthat_boot_test.lua` (comment). Closes #101.
