# Proposal

## Why

Always Allow has no conditions: an item allowed at 30 silver also goes through unasked at 5 gold (#104). It can also be given only from a purchase question, so a player who turned questions off, or has not bought the item yet, cannot use it (#70).

## What Changes

- The addon remembers the price of one unit when an item is allowed. It warns again when a later purchase costs more than twice that price per unit, and says why.
- Choosing Always Allow on that question accepts the new price. Accept buys once and keeps the old price.
- Each item on the Shopping list can be allowed always (default) or for 24 hours. The question keeps its three buttons.
- The Shopping list gets a box to allow an item before buying it: shift-click an item, or type its item ID.
- An item with no remembered price (allowed in an earlier version, or added from the box) stays allowed. The addon remembers the price at its next purchase, which is not asked about.
- The Shopping list and the debug report show the remembered price and when a 24-hour allow ends.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `item-purchase-warnings`: an allow can stop applying because of price or time.
- `addon-settings`: the Shopping area can add an allowed item, shows its price and sets how long it is allowed.
- `savings-ledger`: a purchase above the price limit counts like any other warned purchase.
- `debug-tools`: the report shows each allowed item's price and end time.

## Impact

- Code: `Intercepts/ItemGuard.lua`, `Intercepts/Merchant.lua` and `Intercepts/Auction.lua` (pass the quantity), `Intercepts/Adapter.lua` (real-time clock), `Options/Options.lua`, `Core/Addon.lua`.
- Saved data: two optional fields on each allowed item. Existing items stay valid, with no migration step.
- Docs: `README.md`, `docs/settings.md`, `docs/faq.md`, `docs/listing.md`, `docs/test-plan.md`.
- Version: minor bump (new player-visible feature).
