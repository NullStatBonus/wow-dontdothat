## MODIFIED Requirements

### Requirement: Alerts toggle
The system SHALL let the player toggle the sound and on-screen message independently. Sound, message and chat SHALL share the per-action cooldown. Presentation choices SHALL NOT change purchase questions, decisions or badges.

#### Scenario: Silent with an active visual
- **WHEN** the player selects Silent and enables on-screen messages
- **THEN** an eligible warning without a question shows the chosen visual without playing a cue
- **AND** a purchase question still suppresses the duplicate visual

#### Scenario: Legacy mute
- **WHEN** a previously muted profile is activated or copied
- **THEN** both outputs stay off until the player changes either one
- **AND** subsequent choices survive reload without editing an inactive profile or copy source

#### Scenario: Alerts off
- **WHEN** both sound and messages are disabled
- **THEN** neither sound nor alert visual appears while questions and the chat line may still show
