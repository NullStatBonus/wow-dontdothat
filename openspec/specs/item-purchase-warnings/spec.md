# item-purchase-warnings Specification

## Purpose
Warns the player before they spend gold on non-essential items at vendors and the auction house, with a per-category choice of where each warning applies and a minimum price below which nothing is flagged.

## Requirements

### Requirement: Item categories
The system SHALL group items into these categories: Armor, Weapons, Bags, Vanity, Recipes, Potions/elixirs/flasks, Gems/enchants, Food and drink, Trade goods, Ammo/quivers/pouches, Class reagents, Mounts, and Keys/quest/misc, and SHALL place every item in exactly one.

#### Scenario: Armor piece
- **WHEN** the player considers buying a chest piece
- **THEN** it belongs to Armor

#### Scenario: Unrecognized item
- **WHEN** an item matches no listed category
- **THEN** it belongs to Keys/quest/misc and is treated with that category's mode

### Requirement: Per-category surface mode
The system SHALL give each category one mode: Off, Vendor, AH, or Both. A category warns only on the surfaces its mode names.

#### Scenario: AH-only category at a vendor
- **WHEN** a category set to AH is offered by a vendor
- **THEN** buying it produces no warning

#### Scenario: Both
- **WHEN** a category set to Both is bought at a vendor or bid on at the auction house
- **THEN** each produces a warning

#### Scenario: Off
- **WHEN** a category is set to Off
- **THEN** it never produces a warning, badge, or tooltip line

### Requirement: Default modes
The system SHALL start with Armor, Weapons, and Vanity set to Both; Bags, Recipes, Potions/elixirs/flasks, Gems/enchants, Food and drink, Trade goods, Ammo/quivers/pouches, and Class reagents set to AH; and Mounts and Keys/quest/misc set to Off.

#### Scenario: First install
- **WHEN** the addon runs for the first time
- **THEN** every category has the mode listed above

### Requirement: Minimum price
The system SHALL NOT warn about a purchase whose total price is below the player's minimum price, which defaults to 10 silver. A vendor stack's total is the unit price times the quantity, and an auction's is the bid or buyout amount.

#### Scenario: Cheap item
- **WHEN** the player buys one item costing 4 copper with the default minimum
- **THEN** no warning is shown

#### Scenario: Cheap items in bulk
- **WHEN** the player buys 20 items at 8 copper each, a total of 1 silver 60 copper
- **THEN** the purchase is compared against the minimum as 1 silver 60 copper

#### Scenario: At the minimum
- **WHEN** the total equals the minimum price
- **THEN** the warning is shown

#### Scenario: Minimum of zero
- **WHEN** the minimum price is zero
- **THEN** every purchase in an active category is warned about

### Requirement: Vendor purchase prompt
The system SHALL, when the player buys a flagged item from a vendor, play the warning sound and show a Buy once / Review exception / Cancel question naming the item, its total price, the reason, and the earn-back estimate, and SHALL complete the purchase only if the player accepts or chooses Always Allow, and only if the vendor's row still holds the item and price the question named.

#### Scenario: Player declines
- **WHEN** the player cancels the question
- **THEN** the item is not bought and the declined price is recorded as avoided

#### Scenario: Player accepts
- **WHEN** the player accepts the question
- **THEN** the purchase goes through exactly as without the addon and is recorded as spent against the rules

#### Scenario: Player chooses Always Allow
- **WHEN** the player chooses Always Allow
- **THEN** the second decision explains that it submits this offer and records a character exception, retained even on refusal. Only a confirmed payment supplies the price

#### Scenario: Quantity purchases
- **WHEN** the player buys a stack or several units at once
- **THEN** one question covers the whole quantity and its total price

#### Scenario: The vendor changed while the question was open
- **WHEN** the player accepts after the vendor's list changed, the price changed, or the vendor window closed
- **THEN** nothing is bought, the debug log records `items: vendor row <n> changed while the question was open, purchase dropped`, and the question's choice is not applied to another item

### Requirement: Auction house purchase prompt
The system SHALL, when the player places a bid or buyout on a flagged auction, ask in the game's own dialog with the bid or buyout amount and only Accept and Cancel, and SHALL place it only if the player accepts. An item the player allowed at a vendor or in settings SHALL pass without a question.

#### Scenario: Buyout declined
- **WHEN** the player cancels the question for a buyout
- **THEN** no buyout is placed and the amount is recorded as avoided

#### Scenario: Bid accepted
- **WHEN** the player accepts the question for a bid
- **THEN** the bid is placed as without the addon

#### Scenario: Auction house closed
- **WHEN** the auction house closes while the question is open
- **THEN** the question closes, nothing is bought and nothing is recorded as avoided

### Requirement: Fallback when a prompt is unsafe
The system SHALL show a badge and tooltip line for a flagged item instead of a question on any surface where a question would risk breaking the default interface, and SHALL NOT block the purchase there.

#### Scenario: Client refuses interception
- **WHEN** the client refuses the addon's confirmation for a surface
- **THEN** the question switches off for the session on that surface, flagged items still show badge and tooltip, and the purchase can still be made

#### Scenario: Refusal under another name
- **WHEN** the client blocks the addon's purchase call and names it `bid()` or `UNKNOWN()`
- **THEN** it counts as a refusal, the debug log records `items: purchase call refused by the game`, and nothing is recorded as spent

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

### Requirement: Class item families
The system SHALL let a class's rule data name item families that are warned about at vendors, recognising each item by its item ID and not by its name, with a list of families that are kept, a plain-language reason, and no change to the item categories. The warning SHALL follow the Shopping switch, the minimum price and the ask-before-buying setting like any other item warning.

#### Scenario: Warlock grimoire
- **WHEN** a warlock buys a secondary demon grimoire, such as Grimoire of Soothing Kiss (Rank 2), from a demon trainer for more than the minimum price
- **THEN** the warning sound plays and an Accept / Cancel question says secondary demon abilities can wait, and the purchase completes only if accepted

#### Scenario: Any client language
- **WHEN** the game shows the grimoire under a name in another language
- **THEN** it is warned about exactly as on an English client

#### Scenario: Kept grimoires
- **WHEN** a warlock buys a grimoire the expert guides recommend, such as Grimoire of Firebolt (Rank 3), Grimoire of Torment (Rank 2), Grimoire of Blood Pact (Rank 2) or Grimoire of Spell Lock (Rank 1)
- **THEN** no question is shown

#### Scenario: Other classes
- **WHEN** a mage buys a grimoire
- **THEN** it is judged by its item category only

#### Scenario: A name is not enough
- **WHEN** an item that is not a grimoire has a grimoire's name
- **THEN** it is judged by its item category only

#### Scenario: Shopping off
- **WHEN** the Shopping area is turned off
- **THEN** grimoire purchases are not asked about

#### Scenario: Below the minimum price
- **WHEN** a grimoire costs less than the minimum price
- **THEN** no question is shown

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

### Requirement: Allowed for 24 hours
The system SHALL let an item be allowed for 24 hours of real time instead of always, counted across logout and reload. After that the item SHALL be warned about as if it was never allowed.

#### Scenario: Within the time
- **WHEN** the player allowed an item for 24 hours, logs out, and buys it 2 hours later
- **THEN** no warning is shown

#### Scenario: After the time
- **WHEN** the player buys the item 25 hours later
- **THEN** the purchase is warned about as before the allow

### Requirement: Complete commodity quotes
The system SHALL use a commodity total only when the rows cover the entire requested quantity.

#### Scenario: Missing rows
- **WHEN** two units are visible and ten are requested
- **THEN** the original request goes through once without a partial warning, price or ledger entry
