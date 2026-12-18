## Context

The client can reject a purchase after the call returns. Money events give a balance without a transaction ID.

## Goals / Non-Goals

Keep the allow choice immediately and keep the last paid price until payment. Preserve ledger rules. UI migration (#117) and existing spec warnings (#119) stay separate.

## Decisions

Use the existing five-second spend window. Associate a pending price with the exact allowed entry. Ignore bids and unknown quantities. Discard stale entries after removal or replacement. Use the existing unknown-quote path when rows do not cover the order.

## Risks / Trade-offs

Another debit of the same amount can look like payment. Missing or ambiguous evidence can delay learning. Incomplete quotes retain the game's own confirmation only.
