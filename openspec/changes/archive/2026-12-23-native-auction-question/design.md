## Context

`C_AuctionHouse.PlaceBid` has `HasRestrictions` in the Forever API documentation (1.60.1.71619). Up to 1.2.0 the player's click landed on the game's dialog button and the purchase worked. From 1.3.0 it landed on an addon button and the game refused it. The simulated clients do not model this difference.

## Decisions

- Use `StaticPopup_Show` for the `ah` surface only, on both clients and for bids, buyouts and commodities. Vendor purchases are not restricted, so they keep the window with the exception review.
- Two buttons only. The exception review needs the addon window, which cannot buy an auction.
- Let the game close its dialog after a click, as before 1.3.0. A dialog hidden without an answer expires the question and counts nothing.
- Keep the later checks: changed offer, changed profile, busy question and closed auction house.
- Mark a refusal by the blocked-action event during the purchase call, not by the function name.

## Risks

- The simulated clients cannot show a refusal. The owner bought a flagged item auction on WoW Forever with this build and the game did not block it. If a later client refuses, put the warning on its `BUYOUT_AUCTION` and `BID_AUCTION` dialogs, as the bank tab warning does.

## Non-Goals

- The CheckThat contract stamp and pin (#129).
