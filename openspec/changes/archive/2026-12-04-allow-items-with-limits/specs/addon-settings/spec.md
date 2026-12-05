# Spec Delta

## MODIFIED Requirements

### Requirement: Purchases page
The system SHALL provide a Shopping area on the What to watch page with a minimum price control made of gold, silver, and copper boxes labeled with their coin icons, and a collapsed "Choose categories" section with one dropdown per item category offering Off, Vendor, AH, and Both, followed by a list of the items allowed on this character, each with its icon, name, remembered price, a choice of how long it is allowed and a Remove button.

#### Scenario: Every category listed
- **WHEN** the player opens Choose categories
- **THEN** all thirteen categories appear, including those that default to Off

#### Scenario: Collapsed by default
- **WHEN** the player opens What to watch
- **THEN** the category dropdowns are not shown until Choose categories is opened

#### Scenario: Changing a mode
- **WHEN** the player changes a category's dropdown
- **THEN** the next matching purchase follows the new mode without a reload

#### Scenario: Entering the minimum
- **WHEN** the player enters 10 in the silver box
- **THEN** the minimum price is 10 silver

#### Scenario: Overflowing a box
- **WHEN** the player enters 150 in the copper box
- **THEN** the boxes show 1 silver 50 copper

#### Scenario: Invalid entry
- **WHEN** the player enters something that is not a whole number of zero or more
- **THEN** the previous value is kept

#### Scenario: Default minimum
- **WHEN** the addon runs for the first time
- **THEN** the boxes show 0 gold, 1 silver, 0 copper

#### Scenario: Reset to defaults
- **WHEN** the player confirms Reset all settings on Home
- **THEN** all category modes and the minimum price return to their defaults

#### Scenario: Allowed items listed
- **WHEN** the player chose Always Allow for Mageweave Bag and opens What to watch
- **THEN** the Shopping area lists Mageweave Bag with a Remove button

#### Scenario: Removing an allowed item
- **WHEN** the player clicks Remove next to an allowed item and then buys that item
- **THEN** the item is gone from the list and the purchase is warned about as before

#### Scenario: No allowed items
- **WHEN** the character has no allowed items
- **THEN** the Shopping area says how to allow an item, from the question or from the box

#### Scenario: Remembered price shown
- **WHEN** the player allowed Mageweave Bag at 80 silver and opens What to watch
- **THEN** its row shows 80 silver each

#### Scenario: Allowed for 24 hours
- **WHEN** the player picks For 24 hours next to an allowed item
- **THEN** the row shows when the allow ends, and after that time the item is no longer listed

#### Scenario: Back to always
- **WHEN** the player picks Always next to an item allowed for 24 hours
- **THEN** the item stays allowed with no end time

## ADDED Requirements

### Requirement: Allow an item from settings
The Shopping area SHALL have a box that allows an item on this character from a shift-clicked item link or a typed item ID, whether or not "Ask before buying" is on. Text that names no item SHALL be refused with a message, and an item already allowed SHALL keep its price and time.

#### Scenario: Shift-clicked item
- **WHEN** the player shift-clicks an item into the box and confirms
- **THEN** the item is listed as allowed and its next purchase is not warned about

#### Scenario: Item ID
- **WHEN** the player types the ID of an item the game knows and confirms
- **THEN** the item is listed as allowed

#### Scenario: Not an item
- **WHEN** the player types text that names no item
- **THEN** nothing is allowed and a message says what to enter

#### Scenario: Already allowed
- **WHEN** the player adds an item that is already on the list
- **THEN** its remembered price and end time do not change
