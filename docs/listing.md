# Store listing

This page has the text and field values for the CurseForge and Wago projects. Both TOC files already have the project IDs (`## X-Curse-Project-ID`, `## X-Wago-ID`). To release, see [publishing.md](publishing.md). The category names and field limits below come from memory of the site forms. Check them when you fill in the forms. If a name is different, choose the closest match.

## Fields

| Field | Value |
|---|---|
| Project name | Don't Do That |
| Slug / URL name | dont-do-that (use whatever is free) |
| Summary (one line, keep under 250 characters) | Save your gold for your level 40 & 60 mounts. Marks skippable trainer spells, guards vendor & AH impulse buys, and tracks your mount fund. All 9 classes, Classic Era & WoW Forever. |
| Main category | Auction & Economy |
| Additional categories | Quests & Leveling, Miscellaneous |
| Game versions | CurseForge calls Classic Era **Classic**: tick Classic (1.15.x) and Forever (1.60.x). The packager reads `## Interface` from each TOC: 11509 for `DontDoThat_Vanilla.toc`, 16001 for `DontDoThat_Camelot.toc`. |
| License | MIT |
| Source code URL | `https://github.com/NullStatBonus/wow-dontdothat` |
| Issues URL | `https://github.com/NullStatBonus/wow-dontdothat/issues` |
| Relations | None. The Ace3 libraries are bundled. |
| Tags | gold, saving, mount, mount gold, leveling, trainer, class trainer, spells, spell ranks, talents, auction house, vendor, budget, quality of life, fresh, hardcore, self-found, classic, forever |
| Release type | Release (use Beta for pre-release tags) |
| Changelog | Taken from `CHANGELOG.md` by the packager; nothing to type. |
| Donations | none |

## Description

Paste this into the description box (CurseForge and Wago both take Markdown or HTML; use the Markdown editor if offered). Image links point to `main` on GitHub so they render inline on CurseForge and Wago once merged; you can also upload the files from `docs/images/` (and any live in-game screenshots) to the project's Images/Gallery tab.

---

![Don't Do That — Save Your Gold for Your Mount](https://raw.githubusercontent.com/NullStatBonus/wow-dontdothat/main/docs/images/banner.png)

**Your trainer wants your gold. Your mount needs it more.**

Don't Do That is the leveling addon that helps you keep your gold for your **level 40** and **level 60** mounts. It works on **Classic Era** and **WoW Forever**, for all nine classes, in any game client language.

### What it does

![Skip Spells You Don't Need Yet](https://raw.githubusercontent.com/NullStatBonus/wow-dontdothat/main/docs/images/feature-trainer.png)

- **Skip spells you don't need yet.** Color-coded **(i)** marks appear right in your class trainer window. Hover to see *why* and how much gold you keep (or click to pin the explanation):
  - **Red — Save your gold:** Wait until after your mount.
  - **Gold — Not worth buying yet:** Too little upgrade for the price.
  - **Blue — Optional:** Situational utility you can level without.
- **Recommended trainer filter.** Hide (or dim on Forever) every spell the addon marks as skippable right from the trainer's Filters menu.
- **Find a spell by name or reason.** Check which ranks can wait and change warnings directly in the list.
- **Class- and spec-aware advice.** Follows the **Wowhead** and **Method** leveling guides (spec by spec) plus game spell data. Understands **Paladin & Warlock** class mounts, **Warlock demon grimoires**, and leaves **Hunter Beast Training** untouched.

![Pause Before You Overspend](https://raw.githubusercontent.com/NullStatBonus/wow-dontdothat/main/docs/images/feature-guard.png)

- **Pause before you overspend.** Before you buy a marked spell or an unnecessary vendor/AH item, the addon asks **"Buy anyway?"** — showing roughly how long it takes to earn that gold back and how much you'll have left for your mount.
- **Guards every leveling gold trap.** Watches vendors and the auction house across 13 item categories (gear, bags, potions, recipes, reagents, and more), plus bank slots, Hunter stable slots, COD mail, talent and pet resets, and your first lesson in a new non-gathering profession. The addon checks the slot price again before it buys.
- **Custom alerts & profiles.** Choose a compact, movable **Toast** or the classic center-screen **Warning**, preview a spell, set sound and chat independently, and switch between shared and personal settings in **Profiles**. The settings window shows your active profile. Your mount progress stays with each character.

![Watch Your Mount Fund Grow](https://raw.githubusercontent.com/NullStatBonus/wow-dontdothat/main/docs/images/feature-progress.png)

- **Watch your mount fund grow.** The **Progress** page tracks the gold you kept by waiting, your projected savings, and your Honored reputation / PvP rank 3 mount discounts.

### Built to stay out of your way

Open settings from chat or the game menu. Use the coin arrows to set a minimum purchase total. Check your mount fund and choose a warning level on Home. Preview warnings, pick a background color, and move the toast. Its default position leaves room for KeepThat and Closest Vendor notices. Review the cost and reason before you confirm a purchase. Open **Advanced** to switch between **Tuning**, **Classes** and **Debug**.

- **You choose whether to buy.** If a required question cannot open, try the purchase again to review it.
- **Pick your strictness:** Switch to **Mark only** (no popups, just trainer icons) for funded alts, or keep **Ask before buying** for fresh / Self-Found characters.
- **Buy once** approves this offer. Choose **Review exception → Always Allow** to buy now and allow this item on this character. The addon asks again above twice the last approved unit price.
- **Auto-retires:** Every warning turns off automatically once you buy your level 40 or level 60 mount.

**Start:** Type `/ddt` to open settings, `/ddt demo` for a 40-second tour of sample warnings (nothing is bought), or `/ddt help` for all commands.

**Problems?** Type `/ddt debug on`, repeat what went wrong, then type `/ddt log`. Scroll through the report before you copy it. Share it with your client (**Classic Era** or **WoW Forever**).

Free and open source (MIT). Bundled Ace3 libraries keep their own license.

---

## Store graphics & screenshots

### Ready-to-upload promotional graphics (`docs/images/`)

1. **Hero banner** (`docs/images/banner.png`) — `https://raw.githubusercontent.com/NullStatBonus/wow-dontdothat/main/docs/images/banner.png`
2. **Trainer marks & tooltips** (`docs/images/feature-trainer.png`) — `https://raw.githubusercontent.com/NullStatBonus/wow-dontdothat/main/docs/images/feature-trainer.png`
3. **Purchase guard & mount fund** (`docs/images/feature-guard.png`) — `https://raw.githubusercontent.com/NullStatBonus/wow-dontdothat/main/docs/images/feature-guard.png`
4. **Progress & mount tracker** (`docs/images/feature-progress.png`) — `https://raw.githubusercontent.com/NullStatBonus/wow-dontdothat/main/docs/images/feature-progress.png`

### Live in-game screenshots to capture alongside them

1. A trainer window with red, gold, and blue **(i)** marks and a tooltip open on one.
2. The "Buy anyway?" question with the earn-back time and mount fund line (`/ddt test`).
3. The toast after trying to buy a flagged item (and, if wanted, the large Warning message).
4. The Progress page with savings tallied.
5. The Home page under Options > AddOns, and the Appearance > Warnings tab.
6. The Recommended filter in the trainer's Filters menu.

Use 1920x1080 or larger, UI scale unchanged, with the chat frame showing nothing private.

## Before each release

1. Check the Game versions row still matches the `## Interface` values in both TOCs.
2. Skim the description against `README.md`; update both if the features changed.
3. Check the AddOns list shows the addon icon (`DontDoThat/Media/icon.tga`).
