## MODIFIED Requirements

### Requirement: Transactional positioning
Appearance SHALL offer Move for the toast anchor with a clamped placeholder and visible Done/Cancel above settings. Position SHALL commit only on Done; Cancel/Escape SHALL restore the start. Reset position SHALL affect only the anchor. Profile switches, logout or closing the move session unexpectedly SHALL cancel tentative changes. No toast lock SHALL be required.

#### Scenario: Layering
- **WHEN** Move starts while LTT settings are open
- **THEN** the placeholder and Done/Cancel draw above settings and accept input; normal strata/input are restored on completion

#### Scenario: Rollback
- **WHEN** the placeholder moves then Cancel or Escape is used
- **THEN** the starting position returns with no persisted move

#### Scenario: Commit and reset
- **WHEN** Done is used then Reset position is selected
- **THEN** Done saves in the active profile; Reset changes only position, preserving scale, alpha, style and gameplay settings

#### Scenario: Scope change
- **WHEN** the active profile changes during Move
- **THEN** the old transaction cancels without writing its tentative position into either profile
