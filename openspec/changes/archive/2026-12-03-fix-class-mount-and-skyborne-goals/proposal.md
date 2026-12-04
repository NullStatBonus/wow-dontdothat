## Why

Since the November 25, 2026 WoW Forever hotfix, the Charger and Dreadsteed quests teach Journeyman Riding. The addon still tells Paladins and Warlocks to save for the riding lesson and an epic mount (1,200g). Skyborne get 10% off riding at Honored, but the addon does not know their home factions, so their goal stays at full price.

## What Changes

- Paladin level 60 goal: 350g (quest fees 150g + 150g + 50g). Warlock: 406g (6g + 150g + 250g). Both clients. A note says quest materials cost extra.
- Progress shows a class's level 60 note.
- The Honored discount reads the High Order or the Windshapers for Skyborne, by race ID.

## Capabilities

### Modified Capabilities
- `milestones`: level 60 class goals, Skyborne home factions.

## Impact

- `Rules/Data/Paladin.lua`, `Rules/Data/Warlock.lua`, `Intercepts/Adapter.lua`, `Options/Options.lua`, tests, README. No saved data changes.
