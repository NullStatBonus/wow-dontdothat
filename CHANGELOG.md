# Changelog

## 1.5.0

- New: **Skip list revision 4.** It follows the newest leveling guides. Type `/ddt revision 3` to go back.
- Changed: **Toasts only.** The large warning in the center of the screen is gone. Every warning is a toast.
- Changed: **Sound.** The warning sound plays one time when you try several purchases quickly.
- Changed: **Debug report.** `/ddt log` opens a short summary without your names. You can add the recorded details.
- Fixed: **Lost sound.** A notice from another addon could stop the warning sound. The sound now plays.
- Fixed: **Lost warnings.** A warning could disappear when its toast could not open. It now goes to chat.
- Fixed: **Questions** ignored your theme. They now use its colors.
- Fixed: **Guide advice.** The addon told you to skip some ranks that the guides buy. It now follows those lists.

## 1.4.0

- New: **Shared notices.** Toasts from compatible addons now stack together. Set their look and place in Appearance > Notices.
- New: **Mute.** Turn off the toasts and warning sound of this addon in Appearance > Notices.
- New: **Theme.** Choose the colors, size and opacity of settings in Appearance > Theme. Existing profiles stay black.
- Changed: **Toast position.** Toasts join the shared stack. Turn on "Show in its own group" to get your old place and look back.
- Changed: **Sizes.** Set toasts and explanations from 25% to 250%. The old limits were 50% and 200%.
- Changed: **Close buttons** look the same on every window.
- Changed: **Commands.** `/ddt clear` now asks first. `/ddt get` shows the value of every setting.
- Changed: **Debug.** Clear the recording and the purchase record with separate buttons.
- Fixed: **Hidden NPCs.** On WoW Forever, a purchase could fail when the game hid the NPC's name. It now works.

## 1.3.7

- Changed: **Auction questions** use the game's own window with Accept and Cancel. To always allow an item, choose it at a vendor or in settings.
- Fixed: **Auction purchases.** On WoW Forever, the game blocked an item auction after you approved it. The purchase now goes through.
- Fixed: **Blocked purchases.** The addon kept asking after the game blocked a purchase. It now only warns you until you reload.

## 1.3.6

- Fixed: **Settings lists, menus and questions** are now solid black. They were dark gray inside the black window.
- Fixed: **Color picker.** On WoW Forever, OK now saves the color you pick. Before, the old color stayed.

## 1.3.5

- Fixed: **Settings** now uses solid black. The background was dark gray.

## 1.3.4

- Changed: **About.** See getting started tips and compare included and active libraries without expanding a list.
- Changed: **Purchases.** Hover over the neutral information marker to see advice, the reason and the cost.
- Changed: **Debug.** Review purchase recording separately from the report and clear controls.

## 1.3.3

- Changed: **Windows.** Keep library details on About and put slash commands on the CLI tab.
- Changed: **Settings.** Show sample only when an inline preview is unavailable.
- Changed: **Close.** Use the shared slate button with a crimson hover.

## 1.3.2

- Switch between Warnings, Explanations and Sound inside Appearance. The trainer warning keeps the reason and time estimate together.
- Changed: **Advanced.** Tuning opens first. Tabs take you directly to Classes and Debug.
- Changed: Choose Silent to mute sound only. Previously muted profiles keep messages and sound off.
- Changed: Set the delay for sound, messages and chat together in Warnings.
- Fixed: **Always Allow.** A changing list could redirect a Remove click. Releasing the button now leaves the replacement item alone.
- Fixed: The Sound page showed a different spell from its example. Choose an example in Warnings.
- Fixed: Reset all settings did not explain that it clears your character's Always Allow items.
- **Fixed: The settings header showed the full login message.** It now shows the profile name.
- Fixed: The open Profiles page could show the previous profile after test settings started.

## 1.3.1

- **Fixed: Small windows showed the page name twice.**
- Fixed: Short reports left an empty gap below the text box.

## 1.3.0

