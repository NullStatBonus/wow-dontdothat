## MODIFIED Requirements

### Requirement: Local visual contract
The addon SHALL ship the verified LibThatThat 1.0.14 embed with one LibStub and its existing Ace modules. It SHALL resolve active methods at use time, use Raised Steel on shared commands and preserve native and unrelated controls. Missing presentation helpers SHALL leave safeguards usable.

#### Scenario: Geometry and text
- **WHEN** owned compact UI is drawn
- **THEN** spacing follows a 4-unit base, 8-unit compact padding, 12-unit content padding and 16-unit section gaps; GameFontHighlightSmall, GameFontHighlight and GameFontNormal provide supporting, body and heading roles

#### Scenario: Missing font or control
- **WHEN** a preferred font object or standard control is absent
- **THEN** an available guarded fallback is used without disabling purchase safeguards

#### Scenario: Standalone
- **WHEN** only DDT is installed
- **THEN** its settings and owned UI work with its bundled dependencies

#### Scenario: Provider changes
- **WHEN** a later library wins before a window reopens
- **THEN** About and exports identify the active minor independently from the packaged source and unavailable helpers use the safe fallback

#### Scenario: Command feedback
- **WHEN** keyboard focus moves from the selected action
- **THEN** the selection remains marked, focus has a visible outline and disabled actions show the reason without hover

### Requirement: Independent custom-surface dimming
Toasts and pinned explanations SHALL default to pure black backgrounds with a user-selectable color and independent background and content opacity. A toast icon SHALL follow the text until its own opacity is set. Background alpha zero SHALL draw no fill, border, texture or decorative accent; text/icons SHALL retain their own alpha. Protected prompts and three-action items SHALL keep native controls. Appearance changes SHALL NOT alter enabled states or verdicts.

#### Scenario: Background off
- **WHEN** background opacity is zero with any supported color
- **THEN** only text/icons at their own opacity remain, including newly created elements

#### Scenario: Dimming
- **WHEN** text/icon opacity changes
- **THEN** the affected content dims while background alpha is unchanged
