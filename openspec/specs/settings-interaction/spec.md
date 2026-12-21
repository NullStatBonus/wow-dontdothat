# settings-interaction Specification

## Purpose
How the settings are organized and reached: the landmark pages, a useful root entry in the game's options, the standalone Classes window, page layout, shared controls that apply at once, the diagnostic report window and the addon's identity in the AddOns list.

## Requirements

### Requirement: Settings landmarks
The system SHALL open DontDoThat settings through one shared settings window. Order SHALL be Home, What to watch, Progress, Appearance, Advanced, Profiles and About. Preserve Warnings, Explanations and Sound under Appearance, Tuning, Classes and Debug under Advanced, and all launchers, validation, character progress and rules.

#### Scenario: Shared controls
- **WHEN** a player opens Home, What to watch, Progress, Advanced, Classes, Tuning or Debug
- **THEN** the shared form controls use the registered settings without embedding an Ace pane

#### Scenario: Tuning and live help
- **WHEN** the player opens Tuning from Advanced, navigation or `/ddt settings tuning`
- **THEN** the form displays the revision and resolves calculated help to text before layout

#### Scenario: Minimum total
- **WHEN** the player clicks a coin arrow or presses Up or Down in the focused amount
- **THEN** only that denomination changes by one within its valid range

#### Scenario: Window failure
- **WHEN** the shared window cannot start
- **THEN** the addon reports the failure without opening the standalone Ace tree

#### Scenario: Direct entry
- **WHEN** a page or Appearance tab opens directly
- **THEN** purpose text precedes controls and the relevant next action is visible without hovering

#### Scenario: About
- **WHEN** About opens
- **THEN** the name, muted version, purpose sentence and individual command-purpose rows follow the siblings’ hierarchy

### Requirement: Shared profile management
Every route SHALL use the unchanged LibThatThat NewProfilesPage descriptor. The host SHALL supply raw keys and perform one validated AceDB operation. It SHALL protect assigned, personal, default, temporary and active profiles from deletion.

#### Scenario: Profile actions
- **WHEN** a player switches, resets, copies or deletes
- **THEN** LibThatThat asks once and only an approved, still eligible operation changes settings

#### Scenario: New profile
- **WHEN** a player submits a valid unused name
- **THEN** the new profile becomes active with defaults and no extra prompt

#### Scenario: Stale or cancelled action
- **WHEN** the player cancels, navigates away or closes the window, or the owner, active profile or permissions change
- **THEN** the pending action writes nothing

#### Scenario: Missing profile capability
- **WHEN** NewProfilesPage is unavailable
- **THEN** the launcher explains the failure and Home stays usable without an Ace fallback

#### Scenario: Profiles under test
- **WHEN** a test run locks profiles
- **THEN** Profiles explains the lock and directs the player to Restore on Home without changing character progress

#### Scenario: Failed page
- **WHEN** a page fails to draw
- **THEN** the same window offers Retry, navigation and Close with no automatic retry or edits

### Requirement: Class spell ledger
Classes SHALL open on the player’s class with searchable spells, advice filters, grouped or alphabetical ordering, spec selection and inline warning switches. Only editable advice SHALL offer a switch. Group settings and projected savings SHALL remain available under Class rules.

#### Scenario: Inspect a spell
- **WHEN** a spell has different skip reasons for several ranks or specs
- **THEN** its skip row lists the ranks once and Details preserves each reason. Back keeps the search and filter.

#### Scenario: Change an inline warning
- **WHEN** the player changes a warning after searching or sorting
- **THEN** all ranks of the displayed spell change together in that class and profile. Other spells and classes stay unchanged.

#### Scenario: Replace the profile
- **WHEN** the active profile changes
- **THEN** any open details close and the new settings appear without applying a previous selection

### Requirement: Useful root settings entry
The Blizzard category SHALL launch the shared window on Home. Bare `/ddt` SHALL return there even after a deep link.

#### Scenario: Root content
- **WHEN** the player clicks Open Don't Do That
- **THEN** the window opens on Home with the enable, nudge and reset controls