- **New: Buy once or review a lasting item exception before you buy.**
- Changed: Find Classes, Tuning and Debug under Advanced.
- Changed: Warnings share screen space with other addons that use LibThatThat.
- Fixed: A purchase could proceed when its required question failed to open.
- Fixed: An old question could approve a different purchase after you changed vendors.
- Fixed: Changing profiles could hide later bank and stable questions. You now get a fresh question if the price changes and you try again.

## 1.2.0

- **New: Open all settings in one window from chat or the game menu.**
- New: Home shows your mount fund and three warning choices.
- New: Search spells and reasons in Classes. Change warnings directly in the list.
- New: Trainer questions show the cost and reason together.
- Changed: Profiles now asks once before you switch, reset, copy or delete a profile.
- Changed: Use arrow buttons or the Up and Down keys to adjust each coin amount.
- Changed: Warnings match the width of KeepThat and Closest Vendor notices. Saved positions stay in place.
- Changed: Debug recording keeps technical messages out of chat.
- Fixed: Restore could select Default for a long profile name with accented letters.
- Fixed: Tuning and some class pages could show Retry instead of the settings.
- Fixed: The default warning could cover notices from KeepThat and Closest Vendor. It now appears below them.
- Fixed: A second purchase could replace an open question.
- Fixed: A vendor could change the bundle size after you saw the total.
- Fixed: Reports could show private profile names.
- Fixed: An unavailable sound could play a different sound.

## 1.1.1

- **Fixed: Always Allow waits for payment before it saves a price.** Before, a failed purchase could set the price.
- Fixed: The addon skips incomplete auction prices. Before, it could show part of the cost as the full price.

## 1.1.0

- **New: The addon asks again when the price of an allowed item more than doubles.** The question shows both prices.
- New: You can allow an item for 24 hours.
- New: You can allow an item in What to watch before you buy it.
- Changed: Items you allowed before also get a price limit. Your next purchase of the item sets it.

## 1.0.3

- **Fixed: Debug recording stays on when you reset or copy a profile.** Before, the Debug page showed it off while the log still recorded.
- Fixed: A `|` in a profile name shows as typed in chat and settings. Before, it could change the color of the text.

## 1.0.2

- **Fixed: Paladins and Warlocks see the right level 60 mount goal.** Before, the goal was the full price of riding and an epic mount.
- Fixed: Honored Skyborne see the 10% riding discount in their mount goal. Before, the goal stayed at full price.

## 1.0.1

- Changed: **The addon tells CheckThat its slash commands.** Testers get Run buttons for `/ddt` in the plans.

## 1.0.0

- **New: Always Allow on the purchase question.** The addon buys the item and stops asking about it on this character.
- New: What to watch lists the items you always allow. Remove an item to be asked again.
- New: The Profiles page lets you choose, create, copy, reset or delete a profile. Characters can share one or use their own.
- New: Chat names the profile in use at login and each time you switch.
- New: `/ddt testsettings` is for testers. It uses a temporary profile with default settings. Your own profile stays safe.
- New: The debug report shows the profile in use, test settings and which version wrote your saved data.
- **New: Skip list revision 3 follows the WoW Forever leveling guides of Wowhead and Method.** It is the new default. Each spec follows its own guide.
- Changed: Revision 3 skips some ranks that revision 2 did not, and buys some that revision 2 skipped. Each skip still says why.
- Changed: The chat notice about the skip list shows once more, for revision 3. Type `/ddt revision 2` to go back.
- Changed: Reset all settings also removes the items this character always allows.
- Changed: Class pages say that each switch covers every rank of the spell.
- Fixed: A vendor question buys nothing when the vendor's list changed. Before, Accept could buy a different item.

## 0.14.0

