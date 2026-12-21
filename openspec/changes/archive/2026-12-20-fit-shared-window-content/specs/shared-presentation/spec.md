## ADDED Requirements

### Requirement: Shared window content
The settings window SHALL present the page title once in compact mode and retain the selected page on resize. The report text box SHALL fill the available height and use one scroll area for long reports.

#### Scenario: Compact navigation
- **WHEN** Advanced switches between the wide and compact layouts
- **THEN** the page stays open and the page menu replaces the heading in compact mode

#### Scenario: Report length
- **WHEN** the player resizes a short report or opens a longer report
- **THEN** the report retains its text and keyboard focus during resize and the player can scroll the whole report in one area
