# Don't Do That — Slash Commands

![Don't Do That — Save Your Gold for Your Mount](images/banner.png)

← [Back to README](../README.md) · [Settings & Setup](settings.md) · [FAQ & Troubleshooting](faq.md)

## Everyday commands

| Command | What it does |
|---|---|
| `/ddt` | Opens settings at **Home**. |
| `/ddt settings [page]` | Opens a specific page: `watch`, `progress`, `appearance`, `warnings`, `explanations`, `sound`, `advanced`, `classes`, `debug`, `about`, or `profiles`. |
| `/ddt demo` | Runs a 40-second guided tour of sample warnings, marks, tooltip, explanation, and question. Buys nothing. |
| `/ddt preview [name]` | Shows one sample: `toast`, `warning`, `mark`, `tooltip`, `explanation`, or `prompt` (omit `name` to list them). |
| `/ddt revision [1\|2\|3]` | Shows or changes the skip list revision. |
| `/ddt status [topic]` | Prints current settings (`nudge`, `warnings`, `explanations`, `sound`). |
| `/ddt help [topic]` | Lists commands (`appearance`, `rules`, `diagnostics`). |
| `/ddt version` | Shows the addon version and game build. |

## Debug & bug-report commands

| Command | What it does |
|---|---|
| `/ddt debug on` / `off` | Starts or stops debug recording. |
| `/ddt log` | Opens the copyable debug report (`Escape` closes it; prints to chat if the window can't open). `/ddt export` does the same. |
| `/ddt log clear` | Prompts, then clears the debug recording (`/ddt clear` clears immediately). |

See [Reporting a problem](faq.md#reporting-a-problem) for step-by-step bug-report instructions.

## Power-user settings commands

Change or inspect settings directly from chat or macros:

- `/ddt get` — lists all setting keys.
- `/ddt get <key>` — shows one setting.
- `/ddt set <key> <value>` — updates one setting immediately (invalid values are rejected without changing anything).

**Available keys and values:**

| Key | Valid values |
|---|---|
| `enabled` | `on`, `off` |
| `nudge` | `mark`, `ask`, `everything` |
| `watch.spells`, `watch.professions`, `watch.shopping` | `on`, `off` |
| `alerts` | `on`, `off` |
| `appearance.message`, `appearance.chat` | `on`, `off` |
| `appearance.warning-style` | `toast`, `warning` |
| `appearance.toast.background-opacity`, `appearance.toast.text-opacity` | `0`–`100` |
| `appearance.toast.scale` | `50`–`200` |
| `appearance.explanation.background-opacity`, `appearance.explanation.text-opacity` | `0`–`100` |
| `appearance.explanation.scale` | `50`–`200` |
| `alert.cooldown` | `1`–`30` (seconds) |
| `alert.channel` | WoW sound channel name |

## Tester & developer commands

- `/ddt test` — shows a single sample warning and question (buys nothing). If both "Ask before buying" and sound are off, notes that only the chat line would show.
- `/ddt testsettings on` / `off` — for CheckThat testers; switches to a temporary default-settings profile without touching your own profile. See [test-plan.md](test-plan.md#test-settings).
- `/ddt probe` and `/ddt trainerids [hover]` — developer diagnostics.
