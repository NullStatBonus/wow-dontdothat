# In-game test plans

The in-game checks live in CheckThat test plans. This file points there and keeps only the checks no plan covers yet, so it cannot drift from the plans.

| Plan | Kind | Covers |
| --- | --- | --- |
| [`plans/dontdothat.yaml`](../plans/dontdothat.yaml) | foundation, release gate | load and version, test settings and saved data across `/reload`, purchase calls wired at login, the settings window, the trainer window, the vendor question (Cancel, no purchase), the warning draws and plays, no Lua error. WoW Forever is the gate client. Buys nothing |
| [`plans/dontdothat.purchases.yaml`](../plans/dontdothat.purchases.yaml) | feature plan | vendor, trainer and auction purchases (approval and cancellation), a stack at the auction house, what is counted as spent. Needs about 3 gold, level 10 and a marked trainer spell |

`make test` covers the rules, prices, Tally, Savings, settings, migrations, commands, the debug report, test settings with the real bundled AceDB (real TOC order, saved variables from a WoW Forever and a Classic Era player) and every guard against a fake game. `make plan` (with the CheckThat tools installed) validates, compiles and replays each plan, and runs the foundation plan's offline block on the Classic Era and Forever TOCs with recorded trainer calls. The unit tests prove the logic. A plan keeps only what a fake game cannot prove: real game data and events, drawing, sound, other addons and saved variables across `/reload`.

The WoW Forever API facts the fixes rely on were checked against Blizzard's API documentation for build 1.60.1.70959 (wow-addon-api): no `GetNumTalentTabs`; the trait fields `currentRank`, `activeEntry`, `definitionID` and `spellID`; `C_MerchantFrame.GetItemInfo` with `hasExtendedCost`; `C_AuctionHouse.PlaceBid`. The Classic Era return positions (`GetMerchantItemInfo`, `GetAuctionItemInfo`, `GetInboxHeaderInfo`) and the Bids-tab list type were checked against Blizzard's Era UI source: the Bids tab sets `AuctionFrame.type = "bidder"` and its Buyout button calls `PlaceAuctionBid(AuctionFrame.type, ...)`.

## Test settings

Test settings are for people who run the CheckThat test plans. They are not needed to use the addon.

- `/ddt testsettings on` puts your own profile aside and uses a temporary profile named `DDT test` with default settings. `/ddt testsettings off` brings your own profile back and deletes the temporary one. Your own profile is never changed.
- The mode ends by itself. The saved file never names the temporary profile, so a crash, an older version or a missing CheckThat leaves you on your own profile. At the next login with no open CheckThat run, chat says test settings were left on and your own profile is back. `/reload` during a run keeps them on.
- Keep **Profiles** open while switching test settings on and off. Check that the header shows **Test settings** while the page is locked, then shows **Profile:** and your restored name.
- Home offers **Restore my settings**. Profiles explains the lock and stays locked until you restore. Automated coverage in `tests/ct/test_profiles.lua` checks both clients, including navigation, confirmations, stale actions and character progress after reload.
- Chat always names the profile in use: at every login (`Profile in use: Default (your own).`), at every profile switch (`Profile changed. Profile in use: Raid (your own).`) and in every test-settings message.
- While they are on, **Reset all settings** keeps this character's Always Allow items.
- CheckThat starts and ends the mode on its own when it runs the Don't Do That plan. Its entries are `version` (1.0.0 is 10000), `testsettings` (`on` or `off`), `setting` (a key of `/ddt get`, or `marks` or `allowed`) and `trainer` (`rows=<n>` for the open trainer window). An entry only reads state and writes no log line.
- With **Record debug information** on, the log has these lines: `debug log turned on`, `debug log turned off`, `profile reset`, `profile copied from <name>`, `test settings: on (own settings put aside)`, `test settings: reset to defaults`, `test settings: off (own settings restored)`, `test settings: on at login`, `test settings: restored at login`, `test settings: another run started`, `test settings: run already seen`, `test settings: run start without an id`, `test settings: run ended: <reason>`, `checkthat: entries registered: <n>`, `checkthat: run hook registered` and `checkthat: FAILED: <why>`. Each purchase call also writes a line: `items: purchase call made` (or `dropped`, or `refused by the game`) at a vendor or the auction house, and `confirm: training call made for row <n>` at a trainer. A declined question writes none.
- The debug report says whether test settings are on, and the CheckThat status (`working`, `not detected`, `too old` or `failed`; the recorded details have the reason).

## Checks done by hand

Each check is one action, a `Check:` line with what you should see, and a `Log:` line for the reviewer. Setup: install the build and `/reload`, then type `/ddt debug on`. (Loading the addon turns debug recording off, so turn it on after the reload.) Afterwards, `/reload` once more and send the saved variables (`WTF/Account/<account>/SavedVariables/DontDoThat.lua`).

## 1. Spend is counted when the gold leaves

- [ ] On either client, at a vendor, buy armor or a weapon that costs more than 1 silver and choose Buy once.
  Check: Progress > "Spent on things the addon marked" goes up by the item's price.
  Log: `items: spend of <price> pending`, then `items: spent <price> counted`.

## 2. Trainer and beast training (Classic Era, Hunter)

- [ ] At your class trainer, buy a marked spell with Buy anyway, then open Beast Training and train a pet ability.
  Check: both are learned, and no "blocked from an action" message shows.
  Log: `confirm: bought <spell> anyway` and no `confirm: prompts disabled` line.

## 3. Always Allow (either client)

Use an item you have not allowed. Enable Shopping and vendor warnings for its category, with Ask before buying on.

