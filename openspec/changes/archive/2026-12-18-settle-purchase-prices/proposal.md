## Why

An attempted purchase can set a price the player never paid (#111). A partial auction result can understate a stack total (#118).

## What Changes

- Remember a unit price only after a matching gold debit.
- Pass incomplete commodity quotes through once without pricing them.
- Run the CheckThat offline plan in CI.

## Capabilities

### Modified Capabilities
- `item-purchase-warnings`: settle allowed prices and require complete quotes.

## Impact

ItemGuard, Auction, tests, plans, CI and player documentation. No saved data migration.
