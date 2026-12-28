## Decisions

- Save under the database root (`DontDoThatDB.notices`). It is account-wide and stays the same table for the whole session.
- Use the profile name as the scope. The temporary test profile is never migrated, so it leaves no mark.
- Send `high` for "Save your gold" and `normal` for the rest. Lower levels wait for the end of combat, and warnings do not wait today.
- The newest warning still replaces the one before it. The addon cancels its own notices before it sends.
- The notice plays the sound, so a muted addon is silent. If LibThatThat refuses a notice, the addon plays the sound and shows the large message.
- Keep the old toast for a library without `RegisterNotices`. The bundled copy always has it, so players do not reach this path.
- When the player changed any look value, give LibThatThat the whole old look and place, because a missing value comes from the look of all notices. Every toast joins the shared stack once. The old place and look wait there and return when the player turns on **Show in its own group**.
- `/ddt set appearance.toast.*` changes the look that shows now, as LibThatThat's guide says. Without an own group that is the look of all compatible addons.
- Reset all settings clears the addon's own toast look and theme. It never changes the look of all notices.
- The Settings window is built at login, and the theme object with it, so a shared theme arrives before Settings opens.
- Close buttons use the shared glyph when the library has `NewGlyph`. An older library refuses the style, so it keeps its own button.
- Leave the plus and minus of the trainer's category rows alone. They are the game's rows, redrawn with the game's own steps.
- With a library that lacks the shared tabs, the Notices tab shows the old toast's size and opacity.
- Leave the reason out of the toast. It does not fit in two lines. It stays in chat and in the (i) explanation at a trainer.

## Non-Goals

- Purchase questions, the sample question and the report window do not follow the theme. The pinned explanation takes theme colors but keeps its own background, size and opacity. NullStatBonus/wow-dontdothat#135 tracks that decision.
- The large center warning and the question before a purchase stay as they are.
- KeepThat and Closest Vendor still place their own toasts until they join. NullStatBonus/wow-dontdothat#122 tracks the overlap.
