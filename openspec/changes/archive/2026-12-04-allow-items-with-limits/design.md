# Design

## Context

`Guard.Inspect` (`Intercepts/ItemGuard.lua`) decides every warning: question, banner and vendor tooltip. It returns `why = "allowed"` before it looks at the price. `Guard.Run` gets the total only, not the quantity, although every caller knows it. Allowed items live in `db.char.allowedItems` as `[itemID] = { name, icon }`, and the addon has published users with such entries.

## Goals / Non-Goals

**Goals:** keep one decision point for every warning surface; read existing entries as they are.

**Non-Goals:**
- A setting for the multiple, or a limit typed per item. Twice the price is fixed until players ask for more.
- "Until I log out" as a duration. A reload and a logout are hard to tell apart, and 24 hours covers the need.
- Saving a learned price only after the purchase succeeds: #111.
- A fourth button on the question, or an item tooltip menu at vendors.

## Decisions

1. **Two optional fields on the entry:** `price` (copper for one unit, not rounded) and `expires` (server time in seconds). A missing field means no condition, so old entries need no migration and an older version ignores the new fields.

2. **The quantity is a new last argument** of `Guard.Run`, `Guard.Inspect` and `Guard.Tooltip`. The vendor passes the asked quantity or the bundle size, the Era auction the row's count, the Forever auction one item (the game gives no quantity there) or the commodity quantity. Without a quantity the limit is skipped: a stack read as one unit would cause false questions.

3. **An allow that does not apply falls through.** When `total > 2 * price * quantity`, `Inspect` sets `info.allowedPrice` and goes on to the normal checks, so category modes and the minimum price still decide. One helper builds the reason text for the question, banner and tooltip: the price sentence, then the usual reason. The question itself (`ConfirmPopup`) does not change.

4. **A missing price is learned from the next purchase.** `Guard.Run` saves it on the allowed path when the purchase call was made and it is not a bid. This gives one rule for items allowed in earlier versions and items added from settings. Alternative: no limit for these items, ever. Rejected, because every current user's list would keep the gap in #104.

5. **Real time comes from a new `Adapter.ReadClock`** (`GetServerTime`, else `time`). `Adapter.ReadTime`, which #104 suggests, is `GetTime`: it restarts with the computer, so it cannot be saved.

6. **Expired entries are ignored, then removed at login.** `Guard.Allowed` and `Guard.AllowedList` skip them and write nothing, because tooltips and the CheckThat `allowed` entry read through them. The CheckThat count in `Core/Addon.lua` uses `#Guard.AllowedList()`.

7. **Standard AceConfig controls.** The add box is an `input`; the bundled AceGUI edit box already accepts shift-clicked links. Each row adds a `select` (Always, For 24 hours) between the name and Remove. `Guard.AllowText(text)` reads the ID from a link or a number and checks it with the existing `instantInfo`. That call returns no name, so the name comes from the link or `Adapter.ReadItemInfo`. If the game has not loaded it yet, the list shows the ID and looks again the next time the page is built.

## Risks / Trade-offs

- [The first purchase of an item with no price is not asked about, even at a high price] → The player allowed that item. Stated in `docs/faq.md`.
- [A price remembered from a low auction bid makes a later buyout ask] → One Always Allow on that question sets the new price.
- [Vendor and auction prices differ a lot for some items] → That is the case #104 wants a question for.

## Migration Plan

Minor release. No migration step. After a downgrade, older versions ignore both fields and allow the items at any price, with no end time.
