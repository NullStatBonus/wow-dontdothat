## MODIFIED Requirements

### Requirement: Advanced section
The system SHALL keep the deeper controls on an Advanced page and out of the way of the other pages: Tuning, Classes (the per-class rule review), Debug and scope information. Appearance SHALL own Theme (the colors and look of Settings, Classic by default), Notices (sample, shared notice settings, chat and shared cooldown), Explanations and Sound (cue, channel and Play); only its on-screen message enable toggle remains on Home. Nothing on Advanced SHALL be needed to use the addon with its defaults.

#### Scenario: Reaching the deep controls
- **WHEN** the player opens Advanced
- **THEN** Tuning, Classes, Debug and scope guidance are reachable; sound is on Appearance > Sound

#### Scenario: Separate previews
- **WHEN** a player picks a sample in Notices
- **THEN** Show sample shows that spell as a toast
- **AND** Play on Sound plays only audio and neither preview changes purchases, history or cooldowns

#### Scenario: Plain defaults
- **WHEN** the player never opens Advanced
- **THEN** the addon behaves with its default tuning, sound and rule switches
