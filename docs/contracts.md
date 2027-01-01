# Module contracts (shared by parallel workstreams)

Conventions
- Lua 5.1 syntax (WoW). Every addon file starts `local addonName, ns = ...` and attaches its module to `ns`. No new globals except SavedVariables (`DontDoThatDB`) and slash command registration.
- `Rules/**` and `Model/**` are pure Lua: no WoW API calls, no Ace libs, no frames. They take plain tables in and return plain tables, so they run under `tests/run.lua`.
- Anything that calls a WoW API must guard it (`if C_Foo and C_Foo.Bar then`) and wrap fragile calls in `pcall`. Forever API names are unverified until the probe runs; do not assume them.
- Money is always integer copper in data and logic.
- A new file goes in both TOC files, in load order (`tools/check-tocs-match.sh` checks they agree). Spell tables and `Locales/enUS.lua` load before the rule data.

Shapes

```
Action  = { kind = "spell"|"respec"|"professionLearn",
            name = "Serpent Sting", familyId = 1978,             -- familyId groups ranks (see Spell identity below)
            rank = 8, unlockLevel = 58, nextRankLevel = 60,     -- nextRankLevel nil if last rank
            spellId = nil|number, cost = copper|nil, tags = {..}|nil }

Profile = { class = "HUNTER", level = 25,
            treePoints = { BM = 21, MM = 0, SV = 0 },           -- keyed by spec key
            plausibleSpecs = { "BM" },                          -- from SpecInference
            professions = { Cooking = { skill = 75, max = 150 } },   -- known professions
            milestone = { current = 40|60|nil, state = "active"|"finished" } }  -- active from level 1 until the level 60 mount is bought

Verdict = { tier = "keep"|"info"|"deferLow"|"defer",
            cost = copper|nil, costIsEstimate = bool,
            reason = "text", milestone = 40|60|nil,
            source = "skipRank"|"override"|"rotation"|"tag"|"disabled"|"default" }

Service = { familyId = 1978, name = "Serpent Sting", rank = 3, unlockLevel = 18,
            cost = copper|nil, learned = bool, available = bool }   -- trainer/spellbook row, adapter-supplied

Engine (ns.Rules)
  ns.Rules.Evaluate(profile, action) -> Verdict
  ns.Rules.Load(classData)  -- validates, raises a clear error on malformed data
  ns.Rules.GetClass(classKey) -> data table or nil
  ns.Rules.SkipRevisionNumbers() -> { 1, 2, 3 }   -- every revision the loaded classes have, ascending
  ns.Rules.NewestRevision() -> number           -- the default
  ns.Rules.ResolveRevision(wanted) -> number    -- the pick if it exists, else the newest
  ns.Rules.SkipEntries(classData, revision, familyId, rank) -> { entry, ... }   -- empty when the rank is not skipped
  ns.Rules.SkipReason(reason) -> sentence       -- from the locale and the numbers the data records
  ns.Rules.SkipSource(source) -> sentence       -- "From the Wowhead leveling guide for WoW Forever." etc., for the Rules page; sources: guide, guideForever, guideMethod, computed, legacy
  profile.rules.skipRevision = number | nil     -- the player's pick (nil: newest); read from tuning.skipRevision by Settings.RulesFor

SkipRevision (ns.SkipRevision)   -- Model/SkipRevision.lua, takes the saved profile table
  ns.SkipRevision.InUse(p) -> number;  ns.SkipRevision.Available() -> { 1, 2, 3 };  ns.SkipRevision.Describe(n) -> one line
  ns.SkipRevision.Command(argument, p) -> lines   -- /ddt revision [n]: shows, switches, or rejects a number
  ns.SkipRevision.Notice(p) -> lines | nil        -- the load notice, once per profile (marks p.revisionNotice)
  ns.Settings.SkipRevision(p) / SetSkipRevision(n, p) / RevisionNoticeDue(newest, p) / MarkRevisionNotice(newest, p)

SpecInference (ns.SpecInference)
  ns.SpecInference.Infer(classData, treePointsByTalentSet, opts) -> plausibleSpecs (array of spec keys)
  opts = { leadMargin = number, ... }; treePointsByTalentSet is an array (1 or 2 talent sets).
  ns.SpecInference.Depth(treePoints, specKey) -> points; ns.SpecInference.Role(classData, treePoints) -> role

Milestones (ns.Milestones)
  ns.Milestones.Defaults  -- data: { [40] = { riding = copper, mount = copper }, [60] = {...} }
  ns.Milestones.State(level, ridingLearned40, ridingLearned60, manualOverride) -> { current, state }

Ledger (ns.Ledger) -- takes the engine as an argument so it is testable with a stub
  ns.Ledger.Compute(profile, services, engine, costCache) -> { verified = copper, projected = copper, items = {..} }
  ns.Ledger.RespecCost(count, table) -> copper (escalating, capped)
  ns.Ledger.NewState() -> { respecsAvoided = 0, respecsPerformed = 0, spentAgainst = 0, costCache = {} }
Items
  ns.ItemCategory.Classify({ classID, subClassID, equipLoc }) -> category key (one of 13; unknown -> "misc")
  ns.ItemWarning.Flagged(modes, category, surface, total, minPrice) -> bool   -- surface "vendor"|"ah"
  profile.itemModes = { [category] = "off"|"vendor"|"ah"|"both" }; profile.minPrice = copper (default 100)
  ns.ItemGuard.Run(surface, name, link, total, proceed)   -- alert, ask, then proceed() or drop
Guarded dialogs (ns.Resets): KINDS = talent, pet, bank, stable, cod; profile.guard = { bank, stable, cod } (default all true)
  kind = { popups, label, title, ask, rises, advice, price(env,data)|event, accept(env,data,which)|confirmFn, done, avoided(state,cost), performed(state,cost) }
EarnBack (ns.EarnBack)
  ns.EarnBack.Describe(copper, level) -> "about 40 minutes" | nil;  ns.EarnBack.Line(copper) -> prompt sentence | nil
  Rates: Data/GoldRates.lua, copper per hour by level band (estimates, needsReview)
Ledger additions: ns.Ledger.RecordItemAvoided(state, copper), RecordItemPerformed(state, copper)
```

