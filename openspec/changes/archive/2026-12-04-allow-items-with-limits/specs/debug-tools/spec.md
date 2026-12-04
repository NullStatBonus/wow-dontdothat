# Spec Delta

## MODIFIED Requirements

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
