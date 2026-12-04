## Why

On the Profiles page, Reset profile and Copy from change the debug recording settings but not the log, so the Debug page can show recording off while the log still records. A bar (`|`) in a profile name is read as a color code in chat and on the settings pages. (Issue #105.)

## What Changes

- Debug recording and item recording stay as they are when a profile is reset or copied over, as they do at a switch. The log records the reset or the copy.
- The flags kept for a switch are used once, so a later database reset does not bring them back.
- A bar in a profile name shows as typed in chat, on the settings pages (with the lists of the Profiles page) and in the debug report.

## Capabilities

### Modified Capabilities
- `debug-tools`: recording stays on when the profile changes.
- `checkthat-integration`: profile names in chat and on the settings pages.

## Impact

- `Core/Addon.lua`, `Model/TestSettings.lua`, `Options/Options.lua`, tests, README, `docs/contracts.md`, `docs/test-plan.md`. No saved data changes.