Test commands: `lua` is at the scratchpad path given in your task; run from the project root: `<lua> tests/run.lua [pattern]`; syntax check with `<luac> -p file.lua`.

Spell identity (Model/SpellData.lua)

A spell is identified by its family ID, never by its displayed name, so a verdict is the same in every client language. A family is every rank of one spell; its ID is the lowest row ID (primary or alternate) the bundled tables hold for that English name in the class. Pet spells sit in their owner's table and no name repeats across kinds within a class.

```
SpellData.FamilyId(class, englishName)  -> familyId | nil     rule files are written with English names; resolve once at load
SpellData.FamilyOfId(class, anyRowId)   -> familyId | nil     accepts any row ID or alternate, so a saved ID outlives a table rebuild
SpellData.FamilyName(class, familyId)   -> English name | nil tests and the debug report only
SpellData.NameMap(class, env)           -> { [clientName] = familyId | false }   false = two families share the name
SpellData.DisplayName(class, familyId, env) -> the client's name for the family, English when the client cannot say
```

The game gives a trainer row's spell ID through its tooltip (`SetTrainerService(i)` then `GetSpell()`); `Adapter.ReadTrainer` sets `row.spellId` and `row.familyId = FamilyOfId(class, spellId)`. Only when that gives nothing, resolve with `NameMap(class, env)[row.name]`. Take the rank from the digits of the rank text. Build the map once per class and session; it is the only place the client's spell names are read. Rules/** and Model/** stay free of WoW API calls: `env` is passed in, as `IconFor` does. A missing or erroring `GetSpellInfo` leaves the English names in the map, which is today's behavior. `Probe.SpellIdentity` records whether a client gives the trainer a direct spell ID.

CheckThat integration (DontDoThat/CheckThat.lua, Model/TestSettings.lua)

```
Adapter.checkThat(env) -> the CheckThat global or nil;  Adapter.readVersion(env) -> "1.0.0" | nil
ns.CheckThat.Start(ctx)            -- once, at the end of OnEnable. ctx = { version(), testSettings(), setting(key), char(key), log(msg),
                                   --   runStarted(runId), runEnded(reason), runGone() }
ns.CheckThat.Status() -> "working" | "not detected" | "too old" | "failed: <why>"
ns.CheckThat.RegisterCommands() -> bool -- declares ns.CheckThat.COMMANDS ("/ddt", "/dontdothat") once; false when CheckThat has no Commands or refuses
ns.CheckThat.RunOpen() -> bool     -- CheckThat.ActiveRun("DontDoThat") ~= nil; false when CheckThat is missing, old or raising
ns.TestSettings.On/Off(db, opts, runId)   -- opts = { log(msg), mark(profile), sync() }
ns.TestSettings.Login(db, opts, runOpen) -> "kept" | "restored" | "removed" | nil
ns.TestSettings.Shutdown(db)       -- AceDB OnDatabaseShutdown: sv.profileKeys[charKey] = the own profile
db.char.testSettings = { profile = <own profile>, runId = <run id> | nil }   -- exists only while the mode is on; older versions ignore it
```

- Profile names: the temporary profile is `DDT test`; the fallback when a record names nothing usable is `Default`. Never save the temporary name to the profile key.
- Entries (read only, no log line, scalars of at most 100 characters, registered at login, never at file scope): `trainer` = `rows=<n>` for the open trainer window (nothing when no services are readable), `version` = major*10000 + minor*100 + patch (1.0.0 is 10000, 1.1.0 is 10100; nothing when unreadable), `testsettings` = `on`|`off`, `setting <key>` = what `/ddt get <key>` prints, or `marks` (`none`, `40`, `60` or `40, 60`) or `allowed` (a count); nothing for an unknown key.
- Commands: `CheckThat.Commands("DontDoThat", { "/ddt", "/dontdothat" })` at login, after the run hook and before the entries. The plans have no `commands:` key (it would raise their `needs` to CheckThat 1.0.0). A success writes no line. The TOCs list no `OptionalDeps: CheckThat`: the addon registers at `PLAYER_LOGIN`, so load order does not matter.
- Run hook: `start` with a new run id turns the mode on (the same id changes nothing, a missing id is ignored), `end` turns it off. After a CheckThat error only `end` still restores.
- Log lines (English, stable wording; a reworded line is a plan change): `debug log turned on`, `debug log turned off`, `profile reset`, `profile copied`, `test settings: on (own settings put aside)`, `test settings: reset to defaults`, `test settings: off (own settings restored)`, `test settings: on at login`, `test settings: restored at login`, `test settings: temporary profile removed at login`, `test settings: another run started`, `test settings: run already seen`, `test settings: run start without an id`, `test settings: run ended: <reason>`, `test settings: FAILED: <why>`, `checkthat: entries registered: <n>`, `checkthat: run hook registered`, `checkthat: run hook not available`, `checkthat: run hook refused`, `checkthat: commands refused`, `checkthat: FAILED: <why>`. Purchase lines: `items: vendor row <n> changed while the question was open, purchase dropped` (the vendor row changed before Accept), `items: purchase call made` and `items: purchase call dropped`, or `items: purchase call refused by the game` (every vendor and auction purchase call, asked about or not; not written when the player declines), `items: price limit for <item ID> set from <copper> each` (a matching debit set or updated an allowed price), `confirm: training call made for row <n>` (every Forever trainer purchase through the addon's Train button) and `confirm: profession dialog opened for row <n>`. The login restore runs before debug is on again, so its line is not logged unless the mode was kept; the saved `profileKeys` value is the evidence for a restore.
- New entries retain numeric epoch `t`. The `msg` field starts with `HH:MM:SS [DontDoThat] [DEBUG] [Log] ` in the shared logger. Prior entries are unchanged. Local chat uses FormatChatLine and never receives a recording feed.
- Shared UI evidence includes `settings: shared window opened <page>`, `settings: <page> failed during <phase>`, `report: shared copy opened` and `popup: busy, second purchase deferred`. The report has no character, realm or profile names. Vendor row validation includes bundle size.
- The debug log defaults to 500 entries (`DEFAULT_MAX` in Debug/Log.lua). A plan step that needs a line must not rely on one written earlier than that.
- The Settings header reads `Profile: <name>` for a normal profile and `Test settings` for the temporary profile. The header escapes each vertical bar once.
- Chat lines name the profile in use: `Profile in use: <name> (your own|temporary).` at login, `Profile changed. Profile in use: <name> (your own|temporary).` at a switch the addon did not make; its own messages (on, reset, off, not on, restored, kept) say the same.

Nil reads in the fake client (`ct test` and `ct offline`)

Source: CheckThat's census manifests, Era 1.15.9.70576 and Forever 1.60.1.71139. Lists from `make test-ct`. Each global the addon's files read as nil is guarded. The Forever `GetItemInfo` read was a bug until the commodity purchase fell back to `C_Item.GetItemInfo` (the question named the item `[nil]`). Recheck after a change to the adapter or to a fake-client surface.

- **Absent from the real client, read through a guard** (type check or `call`, then nil or the other client's path): Era lacks `C_Bank`, `C_ClassTalents`, `C_SkillInfo`, `C_Trainer` and `RegionalUniqueNamesEnabled`. Forever lacks `BuyStableSlot`, `ConfirmPetUnlearn`, `GetFactionInfoByID`, `GetItemInfo`, `GetItemInfoInstant`, `GetMerchantItemInfo`, `GetNumSkillLines`, `GetNumTalentTabs`, `GetSpellInfo`, `LearnPreviewTalents`, `PlaceAuctionBid`, `PurchaseSlot` and `UnitPVPRank`; the addon uses `C_Item`, `C_MerchantFrame` and `C_Reputation` there, or reads no discount.
- **Loaded with the trainer window, so not in a login census**: `ClassTrainerFrame`, `ClassTrainerFrame_Update`, `ClassTrainerFrame_InitServiceButton`, `ClassTrainerTrainButton` and `ClassTrainerSkill1`. The code hooks them only when the function exists.
- **The addon's own variable**: `DontDoThatDB` is nil until AceDB creates it at load.

## Presentation in 1.3.0

The two manifests share one generated LibThatThat 1.0.21 inventory. The full pin is in `DontDoThat/Libs/VERSIONS.txt`. LibStub chooses the highest active minor. AceDB stores profiles. AceConfigRegistry serves data through the LTT bridge. AceAddon, AceEvent, AceHook, AceConsole and CallbackHandler supply lifecycle, events, hooks and commands. There is no Ace renderer in the ZIP.

- UX10 and UX21 use one native settings window, a registered `DontDoThat` source and seven launchers. App suffixes are `_parent`, `_watch`, `_progress`, `_appearance`, `_advanced`, `_profiles` and `_about`. Advanced owns Classes, Tuning and Debug. Existing slash links select those sections. LTT owns profile presentation and confirmations. DDT validates raw keys before the AceDB operation. The active form alone resolves `allowedAdd`. A link only changes its focused draft.
- UX19 and UX32 keep the recording local. `/ddt log clear`, `/ddt clear` and **Clear recording** confirm the recording alone. **Clear purchase record** confirms the item trace alone. Escape, busy, stale and failed presentations cannot clear data. The themed LTT report window takes a fresh snapshot: a summary of known fields, and the recorded details only when the player adds them. A failed open gives one local retry message.
- UX20 and UX40 leave trainer filtering, interception, protected clicks, game dialogs and native tooltip ownership in game or host code. Native roots only anchor, move, animate and dismiss LTT components. `UI/Toast.lua` registers one `DontDoThat` source with LTT shared notices (category `money`, saved in `DontDoThatDB.notices`, scope is the profile name). Kinds are `save_gold` (high), `not_yet`, `optional` and `warning` (normal), and `sample` (temporary). A notice carries no sound: `UI/Alert.lua` plays it, at most once in the cooldown for all purchases. The key `warning` marks the live notice. The old place and look in `profile.toast` are read once for each profile (`Migrate`) and never deleted. The `appearance.toast` keys use `Look` and `SetLook` in percent. The old toast and its size and opacity rows show only when the library lacks the shared notices. `UI/Style.lua` makes the theme controller: `profile.theme` (default `classic`), `profile.look`, and `DontDoThatDB.sharedTheme`. `DontDoThatDB.lookKept` marks that `Settings.KeepOldLook` wrote `black` into the profiles from before the theme choice. With debug on, the log has `notice: <event> <kind>`, `notice: old place and look kept`, `notice: old place and look not set`, `notice: old place and look not read`, `notice: old place and look refused: <reason>`, `theme: unavailable: <reason>` and `notice: refused <reason>`.
- UX36 uses an LTT decision window for item offers and one LTT confirmation for a trainer or supported reset. The host rechecks the offer before accepting. Bank and stable slots keep Blizzard’s question if the initial price is unreadable. A changed or lost price prevents approval. An expired question releases the slot guard without counting a decline. Closing the relevant shop, leaving a trainer or replacing the profile expires pending actions. `popup: shown`, `popup: accept`, `popup: allow`, `popup: cancel` and `popup: expired` distinguish outcomes. `confirm: question unavailable, purchase deferred` requires a fresh request. Explicit warning-only settings and supported Blizzard fallbacks keep their own paths.

Run `make check` against a clean tree and verify the packaged copy with `tools/check-embeds.sh`. This repo has no policy engine. Hash, inventory, renderer and private access checks run in the existing packaging gate. Behavioral tests exercise the actual callbacks. For the optional notice matrix use `python3 tools/test-notices.py path/to/KeepThat path/to/ClosestVendor`. Keep these consumers out of DDT release dependencies.
