## Context

Compared shipped DontDoThat-v1.1.0.zip, the 1.1.1 candidate and a14f445. Changes in the candidate concern price settlement, quote completeness and the CheckThat trainer entry. The same UI files ship in both. Use LibThatThat 1.0.14 at 5de0f3eff1ec62d9abef9588ea747061f5dd2f89, runtime SHA-256 3a47386530f27582d15a8d10a259287b20f522233ee6a10e15d812c4cdb2d213. Follow LTT #50, UX contract v1 and #117.

## Goals / Non-Goals

One presentation per task. Preserve all host validation, protection, thresholds, raw key mapping and event order. No new permanent preferences for button styles or demo state. Separate acceptance cases cover changed bundles (#121), placement (#122), recording (#125), communications (#126), export privacy (#127) and color (#66). Do not silently reposition existing warnings.

Blizzard category registration still uses AceConfigDialog through a thin launcher until LibThatThat #75 (duplicate #76). The LTT session received this second consumer. The separate migration to CheckThat doc 10 review files is tracked in #129. Neither plan import has a ready handoff result.

## Surface inventory before implementation

Paths are relative to DontDoThat. Proposed API names refer to minor 14. No row has native evidence yet on Era or Forever. Record the actual mounted path, deletions, remaining gaps, tests and both client verdicts before closing #117.

| UX | Current path and behavior | Proposed binding or reason to retain |
| --- | --- | --- |
| 6,9 | Core/Slash.HandleSlash /ddt, /dontdothat and settings links → Options/Options.Register, PanelTables, Open, PATHS, CollapseClasses, Root, Pages. Blizzard launchers and standalone Ace tree | NewSettingsWindow, same registered paths, compact menu, one recovery pane with Retry and Close. Keep Blizzard registration. |
| 6,9 | Options.Home, Watch, Tuning, Rules, ClassesLauncher. Presets, category menus, price fields, exceptions, empty lists, class groups, toggles | NewChoiceCards for mutually exclusive policies, NewForm, NewFieldRow, NewControl or registered path. Keep validators, disabled reasons, class restrictions and search state. |
| 6 | Options.Progress, Milestones, Savings, Tally. Per-character marks and counts | Registered groups and NewStatus. Host owns reset and recalculation. |
| 6,7 | Options.Profiles → args.manage, Model/TestSettings. Choose, create, copy, delete, reset, lock, restore | ProfileOptions once before wrapping. Bind profiles by path without a renderer. Keep one AceDB owner. |
| 6,10 | Options.About, AboutSections, Debug and Addon registration | NewAbout, LibraryVersions, VersionReport with generated Versions.lua and current LibStub query. Include nested Ace modules and missing versions. |
| 4,5,7,8 | Options.Appearance, Warnings, Explanations, Sound → UI/Style.ApplySurface, Button, Font, SetEscape, Toast.StartMove/FinishMove/CancelMove/ResetPosition | NewAppearanceEditor, NewMove, NewSoundPicker and NewNotificationPreview. Preserve channel, cooldown, opacity, anchor, defaults and unavailable sounds. |
| 4,5,8,9 | UI/Alert.Trigger, PlaySound, ShowVisual → Toast.Show, AlertBanner.Show and sample variants. Demo.Run, Preview and interruption | NewToastQueue, distinct NewToastStack instances for live, sample and move, NewPanel and NewStatus. Keep generation guards. |
| 2,3,9 | Intercepts/Trainer.Enable, TrainerFilter.Render, Merchant.Install → UI/Badge.Attach, InfoBubble.Create/buildPin, TooltipAugment.Augment | NewIconOverlay, NewItemCue, ItemTooltips.Register and NewPanel. Keep Blizzard filter, native tooltips and protected controls. No separate companion window exists. |
| 1,2,3,8 | Intercepts/Confirm.Install → UI/ConfirmPopup.Ask/Show and Demo sample dialog | NewConfirmation for safe two-action prompts. Preserve protected trainer button, reason, cost, safe Cancel and host checks. |
| 1,2,3 | Intercepts/Merchant.Install, Auction.Install, ItemGuard.Run → ConfirmPopup register, Adapter popup. Resets.Enable augments stock dialogs | Host-only StaticPopup for three choices, bank, stable, reset and COD. Preserve blocked, stale, insufficient funds, busy and closed states. |
| 9,10 | Debug/Export.Build, Show, PrintToChat → AceGUI Frame and MultiLineEditBox. Core/Slash.askClearLog | NewCopyWindow on reviewed sanitized snapshots, separate owner focus, selectable read-only text and chat fallback. Confirm clear once. |
| 4,10 | Core/Addon initialization, Core/Slash, Debug/Log.Add, SetEnabled, Clear, CheckThat.lua, plans | FormatChatLine for local feedback. NewLogger with existing epoch and bounded entries. Preserve old records and verify anchored matchers separately. |

## Decisions

The review file is docs/mockups/117.html. Browser controls outside the game frame drive only synthetic scenarios. Owner approved the settings, profiles, alerts, prompts, and report mock on 2026-12-19 (“love it”). Local HTML SHA-256 4aa0b21813f732eac0c980dcbe7a5a0052f1b174f0a2ba87842e8b315865e537. Chromium passed 340, 580 and 940 px browser checks. Check registered AceConfigDialog TreeGroup, Blizzard_StaticPopup and the LTT settings and copy implementations before mounting controls. Use the same launcher dispatcher and keep one safe fallback per missing capability.

## Risks / Trade-offs

A provider can change after load. Test both load orders and equal minor, missing, older and newer helpers. Compare before and after profiles, actions, keyboard focus, layered windows, pooled rows and reports. Verify the package and rollback without clearing saved data. Synthetic review cannot establish native input behavior.

## Implementation and acceptance evidence

The following rows refer to the release candidate. Shared APIs require active minor 14. CheckThat results describe fake-client runs, including the actual bundled libraries. Native Era and native Forever remain unverified for every row. The local browser mock and a successful offline test do not establish pixel fit, focus order, Escape handling in combat or protected event delivery.

| UX | Surface and binding | Disposition and test evidence |
| --- | --- | --- |
| 1 | Intercepts/Confirm.Handle and OverlayClick, UI/ConfirmPopup.Ask | Migrated safe trainer decisions to NewConfirmation with NewStatus. test_ltt and trainer_confirm cover an occupied prompt, closure and row selection. The host keeps click authority. Protected actions stay native. |
| 2 | Intercepts/Merchant.Install, ItemGuard.Run, UI/ConfirmPopup.Show | Host-only StaticPopup preserves three decisions and stock input. item_guard covers 10 units at 500 per five, changed to one, both answers rejected and a valid control. test_merchant exercises the three buttons. #121. |
| 3 | UI/InfoBubble.buildPin, Badge.Attach, TooltipAugment.Augment | Migrated panel, badge decoration and quote section to NewPanel, NewIconOverlay and NewTooltipSections.Register. The trainer mark needs hover and click-to-pin on the existing row. NewItemCue would replace the row with an interactive selector. Global ItemTooltips receives only an item ID, which cannot identify this vendor, quantity or auction total. A private quote section avoids replaying unrelated global providers. bubble and test_ltt cover pinned samples. Native badge and quote layout unverified. |
| 4 | Options.Warnings, Explanations and Sound, UI/Alert.Trigger and AlertBanner.Show | Migrated style to NewChoiceCards, appearance to NewAppearanceEditor and PickColor, audio to NewNotificationPreview with NewSoundPicker and cooldown to NewFieldRow. NewStatus shows tier words. alert, demo and test_ltt cover mute, absent cue, silent settings preview and mounting. Color picker behavior in the game remains open under #66. |
| 5 | UI/Toast.Show, ShowSample, StartMove, Style.Button and ApplySurface | Migrated to NewToastQueue, separate NewToastStack instances, NewMove, NewControl and ApplySurface. toast and test_ltt cover scope cancellation, opacity and live priority. Anchor belongs to the profile. Native combined placement and scale checks remain open under #122. |
| 6 | Options.Register, Open, Root, Rebuild, Refresh, PanelTables and About | Migrated standalone settings to NewSettingsWindow. NewForm and NewFieldRow bind the registered settings on Home, What to watch, Progress, Advanced, Classes, Tuning and Debug. Only Profiles uses the embedded Ace path with the pinned provider. NewFeaturePage links the three Appearance pages. NewAbout and NewStatus present support information. test_ltt exercises all routes, the launcher and recovery. Ace registration and notifications remain blocked on [LTT #75](https://github.com/NullStatBonus/wow-libthatthat/issues/75#issuecomment-7876603585). |
| 7 | Options.Profiles and Model/TestSettings | Migrated to ProfileOptions, preserving the same registered manage group and raw keys. test_profiles, test_boot and test_testsettings cover copying, reset, temporary scope and reload. |
| 8 | UI/Demo.Preview, Interrupt and cleanup | Migrated the sample dialog to a separate NewConfirmation with inert actions. demo, toast and test_ltt cover sample interruption and stale timers. Native keyboard and mouse-wheel checks pending. |
| 9 | Options.Open, Debug/Export.Show and Close | Migrated to shared recovery, Retry, OnLeave and NewCopyWindow. test_ltt injects a failed mount, retries, checks missing methods and closes a report. Legacy AceGUI Frame and MultiLineEditBox remain only for an unavailable provider. No buttonStyle override or deliberate keyboard focus transfer. Native stacked-window and pool inspection pending. |
| 10 | Debug/Log.Init, Core/Slash, Intercepts/Adapter, Debug/Export.Build | Migrated to NewLogger, FormatChatLine and VersionReport. Removed production debug printer and copied-profile name. log, export, test_ltt and ltt_provider cover retention, redaction, one acknowledgement, load order and absent methods. #125, #126, #127. |

The comparison with a14f445 uses the same ZIP writer. Size increased from 363451 to 432363 bytes. All 124 extracted files matched staging. The adapter increased from 530 to 541 lines. Total non-vendor Lua increased from 17025 to 17586 lines. The compatibility paths keep old dialogs and layout only when shared helpers are absent. This candidate does not claim a timing or allocation improvement. Other addon test jobs shared the machine during verification. Warm timing, allocations and an installed rollback remain unverified under #117. No saved data was cleared.

Final local release checks passed with 892 Lua tests, 13 Python tests, 71 Era and 76 Forever whole-addon checks, 20 foundation offline cases, both plan replays and package verification. The additional UI-source run used Era 7ad9be4 and Forever 28a0b34 with at least 22824 and 42920 Blizzard providers respectively. All ten widget tests per client passed. Confidence was PARTIAL on each client with no simulated input interactions. CheckThat doc 10 check-plan is unverified pending #129. Use manual observations only.

## Minor 15 refresh for PR 130

This amendment supersedes the minor 14 candidate numbers above. The release remains 1.2.0. The approved placement review (local placement.html SHA-256 3a8a212ad47ba51aecf14c9276efc0be1e25368f22229d2475bb71a93b8ec304) compared the former default with 288 units. The owner then requested a common width. The revised standard.html review (391004f6cd8895a6451db346af5feb506a260ec7dfef22e04bc08bedd8bc5ea4) was opened in Safari and exercised in Chromium. The mock is synthetic. Only the addon tests below measured WoW frame APIs.

The release embeds LTT 7936509d7dabb078616650c8dc34bce7d6d1af1f. The verified runtime digest is 822f363a827bfadc4c77bd6a4c52923537e980a40fbecab1ea79f55bebccc2ce. Both XML paths now load LibStub, LTT and regenerated Versions.lua before Ace. The packaged ZIP contains one LibStub, all licenses and 124 files matching staging. The same ZIP writer produced 440442 bytes. No private Ace wiring was added. LTT #75, #77 and #78 remain separate upstream issues.

The [minor 15 gallery](https://github.com/NullStatBonus/wow-libthatthat/blob/7936509d7dabb078616650c8dc34bce7d6d1af1f/docs/GALLERY.md) maps to this addon as follows.

- 04. FitPosition handles the fresh default and reset only. Resolve it at minor 15. Keep the existing path at minor 14 and leave explicit offsets alone. CapturePosition would change the representation of saved relative anchors.
- 01, 03 and 06. The addon has registered Ace rule groups and no owned virtual list or sortable table.
- 02, 05, 07 and 08. Keep the trainer filter native and retain existing settings routes. No new item drops, search field or filter menu.
- 09 and 11. The sanitized diagnostic snapshot requires NewCopyWindow. There is no live history editor or paste workflow.
- 10. Progress shows savings totals and mount choices. There is no running operation.

UX-5 uses the three real slash commands with no saved position. Compare KeepThat 1a6e0ea and f87467b with Closest Vendor 0502d62 and 1613a90. Each pair of commits supplies minors 14 and 15 respectively. The optional tests/notices runner copies the independent hosts, checks actual load order and highest active minor, then tests each host, each pair and the triple in forward and reverse order. It measures at entry, 0.10 s and 0.25 s, repeats for 1280×900, 940×540 and 580×420, then reloads. The simulator retains the original screen coordinates on resize, so horizontal bounds use measured TOP offsets projected onto the requested width.

| Default preview after 0.25 s | Width | Era top to bottom | Forever top to bottom |
| --- | ---: | ---: | ---: |
| KeepThat | 280 | 140–191.0 | 140–191.3 |
| Closest Vendor | 280 | 200–261.1 | 200–261.6 |
| Don't Do That | 280 | 288–350.9 | 288–351.2 |

No default intersection. Minimum gaps were 9.0 and 8.7 units across the three addons. DDT had 26.9 and 26.4 units of clearance below Closest Vendor. A separate DDT test doubled the reason at 50%, 100% and 200%. With 420 units of height and 200% scale the warning fits by moving up to 190.0 or 188.1. This can overlap another notice, so #122 stays open for the extreme-scale case. Explicit positions still take precedence. Native wrapping, burst promotion, input and interaction with other live notifications remain unverified.

UX-8 and UX-9. An idle tracker has no key handler. Focus and Escape, a second focus and hide, Settings, warning controls and report close passed in both simulators. Removing the fit adjustment or attaching the idle handler in a scratch copy failed the corresponding checks. The separate UI-source run used the same Blizzard revisions above. All 13 tests per client passed with four interactions per client and PARTIAL confidence. Native chat, movement and Esc behavior still require observation.

Local release checks passed with 892 Lua tests, 13 Python tests, 74 Era and 79 Forever whole-addon tests, 20 offline cases, both plan replays and package validation. The update does not change either purchase decision path, eligibility, saved mute flags, or report privacy.

## Settings correction for PR 130

The first integration opened the shared shell but still mounted Ace on Home and six other pages. A shell error also opened the standalone Ace tree. Both checks failed on Era and Forever before the correction. The approved Home mock now maps to NewStatus for the mount fund, NewChoiceCards for the warning policy and NewForm for settings. The shared money row saves one total and rejects silver or copper above 99. NewConfirmation protects resets and clearing. The host keeps shift-click insertion for the focused item field. Reused exception rows follow the current item.

UX-6, UX-7 and UX-9. The offline checks now inspect the rendered controls, exercise the class drill-down, change a policy, cancel a reset and verify failure recovery. Both Blizzard UI source runs passed 16 cases each with PARTIAL confidence and no handled errors. Native input and layout remain unverified. Registration, change notifications and game launchers still use Ace under LTT #75. The registered Profiles group remains embedded as required by #117.

## Tuning and money controls

Advanced → Tuning reached recovery in game. The previous simulator accepted a function as help text. Requiring plain text reproduced recovery on both clients. Evaluate the host savings description on construction and refresh, including class controls. The same test opens Tuning from Advanced, navigation and chat. The minimum total field opts into LTT coin arrows and checks click and key steps for all three denominations. Native confirmation is outstanding.

## Classes option B

Owner approved the Classes ledger in `docs/mockups/classes.html` (local SHA-256 `ad38abaf304c2f6868c104ca83238a1da14f086cc5f9ecc07c37d0ffd3acfd35`). Profiles is outside the approval. The pinned collection browser expands marks only after selection. Classes combines LTT NewList, NewControl, NewForm and NewDrawer so warning switches and Details are available on each eligible row without selection. The existing nested form remains available with older providers.

The class summary supplies structured ranks and tags. Each advice group reuses the registered spell option, including saved scope, worth and changes to the trainer. The active filter, sort and query stay local to the view. Class rules keeps the existing tag options and estimates. The tests cover all nine classes, narrow and wide layouts, reusing a button after filtering, cancellation on profile change and return from details. Native layout and input still require review on both clients.

## Shared Profiles for PR 130

UX-6 supersedes the earlier Profiles exception. The owner approved the interactive six-row review before implementation. The review file stays local.

PR #130 at 04c79d5. The packaged files match the checkout for both manifests, routing, storage, test mode and LTT. The old embed is 1.0.15. The target 1.0.16 tag resolves to 617f688f80f56a14695883863dc699a361852948. Runtime SHA-256 matches d2a926ea3f70381be3ff81cdb26c7b1aa0cf041cf6837fa1ac4f80b3d162dd43.

| Route | Audit at 04c79d5 |
|---|---|
| /ddt settings profiles and /dontdothat settings profiles | Core/Slash.lua dispatches to Options.Open. Keep both commands. |
| Blizzard AddOns | Options.PanelTables creates a launcher. The fallback rebuilds full groups, including Profiles. Remove this fallback for Profiles. |
| Sidebar, compact menu and Alt + arrows | Options.sharedWindow currently assigns a registered path. Insert the unmodified shared descriptor here. |
| Search | No independent Profiles search destination. The Classes search is local to spells. |
| Registered root | Options.Pages includes the wrapped AceDBOptions manager. Remove visible profile controls from the registered root. |
| Missing capability | Keep unrelated settings usable. Explain why profile operations are unavailable without opening an Ace pane. |
| Temporary settings | Model/TestSettings.lua owns the DDT test profile. Lock all management and preserve Home restore and /ddt testsettings off. |
| Storage | Core/Addon.lua creates one AceDB using Default. Keep debug wrappers and existing profile callbacks. Only unused named keys qualify for deletion. Keep progress, tally and allowed items in character scope. |

The review mock in docs/mockups/profiles-16.html uses synthetic data. SHA-256 4a88aabca97a28799dd0c1b365ee2a98d1331ec9d5ea60bfac498aa654e148a4. Browser checks passed at 340, 580 and 940 pixels. The unchanged NewProfilesPage descriptor now sits before About. AceDB stores raw keys. No Profiles group remains in the registered tree. Missing capability leaves Home available. Blizzard category registration still uses AceConfigDialog under LTT #75.

CheckThat exercises the sidebar, Alt+Up, compact picker, both chat commands and Blizzard launcher. The tests count decisions and database calls, revoke deletion from a second character, change owner and active profile, and check focus, Restore, progress and Always Allow. The host protects profiles held for another character’s Restore. Restore uses AceDB’s 50-character limit for UTF-8 names.

Offline tests cannot verify native input, layout, protected actions or persistence in a live client.
