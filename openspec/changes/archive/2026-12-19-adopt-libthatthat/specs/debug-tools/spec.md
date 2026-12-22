## MODIFIED Requirements

### Requirement: Debug log
The system SHALL bind a single opt-in logger to existing account storage and retain the configured cap, numeric times and legacy entries. New messages SHALL include time, addon, severity and area. Toggle feedback SHALL appear once in local chat without echoing technical entries.

#### Scenario: Log bounded
- **WHEN** the log exceeds its maximum size
- **THEN** the oldest entries are dropped

#### Scenario: Clear
- **WHEN** the player enters `/ddt clear`
- **THEN** the log is emptied

#### Scenario: Confirm clear
- **WHEN** the player cancels the clear action from Settings or /ddt log clear
- **THEN** all entries remain and a stale confirmation cannot clear a later log

### Requirement: Report shows test settings
The report SHALL state whether test settings are on and retain CheckThat status. It SHALL omit active and temporary profile names from every section including embedded log text and chat fallback.

#### Scenario: Report with test settings on
- **WHEN** the player exports while test settings are on
- **THEN** the report says test settings are on without disclosing the temporary profile name

### Requirement: Presentation report context
The report SHALL list profile scope without names, warning style, message enabled state, appearance values, saved position, sound/channel/cooldown and active sample/Move state. Samples SHALL be distinguishable from real recorded decisions. Diagnostic recording and item traces SHALL still turn off at each login as required by existing specs.

#### Scenario: Current report
- **WHEN** log runs after changing a presentation value
- **THEN** the report includes the new effective value and accurate scope without recording a fake purchase

#### Scenario: Debug login safety
- **WHEN** recording was enabled before relog
- **THEN** it is off again and presentation migration has not re-enabled it

### Requirement: Debug recording stays on when the profile changes
The system SHALL keep debug logging and item recording as they are when the player switches, resets or copies over the profile in use, and the log SHALL match the setting shown. With debug logging on, the system SHALL log `profile reset` or `profile copied`.

#### Scenario: Reset profile
- **WHEN** the player resets the profile while debug logging and item recording are on
- **THEN** the other settings are the defaults, both are still on, and the log records `profile reset`

#### Scenario: Copy from
- **WHEN** the player copies another profile while debug logging is on
- **THEN** it is still on, and the log records `profile copied`

#### Scenario: Copy from a profile that records
- **WHEN** the player copies a profile with debug logging on while it is off
- **THEN** it stays off

#### Scenario: Database reset after a switch
- **WHEN** the whole database is reset after an earlier profile switch
- **THEN** debug logging is off
