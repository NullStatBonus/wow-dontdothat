## MODIFIED Requirements

### Requirement: Options category with subpages
The addon SHALL register the existing parent and six child identities with localized LTT launchers. Commands and launchers SHALL share a single standalone LTT shell in Home, What to watch, Progress, Appearance, Advanced, Profiles and About order. No Ace renderer may open on failure.

#### Scenario: Repeated registration
- **WHEN** game settings is registered twice and the player opens a child
- **THEN** one launcher opens that page in the current window without duplicate callbacks

#### Scenario: Partial failure
- **WHEN** the native category API is absent or a provider is unavailable
- **THEN** slash access or explicit retry remains available and drafts are never committed by recovery

#### Scenario: Opening settings
- **WHEN** the Home launcher is selected
- **THEN** the shared Home page opens once

#### Scenario: Child entry
- **WHEN** Appearance is selected under the addon
- **THEN** the same effective controls and saved values as standalone Appearance are shown
