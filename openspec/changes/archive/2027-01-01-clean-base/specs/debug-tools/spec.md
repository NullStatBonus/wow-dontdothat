## ADDED Requirements

### Requirement: Private support report
`/ddt log` and its exact alias `/ddt export` SHALL open a window with a short summary, selected for copying. The summary SHALL be built only from known fields: versions, client build, settings by their keys, recording state, the number of recorded events, the time of the last recorded failure, notice and CheckThat status, and library versions. It SHALL NOT have recorded text, item names, savings, error text or an unknown saved value.

#### Scenario: Short report
- **WHEN** the player enters `/ddt log` after recording some events
- **THEN** the window shows the summary with the number of events, and none of their text

### Requirement: Report details
**Include recorded details** SHALL add the savings, items, recorded events and API probe; it SHALL be off each time the report opens, except when the player asks for a probe by command. The names of the player's characters, realms and profiles SHALL be removed from both. The text in the window SHALL be exactly the text that is copied. Closing the window or changing the profile SHALL release it, and a failure SHALL NOT send report text to chat.

#### Scenario: Add the details
- **WHEN** the player turns on Include recorded details
- **THEN** the same window shows the summary and the details, selected for copying
- **AND** the next report opens short again

#### Scenario: Probe by command
- **WHEN** the player enters `/ddt probe` or `/ddt trainerids`
- **THEN** the window opens with the details and that result

#### Scenario: The window cannot open
- **WHEN** the shared window fails
- **THEN** chat says "Could not open the report. Try /ddt log again." and has no report text

## MODIFIED Requirements

### Requirement: Trainer and talent snapshot
The system SHALL include in the report details the visible trainer services with levels, costs, and ranks, and the player's talent points per tree.

#### Scenario: Trainer open during export
- **WHEN** the player adds the details to the report while a trainer window is open
- **THEN** they list each service with its level, cost, and rank

### Requirement: Rank-purchase observation
The system SHALL record whether higher ranks of a spell were purchasable without lower ranks learned, as observed at trainers.

#### Scenario: Higher rank available
- **WHEN** a trainer shows rank 4 purchasable while rank 3 is unlearned
- **THEN** the report details note that rank skipping is possible for that spell

### Requirement: Presentation report context
The report SHALL list profile scope without names, message enabled state, appearance values, whether an old toast place is saved, channel, cooldown, notice status and whether a sample is showing. Samples SHALL be distinguishable from real recorded decisions. Diagnostic recording and item traces SHALL still turn off at each login as required by existing specs.

#### Scenario: Current report
- **WHEN** log runs after changing a presentation value
- **THEN** the report includes the new effective value and accurate scope without recording a fake purchase

#### Scenario: Debug login safety
- **WHEN** recording was enabled before relog
- **THEN** it is off again and presentation migration has not re-enabled it

### Requirement: Report lists allowed items
The details of the debug report SHALL list the items allowed on the current character, each by item ID and name, with its remembered price and end time when it has them, and SHALL say when there are none. The record of a purchase let through because its item was allowed SHALL say so.

#### Scenario: Allowed items in the report
- **WHEN** the player allowed Mageweave Bag and adds the details to the debug report
- **THEN** the report lists Mageweave Bag with its item ID

#### Scenario: Allowed purchase recorded
- **WHEN** "Record item purchases" is on and the player buys an allowed item
- **THEN** the report's recent purchases show that it passed because it was allowed

#### Scenario: Price and end time in the report
- **WHEN** the player allowed Mageweave Bag at 80 silver for 24 hours and adds the details to the debug report
- **THEN** its line shows 80 silver each and when the allow ends

## REMOVED Requirements

### Requirement: Copyable export

**Reason**: The report now opens as a short summary without private data.

**Migration**: See "Private support report". `/ddt log` and `/ddt export` still open it.
