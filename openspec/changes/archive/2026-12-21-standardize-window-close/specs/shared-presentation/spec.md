## ADDED Requirements

### Requirement: Consistent settings and window actions
DontDoThat SHALL use the shared Close button for addon windows, explain Settings sections, and present Enable debug recording, Show debug report and Clear recording in order. About SHALL retain library details and show commands separately on CLI. An inline example SHALL replace the redundant sample action.

#### Scenario: Review the controls
- **WHEN** a player opens Advanced and inspects Debug
- **THEN** the recording toggle precedes report and clear actions
- **AND** closing Settings leaves the selected profile intact
