# Don't Do That

![Don't Do That — Save Your Gold for Your Mount](docs/images/banner.png)

**Your trainer wants your gold. Your mount needs it more.**

Don't Do That is a World of Warcraft addon for **Classic Era** and **WoW Forever** that helps you keep your gold while leveling, so you can buy your **level 40** and **level 60** mounts on time. It covers all nine classes, knows your spec, and watches the places where leveling gold quietly disappears: class trainers, vendors, the auction house, bank and stable slots, COD mail, talent resets, and new professions.

## Quick start

1. Install **Don't Do That** from **CurseForge** or **Wago** with your addon manager (or [install manually](#install)).
2. Launch the game or type `/reload`.
3. Visit your class trainer and look for the colored **(i)** marks next to spells you can wait on.
4. Type `/ddt` anytime to open settings, or `/ddt demo` for a quick 40-second tour of warnings (nothing is bought).

## Built to stay out of your way

Nobody wants an addon that nags them or locks their buttons. Don't Do That is designed to be helpful, not bossy:

- **It only asks — it never blocks.** You can always click **Buy anyway** on any warning.
- **You choose how strict it is.** Use **Mark only** for quiet trainer icons with zero popups, **Ask before buying** (default, red spells only), or **Ask about everything**.
- **One-click Always Allow.** Tired of being asked about water, ammo, or a favorite consumable? Click **Always Allow** once and the addon buys it and never asks about that item again on this character.
- **Auto-retires at your mount.** Once you buy the mount you chose to stop at (level 40 or level 60), every warning turns off automatically.

## Pick your setup

- **Fresh server, first character, or Self-Found:** Keep the defaults (stop at level 60, ask before buying) so every silver goes toward riding and your mounts.
- **Leveling an alt funded by a main:** Create a second profile on the **Profiles** page set to **Mark only** (or stop at level 40) so you still see which trainer ranks are traps without extra popups.
- **New or returning to Classic:** Turn on the **Recommended** filter in the trainer's Filters menu to declutter the spell list, and hover **(i)** marks to learn *why* a rank isn't worth the gold yet.

## What it does

The addon runs from level 1 until you buy the mount you chose to stop at (default: **level 60**, or switch to **level 40** on Home). Every piece can be toggled independently.

### At the trainer

![Skip spells you don't need yet](docs/images/feature-trainer.png)

- **Marks spells you can skip.** A colored **(i)** shows next to skippable ranks. Hover over it to see why and what it costs, or click it to keep the explanation open:
  - **Red — Save your gold:** You don't need this spell or rank until later.
  - **Gold — Not worth buying yet:** This rank gives too little for its price.
  - **Blue — Optional:** Situational utility you can easily level without.
- **Asks "Buy anyway?"** before you train a red-marked spell, showing roughly how long it takes to earn that gold back and how much you'll have left for your mount. You can also opt in to questions for gold and blue spells, or switch to marks only.
- **Knows your class and spec.** Advice adapts to your talents automatically, or you can choose a spec. It also accounts for **Warlock demon grimoires** and leaves **Hunter Beast Training** (training points) untouched.
- **Recommended trainer filter.** Use the trainer's **Filters** menu to hide skippable spells (on WoW Forever, the filter dims those rows instead of hiding them).

### At vendors, the auction house, and other gold sinks

![Pause before you overspend](docs/images/feature-guard.png)

- **Smart shopping guard.** Warns before impulse buys while leveling across 13 item categories: armor, weapons, vanity items, bags, recipes, potions, gems and enchants, food, trade goods, ammo, class reagents, mounts, and other items.
  - For each category, choose whether to watch **vendors**, the **auction house**, **both**, or **nowhere**.
  - Defaults: armor, weapons, and vanity items are watched at both; other categories (except mounts) are watched at the auction house only; purchases under **1 silver** are ignored (configurable).
  - Click **Always Allow** on any item question to buy it and stop being asked about that item on this character (at both vendors and the auction house). Allowed items aren't counted as spent or turned down in your savings. Remove them anytime under **What to watch > Shopping**.
- **Other gold traps.** Also warns before you pay for:
  - Bank slots and Hunter stable slots
  - COD mail
  - Talent resets and Hunter pet skill resets
  - Your first lesson in a new non-gathering profession

  For COD mail and talent/pet resets, Blizzard's own confirmation dialog stays on screen with Don't Do That's warning added to it and a warning sound — no toast or banner covers it. Each guard (except the first profession lesson) can be toggled under **What to watch > Other** (Hunter-only switches show only for Hunters).

### Warnings you can see and hear

- **Toast or classic Warning banner.** Choose **Toast** (default for new installs — a compact, movable, resizable box near the top of the screen) or **Warning** (the large center-screen banner; existing upgraders keep Warning until they switch).
- **Sound + chat recap.** Choose your warning sound, volume channel, and per-item cooldown (default **3 seconds**). Every warning also prints a single line to chat (toggleable) so you can check it later.
- **No double-nagging.** When a "Buy anyway?" question appears, the question *is* the warning — no extra toast or banner pops up behind it.
- **Mount-fund reminder.** If a purchase would leave you short of your next mount, the question tells you directly — for example: *"After this you'll have 61g of the 100g for your level 40 mount."*
- **Pinned explanations.** Click any **(i)** mark to pin its explanation in a black, wrapped box with its own opacity and scale. Close it with its button or `Escape` (sample explanations from previews or `/ddt demo` close automatically or with their button, not `Escape`).

### Track your mount fund and savings

![Watch your mount fund grow](docs/images/feature-progress.png)

The **Progress** page totals the gold you kept by waiting and tracks how close you are to your mounts:

- **Class- and discount-aware goals.** On Classic Era, standard goals are **100g** at 40 (20g riding + 80g mount) and **1,000g** at 60. **Paladins** and **Warlocks** automatically get their class-mount goals: at 60, the quest fees of the Charger (**350g**) or Dreadsteed (**406g**), without the quest materials. **Honored** reputation with your home city (for Skyborne, the High Order or the Windshapers) lowers the standard goals by 10%, and **PvP rank 3** on Classic Era takes off another 10%. Progress shows your active discounts.
- **Honest savings tally:**
  - **Kept so far** counts only spells your character can actually train (excluding other races' spells, spell effects, talent-granted first ranks, and optional blue spells) so it matches **Projected savings**.
  - **Spent on things the addon marked** increases only when your gold actually leaves your bags within 5 seconds of a purchase (failed buys and auction bids don't count; buyouts and post-warning buys do).
  - Buying (or marking) your final mount preserves your final tally instead of wiping it.

### Works in any game language

Spells, talents, professions, trainers, and items are all matched by **game ID**, never by English text — so every warning and trainer mark works on clients in any language, using your client's own spell names. The addon's own menus and messages are in English, and community translations are easy to add (see [docs/localization.md](docs/localization.md)).

## How the advice is built

Spell advice combines three sources:

- **Expert leveling guides.** Follows the **Wowhead** and **Method** leveling guides (spec by spec) wherever they recommend which ranks to train or skip.
- **Game spell data.** Where a guide doesn't comment on a rank, the addon compares its trainer price against the actual power gain and how long you stay at that level.
- **Common leveling specs.** Determines which spells belong to your spec's core rotation versus situational or off-spec utility.

Skip lists use numbered revisions:

- **Revision 3 (default):** Follows the WoW Forever leveling guides from Wowhead and Method, spec by spec.
- **Revision 2:** Built from the Wowhead Classic leveling guides and game spell data.
- **Revision 1:** The original skip list.

Switch revisions anytime with `/ddt revision <1|2|3>` or on **Advanced > Tuning**. The addon never overrides a spell toggle you changed yourself.

## Install

Install **Don't Do That** from **CurseForge** or **Wago** using your addon manager.

To install manually:

1. Copy the `DontDoThat` folder into your AddOns directory:
   - **Classic Era:** `World of Warcraft/_classic_era_/Interface/AddOns/`
   - **WoW Forever:** `World of Warcraft/_classic_beta_/Interface/AddOns/`
2. Launch the game or type `/reload`.

## Settings

Type `/ddt` to open settings at **Home**, or go to **Options > AddOns > Don't Do That**. The addon also displays its own icon in the character-select AddOns list.

- **Home:** Turn the addon on or off, choose your warning strictness (Mark only, Ask before buying, Ask about everything), choose whether to stop at your level 40 or level 60 mount, toggle the on-screen message, or reset all settings (resetting also clears this character's Always Allow list, except while test settings are active).
- **What to watch:** Toggle Spells, Professions, and Shopping, pick where each item category is watched (vendors, AH, both, or off), set the minimum price, toggle bank/stable/COD/reset guards, and manage **Always allowed on this character** (with a **Remove** button per item).
- **Progress:** View your mount goals, discounts, projected savings, and tally. Mark mounts you already own (stored per character), or click **Start the count over** to clear recorded trainer prices, declined/bought items, and reset counts (spellbook totals recalculate automatically).
- **Appearance:** Three tabs:
  - **Warnings:** Pick Toast or Warning, preview it, adjust toast background opacity, text/icon opacity, and scale, **Move** the toast (**Done** saves, **Cancel** or `Escape` reverts without closing settings, scale changes keep its position), reset its position, and toggle the chat line.
  - **Explanations:** Adjust opacity and scale for pinned explanations, with a preview.
  - **Sound:** Choose the warning sound, volume channel, test sound button, and per-item cooldown. Turning sound off also turns off the on-screen message (chat lines and questions stay).
- **Advanced:** Fine-grained **Tuning** (per-tier prompts, stop level, skip revision), **Classes** (browse and toggle every spell per class — each switch covers all ranks of that spell; in Blizzard's Options window, an **Open classes** button opens the standalone window), and **Debug**.
- **About:** Quick reference for mark colors, how to use the addon, and common commands.
- **Profiles:** Choose, create, copy, reset, or delete profiles so characters can share settings or keep their own. Your tally, mount marks, and Always Allow items always stay per character. (Locked while test settings are active.)

## Commands

| Command | What it does |
|---|---|
| `/ddt` | Opens settings at Home. |
| `/ddt settings [page]` | Opens a page: `watch`, `progress`, `appearance`, `warnings`, `explanations`, `sound`, `advanced`, `classes`, `debug`, `about`, or `profiles`. |
| `/ddt demo` | Runs a 40-second guided tour of sample warnings, marks, tooltip, explanation, and question. Buys nothing. |
| `/ddt preview [name]` | Shows one sample: `toast`, `warning`, `mark`, `tooltip`, `explanation`, or `prompt` (omit name to list them). |
| `/ddt revision [1\|2\|3]` | Shows or changes the skip list revision. |
| `/ddt status [topic]` | Prints current settings (`nudge`, `warnings`, `explanations`, `sound`). |
| `/ddt help [topic]` | Lists commands (`appearance`, `rules`, `diagnostics`). |
| `/ddt version` | Shows the addon version and game build. |
| `/ddt debug on` / `off` | Starts or stops debug recording. |
| `/ddt log` | Opens the copyable debug report (`Escape` closes it; prints to chat if the window can't open). `/ddt export` does the same. |
| `/ddt log clear` | Prompts, then clears the debug recording (`/ddt clear` clears immediately). |

<details>
<summary>Power-user, tester, and developer commands</summary>

- `/ddt get` — lists all setting keys.
- `/ddt get <key>` — shows one setting.
- `/ddt set <key> <value>` — updates one setting immediately (invalid values are rejected without changing anything).
  - Keys: `enabled`, `nudge` (`mark`, `ask`, `everything`), `watch.spells`, `watch.professions`, `watch.shopping`, `alerts`, `appearance.message`, `appearance.warning-style` (`toast`, `warning`), `appearance.chat`, `appearance.toast.background-opacity`, `appearance.toast.text-opacity`, `appearance.toast.scale`, `appearance.explanation.background-opacity`, `appearance.explanation.text-opacity`, `appearance.explanation.scale`, `alert.cooldown`, `alert.channel`.
  - Switches take `on` or `off`; opacity is `0–100`; scale is `50–200`; `alert.cooldown` is `1–30`.
- `/ddt test` — shows a single sample warning and question (buys nothing). If both "Ask before buying" and sound are off, notes that only the chat line would show.
- `/ddt testsettings on` / `off` — for CheckThat testers; switches to a temporary default-settings profile without touching your own profile. See [docs/test-plan.md](docs/test-plan.md#test-settings).
- `/ddt probe` and `/ddt trainerids [hover]` — developer diagnostics.

</details>

## Good to know

### Spells and classes
- Every spell rule and advice tier can be turned off individually under **Advanced > Classes** or **Tuning**.
- Revision 3 covers most specs via Wowhead and Method WoW Forever guides; specs without a guide statement fall back to Revision 2 (Wowhead Classic guides + spell-data cost/benefit review).
- Beast Training (pet abilities that cost training points) is never marked or questioned; the Pet Trainer NPC is checked.
- Talent choices aren't judged — only the gold cost of resetting talents is flagged. On WoW Forever, your spec is read directly from your talent trees.
- In v0.14.0, Holy Shock (Paladin) and Shadow Word: Death (Priest) moved to updated spell IDs; any existing toggles migrate automatically on login.

### Characters and profiles
- Profiles can be shared across characters or set per character on the **Profiles** page. Your savings tally, marked mounts, asked professions, and Always Allow list are always stored per character.
- Chat names your active profile at login and whenever you switch profiles.
- Debug recording stays as it is when you switch, reset, or copy a profile. It turns off at your next login.

### Warnings and purchases
- Toasts are non-interactive (no buttons); "Buy anyway?" questions are never replaced by a toast.
- **Reset all settings** resets the message style to **Toast** (even for upgraders who kept Warning). The Warning style has no position/opacity sliders, though your Toast settings are preserved if you switch back.
- You can't move the toast in combat; entering combat while moving cancels the move and restores its previous spot.
- Right-clicking a vendor stack checks the full stack price; splitting a stack checks the split amount.
- If a vendor or auction list changes while a question is open (e.g., sorting, searching, or paging), clicking **Buy anyway** buys nothing — reopen the question for the item you want. On Classic Era trainers, **Buy anyway** still trains the exact spell named in the question even if you click another row.
- If the game has no free popup slot for a question, the purchase proceeds and isn't counted as declined.
- **Always Allow** applies at any price at both vendors and the auction house, and matches by item ID (so random-suffix gear like *"of the Bear"* shares one ID). Items can only be added to Always Allow from a "Buy anyway?" question (so not while "Ask before buying" is off), though they can always be removed from settings.

### WoW Forever specifics
- Trainer questions are triggered via an overlay on top of the Train button. Using a keyboard shortcut instead of clicking plays the sound and message without pausing the purchase.
- The **Recommended** trainer filter dims skippable rows rather than hiding them.

## Problems?

1. Type `/ddt debug on`.
2. Repeat the action that went wrong.
3. Type `/ddt log` (or **Advanced > Debug > Show debug report**).
4. Press `Ctrl+A`, then `Ctrl+C`, and paste the report into a bug report along with a short description and your client (**Classic Era** or **WoW Forever**).
5. Type `/ddt debug off` to stop recording.

The debug report includes your addon version, every setting (including defaults), gold tally, recent vendor/auction decisions, event log, active profile, test-settings and CheckThat status, saved-data version history, and loaded libraries/APIs. Review the report before sharing it.

## For developers and testers

- Contributing guide and coding rules: [CONTRIBUTING.md](CONTRIBUTING.md)
- In-game test plans and CheckThat test settings: [docs/test-plan.md](docs/test-plan.md)
- Skip list generation: [tools/skip-revision/README.md](tools/skip-revision/README.md)

```sh
make test     # Lua unit tests + skip-revision tests (+ ct tests if CheckThat is installed)
make check    # TOC, embed, and version checks
```

## License and data

MIT — see [LICENSE](LICENSE). Bundled Ace3 libraries keep their own license (`DontDoThat/Libs/LICENSE-Ace3.txt`). Spell and price data comes from Wowhead and Method leveling guides, trainer lists, and wago.tools game tables.
