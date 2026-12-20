## Why

Don’t Do That draws settings, warnings and reports separately. Issue #117 asks for shared controls with the same purchase decisions and character data.

## What Changes

- Embed LibThatThat 1.0.15 and verify the loaded provider before each use.
- Move the settings tree, owned prompts, alerts, support copy and local messages to the shared presentation.
- Retain native protected actions and the three-choice item prompt.

## Capabilities

### Modified Capabilities
- `shared-presentation`, `settings-interaction`, `warning-presentation`, `visual-preview`, `debug-tools` and `checkthat-integration`.

## Impact

Target 1.2.0 on top of PR #120. Preserve saved profiles, effective settings, launcher routes and rollback. Review synthetic examples before changing addon visuals.