#### Scenario: Root parity
- **WHEN** a player changes a setting after opening Home through Blizzard settings
- **THEN** opening Home again through chat shows the same effective value

#### Scenario: Reopen
- **WHEN** standalone settings were last closed on Classes then `/ddt` opens
- **THEN** Home is selected

### Requirement: Registration and large-tree isolation
The game settings SHALL list launchers for Home, What to watch, Progress, Appearance, Advanced, About and Profiles. The game panel SHALL never embed the full class tree.

#### Scenario: Large rule tree
- **WHEN** the player opens Advanced from game settings
- **THEN** Classes is available in the shared window

#### Scenario: Repeated registration
- **WHEN** pages rebuild or reopen repeatedly
- **THEN** the root Home and children stay current with no duplicate categories, callbacks or stale parent table

#### Scenario: Missing game registration
- **WHEN** game-options registration fails or APIs are absent
- **THEN** the standalone tree remains available and supported commands still work

### Requirement: Corrected settings layout
Standalone settings SHALL fit the available screen in the shared shell and remain resizable. Standard dropdowns, sliders and buttons SHALL use compact content-appropriate widths; explanatory text and checkbox labels SHALL use the full row. Introductions SHALL sort before controls, not through negative Ace orders. Titles SHALL show only Don’t Do That; Advanced SHALL explain settings scope.

#### Scenario: Small window
- **WHEN** settings open at the default size
- **THEN** choices and complete labels fit or wrap and scrolling keeps all actions reachable

#### Scenario: Context ordering
- **WHEN** a page is rendered through the actual Ace registry
- **THEN** its introduction is first, followed by section guidance then choices, with no duplicated headings or consecutive blank gaps

#### Scenario: Scope
- **WHEN** Advanced opens
- **THEN** it explains shared profile settings, per-character savings/cost data and account-wide diagnostics without adding a new profile system

### Requirement: Common controls and immediate parity
Applicable controls SHALL use Background color, Background opacity, Text opacity, Icon opacity, Scale, Preview, Move, Reset position, Record debug information and Show debug report. Dependent controls SHALL retain values and explain prerequisites; inapplicable style-specific controls SHALL be hidden with a concise explanation. UI and CLI SHALL share validation and refresh without reload.

#### Scenario: Inactive style
- **WHEN** Warning is selected
- **THEN** toast appearance/position controls are hidden with an explanation and their values remain saved

#### Scenario: Disabled feature
- **WHEN** alerts or on-screen messages are off
- **THEN** controls explain their disabled state without resetting choices; explicit previews remain available

#### Scenario: Live update
- **WHEN** a setting changes in the CLI while its page is open
- **THEN** the current effective value and visible real UI update consistently

### Requirement: Matched diagnostic window
The report SHALL use a native LTT copy window and a selected read-only redacted snapshot. Failure SHALL preserve private information and give the player an explicit recovery path. Both confirmation entry points SHALL use the same shared decision with owner validation.

#### Scenario: Copy and reopen
- **WHEN** a player tries to edit text, closes and reopens the report
- **THEN** fresh redacted data appears without duplicate windows

#### Scenario: Window unavailable
- **WHEN** a helper is missing or cannot draw
- **THEN** the addon offers safe recovery without printing report contents to chat

#### Scenario: Clear
- **WHEN** a player uses the debug action or log clear command
- **THEN** one question appears, cancellation or stale approval keeps the data and acceptance clears only the authorized data

#### Scenario: Fallback
- **WHEN** a native LTT snapshot cannot be displayed
- **THEN** the player can try the log command again after restoring the provider

### Requirement: AddOns list identity
Both TOCs SHALL declare the same DDT badge through IconTexture and ship its local square power-of-two alpha-enabled texture. The asset SHALL be appropriate for DDT and independent of sibling installs, with source/license provenance. Missing icon data SHALL NOT prevent loading or settings access.

#### Scenario: AddOns badge
- **WHEN** the game AddOns list opens on either supported client
- **THEN** DDT has its own badge next to its name, with the same asset declared in both TOCs
