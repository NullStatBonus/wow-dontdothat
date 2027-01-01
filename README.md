# Don't Do That

![Don't Do That — Save Your Gold for Your Mount](docs/images/banner.png)

**[Settings & Setup](docs/settings.md)** · **[Commands](docs/commands.md)** · **[FAQ & Troubleshooting](docs/faq.md)** · **[Changelog](CHANGELOG.md)**

---

**Your trainer wants your gold. Your mount needs it more.**

Don't Do That is a World of Warcraft addon for **Classic Era** and **WoW Forever** that helps you keep your gold while leveling so you can buy your **level 40** and **level 60** mounts on time. It covers all nine classes, knows your spec, works in any game client language, and watches the places where leveling gold quietly disappears.

## Install & quick start

1. Install **Don't Do That** from **CurseForge** or **Wago** with your addon manager.
2. Launch the game or type `/reload`.
3. Visit your class trainer and look for the **(i)** marks next to spells you can wait on.
4. Type `/ddt` to open the shared settings window, or `/ddt demo` for a 40-second tour of warnings (nothing is bought).

<details>
<summary>Manual installation</summary>

1. Copy the `DontDoThat` folder into your AddOns directory:
   - **Classic Era:** `World of Warcraft/_classic_era_/Interface/AddOns/`
   - **WoW Forever:** `World of Warcraft/_forever_/Interface/AddOns/`
2. Launch the game or type `/reload`.

</details>

## Built to stay out of your way

- **You choose whether to buy.** If a required question cannot open, try the purchase again to review it.
- **You choose how strict it is.** Use **Mark only** for quiet trainer icons with zero popups, **Ask before buying** *(default)*, or **Ask about everything**.
- At a vendor, **Buy once** approves this offer. Choose **Review exception → Always Allow** to buy now and allow this item on this character. The addon asks again above twice the last approved unit price.
- **Auto-retires at your mount.** Once you buy your chosen mount (level 40 or level 60), every warning turns off automatically.

## What it does

### At the trainer

![Skip spells you don't need yet](docs/images/feature-trainer.png)

- **Marks skippable ranks.** Hover an **(i)** mark to see why and what it costs, or click to pin it: **Red** (save your gold), **Gold** (not worth it yet), **Blue** (optional utility).
- **Class- and spec-aware.** Follows **Wowhead** and **Method** leveling guides plus game spell data, adapts to your talents, accounts for Warlock demon grimoires, and leaves Hunter Beast Training untouched.
- **Recommended filter.** Hide skippable spells right from the trainer's **Filters** menu (dims them on WoW Forever).

### At vendors, the auction house, and other gold sinks

![Pause before you overspend](docs/images/feature-guard.png)

- **Smart shopping guard.** Watches 13 item categories across vendors and the auction house (configurable per category; ignores purchases under 1 silver by default).
- **Other gold traps.** Warns before bank slots, Hunter stable slots, COD mail, talent and pet skill resets, and your first lesson in a new non-gathering profession.
- **Clear, customizable alerts.** A compact **toast** that stacks with other addons' notices shows the price and how long it takes to earn that gold back, with a sound and a chat recap. Questions also show how much you'll have left for your mount.

### Track your mount fund

![Watch your mount fund grow](docs/images/feature-progress.png)

- **Class- and discount-aware goals.** Tracks your level 40 and 60 mount goals (including Paladin Charger and Warlock Dreadsteed quest fees), plus Honored reputation and Classic Era PvP rank 3 discounts.
- **Honest savings tally.** Totals the gold you kept by waiting and your projected savings, and preserves your final tally after you buy your mount.

## Essential commands

| Command | What it does |
|---|---|
| `/ddt` | Opens settings at **Home**. |
| `/ddt demo` | Runs a 40-second guided tour of sample warnings (buys nothing). |
| `/ddt revision [1\|2\|3\|4]` | Shows or switches the spell skip list revision. |
| `/ddt help` | Lists available commands in chat. |
| `/ddt debug on` / `/ddt log` | Records, then opens a short report without your names for bug reports. |

See [docs/commands.md](docs/commands.md) for the full command list and `/ddt set` keys.

## Guides & help

- **[Settings & setup guide](docs/settings.md)** — Recommended setups (Fresh/Self-Found, funded alts, new players), every settings page, profiles, and how spell advice is built.
- **[All slash commands](docs/commands.md)** — Full command table, preview options, and `/ddt get`/`set` keys.
- **[FAQ, good to know & troubleshooting](docs/faq.md)** — Language support, edge cases, Always Allow & savings rules, WoW Forever notes, and how to report a problem.

## Contributing & license

Contributors and testers: see [CONTRIBUTING.md](CONTRIBUTING.md), [docs/test-plan.md](docs/test-plan.md), and [tools/skip-revision/README.md](tools/skip-revision/README.md) (`make test` and `make check`).

MIT — see [LICENSE](LICENSE). Bundled Ace3 libraries keep their own license (`DontDoThat/Libs/LICENSE-Ace3.txt`). Spell and price data comes from Wowhead and Method leveling guides, trainer lists, and wago.tools game tables.
