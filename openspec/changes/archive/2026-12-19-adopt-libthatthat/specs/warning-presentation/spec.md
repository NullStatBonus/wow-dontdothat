## ADDED Requirements

### Requirement: Decision ownership
The host SHALL retain protected and three-choice native prompts. Safe two-action training questions SHALL show the subject, cost, reason and Cancel. Enter SHALL never approve payment. The host SHALL check quote identity and authority again before any action.

#### Scenario: Bundle changed
- **WHEN** ten units quoted at five silver per five change to single units before approval
- **THEN** neither purchase action spends gold, creates an exception or learns a price

## MODIFIED Requirements

### Requirement: Toast content
Toasts SHALL use a 280-unit starting width, content-driven height, neutral title, small tier accent and icon when known. They SHALL include recommendation, item/action, price with estimate marker, reason and existing earn-back line when available. They SHALL remain mouse-transparent outside Move and use the existing four-second hold/fade lifecycle; latest eligible warning SHALL replace the previous one.

#### Scenario: Default notice placement
- **WHEN** no manual position exists or the player resets position
- **THEN** the toast starts centered 288 units below the top if it fits. Live, preview and Move share the 280-unit width. Explicit anchors, including the previous default saved by the player, survive scale changes and reloads.

#### Scenario: Complete verdict
- **WHEN** a sample verdict has a long reason, estimated price and earn-back line
- **THEN** all fields are legible without clipping; missing price or icon is handled without inventing a zero price

#### Scenario: Replacement
- **WHEN** another eligible real warning arrives
- **THEN** the current visual is replaced without duplicate sound or presentation paths

#### Scenario: Tier content
- **WHEN** a skipped rank is displayed
- **THEN** the currently selected revision’s true reason is shown without adding a data-source label
