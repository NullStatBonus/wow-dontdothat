## MODIFIED Requirements

### Requirement: Respects existing switches
The system SHALL apply the overall enable, "Ask before buying", badges and tooltips, and alerts settings to item warnings in the same way it applies them to trainer warnings.

#### Scenario: Master off
- **WHEN** the overall enable is off
- **THEN** no item warnings, prompts, or alerts occur

#### Scenario: Ask before buying off
- **WHEN** "Ask before buying" is off and the player buys a flagged item
- **THEN** the warning sound plays, the toast shows and the purchase goes ahead

#### Scenario: Sound channel
- **WHEN** the player has picked a sound channel other than Master and buys a flagged item
- **THEN** the warning sound plays on the picked channel

### Requirement: Always Allowed items
The system SHALL NOT warn about an item the player allowed on this character while the allow applies: no question, sound, toast or tooltip line at vendors or the auction house, whatever its category or class item family. It SHALL recognise the item by its item ID, not its name. Other items SHALL be warned about as before.

#### Scenario: Allowed item bought again
- **WHEN** the player chose Always Allow for Mageweave Bag and later buys another one at the auction house
- **THEN** no question, sound or toast appears and the purchase goes through

#### Scenario: Same category
- **WHEN** the player allowed Mageweave Bag and buys a different bag at the auction house
- **THEN** that bag is warned about as before

#### Scenario: No tooltip line
- **WHEN** a vendor sells an allowed item
- **THEN** its tooltip has no warning line

#### Scenario: Another character
- **WHEN** the player allowed an item on one character and buys it on another
- **THEN** the other character is warned about it as before

#### Scenario: Class item family
- **WHEN** a warlock chooses Always Allow for a flagged grimoire and later buys it again
- **THEN** no question is shown

#### Scenario: Any client language
- **WHEN** the game shows an allowed item under a name in another language
- **THEN** it is still allowed
