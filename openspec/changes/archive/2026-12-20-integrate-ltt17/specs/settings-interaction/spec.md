## MODIFIED Requirements

### Requirement: Matched diagnostic window
The report SHALL use a native LTT copy window and a selected read-only redacted snapshot. Failure SHALL preserve private information and give the player an explicit recovery path. Both confirmation entry points SHALL use the same shared decision with owner validation.

#### Scenario: Copy and reopen
- **WHEN** a player tries to edit text, closes and reopens the report
- **THEN** fresh redacted data appears without duplicate windows

#### Scenario: Window unavailable
- **WHEN** a helper is missing or cannot draw
- **THEN** the addon offers safe recovery without printing report contents to chat

#### Scenario: Clear
- **WHEN** a player uses the debug action or log clear command
- **THEN** one question appears, cancellation or stale approval keeps the data and acceptance clears only the authorized data

#### Scenario: Fallback
- **WHEN** a native LTT snapshot cannot be displayed
- **THEN** the player can try the log command again after restoring the provider
