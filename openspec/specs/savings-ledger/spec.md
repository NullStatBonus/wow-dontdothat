# savings-ledger Specification

## Purpose
Quantifies gold the player avoided spending by comparing character state against the rules, separating provably saved gold from projected savings, and tracking respecs explicitly.

## Requirements

### Requirement: Savings derived from character state
The system SHALL compute savings from what the character has and has not learned, not from whether a prompt was dismissed.

#### Scenario: Deferred spell not learned
- **WHEN** a flagged spell is available to the player at their level and is not learned
- **THEN** its cost counts toward projected savings

#### Scenario: Prompt dismissed but spell bought elsewhere
- **WHEN** the player dismisses a prompt but the spell is learned anyway
- **THEN** no savings are counted for it

#### Scenario: Service hidden by the Recommended filter
- **WHEN** a flagged service is hidden from the trainer by the Recommended filter
- **THEN** it still counts toward savings

### Requirement: Verified versus projected
The system SHALL count a skipped spell rank as verified savings when a higher rank of the same spell is learned, and as projected savings when no higher rank has been learned.

#### Scenario: Higher rank learned
- **WHEN** rank 3 was never learned and rank 4 has been learned
- **THEN** rank 3's cost is verified savings

#### Scenario: No higher rank yet
- **WHEN** rank 3 is unlearned and no higher rank is learned
- **THEN** rank 3's cost is projected savings

### Requirement: Only available actions count
The system SHALL count an action only once it has become available to the player and SHALL NOT count actions above the player's level.

#### Scenario: Not yet available
- **WHEN** a flagged spell requires a level the player has not reached
- **THEN** it contributes nothing to savings

### Requirement: Observed cost cache
The system SHALL record the actual cost of each trainer service when the player views it and use that value in preference to an estimate.

#### Scenario: Trainer viewed
- **WHEN** the player opens a trainer showing a service's cost
- **THEN** the cost is stored and used for future savings calculations

#### Scenario: Never seen
- **WHEN** a service has no observed cost
- **THEN** the data file's estimate is used and marked as an estimate

### Requirement: Respec tracking
The system SHALL track respecs explicitly, counting respecs avoided and respecs performed against the rules, and SHALL count each respec at the price quoted by the client when one is known, else at the estimate from an editable escalating-cost table with a cap.

#### Scenario: Respec declined
- **WHEN** the player cancels a respec prompt
- **THEN** the avoided counter increases and the estimated cost counts as projected savings

#### Scenario: Respec declined with a quoted price
- **WHEN** the game quoted 10 gold for the respec and the player cancels it
- **THEN** 10 gold counts as projected savings, whatever the table estimate is

#### Scenario: Respec performed
- **WHEN** the player completes a respec while warnings are active
- **THEN** the performed counter increases and the cost is recorded as spent against the rules

### Requirement: Pet training reset tracking
The system SHALL track pet training resets (the Pet Trainer's untrain option) explicitly, separately from talent respecs, counting resets avoided and performed, and SHALL estimate each reset's cost from an editable escalating-cost table with a cap, preferring a price quoted by the client, both for resets performed and for resets declined.

#### Scenario: Pet reset declined
- **WHEN** the player cancels a pet reset prompt
- **THEN** the avoided counter increases and the estimated cost counts as projected savings

#### Scenario: Pet reset declined with a quoted price
- **WHEN** the game quoted a price for the pet reset and the player cancels it
- **THEN** that quoted price counts as projected savings

#### Scenario: Pet reset performed
- **WHEN** the player completes a pet reset while warnings are active
- **THEN** the performed counter increases and the cost is recorded as spent against the rules, separately from talent respecs

### Requirement: Spent against the rules
The system SHALL track gold spent on flagged actions the player went ahead with, shown separately from savings.

#### Scenario: Player buys a deferred spell
- **WHEN** the player learns a spell the rules marked as deferred
- **THEN** its cost is added to the spent-against total

### Requirement: Persistence and reset
The system SHALL persist the ledger across sessions and allow the player to reset it from the Tally view. A reset SHALL clear what the addon has recorded: trainer prices seen, declined and completed purchases, and reset counts. Spell totals that are worked out from the spellbook SHALL be recalculated, not zeroed, and the reset control SHALL say so before the player confirms.

#### Scenario: Reset
- **WHEN** the player resets the tally
- **THEN** declined purchases, reset counts, recorded spending and trainer prices return to zero

#### Scenario: Spell totals after a reset
- **WHEN** the player has learned a rank the addon marked and then resets the tally
- **THEN** that rank still counts as spent, because it is read from the spellbook, and the reset control's text said this would happen

### Requirement: Avoided purchases
The system SHALL count each declined item purchase, with its total price, as avoided cost, kept separate from verified and projected savings and shown on the Tally page.

#### Scenario: Item purchase declined
- **WHEN** the player cancels the question for an item costing 2 gold
- **THEN** the avoided count increases by one and the avoided total by 2 gold

#### Scenario: Item purchase confirmed
- **WHEN** the player accepts the question
- **THEN** nothing is added to avoided, and the price is added to the spent-against total

#### Scenario: Item allowed
- **WHEN** the player chooses Always Allow for an item, or buys an item while its allow applies
- **THEN** nothing is added to avoided or to the spent-against total

#### Scenario: Separate from savings
- **WHEN** the player views Tally
- **THEN** avoided purchases are shown as their own figure and are not added to verified or projected totals

#### Scenario: Reset
- **WHEN** the player resets the tally
- **THEN** the avoided count and total return to zero

#### Scenario: Allowed item above its price limit
- **WHEN** the player is asked about an allowed item because its price jumped, and accepts or cancels
- **THEN** the purchase is counted as spent or avoided like any other question

### Requirement: Tally counts only spells the character can buy
The Tally SHALL leave out spells the character can never buy from a trainer (other races' racials, spell effects and first ranks a talent grants), and SHALL treat a spell the spellbook reports as not learned as not learned. Tally and Projected savings SHALL use the same tiers.

#### Scenario: Other race's racial
- **WHEN** a Human priest opens Progress
- **THEN** no other race's racial spell counts in Kept so far

#### Scenario: Talent first rank
- **WHEN** a priest has the Lightwell talent
- **THEN** Lightwell rank 1 does not count as kept or spent

### Requirement: Amounts survive the mount goal
Finishing the last mount goal SHALL NOT remove amounts already shown in Tally.

#### Scenario: Final mount bought
- **WHEN** the player marks the last mount as bought
- **THEN** Tally shows the same kept and spent amounts as before

### Requirement: Spent anyway counts real purchases
The system SHALL count gold as spent on a marked purchase only when the player's money drops after the purchase, and SHALL NOT count auction bids.

#### Scenario: Purchase fails
- **WHEN** the player accepts a flagged vendor purchase and it fails because the bags are full
- **THEN** nothing counts as spent

#### Scenario: Bid
- **WHEN** the player bids on a flagged auction without buying it out
- **THEN** nothing counts as spent
