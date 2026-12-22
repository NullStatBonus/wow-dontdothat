## Context

The settings window currently reuses the login sentence for its subtitle. The login message has a separate purpose in chat.

## Goals / Non-Goals

Show a short, localized profile label on every settings page. Keep existing chat, profile storage and temporary profile controls.

## Decisions

Read the current AceDB profile when the window refreshes. Reuse the existing pipe escaping helper exactly once. Show a distinct temporary label for test settings.

## Risks / Trade-offs

A stale caption could identify the wrong profile. Exercise the active window while switching into and out of test settings.

Use one sound picker. Silent maps to the saved audio switch without losing the cue. Migrate only the active or copied profile before use and retain a per-profile marker across default stripping. Show a visual sample through the existing demo path. Warnings owns the delay for chat, sound and visuals. Reset wording follows the current profile and identifies protected test data.
