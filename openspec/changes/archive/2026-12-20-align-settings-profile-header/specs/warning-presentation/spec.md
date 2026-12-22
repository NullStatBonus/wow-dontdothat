## MODIFIED Requirements

### Requirement: Presentation-only routing
All enabled alert visuals SHALL use the selected style and shared verdict content. A real question for an attempt SHALL suppress its alert visual, in either style. When a question is wanted but cannot be shown, the selected visual SHALL appear instead. Existing tier gates, master/area/message toggles, cooldowns, chosen sound/channel and ledger behavior SHALL remain. Styling SHALL NOT enable warnings or sound, change interception, or merge notification and question roles.

#### Scenario: Question
- **WHEN** a flagged attempt opens a real question
- **THEN** the existing alert sound rules apply but no Toast or Warning duplicates it

#### Scenario: No question
- **WHEN** a flagged purchase proceeds without a question
- **THEN** one visual in the selected style shows when messages are enabled and the cooldown permits it, even with sound off

#### Scenario: Hover
- **WHEN** a marked row is hovered
- **THEN** no attempt alert, sound or chat line is produced

#### Scenario: Style change
- **WHEN** the user changes Toast to Warning
- **THEN** future visuals change style only and no sound, attempt, chat line or ledger entry is generated

### Requirement: Chat record of warnings
Every flagged attempt that passes the addon enable, tier and cooldown gates SHALL print one chat line naming the item or action, cost and reason, whether a question, Toast, Warning or nothing is shown. A "Also note warnings in chat" setting SHALL control it, defaulting on for new and existing profiles. The alerts toggle SHALL NOT suppress it. Samples from demo or preview SHALL NOT print it.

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
