## ADDED Requirements

### Requirement: Debug recording stays on when the profile changes
The system SHALL keep debug logging and item recording as they are when the player switches, resets or copies over the profile in use, and the log SHALL match the setting shown. With debug logging on, the system SHALL log `profile reset` or `profile copied from <name>`.

#### Scenario: Reset profile
- **WHEN** the player resets the profile while debug logging and item recording are on
- **THEN** the other settings are the defaults, both are still on, and the log records `profile reset`

#### Scenario: Copy from
- **WHEN** the player copies another profile while debug logging is on
- **THEN** it is still on, and the log records `profile copied from <name>`

#### Scenario: Copy from a profile that records
- **WHEN** the player copies a profile with debug logging on while it is off
- **THEN** it stays off

#### Scenario: Database reset after a switch
- **WHEN** the whole database is reset after an earlier profile switch
- **THEN** debug logging is off
