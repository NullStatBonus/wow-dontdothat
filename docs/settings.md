# Don't Do That — Settings & Setup

![Don't Do That — Save Your Gold for Your Mount](images/banner.png)

**[Overview](../README.md)** · **Settings & Setup** · **[Commands](commands.md)** · **[FAQ & Troubleshooting](faq.md)** · **[Changelog](../CHANGELOG.md)**

---

Type `/ddt` to open settings at **Home**, or select **Options > AddOns > Don't Do That** and click **Open Don't Do That**. Each category opens its page in the same window. In a small window, select the page name at the top to change pages. The addon also displays its own icon in the character-select AddOns list.

## Pick your setup

- **Fresh server, first character, or Self-Found:** Keep the defaults (stop at level 60, **Ask before buying**) so every silver goes toward riding and your mounts.
- **Leveling an alt funded by a main:** Create a second profile on the **Profiles** page set to **Mark only** (or stop at level 40) so you still see which trainer ranks are traps without extra popups.
- **New or returning to Classic:** Turn on the **Recommended** filter in the trainer's **Filters** menu to declutter the spell list, and hover **(i)** marks to learn *why* a rank isn't worth the gold yet.

## Settings pages

### Home

- Check your mount fund and turn warnings on or off.
- Choose your warning strictness:
  - **Mark only** — quiet trainer icons with zero popups.
  - **Ask before buying** *(default)* — asks before red-marked spells and watched purchases. Trainer questions show the price and reason, followed by any available earn-back estimate and mount fund balance.
  - **Ask about everything** — also asks before gold and blue spells.
- Choose whether to stop at your **level 40** or **level 60** mount (default: level 60).
- **Show notices on screen** turns the on-screen notice on or off. Try a sample on **Appearance → Notices**.
- **Reset all settings** — read the profile name before confirming. This restores defaults for every character using that profile and clears **Always Allow** for this character only. Your tally and progress stay. To keep the list, reset the profile in **Profiles** instead. In test settings only the temporary profile resets.

### What to watch

At a vendor, choose **Buy once** to approve only the displayed purchase. **Review exception** shows what changes before you choose **Always Allow**. The choice applies to this character even if the purchase fails. **Back** returns to the offer. **Cancel** declines it. If the question cannot open, start the purchase again and review the new offer.

At the auction house, the question has only **Accept** and **Cancel**. To stop questions about an item there, click **Allow an item** below.

- Toggle **Spells**, **Professions**, and **Shopping** independently.
- **Minimum total** applies to the whole purchase. Enter gold, silver and copper, then press Enter. Use the arrow buttons or press Up or Down in a field to change it by one. Use 0–99 for silver and copper. An invalid amount leaves the previous total in place.
- **Shopping guard (13 item categories):** Armor, weapons, vanity items, bags, recipes, potions, gems and enchants, food, trade goods, ammo, class reagents, mounts, and other items.
  - For each category, choose whether to watch **vendors**, the **auction house**, **both**, or **nowhere**.
  - **Defaults:** Armor, weapons, and vanity items are watched at **both**; other categories (except mounts) are watched at the **auction house** only; purchases under **1 silver** are ignored (configurable).
- **Other gold traps:** Toggle guards for bank slots, Hunter stable slots, COD mail, talent resets, and Hunter pet skill resets (Hunter-only switches show only for Hunters; your first lesson in a new non-gathering profession is covered by **Professions**).
- **Always allowed on this character:** Items the addon doesn't ask about, with the unit price for each. The choice takes effect immediately. The price appears or changes after the addon sees the gold leave. Choose **Always** or **For 24 hours**, or click **Remove**. To add one, click **Allow an item**, then shift-click the item or type its item ID. Press Enter to add it.

### Progress

- View your **mount goals**, active **discounts**, **projected savings**, and **savings tally**:
  - **Standard Classic Era goals:** **100g** at 40 (20g riding + 80g mount) and **1,000g** at 60.
  - **Paladins & Warlocks:** Automatically use class-mount quest fees at 60 — Charger (**350g**) or Dreadsteed (**406g**), without quest materials.
  - **Discounts:** **Honored** reputation with your home city (for Skyborne, the High Order or the Windshapers) lowers standard goals by 10%, and **PvP rank 3** on Classic Era takes off another 10%.
- Mark mounts you already own (stored per character).
- Click **Start the count over** to clear recorded trainer prices and declined/bought items and reset counts (spellbook totals recalculate automatically).

### Appearance

Choose **Theme**, **Notices**, **Explanations** or **Sound** in the tab row under **Appearance**. The Sound tab plays a sample only when you choose Play.

- **Theme:** Choose the colors of the settings window. **Classic** is the default. If you used the addon before this update, your settings window stays **Black**. You can also change its size and opacity. The change applies to Don't Do That only, until you turn on the shared theme for all compatible addons. A profile that still has the default look follows the shared theme when there is one. Purchase questions and the debug report use the same theme. Pinned explanations keep their own size and opacity. They use the theme's background color until you choose one.

- **Notices:**
  - Every warning is a toast: a small box in the shared notices. A profile that used the large center-screen warning now gets toasts.
  - A toast shows the name and the advice, then the price and the time to earn it back. The reason is in the chat line. At a trainer, it is also in the **(i)** explanation.
  - Toasts share one stack with the notices of other addons that support shared notices. The stack starts 140 units below the top of the screen. If you moved the toast before this update, its old place returns when you turn on **Show in its own group**.
  - Choose **Frost Nova (Rank 2)** or **Portal: Stormwind** and press **Show sample**. The sample makes no sound. It buys nothing and leaves the cooldown and tally alone.
  - Set the size, opacity, color and place of toasts here. A bar says whether a change applies to **Only this addon** or to **All compatible addons**. Turn on **Show in its own group** to give Don't Do That its own look and place. You can also mute it. A muted toast makes no sound.
  - The size, opacity, color and place you chose before this update are kept. Don't Do That joins the shared stack, and they return when you turn on **Show in its own group**. These choices follow when you copy, reset or delete a profile.
  - Toggle the single-line **chat recap**. **Time between repeats** defaults to 3 seconds. The same purchase gets one notice and one chat line in this time. The sound plays once in this time for all purchases. Purchase questions still appear.
- **Explanations:** Set the size (25 to 250%), background color, background opacity and text opacity (0 to 100%) of pinned **(i)** explanations. Press **Show sample** to try them. **Default look** starts over.
- **Sound:** Choose a cue and volume channel, then press **Play** to listen. **Master** can play even when sound effects are muted. **Silent** mutes only the warning sound and remembers the previous cue. On **Home**, turn **Show notices on screen** on or off independently.

If a profile had warning sounds off before this update, both sound and messages stay off until you choose otherwise. Chat and purchase questions keep their settings. A missing cue stays selected and silent.

### Advanced

Select **Advanced** under **Addon**. **Tuning** opens first. Select **Classes** or **Debug** to switch tabs directly.

- **Tuning** (`/ddt settings tuning`): Fine-grained controls for per-tier prompts, stop level, and skip list revision.
- **Classes** (`/ddt settings classes`) opens a searchable spell list for your class. Choose a class to review its rules. **Spec** sets the override for that class. Choose **Automatic** to follow your talents.
  - Search for a spell or a reason. Choose an advice tab, or use the menu in a narrow window. Click **Spell** to switch between grouped and alphabetical order.
  - Clear **Warn** to mute every rank of a spell for this class in the current profile. **Warnings off only** finds those switches again. **Worth buying** and **Optional** are read-only.
  - Select **Details** for the reasons and ranks by spec. **Back** returns to your filtered list. **Class rules** shows estimated savings at levels 40 and 60 and the switches for groups of spells.
- **Debug** (`/ddt settings debug`) opens recording and report controls. **Show debug report** opens a short summary without the names of your characters or profiles. Turn on **Include recorded details** there to add the recording, your savings, your items and what the game offers the addon. **Clear recording** asks, then clears only the recording, as `/ddt log clear` does. **Clear purchase record** asks, then clears only the recorded vendor and auction decisions.

### Profiles

The settings window shows **Profile: Default** below the addon name when you use the shared default. This line follows profile changes. It reads **Test settings** during a temporary run.

Open **Profiles** with `/ddt settings profiles`. **Switch profile** selects this character’s profile, or returns to **Default** from that profile. **Existing Profiles** selects a saved profile. **New → Okay** switches to a fresh profile with default settings.

**Reset Profile** restores defaults. **Copy From** replaces the active settings and leaves the source intact. Both affect everyone using the active profile. **Delete a Profile** lists only unused named profiles. Switch, reset, copy and delete each ask once.

Your savings tally, marked mounts and Always Allow items stay with your character. During test settings, use **Home → Restore my settings** or `/ddt testsettings off` to unlock Profiles.

### About

See the addon version, getting started tips and a comparison of embedded and active libraries. Open **CLI** for commands.

## How the advice is built

Spell advice combines three sources:

- **Expert leveling guides:** Follows the **Wowhead** and **Method** leveling guides (spec by spec) wherever they recommend which ranks to train or skip.
- **Game spell data:** Where a guide doesn't comment on a rank, the addon compares its trainer price against the actual power gain and how long you stay at that level.
- **Common leveling specs:** Determines which spells belong to your spec's core rotation versus situational or off-spec utility.

Skip lists use numbered revisions:

- **Revision 4 (default):** Follows the WoW Forever guides as they read at the end of 2026, with the spell lists that Revision 3 missed.- **Revision 3:** Follows the WoW Forever leveling guides from Wowhead and Method, spec by spec (specs without a guide statement fall back to Revision 2).
- **Revision 2:** Built from the Wowhead Classic leveling guides and game spell data.
- **Revision 1:** The original skip list.

Switch revisions anytime with `/ddt revision <1|2|3|4>` or on **Advanced > Tuning**. The addon never overrides a spell toggle you changed yourself.
