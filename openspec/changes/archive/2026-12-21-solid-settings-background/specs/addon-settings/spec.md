## ADDED Requirements
### Requirement: Opaque Settings background
The Settings window SHALL use opaque black independently of appearance preferences for other windows.

#### Scenario: Refresh Settings
- **WHEN** a player opens Settings or changes pages
- **THEN** the window background remains RGB (0, 0, 0) at full opacity and other windows retain their configured appearance.
