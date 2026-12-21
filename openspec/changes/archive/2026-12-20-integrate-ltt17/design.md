## Context

The owner approved the functional five-screen comparison for UX10, UX19–21, UX32, UX36 and UX40 on 20 December 2026, including the explicit change from banner-and-proceed to holding a required purchase. The review used simulated data. The current default for #122 already uses Y −288. Preserve moved anchors and keep −160 only in historical overlap tests.

## Goals / Non-Goals

- Use LTT for all addon-owned presentation and retain the localized setting factories, AceDB, saved data and event lifecycles.
- Preserve Blizzard training, filters, reset warnings, tooltip ownership and game transactions. No skin changes, gameplay-rule migration, new commands, settings, cross-addon reservation or automatic replay.

## Decisions

1. Resolve current LTT methods and register settings once per provider. Use rendered pages and shared Profiles only. The old AceGUI and dialog branch leaves the package.
2. Keep ownership in the addon. Questions own a single host request. Never grant permission on busy, failed, stale or dismissed presentation. Retry requires fresh review. A damaged Profiles provider leaves Home and all launcher targets available through the native LTT unavailable page. A character exception survives a refused request and learns price only on payment.
3. Keep item overlays on native anchors. Bind help, notices, previews, report and recovery through LTT. Hold timer identity independently from widget internals.
4. Keep logs local and redacted. Use one destructive confirmation for explicit clear requests. Retain existing saved-variable ownership.

## Risks / Trade-offs

Simulated clients cannot certify native focus, positioning or combat. Verify both clients and all three notice owners. Use the complete prior release and preserved settings for cold rollback. Do not replace a single library file.

## Focused verification on 20 December 2026

The local release candidate contains 93 files and 1,406,953 unpacked bytes. The deflated ZIP is 377,366 bytes, down from 453,049 bytes for the 125-file #130 candidate at 6a7bbba. Both manifests load the one pinned runtime. The archive and source passed the same embed checks. Unpacked negative controls rejected a renderer and a private input read. The host diff excludes Libs and removes 364 net lines. See docs/contracts.md for the seven flow mappings and retained dependencies.

- 355 focused Lua tests and 129 CheckThat tests passed in the selected suites. The two simulated clients passed a standalone profile smoke test, a required-prompt failure with only minor 16, cold restore of the entire previous ZIP with the saved fixture, and one profile confirmation under both load orders of actual runtime minors 16 and 17.
- Eleven notice configurations per client passed with the existing KeepThat and Closest Vendor sources and again with their adoption candidates. No consumer checkout is required in CI.
- Counting CreateFrame calls after login through 13 page opens and refreshes at 940 × 690 took 695 new frames on the first tour versus 654 previously. Neither client allocated additional frames on the second or third tour. This measures simulated frame creation, not live frame time.
- Both plans compile with CheckThat 1.5.0. The separate check-plan handoff remains unverified because the repository lacks the per-plan route review files. Native focus, scaling, warning overlap, trainers, protected actions and transactions require the owner's live checks.
