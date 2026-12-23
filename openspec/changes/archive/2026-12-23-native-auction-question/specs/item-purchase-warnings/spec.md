## MODIFIED Requirements

### Requirement: Auction house purchase prompt
The system SHALL, when the player places a bid or buyout on a flagged auction, ask in the game's own dialog with the bid or buyout amount and only Accept and Cancel, and SHALL place it only if the player accepts. An item the player allowed at a vendor or in settings SHALL pass without a question.

#### Scenario: Buyout declined
- **WHEN** the player cancels the question for a buyout
- **THEN** no buyout is placed and the amount is recorded as avoided

#### Scenario: Bid accepted
- **WHEN** the player accepts the question for a bid
- **THEN** the bid is placed as without the addon

#### Scenario: Auction house closed
- **WHEN** the auction house closes while the question is open
- **THEN** the question closes, nothing is bought and nothing is recorded as avoided

### Requirement: Fallback when a prompt is unsafe
The system SHALL show a badge and tooltip line for a flagged item instead of a question on any surface where a question would risk breaking the default interface, and SHALL NOT block the purchase there.

#### Scenario: Client refuses interception
- **WHEN** the client refuses the addon's confirmation for a surface
- **THEN** the question switches off for the session on that surface, flagged items still show badge and tooltip, and the purchase can still be made

#### Scenario: Refusal under another name
- **WHEN** the client blocks the addon's purchase call and names it `bid()` or `UNKNOWN()`
- **THEN** it counts as a refusal, the debug log records `items: purchase call refused by the game`, and nothing is recorded as spent
