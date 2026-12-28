# debug-tools Specification

## Purpose
Lets the developer gather in-game facts about the client, trainers, talents, and costs from a real player's session, and return them as text, so the addon's assumptions can be verified and tuned.

## Requirements

### Requirement: API probe
The system SHALL provide a probe command that reports the client build and Interface number, which relevant trainer, talent, and respec functions exist, and the results of calling safe read-only ones.

#### Scenario: Run probe
- **WHEN** the player enters `/ddt probe`
- **THEN** a report lists the build, Interface number, and availability of each probed function

### Requirement: Failure-tolerant data collection
The system SHALL record an error or restricted-value result for any probed call that fails instead of aborting the report.

#### Scenario: Restricted call
- **WHEN** a probed call errors or returns a restricted value
- **THEN** the report notes that and continues

### Requirement: Trainer and talent snapshot
The system SHALL include in the export the visible trainer services with levels, costs, and ranks, and the player's talent points per tree.

#### Scenario: Trainer open during export
- **WHEN** the player exports while a trainer window is open
- **THEN** the report lists each service with its level, cost, and rank

### Requirement: Rank-purchase observation
The system SHALL record whether higher ranks of a spell were purchasable without lower ranks learned, as observed at trainers.

#### Scenario: Higher rank available
- **WHEN** a trainer shows rank 4 purchasable while rank 3 is unlearned
- **THEN** the export notes that rank skipping is possible for that spell

### Requirement: Observed quotes
The system SHALL record respec price quotes shown by the client and the interception outcomes observed for each surface.

#### Scenario: Respec quote seen
- **WHEN** the client displays a respec price
- **THEN** it is stored with the respec count and time

### Requirement: Copyable export
The system SHALL expose `/ddt log` as the primary command and `/ddt export` as its exact compatibility alias, and show the same report in a text window whose contents can be selected and copied, and SHALL include settings, ledger, recent log, and library versions.

#### Scenario: Export
- **WHEN** the player enters `/ddt log` or `/ddt export`
- **THEN** a window opens with the full report selected for copying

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

### Requirement: Debug off by default
The system SHALL leave debug logging off by default and make no extra chat output unless debugging is on, and SHALL turn debug logging and item recording off at every login so a previous session never leaves them on.

#### Scenario: Normal play
- **WHEN** debug logging is off
- **THEN** the addon prints nothing to chat during normal use

#### Scenario: Left on last session
- **WHEN** the player turned debug logging on and logs in again
- **THEN** debug logging is off

### Requirement: Presentation report context
The report SHALL list profile scope without names, warning style, message enabled state, appearance values, saved position, sound/channel/cooldown and active sample/Move state. Samples SHALL be distinguishable from real recorded decisions. Diagnostic recording and item traces SHALL still turn off at each login as required by existing specs.

#### Scenario: Current report
- **WHEN** log runs after changing a presentation value
- **THEN** the report includes the new effective value and accurate scope without recording a fake purchase

#### Scenario: Debug login safety
- **WHEN** recording was enabled before relog
- **THEN** it is off again and presentation migration has not re-enabled it

### Requirement: Report lists every setting
The debug report SHALL list the value of every setting, with defaults applied, including those never changed.

#### Scenario: Default settings
- **WHEN** the player has changed no setting and opens the debug report
- **THEN** the report shows the nudge level, areas, stop point, skip revision, item modes and minimum price

### Requirement: Rejected events are stored once
The system SHALL store each event the client rejects once, however often it logs in.

#### Scenario: Several logins
- **WHEN** the client rejects the same event at each of three logins
- **THEN** the saved data and the report list that event once

### Requirement: Report lists allowed items
The debug report SHALL list the items allowed on the current character, each by item ID and name, with its remembered price and end time when it has them, and SHALL say when there are none. The record of a purchase let through because its item was allowed SHALL say so.

#### Scenario: Allowed items in the report
- **WHEN** the player allowed Mageweave Bag and opens the debug report
- **THEN** the report lists Mageweave Bag with its item ID

#### Scenario: Allowed purchase recorded
- **WHEN** "Record item purchases" is on and the player buys an allowed item
- **THEN** the report's recent purchases show that it passed because it was allowed

#### Scenario: Price and end time in the report
- **WHEN** the player allowed Mageweave Bag at 80 silver for 24 hours and opens the debug report
- **THEN** its line shows 80 silver each and when the allow ends

### Requirement: Debug switch is logged
The system SHALL write `debug log turned on` to the log when debug turns on, and `debug log turned off` before it turns off, whether the player used `/ddt debug` or the settings page.

#### Scenario: Turn debug on
- **WHEN** the player enters `/ddt debug on`
- **THEN** the next log line is `debug log turned on`

#### Scenario: Reset all settings
- **WHEN** Reset all settings turns the log off
- **THEN** the log records `debug log turned off` first

#### Scenario: Turn debug off
- **WHEN** the player enters `/ddt debug off`
- **THEN** the log ends with `debug log turned off` and recording stops

### Requirement: Report shows test settings
The report SHALL state whether test settings are on and retain CheckThat status. It SHALL omit active and temporary profile names from every section including embedded log text and chat fallback.

#### Scenario: Report with test settings on
- **WHEN** the player exports while test settings are on
- **THEN** the report says test settings are on without disclosing the temporary profile name

### Requirement: Report shows the saved-data version
The system SHALL record the running addon version in the saved data at each load, keep the version it replaced, and show both in the debug report as `saved data version: <current> (earlier: <previous>)`, or the current one alone when there is no earlier one, or `unknown` when the version cannot be read. An unreadable version SHALL NOT overwrite a recorded one.

#### Scenario: Upgrade
- **WHEN** the addon loads at 1.0.0 over data last written by 0.14.0
- **THEN** the report says `saved data version: 1.0.0 (earlier: 0.14.0)`

#### Scenario: Same version
- **WHEN** the addon loads again at the same version
- **THEN** the recorded versions do not change

#### Scenario: Downgrade
- **WHEN** an older build without this record loads the data
- **THEN** it ignores the record and reads its profile as before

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
