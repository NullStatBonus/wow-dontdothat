# shared-presentation Specification

## Purpose
The visual rules every Don't Do That surface shares with its sibling addons: spacing, fonts, colors, text hierarchy, safe handling of long or localized text, and the separate opacity and scale of its own custom surfaces.

## Requirements

### Requirement: Local visual contract
The addon SHALL ship the verified LibThatThat 1.0.21 embed with one LibStub and only the Ace modules it uses. It SHALL resolve active methods at use time, use Raised Steel on shared commands and preserve native and unrelated controls. Missing presentation helpers SHALL leave safeguards usable.

#### Scenario: Geometry and text
- **WHEN** owned compact UI is drawn
- **THEN** spacing follows a 4-unit base, 8-unit compact padding, 12-unit content padding and 16-unit section gaps; GameFontHighlightSmall, GameFontHighlight and GameFontNormal provide supporting, body and heading roles

#### Scenario: Missing font or control
- **WHEN** a preferred font object or standard control is absent
- **THEN** the addon reports the unavailable surface through a surviving LTT route without building duplicate controls or disabling safeguards

#### Scenario: Standalone
- **WHEN** only DDT is installed
- **THEN** its settings and owned UI work with its bundled dependencies

#### Scenario: Provider changes
- **WHEN** a later library wins before a window reopens
- **THEN** About and exports identify the active minor independently from the packaged source and unavailable helpers use the safe fallback

#### Scenario: Command feedback
- **WHEN** keyboard focus moves from the selected action
- **THEN** the selection remains marked, focus has a visible outline and disabled actions show the reason without hover

#### Scenario: Competing notice
- **WHEN** a live warning arrives during a sample and the sample expires
- **THEN** the live warning remains until its own expiry, with the saved position intact and no repeated cue

### Requirement: Semantic hierarchy and content safety
Owned UI SHALL use neutral primary text and restrained tier accents with visible tier/recommendation wording. Existing Keep, Optional, Not worth buying yet and Save your gold meanings SHALL remain. Text SHALL wrap or grow without hiding essential names, prices, reasons or actions. Native tooltip sections SHALL coexist with other addons without global hooks.

#### Scenario: Long reason
- **WHEN** a long localized item name and revision-specific reason are displayed
- **THEN** the full recommendation and actions remain reachable and no fixed-height clipping hides them

#### Scenario: Color independent
- **WHEN** a warning is viewed without distinguishing its tier color
- **THEN** visible wording still communicates the recommendation and estimated costs remain identified as estimates

#### Scenario: Neutral ink
- **WHEN** owned content is drawn on black
- **THEN** primary and secondary ink approximate #DDDDDD and #AAAAAA while retaining readable contrast

### Requirement: Independent custom-surface dimming
Toasts and pinned explanations SHALL default to pure black backgrounds with a user-selectable color and independent background and content opacity. A toast icon SHALL follow the text until its own opacity is set. Background alpha zero SHALL draw no fill, border, texture or decorative accent; text/icons SHALL retain their own alpha. Protected prompts and three-action items SHALL keep native controls. Appearance changes SHALL NOT alter enabled states or verdicts.

#### Scenario: Background off
- **WHEN** background opacity is zero with any supported color
- **THEN** only text/icons at their own opacity remain, including newly created elements

#### Scenario: Dimming
- **WHEN** text/icon opacity changes
- **THEN** the affected content dims while background alpha is unchanged

### Requirement: Shared window content
The settings window SHALL present the page title once in compact mode and retain the selected page on resize. The report text box SHALL fill the available height and use one scroll area for long reports.

#### Scenario: Compact navigation
- **WHEN** Advanced switches between the wide and compact layouts
- **THEN** the page stays open and the page menu replaces the heading in compact mode

#### Scenario: Report length
- **WHEN** the player resizes a short report or opens a longer report
- **THEN** the report retains its text and keyboard focus during resize and the player can scroll the whole report in one area

### Requirement: Settings profile header
Every Settings page SHALL show the localized label `Profile: %s` with the active profile name displayed as literal text. During test settings the header SHALL identify test mode. Chat announcements SHALL retain their existing profile details.

#### Scenario: Profile changes
- **WHEN** a player selects a profile containing a vertical bar
- **THEN** the header displays that profile name literally after the label

#### Scenario: Temporary profile
- **WHEN** a player turns test settings on and then off
- **THEN** the header identifies test settings and then shows the restored profile

### Requirement: Consistent settings and window actions
DontDoThat SHALL use the shared Close button for addon windows, SHALL draw its questions and the report window in the theme that the player chose, explain Settings sections, and present Enable debug recording, Show debug report and Clear recording in order. About SHALL retain library details and show commands separately on CLI. An inline example SHALL replace the redundant sample action.

#### Scenario: Themed question
- **WHEN** the player picks another theme and then attempts a flagged purchase
- **THEN** the question has the colors of that theme

#### Scenario: Review the controls
- **WHEN** a player opens Advanced and inspects Debug
- **THEN** the recording toggle precedes report and clear actions
- **AND** closing Settings leaves the selected profile intact
