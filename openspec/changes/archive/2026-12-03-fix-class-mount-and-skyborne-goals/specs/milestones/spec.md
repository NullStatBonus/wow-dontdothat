## MODIFIED Requirements

### Requirement: Discounts are data
The system SHALL treat reputation and PvP rank discounts to mount costs as data and SHALL NOT assume a fixed price in logic. It SHALL lower a milestone's default target by each discount the player qualifies for: 10% at Honored or better with the home race's faction on both clients (for Skyborne, the High Order or the Windshapers, by their race ID), and on Classic Era another 10% at PvP rank 3 or higher. Discounts SHALL add, and SHALL NOT apply to a class's own milestone target.

#### Scenario: Price data changes
- **WHEN** a milestone's cost data is edited in a data file
- **THEN** displays and savings use the new value

#### Scenario: Honored on Era
- **WHEN** a Classic Era player is Honored with their home faction and below PvP rank 3
- **THEN** the level 60 target is 900 gold and Progress says a discount applies

#### Scenario: Honored and PvP rank 3 on Era
- **WHEN** a Classic Era player is Honored with their home faction and PvP rank 3
- **THEN** the level 60 target is 800 gold

#### Scenario: Honored on Forever
- **WHEN** a WoW Forever player is Honored with their home faction
- **THEN** the level 60 target is 1,080 gold

#### Scenario: Honored Skyborne
- **WHEN** a WoW Forever High Order Skyborne is Honored with the High Order
- **THEN** the level 60 target is 1,080 gold

#### Scenario: Class target not discounted
- **WHEN** a Paladin who is Honored opens Progress
- **THEN** the level 40 class target is unchanged

#### Scenario: Standing unknown
- **WHEN** the faction standing or PvP rank cannot be read
- **THEN** that discount is not applied

### Requirement: Class milestone overrides and notes
The system SHALL let a class's rule data override the riding and mount costs of the level 40 or level 60 milestone, and SHALL use the default targets for any milestone the class does not override. A class MAY also give a milestone a short note, which the Progress page shows with that milestone.

#### Scenario: Paladin level 40 target
- **WHEN** a Paladin opens Progress with default data
- **THEN** the level 40 target is 10 gold, shown with the Paladin note

#### Scenario: Paladin level 60 target
- **WHEN** a Paladin opens Progress with default data
- **THEN** the level 60 target is 350 gold, the fees of the Charger quests, with a note that quest materials cost extra

#### Scenario: Class without overrides
- **WHEN** a Hunter opens Progress
- **THEN** both targets are the defaults and no note is shown

#### Scenario: Progress toward an overridden target
- **WHEN** a Paladin with 6 gold is working toward the level 40 mount
- **THEN** the progress line compares the 6 gold with the 10 gold target

#### Scenario: Price data edited
- **WHEN** the Paladin level 40 cost is edited in the class data file
- **THEN** the Progress page and the progress line use the new value

## ADDED Requirements

### Requirement: Warlock mount goals
The system SHALL give Warlocks a level 40 target of 0 gold, because the Summon Felsteed quest is free and teaches Apprentice Riding, with a Warlock-themed note on the Progress page, and a level 60 target of 406 gold, the fees of the Dreadsteed quests, with a note that quest materials cost extra.

#### Scenario: Warlock Progress page
- **WHEN** a warlock opens Progress with default data
- **THEN** the level 40 line shows 0 gold and the note "Your Felsteed is paid for in souls, not gold."

#### Scenario: Level 60 quest fees
- **WHEN** a warlock opens Progress
- **THEN** the level 60 target is 406 gold

#### Scenario: Learning the Felsteed
- **WHEN** a warlock learns Summon Felsteed and with it Apprentice Riding
- **THEN** the level 40 milestone is marked complete

## REMOVED Requirements

### Requirement: Warlock mount perk
**Reason**: The level 60 goal is no longer the default.
**Migration**: See "Warlock mount goals".
