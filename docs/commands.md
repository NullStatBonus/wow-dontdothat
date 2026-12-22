# Don't Do That — Commands

![Don't Do That — Save Your Gold for Your Mount](images/banner.png)

**[Overview](../README.md)** · **[Settings & Setup](settings.md)** · **Commands** · **[FAQ & Troubleshooting](faq.md)** · **[Changelog](../CHANGELOG.md)**

---

## Everyday commands

| Command | What it does |
|---|---|
| `/ddt` | Opens settings at **Home**. |
| `/ddt settings [page]` | Opens a specific page: `watch`, `progress`, `appearance`, `warnings`, `explanations`, `sound`, `advanced`, `classes`, `tuning`, `debug`, `about`, or `profiles`. `advanced` opens the **Tuning** tab. |
| `/ddt demo` | Runs a 40-second guided tour of sample warnings, marks, tooltip, explanation, and question. Buys nothing. |
| `/ddt preview [name]` | Shows one sample: `toast`, `warning`, `mark`, `tooltip`, `explanation`, or `prompt` (omit `name` to list them). |
| `/ddt revision [1\|2\|3]` | Shows or changes the skip list revision. |
| `/ddt status [topic]` | Prints current settings (`nudge`, `warnings`, `explanations`, `sound`). |
| `/ddt help [topic]` | Lists commands (`appearance`, `rules`, `diagnostics`). |
| `/ddt version` | Shows the addon version and game build. |

## Debug & bug-report commands

| Command | What it does |
|---|---|
| `/ddt debug on` / `off` | Starts or stops recording. Chat confirms your choice. Technical details stay in the log. |
| `/ddt log` | Opens a fresh copy of the debug report without profile names and closes it with `Escape`. If the window cannot open, chat gives retry instructions and keeps the report private. `/ddt export` does the same. |
| `/ddt log clear` | Asks once before clearing the recording. The item trace stays intact. `/ddt clear` clears the recording immediately. |

See [Reporting a problem](faq.md#reporting-a-problem) for step-by-step bug-report instructions.

## Settings keys (`/ddt get` & `/ddt set`)

Change or inspect settings directly from chat or macros:

- `/ddt get` — lists all setting keys.
- `/ddt get <key>` — shows one setting.
- `/ddt set <key> <value>` — updates one setting immediately (invalid values are rejected without changing anything).

| Key | Valid values | Default |
|---|---|---|
| `enabled` | `on` or `off` | `on` |
| `nudge` | `mark`, `ask`, `everything` | `ask` |
| `watch.spells`, `watch.professions`, `watch.shopping` | `on` or `off` | `on` |
| `alerts` | `on` restores the saved cue, `off` selects Silent. Only sound changes. | `on` |
| `appearance.message`, `appearance.chat` | `on` or `off` | `on` |
| `appearance.warning-style` | `toast`, `warning` | `toast` |
| `appearance.toast.background-opacity`, `appearance.toast.text-opacity` | Whole numbers `0`–`100` | `100` |
| `appearance.toast.scale` | Whole numbers `50`–`200` | `100` |
| `appearance.explanation.background-opacity`, `appearance.explanation.text-opacity` | Whole numbers `0`–`100` | `100` |
| `appearance.explanation.scale` | Whole numbers `50`–`200` | `100` |
| `alert.cooldown` | Whole numbers `1`–`30` (seconds). Shared by sound, message and chat. | `3` |
| `alert.channel` | WoW sound channel name | `Master` |

Example:

```text
/ddt set appearance.toast.background-opacity 80
```

## Tester & developer commands

- `/ddt test` — shows a single sample warning and question (buys nothing). If questions, sound and on-screen messages are off, only the optional chat line remains.
- `/ddt testsettings on` / `off` — for CheckThat testers; switches to a temporary default-settings profile without touching your own profile. See [test-plan.md](test-plan.md#test-settings).
- `/ddt probe` and `/ddt trainerids [hover]` — developer diagnostics.