- [ ] Buy one affordable weapon or piece of armor above your warning threshold with **Review exception → Always Allow**.
  Check: you receive the item once.
  Log: `items: always allowed <item ID> <name>`, then `items: purchase call made`.
- [ ] Open `/ddt` > What to watch > Shopping.
  Check: the item shows the price you paid for one.
  Log: `items: price limit for <item ID> set from <copper> each`.

- [ ] Buy the same item again.
  Check: the item is bought without a question.
  Log: `items: vendor <name> ... -> passed through: allowed`.
- [ ] Open `/ddt` > What to watch, click the Allow an item box, shift-click an item in your bags and press Enter.
  Check: the item is on the list below the box.
  Log: `items: always allowed <item ID> <name>`.

The automated tests cover refused purchases, late payments, overlapping purchases and incomplete auction rows. These cases depend on server timing.

## 4. Test settings (either client)

- [ ] Type `/ddt testsettings on`, open `/ddt`, then type `/ddt testsettings off`.
  Check: chat names the temporary profile "DDT test" and your own profile when it turns on, an amber banner with Restore my settings shows on every page, and chat names your own profile when it turns off.
  Log: `test settings: on (own settings put aside)`, then `test settings: off (own settings restored)`.
- [ ] Type `/ddt testsettings on`, then `/reload` with no CheckThat run open.
  Check: chat says test settings were left on and names your own profile, and your settings are as before.
  Log: saved variable `profileKeys` names your own profile, and `char` has no `testSettings` entry.

The optional `python3 tools/test-notices.py /path/to/KeepThat /path/to/ClosestVendor` check runs the three real preview commands on both clients. It tests each addon alone, every pair and the triple in both orders. The simulator projects horizontal offsets when the screen size changes. Check real font wrapping separately.

## 5. Shared windows (both clients)

Use the setup above. No purchase is necessary. The automated tests exercise changed vendor bundles, repeated decisions and temporary profiles. In `tests/guarded_dialogs_test.lua`, changed or unreadable slot prices and expired questions must leave the balance and savings untouched and allow a fresh question. In `tests/ct/test_surfaces.lua`, a failed Move attempt must release mouse and keyboard input and allow a retry.

- [ ] Type `/ddt`.
  Check: Home shows mount progress and three warning choices. Only one settings window opens.
  Log: `settings: shared window opened home`.
- [ ] In a narrow settings window, type `/ddt settings advanced`.
  Check: **Advanced** appears once in the page menu. **Tuning** opens with an underline. **Classes** and **Debug** stay visible.
  Log: `settings: shared window opened advanced`.
- [ ] Type `/ddt settings classes`.
  Check: Your class opens with a spell list, advice filters and a Details button on each row.
  Log: `settings: shared window opened classes`.
- [ ] On **Classes**, click **Class rules**.
  Check: The panel that opens has the same background as the settings window.
- [ ] Select **Tuning** on the **Advanced** page.
  Check: The skip list and warning choices appear without a Retry message.
  Log: `settings: shared window opened tuning`.
- [ ] Type `/ddt settings warnings`.
  Check: The notice settings fit. There is no choice of a warning style.
  Log: `settings: shared window opened warnings`.
- [ ] With **Portal: Stormwind** selected, press **Show sample**.
  Check: A toast for the Portal appears without a sound.
- [ ] In **Appearance → Sound**, press **Play** with an audible cue selected.
  Check: One cue plays. No sample appears.
- [ ] On **Home**, select **Reset all settings**.
  Check: The question identifies the profile and explains which Always Allow items it will clear or keep. Choose **Cancel**.
- [ ] Type `/ddt log` while settings are open.
  Check: A short report opens in front in your theme. Its text is selected and has none of your character or profile names.
  Log: `report: shared copy opened`.
- [ ] Turn on **Include recorded details**.
  Check: The same window now has a longer text, and it is selected.
- [ ] Type `/ddt test` with Ask before buying on.
  Check: The question shows a name, cost, reason and Cancel.
  Log: `popup: shown`.
- [ ] Press Escape.
  Check: The question closes without a purchase.
  Log: `popup: cancel`.

## 6. Review an exception without buying (both clients)

Use the setup above. At a vendor choose watched armor that costs more than you carry.

- [ ] Right-click the armor.
  Check: The question shows the item, price and quantity. No purchase starts.
  Log: `popup: shown`.
- [ ] Click **Review exception**.
  Check: The second step explains the character choice and the effect of a failed purchase.
  Log: No `items: purchase call made` or `items: always allowed`.
- [ ] Press Escape.
  Check: The question closes. The vendor stays open. Your gold stays the same.
  Log: `popup: cancel` once.

## 7. Native boundaries (both clients)

Use the same setup. Leave KeepThat and Closest Vendor at their default positions.

- [ ] In Game Settings, click the **What to watch** launcher.
  Check: One window opens. The Allow an item field accepts a Shift-click. Chat can still take focus.
  Log: `settings: shared window opened watch`.
- [ ] At a class trainer, click an **(i)** mark.
  Check: The reason is readable above the row. Closing the explanation leaves the Train button unchanged.
  Log: No `confirm: bought` from the mark.
- [ ] With both other addons showing their standard previews, type `/ddt preview toast`.
  Check: The Don't Do That sample is readable. It shows a spell, a price and the time to earn it back.
  Log: `notice` lines are absent for a sample. No purchase.
- [ ] Turn on debug logging and type `/reload`. In **Appearance → Notices**, turn on **Mute**. Then buy a marked item with questions off.
  Check: No toast and no warning sound. Turn the mute off again.
  Log: `notice: muted save_gold`.
