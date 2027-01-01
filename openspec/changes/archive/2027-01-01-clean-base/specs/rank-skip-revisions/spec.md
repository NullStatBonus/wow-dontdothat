## ADDED Requirements

### Requirement: A computed skip has full weight
A skip that the computed review decided SHALL read "save your gold" and ask like a skip that a guide states. Only a skip that a guide itself words softly SHALL read "not worth it yet". When the plausible specs of a player disagree, the softer wording SHALL be used. The prompt tier settings SHALL decide which wording asks or plays a sound, as for every other warning.

#### Scenario: Computed skip with default settings
- **WHEN** a player with default settings buys a rank that revision 4 skips for a computed reason only
- **THEN** the rank is marked "save your gold" and the addon asks first

#### Scenario: Guide that words a skip softly
- **WHEN** a Hunter with default settings looks at Arcane Shot rank 4, which the guide calls not worth upgrading after level 25
- **THEN** the rank is marked "not worth it yet" and the purchase goes ahead without a question

### Requirement: Revision 4 follows lists in the guides
Where a guide for a spec lists the spells to buy in prose, in a table or in a mandatory list, revision 4 SHALL NOT skip the listed ranks for that spec. Where such a list names the ranks of a spell, the ranks it leaves out SHALL be skipped for that spec.

#### Scenario: Listed spell
- **WHEN** the Forever guide for Frost Mage lists Frost Nova among the spells to train
- **THEN** no Frost Nova rank is skipped for Frost, and ranks 2 to 4 stay skipped for Arcane and Fire

## MODIFIED Requirements

### Requirement: Numbered skip revisions
The system SHALL keep the rank-skip data as numbered revisions. Revision 1 SHALL be the skip list that shipped before revisions existed, unchanged. Revision 2 SHALL be the list produced by the review of the Forever spell data and the Wowhead Classic leveling guides. Revision 3 SHALL build on revision 2 and apply the WoW Forever leveling guides of Wowhead and Method. Revision 4 SHALL build on revision 3, apply the guides as they read on 2026-12-31, and add the guide statements that revision 3 missed.

#### Scenario: Revision 1 unchanged
- **WHEN** the player has chosen revision 1
- **THEN** exactly the ranks skipped before revisions existed are skipped, for every class and spec

#### Scenario: Revision 2 differs
- **WHEN** the player is on revision 2
- **THEN** the ranks the review added are skipped and the ranks the review removed are not

#### Scenario: Revision 3 differs
- **WHEN** the player is on revision 3
- **THEN** the ranks the Forever guides say to skip are skipped for the specs they name, and the ranks they say to buy are not

### Requirement: Revision choice and default
The system SHALL use the newest revision unless the player has picked an earlier one. A player who has never chosen SHALL get the newest revision, and a pick SHALL be remembered across reloads.

#### Scenario: Never chosen
- **WHEN** the player has never chosen a revision
- **THEN** revision 4 is used

#### Scenario: Earlier revision picked
- **WHEN** the player picks revision 1 and reloads the game
- **THEN** revision 1 is still used

#### Scenario: Unknown revision saved
- **WHEN** the saved revision is not one the addon has
- **THEN** the newest revision is used

### Requirement: Load notice
The system SHALL print a notice in the chat window the first time the addon loads after the newest revision becomes available to a profile, and on a new install. The notice SHALL state which revision is in use, say that the newest revision updates the skip list from the newest WoW Forever leveling guides (some ranks are now skipped, some are not, each with its reason), and say how to change the revision. It SHALL NOT repeat on later loads once shown.

#### Scenario: First load on revision 2
- **WHEN** a player who used the addon before revisions existed loads the game with the update installed
- **THEN** the chat shows which revision is in use, that the newest revision updates the skip list from the newest guides, and how to go back to an earlier one

#### Scenario: First load on revision 3
- **WHEN** a player who was told about revision 2 loads the game with the update installed
- **THEN** the chat shows that revision 3 is in use, that it updates the skip list from the Forever guides, and how to go back to an earlier revision

#### Scenario: First load on revision 4
- **WHEN** a player who was told about revision 3 loads the game with the update installed
- **THEN** the chat shows that revision 4 is in use, and how to go back to an earlier revision

#### Scenario: New install
- **WHEN** the addon loads for a profile that has never run it
- **THEN** the same notice is shown

#### Scenario: Notice shown once
- **WHEN** the same profile loads the game again
- **THEN** the notice is not printed again

#### Scenario: Player on an earlier revision
- **WHEN** a profile that picked revision 1 loads after revision 4 ships
- **THEN** the notice says revision 1 is in use, that revision 4 exists and how to switch to it
