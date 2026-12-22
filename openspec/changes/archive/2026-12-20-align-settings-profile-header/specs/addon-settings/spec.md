## MODIFIED Requirements

### Requirement: Consistent page layout
Every settings page SHALL use one title and a one-line introduction, consistent text sizes and one muted note color. Show a heading with one blank line above each section. Use a single blank line between read-only lists, mounts and kept or projected amounts where needed. Never leave two blank lines together. List each amount as a bullet with its colored label followed by the amount.

#### Scenario: Same look on every page
- **WHEN** the player opens each of the six pages in turn
- **THEN** titles, section headings, body text and notes appear in the same sizes and colors on all of them

#### Scenario: Cooldown default
- **WHEN** the addon runs for the first time
- **THEN** the Appearance > Warnings cooldown slider shows the default of 3 seconds

#### Scenario: Headings appear once
- **WHEN** the player opens Progress
- **THEN** Milestones and Tally each show their heading once

#### Scenario: Amounts read the same everywhere
- **WHEN** the player compares the Tally, the projected savings and a class overview
- **THEN** each amount is a bulleted colored label followed by the amount, with a blank line between lines

### Requirement: Advanced section
The system SHALL keep the deeper controls on an Advanced page and out of the way of the other pages: Tuning, Classes (the per-class rule review), Debug and scope information. Appearance SHALL own Warnings (visual sample, style, chat and shared cooldown), Explanations and Sound (cue, channel and Play); only its on-screen message enable toggle remains on Home. Nothing on Advanced SHALL be needed to use the addon with its defaults.

#### Scenario: Reaching the deep controls
- **WHEN** the player opens Advanced
- **THEN** Tuning, Classes, Debug and scope guidance are reachable; sound is on Appearance > Sound

#### Scenario: Separate previews
- **WHEN** a player picks a sample in Warnings
- **THEN** the inline toast and Show sample use the same spell and the selected style
- **AND** Warning hides toast controls and previews the centered message
- **AND** Play on Sound plays only audio and neither preview changes purchases, history or cooldowns

#### Scenario: Plain defaults
- **WHEN** the player never opens Advanced
- **THEN** the addon behaves with its default tuning, sound and rule switches

### Requirement: Reset all settings
Home SHALL offer one confirmed reset that restores the active profile defaults immediately, stops debug recording and clears only the current character's Always Allow items. It SHALL name the profile and affected items before confirmation. Test settings SHALL reset only the temporary profile. Cancel SHALL leave settings and lists unchanged. Profiles reset SHALL keep all character lists. Appearance may reset position only.

#### Scenario: Unverified profile
- **WHEN** the active profile cannot be verified or test settings are marked active while a real profile is selected
- **THEN** reset is unavailable and cannot modify settings or exceptions

#### Scenario: Temporary profile
- **WHEN** the active profile is the temporary one, even if the test marker is missing
- **THEN** reset names the temporary settings and leaves the saved profile and Always Allow items intact

#### Scenario: Resetting
- **WHEN** the player has changed settings on several pages and confirms Reset all settings
- **THEN** every setting returns to its default and Home shows Ask me first

#### Scenario: Warnings right after a reset
- **WHEN** the player confirms Reset all settings and then, without reloading, buys armor for more than 1 silver at a vendor
- **THEN** the purchase is warned about as with the default settings, and What to watch shows each category with its default choice

#### Scenario: Classes page after a reset
- **WHEN** the player picked an older skip revision, confirms Reset all settings and opens Classes
- **THEN** Classes lists the skips of the default (newest) revision

#### Scenario: Declining
- **WHEN** the player declines the confirmation
- **THEN** no setting changes

#### Scenario: Kept
- **WHEN** the player resets all settings
- **THEN** the tally, the professions already asked about and any milestone marked complete are unchanged

#### Scenario: No other reset controls
- **WHEN** the player looks through Tuning, What to watch and Classes
- **THEN** none has a settings-reset control; Appearance may reset position only

#### Scenario: Allowed items after a reset
- **WHEN** the player allowed an item on this character, confirms Reset all settings and buys that item
- **THEN** the purchase is warned about and the Shopping list is empty
