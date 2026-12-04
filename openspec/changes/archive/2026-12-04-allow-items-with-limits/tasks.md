# Tasks

Each new behavior: write the test, break the behavior and see the test fail for the expected reason, restore it and see it pass (AGENTS.md, Testing). Before any ct test or plan change, compare the CheckThat stamp in AGENTS.md with the integration document.

## 1. Price limit

- [x] 1.1 Pass the quantity from `Merchant.lua` (purchase and tooltip) and `Auction.lua` (Era row, Forever bid, Forever commodity) to `ItemGuard`; verify with a unit test for each path that the guard gets the right quantity.
- [x] 1.2 Save `price` on Always Allow, and let `Guard.Inspect` fall through above twice the unit price; verify in `tests/item_guard_test.lua`: price jump, exactly twice, a stack at the same unit price, unknown quantity, and a category that is not watched.
- [x] 1.3 Add the price sentence to the question, banner and tooltip reason; verify in `tests/item_guard_test.lua` that all three name both prices, Accept keeps the old price, Always Allow saves the new one, and the ledger counts Accept and Cancel as usual.
- [x] 1.4 Learn a missing price at the next purchase, with the log line `items: price limit for <id> set from <copper> each`; verify in `tests/item_guard_test.lua` that an old `{ name, icon }` entry is bought unasked and gets a price, and that a bid or a dropped purchase sets none.
- [x] 1.5 Add a ct test to `tests/ct/test_merchant.lua` (`-- covers: Price limit on allowed items`): allow an item at a much lower price than the vendor's, reload, and see the question; verify with `make test-ct`.
- [x] 1.6 Update the Always Allow text in `docs/faq.md` ("any price"), `README.md` and `docs/listing.md`; verify that no text still says an allowed item is never asked about.

## 2. Allowed for 24 hours

- [x] 2.1 Add `Adapter.ReadClock` and the `expires` field: ignore expired entries in `Guard.Allowed` and `Guard.AllowedList`, remove them at login, and count with `#Guard.AllowedList()` in `Core/Addon.lua`; verify with unit tests just before and after the end time, and that reading the list writes nothing.
- [x] 2.2 Add the Always / For 24 hours choice, the price and the end time to each row in `Options.Watch`; verify in `tests/options_test.lua`, and that `tests/options_layout_test.lua` passes.
- [x] 2.3 Show the price and end time in `Guard.AllowedReport`; verify in `tests/export_test.lua`.
- [x] 2.4 Document the choice in `docs/settings.md` and `docs/faq.md`; verify the text against the specs.

## 3. Allow an item from settings

- [x] 3.1 Add `Guard.AllowText`; verify in `tests/item_guard_test.lua`: link, ID, unknown ID, other text, an item already allowed, and a name that is not loaded yet.
- [x] 3.2 Add the box to the Shopping area, with its refusal message and a new empty-list note; verify in `tests/options_test.lua`, also with "Ask before buying" off.
- [x] 3.3 Document the box in `docs/settings.md`, and remove the limit "only from a question" from `docs/faq.md`; verify the text against the specs.
- [x] 3.4 Add one check to `docs/test-plan.md` section 3: shift-click an item into the box. `Check:` the item is on the list. `Log:` `items: always allowed <id> <name>`. Verify that `Guard.AllowText` writes this line.

## 4. Integration checks

- [x] 4.1 Run `make test`, `make check`, `make plan` and `openspec validate allow-items-with-limits --strict`; verify all pass.

## Workflow follow-up

- Archive with `/opsx:archive`, set both TOCs to 1.1.0 and write the `## 1.1.0` changelog section.
- Reference #104 and #70 in the PR so that both close.
