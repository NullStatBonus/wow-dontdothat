## MODIFIED Requirements

### Requirement: Profile names show as typed
In local chat and settings a bar in a profile name SHALL remain literal. Shared diagnostic copies SHALL omit the name.

#### Scenario: Bar in a profile name
- **WHEN** the profile in use is named `a|cffff0000b`
- **THEN** local chat and the Profiles page show the literal name in the normal color and exported text omits it

### Requirement: Chat names the profile in use
The system SHALL print one chat line naming the profile in use at every login, and one at every profile switch, whatever the cause: the Profiles page, `/ddt testsettings`, a run start or end, or a login restore. The line SHALL say whether the profile is the player's own or temporary. The system SHALL show the temporary scope while test settings are on. Home SHALL offer Restore my settings and Profiles SHALL explain the management lock.
#### Scenario: Login
- **WHEN** a character logs in on its own profile
- **THEN** chat says `Profile in use: <name> (your own).`

#### Scenario: Login with a run open
- **WHEN** a character logs in with test settings on and a run open
- **THEN** chat says test settings are still on and `Profile in use: DDT test (temporary).`

#### Scenario: Switch from the Profiles page
- **WHEN** the player selects another profile
- **THEN** chat says `Profile changed. Profile in use: <name> (your own).`

#### Scenario: Test settings on
- **WHEN** test settings turn on
- **THEN** chat says `Profile in use: DDT test (temporary)` and names the player's own profile as put aside

#### Scenario: Test settings off
- **WHEN** test settings turn off
- **THEN** chat says `Profile in use: <own> (your own)`

#### Scenario: One line for one switch
- **WHEN** one action switches the profile
- **THEN** chat shows one profile line, not one for each setting or callback

#### Scenario: Banner
- **WHEN** Home opens while test settings are on
- **THEN** a banner at the top says the player is on a temporary profile, names their own profile as safe, and offers Restore my settings
