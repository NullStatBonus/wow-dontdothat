## ADDED Requirements

### Requirement: Profile names show as typed
In chat, on the settings pages and in the debug report, a bar (`|`) in a profile name SHALL show as typed and SHALL NOT start a color code.

#### Scenario: Bar in a profile name
- **WHEN** the profile in use is named `a|cffff0000b`
- **THEN** chat, the Profiles page with its lists, and the debug report show the name as typed, in the normal color
