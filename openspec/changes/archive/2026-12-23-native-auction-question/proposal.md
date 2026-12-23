## Why

On WoW Forever, the game blocks an item auction purchase after the player approves the addon's question (#138). Version 1.3.0 moved that question from the game's dialog to an addon window. The addon also misses the refusal, because the game reports the name `bid()`, so it keeps asking.

## What Changes

- Ask about auctions in the game's own dialog again, with Accept and Cancel.
- Remove Always Allow from the auction question. Items allowed at a vendor or in settings still pass at auctions.
- Treat any blocked action during the addon's own purchase call as a refusal: count nothing and only warn for the rest of the session.

## Capabilities

### Modified Capabilities

- `item-purchase-warnings`
- `purchase-warnings`

## Impact

`UI/ConfirmPopup.lua`, `Intercepts/ItemGuard.lua`, their tests, the purchases plan and the player docs. No saved data changes. Vendor, trainer, bank and stable questions do not change.