- **Changed: "Spent on things the addon marked" counts a purchase only when your gold goes down.** Bids do not count.
- Changed: Purchases after a warning without a question now count as spent too.
- Changed: The Tally does not count optional (blue) spells. Now it agrees with Projected savings.
- Fixed: Classic Era trainers buy the spell the question named. Before, a click on another row changed the purchase.
- Fixed: An auction question buys nothing when the list changes. Before, it could buy a different auction.
- Fixed: Classic Era asks before a buyout from the Bids tab. Before, these buyouts had no question.
- Fixed: Classic Era vendors ask about items you can use. Before, the addon could skip them.
- Fixed: A right-click on a vendor stack uses the price of the whole stack. Before, it used the price of one item.
- Fixed: A question that the game cannot show does not count as turned down. Before, it counted and the purchase went ahead.
- Fixed: COD warnings work after you cancel a talent reset. Before, they could stop for the session.
- Fixed: On WoW Forever, each pet reset records its own price. Before, every reset recorded the first price.
- Fixed: Mail taken with Shift-click uses the price of that mail. Before, it used the last mail you opened.
- Fixed: The Tally does not count other races' spells or talent first ranks. Before, "Kept so far" was too high.
- Fixed: Your mount purchase does not clear the Tally amounts. Before, the spell amounts went to zero.
- Fixed: Prayer of Mending counts once in Projected savings. Before, it counted twice.
- Fixed: The addon knows Holy Light rank 5, Curse of Agony (Bane of Agony) rank 2 and the Holy Shock ranks. Before, these were missing or wrong.
- Fixed: On WoW Forever, the addon reads your talent points to find your spec. Before, it saw no points.
- Fixed: "Worth about" amounts follow the skip list revision. Before, they kept the old amounts until you reloaded.
- Fixed: A profession question shows the earn-back and mount fund lines. Before, these lines were missing.

## 0.13.4

- **Fixed: Reset all settings brings back purchase warnings at once.** Before, vendor and auction house warnings stopped until you reloaded.
- Fixed: After a reset, the Classes page shows the newest skip list. Before, it kept the list you picked earlier.
- Fixed: A reset during Move puts the warning in its default place. Before, the Move stayed open.

## 0.13.3

- **Fixed: On WoW Forever, the addon finds savings and profiles from version 0.13.0 and earlier.** Before, 0.13.1 and 0.13.2 lost them on some setups.

## 0.13.2

- **Fixed: On WoW Forever, characters keep their savings and profile when you turn off an addon.** Before, turning off Closest Vendor or KeepThat could hide them.

## 0.13.1

- Changed: The addon uses the same library versions as Closest Vendor and KeepThat.
- **Fixed: On WoW Forever, each character keeps its savings and profile.** Before, a newer library could hide them.
- Fixed: On WoW Forever, color pickers in addons that use these libraries show the correct transparency. Before, the transparency was inverted.

## 0.13.0

- **New: The "Buy anyway?" question shows your mount fund.** It tells you when a purchase leaves you short of your next mount.
- Changed: `/ddt demo` shows one sample every five seconds. A chat line names each sample.

## 0.12.3

- **Changed: The spell data comes from WoW Forever build 1.60.1.70959.** The addon knows both ranks of the Rogue spell Shank.

## 0.12.2

- New: The mount goal is lower when you get a discount. Honored reputation and PvP rank 3 on Classic Era give 10% each.
- **Fixed: Classic Era uses the correct mount prices.** Before, the level 60 goal was 1,200g instead of 1,000g.
- Fixed: On Classic Era, the addon finds your epic mount in your bags or bank. Before, you had to tick the box yourself.

## 0.12.1

- New: Two switches, "Resetting talents" and "Resetting pet skills", in What to watch.
- Changed: "Start the count over" tells you what it clears.
- **Fixed: All warnings stop when you buy your stop-point mount.** Before, only trainers stopped.
- Fixed: Each character keeps its own mount marks and profession answers. Before, one character's mark could stop warnings on another.
- Fixed: A cancelled talent or pet reset adds the game's price to your savings. Before, it added an estimate.
- Fixed: A note on the game's dialog does not also show a toast. Before, the toast showed behind the dialog.

## 0.12.0

- **New: A small toast can show warnings at the top of the screen.** You can move it and set its size and opacity.
- New: Each warning also shows a line in chat.
- New: `/ddt demo` and `/ddt preview` show sample warnings. The addon does not buy anything.
- New: More commands, such as `/ddt status`, `/ddt help` and `/ddt log`.
- New: The addon has an icon in the AddOns list.
- Changed: The settings have new pages: Home, What to watch, Progress, Appearance, Advanced and About.
- Changed: The pinned explanation is a black panel. You can set its size and opacity.
- Changed: Escape closes the explanation and the debug report window.

