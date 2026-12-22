## MODIFIED Requirements

### Requirement: Local visual contract
The addon SHALL ship the verified LibThatThat 1.0.17 embed with one LibStub and only the Ace modules it uses. It SHALL resolve active methods at use time, use Raised Steel on shared commands and preserve native and unrelated controls. Missing presentation helpers SHALL leave safeguards usable.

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
