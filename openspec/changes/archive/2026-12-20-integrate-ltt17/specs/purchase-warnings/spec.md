## MODIFIED Requirements

### Requirement: A question that cannot be shown is not a decline
A required purchase question that is busy, fails or cannot open SHALL leave the request unapproved. It SHALL NOT record a purchase or saving. A fresh explicit request SHALL check current eligibility and terms. Warning-only choices SHALL retain their existing behavior.

#### Scenario: No free dialog
- **WHEN** the purchase presentation is busy or fails
- **THEN** no call to buy or write an exception occurs, and the player can review again explicitly

#### Scenario: Stale approval
- **WHEN** the merchant, price, quantity or item changes before acceptance
- **THEN** the old approval expires without dispatch

### Requirement: Covered surfaces
The system SHALL annotate class trainer services, talent selection, talent respec, pet or beast training services, profession trainer services for supported classes and professions, vendor purchases of flagged item categories, and auction house bids and buyouts of flagged item categories.

#### Scenario: Respec dialog
- **WHEN** the game opens its talent reset dialog while warnings are active
- **THEN** the warning sound plays and the game's own dialog stays up with the addon's note added; accepting resets the talents and cancelling leaves them alone

#### Scenario: Pet training reset
- **WHEN** the game opens its pet skill reset dialog while warnings are active
- **THEN** the warning sound plays and the game's own dialog stays up with the addon's note added

#### Scenario: Flagged vendor item
- **WHEN** the player buys an item from a vendor in a category whose mode includes Vendor, at or above the minimum price
- **THEN** the warning sound plays and a Buy once / Review exception / Cancel question is shown before the purchase

#### Scenario: Flagged auction
- **WHEN** the player bids on or buys out an auction in a category whose mode includes AH, at or above the minimum price
- **THEN** the warning sound plays and a Buy once / Review exception / Cancel question is shown before it is placed

### Requirement: Graceful degradation
The system SHALL fall back to badge and tooltip on surfaces where interception itself is unavailable, and SHALL NOT silently do nothing.

#### Scenario: Interception unavailable
- **WHEN** a surface cannot be intercepted without risk of breaking the default interface
- **THEN** the badge and tooltip are still shown. If interception succeeded but a required question failed, no purchase is authorized

### Requirement: One-time warning when learning a non-gathering profession
The system SHALL, when the player first trains a profession other than Fishing, Skinning, Herbalism or Mining while warnings are active, play the warning sound and ask Buy anyway / Cancel with the profession's name and why leveling it costs gold, and SHALL train only on explicit approval. The question SHALL NOT show the lesson's price or an earn-back time. After either answer, later trainings of that profession SHALL NOT ask again.

#### Scenario: First time learning a crafting profession
- **WHEN** a player who has not been asked about Leatherworking trains it
- **THEN** the warning sound plays and a question names Leatherworking and why it is not advised yet, with no price or earn-back line
- **THEN** accepting trains the profession and cancelling leaves it untrained

#### Scenario: Asked once only
- **WHEN** the player cancelled the question for Engineering earlier and later tries to train it again
- **THEN** no question is shown and the training proceeds

#### Scenario: Gathering professions
- **WHEN** the player trains Fishing, Skinning, Herbalism, or Mining
- **THEN** no question is shown

#### Scenario: Question not safe
- **WHEN** the profession trainer cannot be safely intercepted
- **THEN** the system falls back to a badge and tooltip and does not block the training

#### Scenario: Required question unavailable
- **WHEN** the host asks before training but presentation fails
- **THEN** training and the one-time decision remain pending until another attempt

#### Scenario: Respects existing switches
- **WHEN** the player has turned off blocking confirmations or the addon is off
- **THEN** no question is shown, and the profession is not recorded as asked about
