## ADDED Requirements

### Requirement: Isolated shared samples
Preview, live and move surfaces SHALL use independent instances and preserve effective scale, opacity and color. A sample SHALL have no authority to spend, train, edit progress or satisfy a live check.

#### Scenario: Interruption
- **WHEN** a live decision interrupts a preview and an earlier timer fires
- **THEN** the live decision remains reachable and later samples require explicit replay
