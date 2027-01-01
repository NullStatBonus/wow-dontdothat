## MODIFIED Requirements

### Requirement: Common controls and immediate parity
Applicable controls SHALL use Background color, Background opacity, Text opacity, Icon opacity, Scale, Preview, Move, Reset position, Record debug information and Show debug report. Dependent controls SHALL retain values and explain prerequisites. UI and CLI SHALL share validation and refresh without reload.

#### Scenario: Inactive style
- **WHEN** a profile that used the Warning style opens Appearance > Notices
- **THEN** the shared notice controls show, with the values that profile saved

#### Scenario: Disabled feature
- **WHEN** alerts or on-screen messages are off
- **THEN** controls explain their disabled state without resetting choices; explicit previews remain available

#### Scenario: Live update
- **WHEN** a setting changes in the CLI while its page is open
- **THEN** the current effective value and visible real UI update consistently
