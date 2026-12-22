## ADDED Requirements

### Requirement: Settings profile header
Every Settings page SHALL show the localized label `Profile: %s` with the active profile name displayed as literal text. During test settings the header SHALL identify test mode. Chat announcements SHALL retain their existing profile details.

#### Scenario: Profile changes
- **WHEN** a player selects a profile containing a vertical bar
- **THEN** the header displays that profile name literally after the label

#### Scenario: Temporary profile
- **WHEN** a player turns test settings on and then off
- **THEN** the header identifies test settings and then shows the restored profile