## 0.11.3

- **Changed: Trainer, item and reset warnings use one set of alert settings.**

## 0.11.2

- **Fixed: Vendor and auction house warnings use the sound channel you select.** Before, they always used Master.

## 0.11.1

- Changed: The Recommended filter dims rows. It does not hide them.
- **Fixed: On Forever, Beast Training lets you buy pet abilities.** Before, the game showed a "protected function" error.
- Fixed: On Forever, the question is about the spell you selected. Before, it could name the wrong row.
- Fixed: The addon knows which type of trainer is open. Before, it could mistake a window for Beast Training.
- Fixed: On Forever, the rank-skip advice and the Progress tally work. Before, all rows looked unranked and not learned.

## 0.11.0

- New: Each skipped rank tells you why.
- New: Chat tells you which skip list is in use the first time it loads.
- New: `/ddt revision 1` brings back the old skip list.
- **Changed: The skip list has numbered revisions, and revision 2 is the default.** It follows the Wowhead leveling guides and your spec.

## 0.10.9

- Changed: The store summary says "safeguards your gold so you can save up for your mount".
- **Fixed: The game's AddOns panel shows each page heading once.** Before, each heading showed two times.

## 0.10.8

- **Fixed: On Forever, Beast Training lets you buy ranks that cost training points.** Before, the addon blocked them.

## 0.10.7

- Changed: Talent resets, pet skill resets, COD mail and Forever bank tabs only warn. The game's own dialog stays.
- **Fixed: The Forever trainer asks "Buy anyway?" before you buy a marked spell.** Before, it bought without a question.
- Fixed: A blocked action stops only the warning that caused it. Before, it also stopped the trainer questions.

## 0.10.6

- **Fixed: On Forever, the addon checks vendor purchases.** Before, it could not read prices after a game change.
- Fixed: On Forever, the addon reads talents, professions and stable slot purchases. Before, it missed them.
- Fixed: The pet trainer reset counts as a pet reset. Before, it counted as a talent reset.

## 0.10.5

- **Fixed: On Forever, the addon checks auction house purchases.** Before, marked items such as bags showed no question.

## 0.10.4

- **Fixed: On Forever, the trainer lets you buy services such as pet training.** Before, the addon blocked them.

## 0.10.3

- **Fixed: The Recommended filter and row marks work in the Forever trainer.** Before, they did not show.

## 0.10.2

- **Changed: The spell data comes from WoW Forever build 1.60.1.70790.** It adds new Rogue spells and removes some Priest and Shaman spells.

## 0.10.1

- **Changed: The spell data and trainer prices come from WoW Forever build 1.60.1.70755.**

## 0.10.0

- **New: The addon works on game clients in all languages.** Its own text can be translated.

## 0.9.0

- **New: Each class page shows all its spells by spec and reason.**
- New: Progress shows how much you can save.

## 0.8.1

- **Changed: The Home page is clearer and has one reset control.**
- Changed: Warnings match the width of KeepThat and Closest Vendor notices. Saved positions stay in place.
- Changed: Debug recording is off when you log in.

## 0.8.0

- **New: Support for Mage, Warlock, Priest, Druid, Shaman, Rogue and Warrior.**
- New: Warlock grimoires and the free Warlock mount are part of the goals.

## 0.7.0

- **New: Support for Paladin, with a low-cost level 40 mount goal.**

## 0.6.0

- **Changed: The settings have five pages.** You can set how strongly the addon warns and what it watches.

## 0.5.0

- **New: The addon tells you to skip Hunter ranks that do not give much.**
- New: The addon asks one time before you learn a new profession.

## 0.4.0

- **New: Rule switches and tuning.**

## 0.3.0

- **New: The addon asks before you buy bank slots and stable slots, and before you pay COD mail.**

## 0.1.0

- **New: First release.** It covers Hunter spells and pet skills, Herbalism, Skinning, vendor and auction house purchases.
