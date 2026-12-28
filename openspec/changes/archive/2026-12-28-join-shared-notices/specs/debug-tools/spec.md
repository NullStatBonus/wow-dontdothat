## MODIFIED Requirements

### Requirement: Debug log
The system SHALL bind a single opt-in logger to existing account storage and retain the configured cap, numeric times and legacy entries. New messages SHALL include time, addon, severity and area. Toggle feedback SHALL appear once in local chat without echoing technical entries.

#### Scenario: Log bounded
- **WHEN** the log exceeds its maximum size
- **THEN** the oldest entries are dropped

#### Scenario: Clear
- **WHEN** the player confirms the question of `/ddt log clear`, `/ddt clear` or Clear recording
- **THEN** the log is emptied, the purchase record stays and chat says "Recording cleared."

#### Scenario: Clear the purchase record
- **WHEN** the player confirms Clear purchase record in Settings
- **THEN** only the recorded vendor and auction decisions are emptied

#### Scenario: Confirm clear
- **WHEN** the player cancels the clear action from Settings or /ddt log clear
- **THEN** all entries remain and a stale confirmation cannot clear a later log
