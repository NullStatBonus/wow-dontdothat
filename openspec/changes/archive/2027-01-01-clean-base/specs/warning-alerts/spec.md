## ADDED Requirements

### Requirement: On-screen toast
The system SHALL show exactly one fading toast that names the action or item, the recommendation, the cost and the earn-back time. It SHALL NOT show it together with a confirmation dialog for the same attempt, including the game's own dialog once the addon's note is on it.

#### Scenario: Toast content
- **WHEN** an alert is shown without a confirmation dialog
- **THEN** the toast has the item name, the recommendation and the cost, and the reason is in the chat record

#### Scenario: Dialog replaces the toast
- **WHEN** an attempt to buy a deferred item opens a confirmation dialog
- **THEN** the warning sound follows its usual limit and no toast is shown

#### Scenario: Note on the game's dialog
- **WHEN** the game's own dialog for a talent reset, pet reset, COD or slot purchase stays up with the addon's note added
- **THEN** the warning sound follows its usual limit and no toast is shown

#### Scenario: Note cannot be added
- **WHEN** the game's dialog cannot take the note
- **THEN** the toast is shown with the sound

#### Scenario: Alerts without prompts
- **WHEN** confirmations are turned off and the player buys a deferred item
- **THEN** the sound and the toast appear and the purchase goes ahead

### Requirement: Toasts and sounds for item purchases
The system SHALL play the alert sound and, when no question is shown, the toast for a flagged item purchase, using the same sound, channel, cooldown, and alerts toggle as other alerts, and SHALL include the earn-back line in the toast.

#### Scenario: Toast without a question
- **WHEN** "Ask before buying" is off and the player buys a flagged item
- **THEN** the sound plays and the toast names the item, price and earn-back line

#### Scenario: Question replaces the toast
- **WHEN** a question is shown for a flagged item
- **THEN** the sound plays and no toast is shown

#### Scenario: Cooldown
- **WHEN** the player makes several flagged purchases within the cooldown
- **THEN** only the first plays the sound

## MODIFIED Requirements

### Requirement: Alert on attempt, not on hover
The system SHALL play the alert sound and show the toast when the player attempts a flagged action whose tier the player chose to be warned about (only defer by default), and SHALL NOT do so on mouseover alone.

#### Scenario: Hover is silent
- **WHEN** the player hovers a flagged trainer row
- **THEN** no loud sound or toast is produced

#### Scenario: Attempt triggers alert
- **WHEN** the player clicks to buy a flagged spell
- **THEN** the sound plays, and the question or, when there is none, the toast appears

#### Scenario: Chosen extra tier
- **WHEN** the player has chosen defer-low-value and attempts to buy such a spell
- **THEN** the sound plays

#### Scenario: Tier not chosen
- **WHEN** a tier is not chosen
- **THEN** attempting to buy it produces no sound or toast

### Requirement: Cooldown
The system SHALL apply a per-action cooldown to the toast and the chat line, so repeated attempts at the same action do not repeat them. The warning sound SHALL play at most once in the same number of seconds for all actions together. The addon SHALL play its own sound, so a notice of another addon never silences it. Only a sound that played SHALL start the wait.

#### Scenario: Rapid repeat
- **WHEN** the player attempts the same flagged action twice within the cooldown
- **THEN** the second attempt does not repeat the toast, the chat line or the sound

#### Scenario: Different purchases
- **WHEN** the player attempts two different flagged actions within the cooldown
- **THEN** each gets its toast and chat line, and the sound plays once

#### Scenario: Another addon's notice
- **WHEN** another addon has just sent a shared notice of its own
- **THEN** the warning still plays its sound

### Requirement: Alerts toggle
The system SHALL let the player toggle the sound and on-screen message independently. Sound, message and chat SHALL share the cooldown setting. Presentation choices SHALL NOT change purchase questions, decisions or badges.

#### Scenario: Silent with an active visual
- **WHEN** the player selects Silent and enables on-screen messages
- **THEN** an eligible warning without a question shows the toast without playing a cue
- **AND** a purchase question still suppresses the duplicate toast

#### Scenario: Legacy mute
- **WHEN** a previously muted profile is activated or copied
- **THEN** both outputs stay off until the player changes either one
- **AND** subsequent choices survive reload without editing an inactive profile or copy source

#### Scenario: Alerts off
- **WHEN** both sound and messages are disabled
- **THEN** neither sound nor toast appears while questions and the chat line may still show

## REMOVED Requirements

### Requirement: On-screen banner

**Reason**: The centered banner is gone.

**Migration**: See "On-screen toast".

### Requirement: Alerts for item purchases

**Reason**: It named the centered banner.

**Migration**: See "Toasts and sounds for item purchases".
