# Spec Delta

## MODIFIED Requirements

### Requirement: Always Allowed items
The system SHALL NOT warn about an item the player allowed on this character while the allow applies: no question, sound, banner or tooltip line at vendors or the auction house, whatever its category or class item family. It SHALL recognise the item by its item ID, not its name. Other items SHALL be warned about as before.

#### Scenario: Allowed item bought again
- **WHEN** the player chose Always Allow for Mageweave Bag and later buys another one at the auction house
- **THEN** no question, sound or banner appears and the purchase goes through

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

## ADDED Requirements

### Requirement: Price limit on allowed items
The system SHALL remember the price of one unit when the player chooses Always Allow. When a later purchase costs more than twice that price per unit, the system SHALL judge it as if the item were not allowed, and any warning SHALL name what the purchase would cost at the remembered price and what it costs now. When the quantity is unknown, the limit SHALL NOT apply.

#### Scenario: Price jump
- **WHEN** the player allowed a potion at 30 silver and buys one at the auction house for 5 gold
- **THEN** the question appears and says this would have cost 30 silver when the item was allowed, and now costs 5 gold

#### Scenario: At the limit
- **WHEN** the player allowed an item at 30 silver and buys one for 60 silver
- **THEN** no warning is shown

#### Scenario: A stack at the same unit price
- **WHEN** the player allowed an item at 30 silver and buys 20 of them for 6 gold
- **THEN** no warning is shown

#### Scenario: Always Allow at the new price
- **WHEN** the player chooses Always Allow on the price question
- **THEN** the item is bought, the new price per unit replaces the remembered one, and the item is allowed always, even if it was allowed for 24 hours

#### Scenario: Accept at the new price
- **WHEN** the player accepts the price question
- **THEN** the item is bought once and the remembered price does not change

#### Scenario: Category not watched
- **WHEN** an allowed item costs more than its limit on a surface where its category is not watched
- **THEN** no warning is shown

### Requirement: Allowed items without a price
The system SHALL keep an item allowed when it has no remembered price, and SHALL remember the price per unit at the next purchase of it that is made. An auction bid below the buyout SHALL NOT set this price.

#### Scenario: Allowed in an earlier version
- **WHEN** the player allowed an item before this version and buys it again
- **THEN** no warning is shown, and the price per unit is remembered

#### Scenario: The purchase is dropped
- **WHEN** the purchase is not made because the listing changed
- **THEN** no price is remembered

### Requirement: Allowed for 24 hours
The system SHALL let an item be allowed for 24 hours of real time instead of always, counted across logout and reload. After that the item SHALL be warned about as if it was never allowed.

#### Scenario: Within the time
- **WHEN** the player allowed an item for 24 hours, logs out, and buys it 2 hours later
- **THEN** no warning is shown

#### Scenario: After the time
- **WHEN** the player buys the item 25 hours later
- **THEN** the purchase is warned about as before the allow
