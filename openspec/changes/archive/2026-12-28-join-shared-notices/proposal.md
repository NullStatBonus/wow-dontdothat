## Why

Each addon draws its own toast, so the toasts of several addons can cover each other. LibThatThat 1.0.21 puts the notices of every joined addon in one stack.

## What Changes

- Embed LibThatThat 1.0.21 in place of 1.0.20.
- Send the warning toast as a shared notice. The title has the name and the advice. The detail has the price and the earn-back time.
- Keep a moved toast in its place, once for each profile.
- Show the LibThatThat **Theme** and **Notices** tabs first on Appearance. They replace the Warnings tab and the toast's own look, Move and Reset controls.
- Carry over the old toast size, opacity and color with the place, once for each profile. Keep the `appearance.toast.*` keys, names and units.
- Give Settings a theme. New players start with Classic at 100%. Existing profiles keep black.
- Follow the LibThatThat commands standard: the same command list, replies, debug report and clear question as the other addons. No command deletes without a question.
- Follow the LibThatThat settings standard: the same names, order, sliders and buttons as the other addons.

## Capabilities

### Modified Capabilities

- `warning-presentation`
- `warning-alerts`
- `visual-preview`
- `shared-presentation`
- `addon-settings`
- `slash-interface`
- `debug-tools`

## Impact

The library embed, the toast, alert sound routing, the Warnings page, the slash keys and the debug report. The saved file gets `notices` and `sharedTheme` tables, and each profile gets `theme` and `look`. The old toast settings stay in the profile and are read once.
