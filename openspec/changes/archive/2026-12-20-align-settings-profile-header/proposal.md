## Why

The Settings header repeats the login announcement and adds a sentence about ownership. The other addons use a shorter profile label. This follows up #117.

## What Changes

- Show the active name after a localized profile label.
- Identify temporary test settings in the same header.
- Keep profile selection, chat announcements and saved settings unchanged.

## Capabilities

### Modified Capabilities
- `shared-presentation` — the Settings header identifies the current profile.

## Impact

The existing LibThatThat settings window reads its subtitle from the host. The change affects the caption and its regression tests.
