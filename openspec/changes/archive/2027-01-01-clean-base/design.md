## Context

Toasts go through the shared notices of LibThatThat. The library limits the sound of a notice by what every addon sends, and it can refuse a notice.

## Decisions

- **The addon plays its own sound.** A notice carries no sound. One timestamp covers all purchases, and only a sound that played sets it. The library limit could drop the warning sound after a silent notice of another addon.
- **Chat is the last resort.** When neither the question nor the toast can show, one chat line gives the warning, also with the chat record off.
- **Drop the saved style on raw data.** `Settings.DropStyle` runs before AceDB. It keeps `styleMarked`, so an earlier version installed again does not classify the profile.
- **The report is an allowlist.** The summary prints known keys only. A text value prints only when it is one plain word. The details keep the full recording for a hard bug.
- **One window, one check box.** Three layouts were compared for the report (check box, two tabs, footer button) and three for the Notices tab (one form, form with a preview, two columns). The check box won: one text, and the player sees what is added. The Notices tab keeps one form, which the shared controls already draw.
- **Computed skips count in full.** The owner decided that the computed review is proven. It is reviewed again only when the spell data changes, and only for a class that no guide covers. A softer wording comes only from a guide.

## Non-Goals

- The stamp of the CheckThat integration (#129).
- New guide sources for specs that no guide covers.

## Risks

- The computed reasons can read oddly for large percentages (#178).
