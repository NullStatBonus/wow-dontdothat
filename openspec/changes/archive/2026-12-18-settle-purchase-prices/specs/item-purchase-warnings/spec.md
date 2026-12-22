## MODIFIED Requirements

### Requirement: Price limit on allowed items
Always Allow SHALL take effect immediately. The system SHALL save the unit price only after a matching gold debit within five seconds. A failed purchase or bid SHALL preserve any previous price. When a later purchase costs more than twice that price per unit, the system SHALL judge it as if the item were not allowed, and any warning SHALL name what the purchase would cost at the remembered price and what it costs now. When the quantity is unknown, the limit SHALL NOT apply.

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
The system SHALL keep an item allowed when it has no remembered price, and SHALL remember the price per unit when the next purchase has a known quantity and a matching gold debit within five seconds. An auction bid below the buyout SHALL NOT set this price.

#### Scenario: Allowed in an earlier version
- **WHEN** the player allowed an item before this version and buys it again
- **THEN** no warning is shown, and the price per unit is remembered

#### Scenario: The purchase is dropped
- **WHEN** the purchase is not made because the listing changed
- **THEN** no price is remembered

#### Scenario: No payment
- **WHEN** the purchase call returns but no gold leaves within five seconds
- **THEN** the item stays allowed without a price

## ADDED Requirements

### Requirement: Complete commodity quotes
The system SHALL use a commodity total only when the rows cover the entire requested quantity.

#### Scenario: Missing rows
- **WHEN** two units are visible and ten are requested
- **THEN** the original request goes through once without a partial warning, price or ledger entry
