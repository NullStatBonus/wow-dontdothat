## MODIFIED Requirements

### Requirement: Opaque Settings background
The Settings window and the lists, drawers, menus and questions inside it SHALL use opaque black independently of appearance preferences for other windows. A notification preview card MAY keep the fill of the shared library.

#### Scenario: Refresh Settings
- **WHEN** a player opens Settings or changes pages
- **THEN** the window background remains RGB (0, 0, 0) at full opacity and other windows retain their configured appearance.

#### Scenario: Panels inside Settings
- **WHEN** a player opens the Always Allow list, the Classes drawer, a menu or a question in Settings
- **THEN** its background is RGB (0, 0, 0) at full opacity
