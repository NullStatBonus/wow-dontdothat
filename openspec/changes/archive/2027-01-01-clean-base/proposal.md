## Why

Two warning looks doubled the work of every later change, and a shared notice of another addon could silence the warning sound. The debug report held more than support needs, and the skip list missed advice that the guides give in lists.

## What Changes

- Show every warning as a toast. Remove the centered warning, its setting and its migration. (#159)
- Play the warning sound from the addon itself, at most once in the cooldown time for all purchases. (#160)
- Draw the purchase question and the report in the theme that the player chose. (#135)
- Open the debug report as a short summary without private data. The player can add the recorded details. (#127)
- Add skip list revision 4 from the guides as they read now. Computed skips keep their full weight. (#161, #83)
- Test a trainer price that changes before the purchase, and the sound next to another addon's notice. (#143)
- Run the skip list tests isolated from the folder they are in, so they pass on Linux. (#145)

## Capabilities

### Modified Capabilities

- `warning-presentation`
- `warning-alerts`
- `visual-preview`
- `slash-interface`
- `addon-settings`
- `settings-interaction`
- `item-purchase-warnings`
- `shared-presentation`
- `debug-tools`
- `rank-skip-revisions`

## Impact

Alerts, toasts, questions, the report window, settings pages, slash keys, the skip data and its build tools. The saved key `alert.style` goes away. No other saved data changes.
