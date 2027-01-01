# warning-presentation Specification

## Purpose
How a purchase warning is shown: the Toast or Warning style, the one-time upgrade that keeps existing players on Warning, routing that never changes what is warned about, the chat record of every warning, and the toast's content and its place in the shared notices.

## Requirements

### Requirement: Presentation-only routing
All enabled alert visuals SHALL be toasts with the shared verdict content. A real question for an attempt SHALL suppress its toast. When a question is wanted but cannot be shown, the toast SHALL appear instead. When the toast cannot be shown either, one chat line SHALL give the warning, also with the chat record off. Existing tier gates, master/area/message toggles, cooldowns, chosen sound/channel and ledger behavior SHALL remain. Presentation SHALL NOT enable warnings or sound, change interception, or merge notification and question roles.

#### Scenario: Question
- **WHEN** a flagged attempt opens a real question
- **THEN** the existing alert sound rules apply but no toast duplicates it

#### Scenario: No question
- **WHEN** a flagged purchase proceeds without a question
- **THEN** one toast shows when messages are enabled and the cooldown permits it, even with sound off

#### Scenario: Hover
- **WHEN** a marked row is hovered
- **THEN** no attempt alert, sound or chat line is produced

#### Scenario: Style change
- **WHEN** the player changes the theme or the look of notices
- **THEN** future visuals change their look only and no sound, attempt, chat line or ledger entry is generated

#### Scenario: Neither question nor toast
- **WHEN** the question and the toast both fail and the chat record is off
- **THEN** one chat line gives the warning and nothing is lost silently

### Requirement: Chat record of warnings
Every flagged attempt that passes the addon enable, tier and cooldown gates SHALL print one chat line naming the item or action, cost and reason, whether a question, a toast or nothing is shown. A "Also note warnings in chat" setting SHALL control it, defaulting on for new and existing profiles. The alerts toggle SHALL NOT suppress it. Samples from demo or preview SHALL NOT print it.

#### Scenario: Question shown
- **WHEN** a flagged attempt opens a question
- **THEN** exactly one chat line is printed alongside the question

#### Scenario: Alerts off
- **WHEN** sound and messages are disabled and chat is enabled
- **THEN** no sound or visual appears but the chat line is printed

#### Scenario: Cooldown
- **WHEN** the same flagged action is attempted repeatedly within the cooldown
- **THEN** only the first attempt prints a chat line

#### Scenario: Chat off
- **WHEN** the chat setting is off
- **THEN** no chat line is printed and sound, visuals and questions are unchanged

### Requirement: Toast content
Toasts SHALL be LibThatThat shared notices with the item or action name and the recommendation in the title, and the price (estimates marked) and earn-back time in the detail. The reason SHALL show in the toast only when no price is known; it SHALL stay in the chat record. The icon SHALL show when known. Each kind SHALL have a stable type, and its urgency SHALL never hold it until combat ends. The latest eligible warning SHALL replace the previous one. The addon's old toast SHALL show only when the library has no shared notices.

#### Scenario: Default notice placement
- **WHEN** the player never moved the toast
- **THEN** it shows in the shared stack, at the place that Shared notices sets

#### Scenario: Complete verdict
- **WHEN** a warning has a price, an estimate marker and an earn-back time
- **THEN** all of them show in the notice; a missing price or icon is handled without inventing a zero price

#### Scenario: Replacement
- **WHEN** another eligible real warning arrives
- **THEN** the current visual is replaced without duplicate sound or presentation paths

#### Scenario: Tier content
- **WHEN** a skipped rank is displayed
- **THEN** its recommendation is in the title, and the selected revision's true reason is in the chat record without a data-source label

#### Scenario: Muted
- **WHEN** the player muted Don't Do That in Shared notices
- **THEN** no toast or warning sound is produced for that visual

#### Scenario: Refused notice
- **WHEN** the library refuses a notice
- **THEN** the warning sound follows its usual limit and one chat line gives the warning, also with the chat record off

### Requirement: Toast positioning and appearance
The place, size, opacity, color, lock and mute of toasts SHALL belong to the shared notice settings, which Appearance > Notices SHALL show. Every toast SHALL join the shared stack. The place, size, opacity and color that the player gave the toast in an earlier version SHALL be handed over once for each profile, SHALL return when the player turns on the addon's own group, and SHALL NOT change another addon. Old saved values SHALL NOT be deleted. The appearance.toast keys SHALL keep their names and percent units. Reset all settings SHALL clear only the addon's own toast look. A profile switch SHALL follow the choices of the new profile, and copying, resetting or deleting a profile SHALL copy, reset or delete its notice choices. A command that changes the look of all notices SHALL say so in chat. Temporary test settings SHALL NOT leave a mark.

#### Scenario: Restyled toast
- **WHEN** a profile with an old toast size, opacity or color loads for the first time
- **THEN** its notices join the shared stack with the shared look
- **AND** the old look returns in the addon's own group, also after a reload and a profile switch, and a later reset stays

#### Scenario: Moved toast
- **WHEN** a profile with a saved toast place loads for the first time
- **THEN** its notices join the shared stack, that place returns in the addon's own group, and a later choice is never overwritten

#### Scenario: No unnecessary lock
- **WHEN** the Notices tab opens
- **THEN** it has no lock of its own; only the shared lock can hold the place

#### Scenario: Inactive values
- **WHEN** a profile that used the Warning style loads for the first time
- **THEN** its shared notice choices are unchanged

### Requirement: Decision ownership
The host SHALL retain protected and three-choice native prompts. Safe two-action training questions SHALL show the subject, cost, reason and Cancel. Enter SHALL never approve payment. The host SHALL check quote identity and authority again before any action.

#### Scenario: Bundle changed
- **WHEN** ten units quoted at five silver per five change to single units before approval
- **THEN** neither purchase action spends gold, creates an exception or learns a price

### Requirement: Toasts only
Every warning visual SHALL be a toast. There SHALL be no warning style setting, control or command value. A style saved by an earlier version SHALL be dropped from every profile on the raw saved data before defaults load, and every other alert, message, sound, cooldown and question setting SHALL remain. The retired key `appearance.warning-style` and the retired `warning` preview SHALL answer that warnings are always toasts, and SHALL change nothing.

#### Scenario: Profile that used the centered warning
- **WHEN** a profile saved with the Warning style, or saved before styles existed, loads
- **THEN** its warnings are toasts, its sound, message, chat and cooldown settings are unchanged, and a reload changes nothing more

#### Scenario: Retired key
- **WHEN** the player enters `/ddt set appearance.warning-style warning`
- **THEN** chat says "Warnings are always toasts now. Nothing was changed."
