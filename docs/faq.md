# Don't Do That — FAQ & Troubleshooting

![Don't Do That — Save Your Gold for Your Mount](images/banner.png)

**[Overview](../README.md)** · **[Settings & Setup](settings.md)** · **[Commands](commands.md)** · **FAQ & Troubleshooting** · **[Changelog](../CHANGELOG.md)**

---

## Spells, classes, and languages

- **Works in any game language.** Spells, talents, professions, trainers, and items are matched by **game ID**, never by English text — so every warning and trainer mark works on clients in any language, using your client's own spell names. The addon's own menus and messages are in English, and community translations are easy to add (see [localization.md](localization.md)).
- **Why does a spell appear twice?** A spell can be worth buying while some ranks can wait. Under **Advanced > Classes**, open **Details** for the reasons. The warning switch applies to every rank of that spell for that class. If a group is off, check **Class rules**. **Advanced > Tuning** controls the advice tiers.
- **Guide coverage.** Revision 4 follows the Wowhead and Method WoW Forever guides for most specs. A spec without a guide statement uses Revision 2 (Wowhead Classic guides and a review of the spell data).
- **Hunter Beast Training & Warlock grimoires.** Beast Training (pet abilities that cost training points) is never marked or questioned; the Pet Trainer NPC is checked. Warlock demon grimoires are accounted for automatically.
- **Talents.** Talent choices aren't judged — only the gold cost of resetting talents is flagged. On WoW Forever, your spec is read directly from your talent trees.
- **v0.14.0 spell-ID migration.** Holy Shock (Paladin) and Shadow Word: Death (Priest) moved to updated spell IDs in v0.14.0; any existing toggles migrate automatically on login.

## Warnings, purchases, and Always Allow

- **No double-nagging.** When a "Buy anyway?" question appears, the question *is* the warning — no extra toast pops up behind it. For COD mail and talent/pet resets, Blizzard's own confirmation dialog stays on screen with Don't Do That's warning added to it and a warning sound — no toast covers it.
- **Toasts are non-interactive.** Toasts have no buttons; "Buy anyway?" questions are never replaced by a toast.
- **Pinned explanations.** Click any **(i)** mark to pin its explanation in a wrapped box with its own size and opacity. Close it with its button or `Escape` (sample explanations from previews or `/ddt demo` close automatically or with their button, not `Escape`).
- **Silent after updating?** If the old warning sound switch was off, messages also stay off. Turn them on in **Home** and keep **Silent** under **Appearance → Sound**.
- **Cannot reset settings?** If the active profile is unknown or test settings do not match it, the reset is blocked. Restore your settings or reload the interface.
- **The large center-screen warning is gone.** Every warning is a toast now. To make it larger, turn on **Show in its own group** in **Appearance → Notices** and raise the size.
- **You hear one sound for several purchases.** The warning sound plays once in the time set by the cooldown, for all purchases together. Each purchase still gets its own toast and chat line.
- **Resetting settings resets the look of toasts.** **Reset all settings** clears the look of Don't Do That's own toast group and the Settings theme. It keeps the toast's place and the look of all notices.
- **Moving or resizing the toast.** Use **Appearance → Notices**. To change Don't Do That alone, turn on **Show in its own group** first.
- **The toast overlaps a notice from another addon.** Addons that do not support shared notices yet still place their own. Move the shared stack, or move the other addon's notice.
- **No toast appears.** Check that Don't Do That is not muted in **Appearance → Notices**. If a toast cannot be shown, the warning goes to chat.
- **Incomplete auction prices.** If the auction house shows too few units to price the full stack, only the game handles the purchase. Check the game's total. The addon skips its warning and saves no price or tally for that stack.
- **Vendor stacks.** Right-clicking a vendor stack checks the full stack price; splitting a stack checks the split amount.
- **List changes while a question is open.** If a vendor or auction list changes while a question is open (for example, sorting, searching, or paging), clicking **Buy once** or **Accept** buys nothing — reopen the question for the item you want. On Classic Era trainers, **Buy anyway** still trains the exact spell named in the question even if you click another row.
- **Bank and stable slots.** If the addon cannot read the price, the game asks you to confirm. If the price changes while the addon’s question is open, no purchase goes through. Ask for the slot again to see the new price.
- **A question cannot open.** If you require approval, the addon holds the purchase without counting a saving. Finish any open question and start the purchase again. Check the current offer before you confirm. Warning-only settings still let the purchase proceed.
- **The game refuses a purchase.** If the game blocks a purchase after you approve it, the addon stops asking until you reload and only warns you. Start the purchase again.
- **How Always Allow works:**
  - Choose it at a vendor or add the item in settings. The auction house question has only **Accept** and **Cancel**, because WoW Forever blocks auction purchases from an addon's own window.
  - Applies at both vendors and the auction house, until the price jumps: the addon remembers the price of one unit and asks again when a later purchase costs **more than twice** that. At a vendor, choose **Buy once** for this offer or **Review exception → Always Allow** to buy and remember your choice on this character. Only a matching payment updates the price.
  - Items with no remembered price (allowed before version 1.1.0, or added in settings) stay allowed at any price until the addon sees payment.
  - The addon waits up to five seconds for a matching gold decrease. A failed purchase keeps your choice and any previous price. Bids do not set a price. The game gives no item ID with a balance change, so simultaneous purchases can delay a price update or make an unrelated payment look like a match.
  - You can allow an item for **24 hours** instead of always. The time keeps running while you're logged out. Choosing **Always Allow** on a price question allows the item always.
  - Matches by **item ID** (so random-suffix gear like *"of the Bear"* shares one ID).
  - Allowed items aren't counted as spent or turned down in your savings tally, unless the price jumped and the addon warned you again.
  - You can also add or remove items under **What to watch > Shopping**, even while "Ask before buying" is off. An item added by its ID may show the number until the game has loaded its name.

## Savings tally and profiles

- **Kept so far** counts only spells your character can actually train (excluding other races' spells, spell effects, talent-granted first ranks, and optional blue spells) so it matches **Projected savings**.
- **Spent on things the addon marked** increases only when your gold actually leaves your bags within 5 seconds of a purchase (failed buys and auction bids don't count; buyouts and post-warning buys do).
- **Final tally is preserved.** Buying (or marking) your final mount preserves your final tally instead of wiping it.
- **Per-character data.** Profiles can be shared across characters or set per character on the **Profiles** page. Your savings tally, marked mounts, asked professions, and Always Allow list are always stored per character.
- **Active profile notice.** Chat names your active profile at login and whenever you switch profiles.
- **Debug recording.** It stays as it is when you switch, reset, or copy a profile. It turns off at your next login.

## WoW Forever specifics

- **Keyboard shortcuts at trainers.** Trainer questions are triggered via an overlay on top of the Train button. Using a keyboard shortcut instead of clicking plays the sound and message without pausing the purchase.
- **Recommended trainer filter.** The **Recommended** filter dims skippable rows rather than hiding them.

If a second purchase needs a decision, answer the first question and try again. If the vendor changes the offer, check the new total before you retry.

At high text scales on short screens, a long warning can reach the notices above it. Use **Move** on **Appearance > Notices** or choose a smaller **Size**. Reset position keeps the other appearance settings.

## Settings window

If `/ddt` opens the old tree, check the version in the AddOns list for the client you launched. Home shows your mount progress and three warning choices. If **Profiles** is unavailable, reinstall the complete addon folder and reload. During a test, select **Home → Restore my settings** to unlock Profiles. If a page fails to load, select **Retry**. If the window cannot open, check that the addon folder includes its bundled libraries.

## Reporting a problem

1. Type `/ddt debug on`.
2. Repeat the action that went wrong.
3. Type `/ddt log` (or **Advanced > Debug > Show debug report**).
4. Press `Ctrl+A`, then `Ctrl+C`, and paste the report into a [GitHub issue](https://github.com/NullStatBonus/wow-dontdothat/issues) along with a short description and your client (**Classic Era** or **WoW Forever**).
5. Type `/ddt debug off` to stop recording.

The report opens as a short summary. For a problem that you can repeat, turn on **Include recorded details** before you copy it. The window shows exactly what you copy.

The summary has the addon and client versions, every setting, the recording state, the number of recorded events, the notices, test-settings and CheckThat status, and the library versions. The details add your savings, allowed items, recent vendor and auction decisions, the event log and what the game offers the addon. The report removes the names of your characters, realms and profiles. Read the details before you share them.
