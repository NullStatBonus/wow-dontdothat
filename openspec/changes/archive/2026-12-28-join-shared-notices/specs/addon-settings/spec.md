## MODIFIED Requirements

### Requirement: Advanced section
The system SHALL keep the deeper controls on an Advanced page and out of the way of the other pages: Tuning, Classes (the per-class rule review), Debug and scope information. Appearance SHALL own Theme (the colors and look of Settings, Classic by default), Notices (visual sample, style, shared notice settings, chat and shared cooldown), Explanations and Sound (cue, channel and Play); only its on-screen message enable toggle remains on Home. Nothing on Advanced SHALL be needed to use the addon with its defaults.

#### Scenario: Reaching the deep controls
- **WHEN** the player opens Advanced
- **THEN** Tuning, Classes, Debug and scope guidance are reachable; sound is on Appearance > Sound

#### Scenario: Separate previews
- **WHEN** a player picks a sample in Notices
- **THEN** Show sample uses that spell and the selected style
- **AND** Warning hides the shared notice settings and previews the centered message
- **AND** Play on Sound plays only audio and neither preview changes purchases, history or cooldowns

#### Scenario: Plain defaults
- **WHEN** the player never opens Advanced
- **THEN** the addon behaves with its default tuning, sound and rule switches

### Requirement: Opaque Settings background
The Settings window and the lists, drawers, menus and questions inside it SHALL start with the Classic theme at 100% size and opacity for a new player, a new profile and a reset, and SHALL follow the theme, size and opacity that the player chose on Appearance > Theme. Each profile in use before the theme choice SHALL keep opaque black, for the pinned explanation too, by writing that old look into the profile once. They SHALL stay independent of the appearance preferences for other windows. The shared theme SHALL stay off until the player turns it on. A notification preview card MAY keep the fill of the shared library.

#### Scenario: Refresh Settings
- **WHEN** a player from before the theme choice opens Settings or changes pages
- **THEN** the window background remains RGB (0, 0, 0) at full opacity and other windows retain their configured appearance.

#### Scenario: Panels inside Settings
- **WHEN** a player from before the theme choice opens the Always Allow list, the Classes drawer, a menu or a question in Settings
- **THEN** its background is RGB (0, 0, 0) at full opacity

#### Scenario: Chosen theme
- **WHEN** a player chooses a theme, size or opacity on the Theme tab
- **THEN** Settings keeps it for that profile after a reload and a profile switch, and a later reset stays

#### Scenario: New player
- **WHEN** the addon runs for the first time, a new profile starts or a profile is reset
- **THEN** Settings and the pinned explanation use the Classic theme at 100% size and opacity, also after a reload

### Requirement: Home page and nudge level
The system SHALL provide a Home page with the overall on/off control, a choice of how firmly the addon nudges the player, and the "stop warning me after" mount choice, plus a Notices section with the "Show notices on screen" check box backed by the existing alert.banner value. Samples SHALL be shown only on Appearance > Notices. The root game-options entry SHALL expose these same controls. The nudge choice SHALL offer Just mark things (marks only, never asks), Ask me first (marks, asks before buying what the player should wait on) and Ask about everything (also asks about low-value and informational items). Ask me first SHALL be the default. Each option SHALL carry its own one-line explanation. The choice SHALL be read from the saved marks, "Ask before buying" and prompt-tier settings rather than stored on its own, and SHALL show Custom as selected when those settings match none of the three, with a line that says what is set (whether marks are on, whether it asks, and which kinds of spell it asks about) and that choosing a level resets them or that they can be fine-tuned under Advanced > Tuning. Choosing a nudge level SHALL set those settings, and choosing Custom SHALL change nothing.

#### Scenario: Default
- **WHEN** the addon runs for the first time
- **THEN** Home shows Ask me first selected

#### Scenario: Choosing a level
- **WHEN** the player chooses Ask about everything
- **THEN** marks stay on, "Ask before buying" is on, and all three tiers ask

#### Scenario: Custom
- **WHEN** the player changes the prompt tiers in Advanced so that they match none of the three levels
- **THEN** Home shows Custom selected, and says that marks are on and which kinds of spell it asks about

#### Scenario: Sound does not affect the level
- **WHEN** the player turns the warning sound off in Appearance > Sound
- **THEN** Home still shows the same nudge level

#### Scenario: Heading and stop choice
- **WHEN** the player opens Home
- **THEN** the levels sit under "When you're about to buy something that can wait", and the stop choice sits under "When to stop warning me" and reads "After my level 60 mount" or "After my level 40 mount"
