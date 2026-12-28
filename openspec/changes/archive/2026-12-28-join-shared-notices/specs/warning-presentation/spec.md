## MODIFIED Requirements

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
- **THEN** no toast, large message or warning sound is produced for that visual

#### Scenario: Refused notice
- **WHEN** the library refuses a notice
- **THEN** the warning sound plays once and the large message shows

### Requirement: Toast positioning and appearance
The place, size, opacity, color, lock and mute of toasts SHALL belong to the shared notice settings, which Appearance > Notices SHALL show while Toast is selected. Every toast SHALL join the shared stack. The place, size, opacity and color that the player gave the toast in an earlier version SHALL be handed over once for each profile, SHALL return when the player turns on the addon's own group, and SHALL NOT change another addon. Old saved values SHALL NOT be deleted. The appearance.toast keys SHALL keep their names and percent units. Reset all settings SHALL clear only the addon's own toast look. A profile switch SHALL follow the choices of the new profile, and copying, resetting or deleting a profile SHALL copy, reset or delete its notice choices. A command that changes the look of all notices SHALL say so in chat. Temporary test settings SHALL NOT leave a mark.

#### Scenario: Restyled toast
- **WHEN** a profile with an old toast size, opacity or color loads for the first time
- **THEN** its notices join the shared stack with the shared look
- **AND** the old look returns in the addon's own group, also after a reload and a profile switch, and a later reset stays

#### Scenario: Moved toast
- **WHEN** a profile with a saved toast place loads for the first time
- **THEN** its notices join the shared stack, that place returns in the addon's own group, and a later choice is never overwritten

#### Scenario: No unnecessary lock
- **WHEN** the Notices tab shows Toast
- **THEN** it has no lock of its own; only the shared lock can hold the place

#### Scenario: Inactive values
- **WHEN** the user switches to Warning then back
- **THEN** the shared notice choices are unchanged
