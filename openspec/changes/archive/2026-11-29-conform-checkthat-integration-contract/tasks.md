## 1. Bridge and tests

- [x] 1.1 Write the `Commands` and older-CheckThat tests first in `tests/ct/test_startup.lua`. They fail.
- [x] 1.2 Add `CT.COMMANDS` and `CT.RegisterCommands()` to `DontDoThat/CheckThat.lua`, called from `CT.Start`. The tests pass. Break the once-flag, the `Start` order, the success log and the refusal retry; each makes a test fail.
- [x] 1.3 Correct the load-order comment in `tests/checkthat_boot_test.lua`.

## 2. Plans, CI and repository files

- [x] 2.1 Delete `plans/dontdothat-pr72.yaml` and its hooks file. Drop it from `Makefile` PLANS, `docs/test-plan.md` and the plans' preambles.
- [x] 2.2 Use `contains: "[DontDoThat]"` in both no-Lua-error steps. Keep all step ids.
- [x] 2.3 Offline: level 7, TOC and hook paths from the repository root, `plans/dontdothat.offline.lua` for the version step, `--addons .` in `make plan`.
- [x] 2.4 Add `evidence/` and `.ct.env` to `.gitignore`.
- [x] 2.5 Raise the pin in `ci.yml` and `release.yml` to CheckThat `c7630d8`.

## 3. Docs and stamp

- [x] 3.1 Update `docs/contracts.md` for the `Commands` call and the log line.
- [x] 3.2 Add the `## CheckThat` section to `AGENTS.md` with the stamp `doc 4, api 4, plan 4, offline 7, ctx 1`.

## 4. Verify

- [x] 4.1 `make test` and `make check`.
- [x] 4.2 `ct validate`, `ct lines --strict`, `ct replay-flow`, `ct offline` and `ct compile` on each plan. `make plan` drops `|| true`.
- [x] 4.3 Archive, bump the patch version in both TOCs and in both plans (`version:` and the `ge` value of the version step), add the CHANGELOG section, and name #101 and #102 in the commit (both close).
