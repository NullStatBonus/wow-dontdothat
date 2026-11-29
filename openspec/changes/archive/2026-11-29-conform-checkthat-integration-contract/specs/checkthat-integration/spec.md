## ADDED Requirements

### Requirement: Slash commands declared to CheckThat
The system SHALL declare `/ddt` and `/dontdothat` to CheckThat at login through `CheckThat.Commands`, so plan steps that run them get Run buttons. A refused or failing call SHALL be logged once and SHALL NOT stop the addon. A success SHALL write no log line.

#### Scenario: Current CheckThat
- **WHEN** the addon loads with a CheckThat that has `Commands`
- **THEN** CheckThat receives `{ "/ddt", "/dontdothat" }` once

#### Scenario: Commands refused
- **WHEN** `Commands` returns `false`
- **THEN** the debug log records one `checkthat: commands refused` line while debug is on, and a later call does not declare again

### Requirement: Older CheckThat API levels
The system SHALL load and work with a CheckThat that lacks a newer function. Without `Commands` it SHALL still register the run hook and the entries. Without `OnRun` and `ActiveRun` it SHALL leave test settings off at login.

#### Scenario: CheckThat without Commands
- **WHEN** the addon loads with a CheckThat of api 3
- **THEN** the status is working, the run hook and the entries are registered, and no command is declared

#### Scenario: CheckThat without a run hook
- **WHEN** the addon loads with a CheckThat of api 2
- **THEN** the status is working, no run hook is registered, and test settings are off
