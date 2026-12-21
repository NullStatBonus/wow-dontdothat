local addonName, ns = ...
local L = ns.L

-- Group titles the page sorts by, so a translation changes the text and not the order.
local ALL_SPECS, OTHER, PET = L["All specs"], L["Other"], L["Pet"]

-- The settings pages. Each page is built by a pure function that returns an AceConfig group, so the
-- content can be tested without the game. Wording is for players: no internal terms.
local Options = {}
ns.Options = Options

local APP = "DontDoThat"
local TITLE = L["Don't Do That"]

local function profile() return ns.db and ns.db.profile end

-- True while test settings are on (a temporary profile is in use).
local function testOn() return ns.TestSettings ~= nil and ns.db ~= nil and ns.TestSettings.IsOn(ns.db) end

local function isOn(key)
  local p = profile()
  return p == nil or p[key] ~= false
end

-- A changed setting should show in an open trainer window straight away, not at its next refresh.
local function applyNow()
  if ns.TrainerFilter then
    pcall(ns.TrainerFilter.RebuildMenu, _G)
    pcall(ns.TrainerFilter.Refresh, _G)
  end
  if ns.TrainerOverlay and ns.TrainerOverlay.SafeRefresh then pcall(ns.TrainerOverlay.SafeRefresh, _G) end
end

-- One look for every page: a gold title and a one-line introduction, then sections (a ruled heading and
-- its items). Body text and notes share one size; notes are the one muted gray. Order numbers come from
-- the builder, so pages never space things with blank rows or hand-picked decimals.
local ACCENT = "|cffffd100"
local MUTED = "|cff9d9d9d"

local Page = {}
Page.__index = Page


-- The amber notice at the top of every page while test settings are on, with the one-click way back.
local AMBER = "|cffffb347"
local function testBanner()
  return {
    type = "group", inline = true, order = 0, name = AMBER .. L["Test settings are on"] .. "|r",
    hidden = function() return not testOn() end,
    args = {
      text = { type = "description", fontSize = "medium", width = "full", order = 1,
        name = function()
          if not ns.TestSettings then return " " end
          return L["You are using a temporary profile with default settings. Anything you change here is thrown away when test settings end. Your own profile %s is safe and unchanged."]:format(
            ns.TestSettings.Shown(ns.TestSettings.OwnProfile(ns.db)))
        end },
      restore = { type = "execute", order = 2, name = L["Restore my settings"],
        func = function()
          if ns.addon and ns.addon.TestSettingsDeps and testOn() then
            ns.TestSettings.Command(ns.db, ns.addon:TestSettingsDeps(), "off")
          end
        end },
      note = { type = "description", fontSize = "medium", width = "full", order = 3,
        name = "|cff9d9d9d" .. L["Also restores on its own at your next login unless a CheckThat run is open."] .. "|r" },
    },
  }
end

local function newPage(name, order, title, intro)
  local page = setmetatable({ args = {}, n = 0, name = name, order = order }, Page)
  page.args.testBanner = testBanner()
  page:add("title", { type = "description", fontSize = "large", width = "full", name = ACCENT .. title .. "|r" })
  if intro then page:text("intro", intro) end
  page.lead = page.n -- items before the first section: the title and introduction
  return page
end

function Page:add(key, widget)
  self.n = self.n + 1
  widget.order = self.n
  self.args[key] = widget
  return widget
end
-- A ruled heading, with a blank line above it once something precedes it.
function Page:section(key, name)
  if self.n > self.lead and self.lastGap ~= self.n then self:gap() end
  return self:add(key, { type = "header", name = name })
end
function Page:text(key, body) return self:add(key, { type = "description", fontSize = "medium", width = "full", name = body }) end
function Page:note(key, body) return self:text(key, MUTED .. body .. "|r") end
-- A blank line between items that would otherwise run together, and above each section heading.
function Page:gap()
  local gap = self:add("gap" .. self.n, { type = "description", fontSize = "medium", width = "full", name = " " })
  self.lastGap = self.n
  return gap
end

function Page:toggle(key, name, desc, get, set)
  -- inline: the explanation is shown under the checkbox, not only on hover.
  return self:add(key, { type = "toggle", width = "full", name = name, desc = desc, descStyle = "inline", get = get, set = set })
end

function Page:group(extra)
  local group = { type = "group", name = self.name, order = self.order, args = self.args }
  for k, v in pairs(extra or {}) do group[k] = v end
  return group
end

-- A toggle bound to a plain profile key; on unless saved as false.
local function profileToggle(page, key, name, desc, field)
  return page:toggle(key, name, desc,
    function() return isOn(field) end,
    function(_, value)
      local p = profile()
      if p then p[field] = value end
      applyNow()
    end)
end

local function money(copper)
  return ns.UIHelpers and ns.UIHelpers.FormatMoney(copper) or tostring(copper)
end

local PRICE_NOTE = L["Prices: from your trainers, else Wowhead's lists, else an estimate."]

-- Whole gold, in gold: "226g", or the exact amount below 1g. For totals where silver and copper are noise.
local function bigMoney(copper)
  if type(copper) ~= "number" then return " " end
  if copper < 10000 then return "|cffffd100" .. (money(copper) or "0c") .. "|r" end
  return ("|cffffd100%sg|r"):format((tostring(math.floor(copper / 10000)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")))
end

-- One bulleted figure: a coloured label, then its amount.
local function figure(label, hex, amountText)
  return ("\226\128\162 |cff%s%s|r   %s"):format(hex, label, amountText)
end

-- What a switch is worth in gold: the savings with it on minus with it off, up to the stop-after mount, for
-- the player's character, or for another class built from its settings. nil when it can't be worked out.
local worthMemo, worthCount = {}, 0

-- A redraw asks the same question many times; answers are reused for a quarter of a second. Without a clock, never reused.
local recentAnswers = {}
local function recent(key, compute)
  local now = ns.Adapter and ns.Adapter.ReadTime() or nil
  local held = recentAnswers[key]
  if now and held and now - held.at < 0.25 then return held.value end
  local value = compute()
  recentAnswers[key] = { at = now or -1, value = value }
  return value
end

local function savingsProfile(classKey)
  local ok, p = pcall(function() return recent("profile", function() return ns.Context and ns.Context.Profile(_G) end) end)
  if ok and p and (classKey == nil or p.class == classKey) then return p end
  if not classKey or not ns.Settings or not ns.Rules then return nil end
  local data = ns.Rules.GetClass(classKey)
  if not data then return nil end
  local pick = ns.Settings.SpecOverride(classKey, data)
  return { class = classKey, plausibleSpecs = pick and { pick } or nil, rules = ns.Settings.RulesFor(classKey) }
end

-- Everything that can change a worth: the rules, the specs, the talents and the prices seen so far.
local function ruleSignature(p, stop)
  local parts = { p.class, stop, table.concat(p.plausibleSpecs or {}, ",") }
  local talents, seenPrices, priceTotal = {}, 0, 0
  for id, active in pairs(p.activeTalents or {}) do if active then talents[#talents + 1] = tostring(id) end end
  table.sort(talents)
  parts[#parts + 1] = table.concat(talents, ",")
  for _, price in pairs(ns.db and ns.db.char and ns.db.char.costCache or {}) do
    seenPrices = seenPrices + 1
    if type(price) == "number" then priceTotal = priceTotal + price end
  end
  parts[#parts + 1] = seenPrices .. "/" .. priceTotal
  parts[#parts + 1] = tostring(p.rules and p.rules.skipRevision)
  for _, bucket in ipairs({ "offAbilities", "offTags", "offKinds" }) do
    local names = {}
    for name in pairs(p.rules and p.rules[bucket] or {}) do names[#names + 1] = tostring(name) end
    table.sort(names)
    parts[#parts + 1] = table.concat(names, ",")
  end
  return table.concat(parts, "|")
end

local function worthLine(copper)
  if copper == nil then return nil end
  if copper <= 0 then return MUTED .. L["Worth nothing for your spec right now."] .. "|r" end
  return MUTED .. L["Worth about %s by your level %d mount."]:format("|r" .. bigMoney(copper) .. MUTED, ns.Settings and ns.Settings.StopAfter() or 60) .. "|r"
end

-- classKey nil means the player's own class. bucket is offKinds, offTags or offAbilities.
local function switchWorth(classKey, bucket, name)
  if not ns.Savings then return nil end
  local p = savingsProfile(classKey)
  if not p then return nil end
  local stop = ns.Settings and ns.Settings.StopAfter() or 60
  local cache = ns.db and ns.db.char and ns.db.char.costCache
  local sig = ruleSignature(p, stop)
  local key = sig .. "#" .. bucket .. "#" .. tostring(name)
  if worthMemo[key] == nil then
    if worthCount > 500 then worthMemo, worthCount = {}, 0 end
    worthCount = worthCount + 1
    local value
    if bucket == "offAbilities" then
      worthMemo["abilities#" .. sig] = worthMemo["abilities#" .. sig] or ns.Savings.ByAbility(p, stop, cache)
      value = worthMemo["abilities#" .. sig][name] or 0
    else
      value = ns.Savings.Worth(p, stop, cache, bucket, name)
    end
    worthMemo[key] = value
  end
  return worthMemo[key]
end

-- A switch's explanation with its gold value beneath it.
local function withWorth(text, classKey, bucket, name)
  return function()
    local line = worthLine(switchWorth(classKey, bucket, name))
    if not line then return text end
    return text and (text .. "\n" .. line) or line
  end
end

local function titleCase(word)
  return (tostring(word):lower():gsub("^%l", string.upper))
end

-- Where the player's switches are kept. Created on first write, so a missing database is just "all on".
local function ruleOff(bucket, create)
  local p = profile()
  if not p then return {} end
  if create then
    p.ruleOff = p.ruleOff or {}
    p.ruleOff[bucket] = p.ruleOff[bucket] or {}
  end
  return p.ruleOff and p.ruleOff[bucket] or {}
end

local function isOff(bucket, class, name)
  local per = ruleOff(bucket)[class]
  return per ~= nil and per[name] == true
end

local function setOff(bucket, class, name, off)
  local all = ruleOff(bucket, true)
  all[class] = all[class] or {}
  all[class][name] = off or nil
end

local function kindOff(kind) return ruleOff("kinds")[kind] == true end
local function setKindOff(kind, off) ruleOff("kinds", true)[kind] = off or nil end

local RULE_KINDS = {
  { key = "skipRank", name = L["Skip ranks that are a small upgrade"], desc = L["Marks a rank that is barely better than the one before it."] },
  { key = "offSpec", name = L["Mark spells for the specs you don't play"], desc = L["Marks spells that suit another talent build, based on where your points are."] },
}

---------------------------------------------------------------------------
-- Home and Tuning

-- The tuning values live under profile.tuning; created on first write.
local function tuning(create)
  local p = profile()
  if not p then return {} end
  if create and not p.tuning then p.tuning = {} end
  return p.tuning or {}
end

local TIER_CHOICES = {
  { key = "defer", name = L["Save your gold"], desc = L["Things you won't need until later. This is what the addon always warned about."] },
  { key = "deferLow", name = L["Not worth buying yet"], desc = L["Low-value spells. Marked, but they don't get in your way unless you tick this."] },
  { key = "info", name = L["Optional"], desc = L["Handy now and then, but you can get by without them."] },
}

local function promptTiers()
  if ns.Settings then return ns.Settings.PromptTiers() end
  return { defer = true, deferLow = false, info = false }
end

local MUTED_TEXT = "|cff9d9d9d"
local NAME_TEXT = "|cffffd100"

-- A level's name in gold, then what it does in gray, on one line.
local function levelLabel(name, detail)
  return NAME_TEXT .. name .. "|r  " .. MUTED_TEXT .. detail .. "|r"
end

local NUDGE_CARDS = {
  {id="mark", title=L["Mark it, but let me buy"], description=L["Shows an (i) and never asks."]},
  {id="ask", title=L["Ask me first"], description=L["Also asks \"Buy anyway?\" before you buy."]},
  {id="everything", title=L["Ask me about everything"], description=L["Also asks about low-value and optional things."]},
}
local NUDGE_LEVELS = {}
for _, card in ipairs(NUDGE_CARDS) do NUDGE_LEVELS[card.id] = levelLabel(card.title, card.description) end

-- "Marks are on. It asks about Save your gold and Optional." for the saved values behind a Custom choice.
function Options.CustomDetail()
  local parts = { isOn("warnings") and L["Marks are on."] or L["Marks are off."] }
  if not isOn("blockingConfirmations") then
    parts[#parts + 1] = L["It never asks."]
  else
    local asked = {}
    local tiers = promptTiers()
    for _, info in ipairs(TIER_CHOICES) do
      if tiers[info.key] then asked[#asked + 1] = info.name end
    end
    if #asked == 0 then parts[#parts + 1] = L["It asks about nothing."]
    else parts[#parts + 1] = L["It asks about %s."]:format((table.concat(asked, ", "):gsub(", ([^,]*)$", " " .. L["and"] .. " %1"))) end
  end
  return table.concat(parts, " ")
end

local function isCustom() return ns.Settings and ns.Settings.Nudge() == "custom" end

local function resetScope()
  local db, ts = ns.db, ns.TestSettings
  if not (db and ts and ns.Settings and type(db.profile)=="table" and type(db.char)=="table") then return end
  local name, temporary = ts.Current(db)
  if not ts.ValidName(name) or not name:find("%S") then return end
  if not temporary and db.char.testSettings ~= nil then return end
  return name, temporary
end

local function resetSummary()
  local name, temporary = resetScope()
  if not name then return L["Cannot verify the active profile. Restore your settings or reload before resetting."] end
  if temporary then
    return L["Reset only these temporary test settings? Your saved profile and this character's Always Allow items are kept."]
  end
  return L["Restore defaults for %s and clear this character's Always Allow items? Other characters keep their lists."]:format(ns.TestSettings.Shown(name))
end

function Options.Home()
  local off = function() return not isOn("enabled") end
  local page = newPage(L["Home"], 1, L["Don't Do That"],
    L["Keeps you from spending gold on things you don't need yet, so you can afford your level 40 and level 60 mounts."])

  profileToggle(page, "enabled", L["Turn on Don't Do That"], L["Turn this off to pause all warnings."], "enabled")

  page:section("nudgeHeader", L["When you're about to buy something that can wait"])
  page:note("nudgeHeaderHelp", L["Choose how often you want to confirm a purchase."])
  page:add("nudge", {
    type = "select", style = "radio", width = "full", name = "",
    values = function()
      local values = { mark = NUDGE_LEVELS.mark, ask = NUDGE_LEVELS.ask, everything = NUDGE_LEVELS.everything }
      if isCustom() then values.custom = levelLabel(L["Custom"], Options.CustomDetail()) end
      return values
    end,
    sorting = function()
      if isCustom() then return { "mark", "ask", "everything", "custom" } end
      return { "mark", "ask", "everything" }
    end,
    get = function() return ns.Settings and ns.Settings.Nudge() or "ask" end,
    set = function(_, value)
      if ns.Settings then ns.Settings.SetNudge(value) end
      applyNow()
    end,
  })
  page:add("customNote", { type = "description", fontSize = "medium", width = "full",
    hidden = function() return not isCustom() end,
    name = MUTED .. L["Pick a level above to set these again, or fine-tune them under Advanced > Tuning.|r"] })

  page:section("stopHeader", L["When to stop warning me"])
  page:note("stopHeaderHelp", L["Choose the mount milestone that ends reminders."])
  page:add("stopAfter", {
    type = "select", width = 1.5, name = "",
    values = { [60] = L["After my level 60 mount"], [40] = L["After my level 40 mount"] }, sorting = { 60, 40 },
    get = function() return ns.Settings and ns.Settings.StopAfter() or 60 end,
    set = function(_, value) tuning(true).stopAfter = value; applyNow() end,
  })

  page:section("bannerHeader", L["On-screen message"])
  page:note("bannerHeaderHelp", L["Choose the look in Appearance under Warnings."])
  page:toggle("banner", L["Show a message on screen"],
    L["When you try to buy something you should wait on and no question is asked, a message says why. Choose its look under Appearance > Warnings."],
    function() local p = profile(); return not (p and p.alert and p.alert.banner == false) end,
    function(_, value)
      local p = profile()
      if p then p.alert = p.alert or {}; p.alert.banner = value end
    end)
  page:section("resetHeader", L["Start over"])
  page:note("resetHeaderHelp", L["Restore the original warning choices."])
  page:add("resetAll", {
    type = "execute", name = L["Reset all settings"],
    desc = L["Your tally and progress are kept. Reset in Profiles leaves Always Allow items alone."],
    confirm = true, confirmText = resetSummary(), disabled = function() return not resetScope() end,
    func = function()
      local name, temporary = resetScope()
      if not name then return end
      ns.Settings.ResetAll()
      local allowed = ns.db.char.allowedItems
      if type(allowed) == "table" and not temporary then for id in pairs(allowed) do allowed[id] = nil end end
      if ns.Toast and ns.Toast.ResetPosition then pcall(ns.Toast.ResetPosition) end -- ends a Move in progress, so Done cannot save the old position again
      applyNow()
      Options.Rebuild() -- built again: Classes lists the skips of the default revision, not the one picked before
    end,
  })

  page.args.nudge.disabled = off
  page.args.stopAfter.disabled = off
  page.args.banner.disabled = off
  return page:group()
end

function Options.Tuning()
  local off = function() return not isOn("enabled") end
  local page = newPage(L["Tuning"], 2, L["Tuning"], L["Fine-tune what counts as worth waiting on and what asks you first."])

  page:section("marksHeader", L["Marks and questions"])
  page:note("marksHeaderHelp", L["Decide how to flag purchases you can delay."])
  profileToggle(page, "warnings", L["Mark things to wait on"], L["Shows a colored (i) next to anything you can wait on. Hover it for the reason and the cost."], "warnings")
  profileToggle(page, "blocking", L["Ask before buying"], L["Asks \"Buy anyway?\" before you buy something you should wait on. You can always say yes."], "blockingConfirmations")

  page:section("countsHeader", L["What counts"])
  page:note("countsHeaderHelp", L["Choose which spell upgrades can wait."])
  for _, kind in ipairs(RULE_KINDS) do
    page:toggle("kind_" .. kind.key, kind.name, withWorth(kind.desc, nil, "offKinds", kind.key),
      function() return not kindOff(kind.key) end,
      function(_, value) setKindOff(kind.key, not value); applyNow() end)
  end

  if ns.SkipRevision then
    page:section("revisionHeader", L["Skip list"])
  page:note("revisionHeaderHelp", L["Choose the advice used to mark spells."])
    local newest = ns.SkipRevision.Newest()
    local values, order = {}, {}
    for _, rev in ipairs(ns.SkipRevision.Available()) do
      local text = rev == newest and L["Revision %d (default): %s"] or L["Revision %d: %s"]
      values[rev] = text:format(rev, ns.SkipRevision.Describe(rev))
      order[#order + 1] = rev
    end
    page:add("skipRevision", {
      type = "select", width = "double", name = L["Which skip list should be used?"],
      desc = L["Which ranks to skip is decided by a numbered revision of the skip list. Pick an earlier one to go back to what an older version advised."],
      values = values, sorting = order,
      get = function() return ns.SkipRevision.InUse() end,
      set = function(_, value) ns.Settings.SetSkipRevision(value); applyNow(); Options.Rebuild() end,
    })
    page:note("revisionNote", L["Each class under Advanced > Classes lists the ranks to skip for the revision you pick, with the reason for each."])
  end

  page:section("tiersHeader", L["Ask and warn about"])
  page:note("tiersHeaderHelp", L["Set the kinds of advice that trigger a warning."])
  for _, info in ipairs(TIER_CHOICES) do
    page:toggle("tier_" .. info.key, info.name, info.desc,
      function() return promptTiers()[info.key] == true end,
      function(_, value)
        local t = tuning(true)
        t.promptTiers = t.promptTiers or {}
        t.promptTiers[info.key] = value
      end)
  end
  page:note("tiersNote", L["Leave all three empty to be asked about nothing. The (i) marks and tooltips still show."])

  for _, key in ipairs({ "warnings", "blocking", "kind_skipRank", "kind_offSpec", "skipRevision",
      "tier_defer", "tier_deferLow", "tier_info" }) do
    if page.args[key] then page.args[key].disabled = off end
  end
  return page:group()
end

---------------------------------------------------------------------------
-- Appearance: Warnings, Explanations and Sound

-- The picker's entries in display order: common sounds first, then sound packs.
local function soundEntries()
  if ns.SoundList then return ns.SoundList.Entries(_G) end
  local out = {}
  for _, entry in ipairs((ns.Sounds and ns.Sounds.list) or {}) do out[#out + 1] = { key = entry.key, label = entry.label } end
  return out
end

function Options.SoundChoices()
  local values = {}
  for _, entry in ipairs(soundEntries()) do values[entry.key] = entry.label end
  return values
end

function Options.SoundOrder()
  local keys = {}
  for _, entry in ipairs(soundEntries()) do keys[#keys + 1] = entry.key end
  return keys
end

local function alertSettings()
  if ns.TrainerConfirm and ns.TrainerConfirm.AlertSettings then return ns.TrainerConfirm.AlertSettings() end
  return {}
end

local CHANNEL_CHOICES = { Master = L["Master"], SFX = L["Sound effects"], Music = L["Music"], Ambience = L["Ambience"], Dialog = L["Dialog"] }
local CHANNEL_ORDER = { "Master", "SFX", "Music", "Ambience", "Dialog" }

local function alert() local p = profile(); return p and p.alert or {} end
local function setAlert(field, value)
  local p = profile()
  if p then p.alert = p.alert or {}; p.alert[field] = value end
end

-- Calls ns[module][fn] only when that module and function exist: these screens are built alongside this page.
local function call(module, fn, ...)
  local m = ns[module]
  if m and type(m[fn]) == "function" then pcall(m[fn], ...) end
end

-- A tab of Appearance: its purpose first, then its sections. The tab label already names it, so no title.
local function newTab(name, order, intro)
  local page = setmetatable({ args = {}, n = 0, name = name, order = order }, Page)
  page:text("intro", intro)
  page.lead = page.n
  return page
end

-- A percent slider bound to profile[surface][field].
local function percentSlider(page, key, surface, field, name, desc, min, max, onChange)
  return page:add(key, {
    type = "range", width = 1.5, name = name, desc = desc, min = min, max = max, step = 1, bigStep = 5,
    get = function()
      local p = profile()
      local v = p and p[surface] and p[surface][field]
      return type(v) == "number" and v or 100
    end,
    set = function(_, value)
      local p = profile()
      if not p then return end
      p[surface] = p[surface] or {}
      p[surface][field] = math.floor(value + 0.5)
      if onChange then onChange() end
    end,
  })
end

local function isWarningStyle() return ns.Settings and ns.Settings.WarningStyle and ns.Settings.WarningStyle() == "warning" end
local function messagesShown() return isOn("enabled") and alert().banner ~= false end

function Options.Warnings()
  local page = newTab(L["Warnings"], 1,
    L["How a warning looks when you try to buy something you should wait on and no question is asked. Nothing here changes what is warned about."])
  page:add("messagesOff", { type = "description", fontSize = "medium", width = "full",
    hidden = messagesShown,
    name = MUTED .. L["On-screen messages are off. Turn them on in Home. You can still preview a message."] .. "|r" })

  page:section("styleHeader", L["Style"])
  page:add("style", {
    type = "select", width = 1.5, name = L["Message style"],
    desc = L["Toast is a small box near the top of the screen. Warning is the large message in the middle."],
    values = { toast = L["Toast"], warning = L["Warning"] }, sorting = { "toast", "warning" },
    get = function() return ns.Settings and ns.Settings.WarningStyle() or "toast" end,
    set = function(_, value) setAlert("style", value) end,
  })
  page:add("preview", {
    type = "execute", name = L["Preview"], desc = L["Shows a sample in the chosen style. Nothing is bought and no warning is counted."],
    func = function() call("Demo", "Preview", isWarningStyle() and "warning" or "toast", true) end,
  })

  page:section("toastHeader", L["Toast"])
  page:add("warningLook", { type = "description", fontSize = "medium", width = "full",
    hidden = function() return not isWarningStyle() end,
    name = MUTED .. L["Warning uses the game's large message in the middle of the screen, so it has no look or position settings. Your toast settings are kept for when you switch back."] .. "|r" })
  local toastOnly = {}
  local function toastControl(widget) toastOnly[#toastOnly + 1] = widget; return widget end
  toastControl(page:note("toastContext", L["Background opacity sets the box behind the text; at 0 only the text and icon show. Text and icon opacity sets the words and the icon. Scale 100 is the normal size."]))
  local refresh = function() call("Toast", "Refresh") end
  toastControl(percentSlider(page, "toastBg", "toast", "bgAlpha", L["Background opacity"], L["How solid the box behind the toast is, in percent."], 0, 100, refresh))
  toastControl(percentSlider(page, "toastText", "toast", "textAlpha", L["Text and icon opacity"], L["How solid the toast's words and icon are, in percent."], 0, 100, refresh))
  toastControl(percentSlider(page, "toastScale", "toast", "scale", L["Scale"], L["The toast's size, in percent of normal."], 50, 200, refresh))
  toastControl(page:add("move", {
    type = "execute", name = L["Move"], desc = L["Drag the sample toast where you want it. Done saves the place; Cancel or Escape puts it back."],
    func = function() call("Toast", "StartMove") end,
  }))
  toastControl(page:add("resetPosition", {
    type = "execute", name = L["Reset position"], desc = L["Puts the toast back in its starting place. No other setting changes."],
    func = function() call("Toast", "ResetPosition") end,
  }))
  for _, widget in ipairs(toastOnly) do widget.hidden = isWarningStyle end

  page:section("chatHeader", L["Chat"])
  page:toggle("chat", L["Also note warnings in chat"],
    L["Adds one line to chat for every warning, even when a question is asked or the sound is off."],
    function() return alert().chat ~= false end,
    function(_, value) setAlert("chat", value) end)

  page:section("cooldownHeader", L["How often"])
  page:add("cooldown", {
    type = "range", width = 1.5, name = L["Seconds between warnings for the same thing"],
    min = 1, max = 30, step = 1,
    get = function() return alert().cooldown or 3 end,
    set = function(_, value) setAlert("cooldown", value) end,
  })
  page:note("cooldownNote", L["This delay applies to sound, on-screen messages and chat for the same purchase. Questions still appear."])

  local off = function() return not isOn("enabled") end
  for _, key in ipairs({ "cooldown", "style", "toastBg", "toastText", "toastScale", "chat" }) do page.args[key].disabled = off end
  return page:group()
end

function Options.Explanations()
  local page = newTab(L["Explanations"], 2,
    L["How the message looks when you click an (i) to keep it open. It stays by its mark until you close it."])
  page:add("marksOff", { type = "description", fontSize = "medium", width = "full",
    hidden = function() return isOn("enabled") and isOn("warnings") end,
    name = MUTED .. L["Marks are off (Advanced > Tuning), so no (i) shows during play. Your choices here are kept, and Preview still works."] .. "|r" })
  page:section("lookHeader", L["Look"])
  page:note("lookContext", L["Background opacity sets the box behind the text; at 0 only the text shows. Text and icon opacity sets the words. Scale 100 is the normal size."])
  local refresh = function() call("InfoBubble", "RefreshAppearance") end
  percentSlider(page, "explanationBg", "explanation", "bgAlpha", L["Background opacity"], L["How solid the box behind the explanation is, in percent."], 0, 100, refresh)
  percentSlider(page, "explanationText", "explanation", "textAlpha", L["Text and icon opacity"], L["How solid the explanation's words are, in percent."], 0, 100, refresh)
  percentSlider(page, "explanationScale", "explanation", "scale", L["Scale"], L["The explanation's size, in percent of normal."], 50, 200, refresh)
  page:add("preview", {
    type = "execute", name = L["Preview"], desc = L["Shows a sample explanation. Nothing is bought."],
    func = function() call("Demo", "Preview", "explanation") end,
  })
  local off = function() return not isOn("enabled") end
  for _, key in ipairs({ "explanationBg", "explanationText", "explanationScale" }) do page.args[key].disabled = off end
  return page:group()
end

function Options.Sound()
  local function soundKey()
    local key = alert().sound
    if key == nil or key == "default" then return ns.Sounds and ns.Sounds.default end
    return key
  end
  local page = newTab(L["Sound"], 3,
    L["Choose a warning sound or Silent. This does not change messages, chat or purchase questions."])

  page:toggle("alerts", L["Play a warning sound"], L["Plays a sound when you try to buy something you should wait on."],
    function() return isOn("alerts") end, function(_, value) if profile() then profile().alerts = value end end)

  page:section("soundHeader", L["Warning sound"])
  page:add("sound", {
    type = "select", width = 1.5, name = L["Sound"],
    values = Options.SoundChoices, sorting = Options.SoundOrder,
    get = soundKey, set = function(_, value) setAlert("sound", value) end,
  })
  page:add("channel", {
    type = "select", width = 1.5, name = L["Volume channel"],
    desc = L["Which of the game's volume sliders controls this sound."],
    values = CHANNEL_CHOICES, sorting = CHANNEL_ORDER,
    get = function() local c = alert().channel; return CHANNEL_CHOICES[c] and c or "Master" end,
    set = function(_, value) setAlert("channel", value) end,
  })
  page:add("test", {
    type = "execute", name = L["Play"],
    func = function() if ns.Alert then pcall(ns.Alert.PlaySound, soundKey(), alertSettings()) end end,
  })
  page:note("soundNote", L["The Master channel plays even when sound effects are muted."])

  local function quiet() return not isOn("enabled") or not isOn("alerts") end
  page.args.alerts.disabled = function() return not isOn("enabled") end
  -- Play sound stays available: it is an explicit preview, not a warning.
  for _, key in ipairs({ "sound", "channel" }) do page.args[key].disabled = quiet end
  return page:group()
end

-- Warnings, Explanations and Sound as tabs under one intro.
function Options.Appearance()
  local page = newPage(L["Appearance"], 4, L["Appearance"],
    L["How warnings, explanations and the warning sound look and sound. What is warned about is set on Home and What to watch."])
  local warnings, explanations, sound = Options.Warnings(), Options.Explanations(), Options.Sound()
  warnings.order, explanations.order, sound.order = 10, 11, 12 -- after the introduction
  page.args.warnings, page.args.explanations, page.args.sound = warnings, explanations, sound
  return page:group({ childGroups = "tab" })
end

---------------------------------------------------------------------------
-- Rules: a tree of class > category > one spell per line, each with its icon and a switch.

local ICON_SIZE = 28
local SEVERITY = { deferLow = 1, defer = 2 }

local function sortedKeys(t)
  local keys = {}
  for k in pairs(t or {}) do keys[#keys + 1] = k end
  table.sort(keys)
  return keys
end

local function byName(items)
  -- By name, then by the first rank a line lists, so one spell's lines run in rank order whatever the sort does with ties.
  table.sort(items, function(x, y)
    if x.name ~= y.name then return x.name < y.name end
    if (x.firstRank or 0) ~= (y.firstRank or 0) then return (x.firstRank or 0) < (y.firstRank or 0) end
    return tostring(x.id) < tostring(y.id)
  end)
  return items
end

-- Groups a class's abilities by what the player is told. Pure; used by the page and by tests.
-- Every entry is { name = , detail = } where detail is the plain-language reason, if any.
-- Specs of a class in tree order: { { key =, name = }, ... }.
local function orderedSpecs(data)
  local list = {}
  for key, spec in pairs(data.specs or {}) do list[#list + 1] = { key = key, name = spec.name or key, tree = spec.tree or 0 } end
  table.sort(list, function(a, b) if a.tree ~= b.tree then return a.tree < b.tree end return a.key < b.key end)
  return list
end

local TAG_LABELS = {
  PvP = L["Spells for fighting players"],
  RaidGroup = L["Spells for groups and raids"],
  LowValue = L["Spells that rarely help"],
  Endgame = L["Spells for level 60"],
}

-- Group titles run: All specs, the specs or tag headings, Other, then Pet.
local function titleRank(title)
  if title == ALL_SPECS then return 0 elseif title == OTHER then return 2 elseif title == PET then return 3 end
  return 1
end

-- Splits entries into titled groups: { { title =, entries = }, ... } in title order, entries by name.
local function buildGroups(entries, titleOf)
  local groups, order = {}, {}
  for _, entry in ipairs(entries) do
    local title = titleOf(entry)
    if not groups[title] then groups[title] = {}; order[#order + 1] = title end
    table.insert(groups[title], entry)
  end
  table.sort(order, function(a, b)
    if titleRank(a) ~= titleRank(b) then return titleRank(a) < titleRank(b) end
    return a < b
  end)
  local out = {}
  for _, title in ipairs(order) do out[#out + 1] = { title = title, entries = byName(groups[title]) } end
  return out
end

local function setOf(list)
  local out = {}
  for _, name in ipairs(list or {}) do out[name] = true end
  return out
end

-- A line on the rules page: the family ID (what switches and worths are keyed by) and the name the client shows for it.
local function entryFor(data, id, detail)
  return { id = id, name = ns.SpellData.DisplayName(data.class, id) or tostring(id), detail = detail }
end

function Options.ClassSummary(data, revision)
  local keep, wait, low, skipped = {}, {}, {}, {}
  local best, tagOf = {}, {}
  local specs = orderedSpecs(data)
  -- Rotation lists come first in the engine, so a spell in one is never shown by its tag.
  local coreBy, sitBy = {}, {}
  for key, spec in pairs(data.specs or {}) do
    for _, id in ipairs(spec.rotation.core or {}) do coreBy[id] = coreBy[id] or {}; coreBy[id][key] = true end
    for _, id in ipairs(spec.rotation.situational or {}) do sitBy[id] = sitBy[id] or {}; sitBy[id][key] = true end
  end
  for id, tags in pairs(data.tags or {}) do
    for _, tag in ipairs(tags) do
      local tier = data.tagTiers and data.tagTiers[tag]
      if tier and SEVERITY[tier] and SEVERITY[tier] > (best[id] and SEVERITY[best[id]] or 0) then
        best[id], tagOf[id] = tier, tag
      end
    end
  end
  local keepBy = {}
  for id in pairs(coreBy) do keepBy[id] = coreBy[id] end
  local allSpecs = {}
  for _, spec in ipairs(specs) do allSpecs[spec.key] = true end
  for id, tier in pairs(data.overrides or {}) do
    if tier == "keep" then
      keepBy[id] = allSpecs
      best[id] = nil
    elseif SEVERITY[tier] then
      best[id], tagOf[id] = tier, nil
    end
  end
  for id in pairs(keepBy) do keep[#keep + 1] = entryFor(data, id); best[id] = nil end
  local optionalBy, optional = {}, {}
  for id, used in pairs(sitBy) do
    if not keepBy[id] then optionalBy[id] = used; optional[#optional + 1] = entryFor(data, id); best[id] = nil end
  end
  for id, tier in pairs(best) do
    if not (coreBy[id] or sitBy[id]) then
      local entry = entryFor(data, id, ns.Rules.WhyWait(data, id, tagOf[id]))
      entry.tag = tagOf[id]
      if tier == "defer" then wait[#wait + 1] = entry else low[#low + 1] = entry end
    end
  end
  -- Ranks to skip: one line per spell and reason, from the revision in use. A rank skipped for some specs only is
  -- listed under those specs; the reason and where it came from are shown with it.
  revision = revision or (ns.SkipRevision and ns.SkipRevision.InUse()) or ns.Rules.NewestRevision()
  local flat = data.skipRevisions and data.skipRevisions[revision] or {}
  local specKeys = {}
  for _, spec in ipairs(specs) do specKeys[#specKeys + 1] = spec.key end
  for id, ranks in pairs(flat) do
    local lines, order = {}, {}
    for _, rank in ipairs(sortedKeys(ranks)) do
      for _, e in ipairs(ranks[rank]) do
        local specSet, listed = {}, e.specs or specKeys
        for _, key in ipairs(listed) do specSet[key] = true end
        local reason, source = ns.Rules.SkipReason(e.reason), ns.Rules.SkipSource(e.source)
        local lineKey = reason .. "|" .. source .. "|" .. table.concat(sortedKeys(specSet), ",")
        if not lines[lineKey] then
          lines[lineKey] = { reason = reason, source = source, specs = specSet, ranks = {} }
          order[#order + 1] = lineKey
        end
        table.insert(lines[lineKey].ranks, tostring(rank))
      end
    end
    for _, lineKey in ipairs(order) do
      local line = lines[lineKey]
      local entry = entryFor(data, id, (L["Skip rank%s %s. %s %s"]):format(#line.ranks > 1 and "s" or "", table.concat(line.ranks, ", "), line.reason, line.source))
      entry.specs = line.specs
      entry.ranks = line.ranks
      entry.firstRank = tonumber(line.ranks[1])
      skipped[#skipped + 1] = entry
    end
  end
  -- General skills (Auto Shot, Dual Wield) are left off the page; pet spells sit under Pet, not under a spec.
  local general, pet = setOf(data.general), setOf(data.pet)
  local function without(list)
    local out = {}
    for _, entry in ipairs(list) do if not general[entry.id] then out[#out + 1] = entry end end
    return out
  end
  local function specTitle(used)
    local titles, count = {}, 0
    for _, spec in ipairs(specs) do
      if used[spec.key] then titles[#titles + 1] = spec.name; count = count + 1 end
    end
    if count == 0 then return OTHER end
    return (count == #specs) and ALL_SPECS or table.concat(titles, ", ")
  end
  local function bySpec(usedBy)
    return function(entry)
      if pet[entry.id] then return PET end
      return usedBy[entry.id] and specTitle(usedBy[entry.id]) or OTHER
    end
  end
  local function byTag(entry)
    if pet[entry.id] then return PET end
    return TAG_LABELS[tagOf[entry.id]] or OTHER
  end
  local usedBy = {}
  for id, used in pairs(coreBy) do usedBy[id] = used end
  for id, used in pairs(sitBy) do usedBy[id] = usedBy[id] or used end
  keep, optional, wait, low, skipped = without(keep), without(optional), without(wait), without(low), without(skipped)
  return { keep = byName(keep), optional = byName(optional), wait = byName(wait), low = byName(low), skipped = byName(skipped),
    keepGroups = buildGroups(keep, bySpec(keepBy)), optionalGroups = buildGroups(optional, bySpec(optionalBy)),
    waitGroups = buildGroups(wait, byTag), lowGroups = buildGroups(low, byTag),
    skippedGroups = buildGroups(skipped, function(entry) if pet[entry.id] then return PET end return specTitle(entry.specs) end),
    revision = revision }
end

-- A read-only line: name, then the reason beneath it, with an icon.
local function item(entry, icon)
  local label = entry.name
  if entry.detail then label = label .. "\n" .. MUTED .. entry.detail .. "|r" end
  return {
    type = "description", width = "full", fontSize = "medium", name = label,
    -- Looked up when drawn, so icons learned at a trainer show up without reloading.
    image = function()
      return icon or (ns.Icons and ns.Icons.Lookup(entry.id)) or nil, ICON_SIZE, ICON_SIZE
    end,
  }
end

-- The same line with a switch: ticked means the addon watches for this ability.
local function abilityToggle(entry, classKey)
  return {
    type = "toggle", width = "full", name = entry.name, desc = withWorth(entry.detail, classKey, "offAbilities", entry.id),
    descStyle = "inline",
    image = function()
      return (ns.Icons and ns.Icons.Lookup(entry.id)) or nil, ICON_SIZE, ICON_SIZE
    end,
    get = function() return not isOff("abilities", classKey, entry.id) end,
    set = function(_, value) setOff("abilities", classKey, entry.id, not value); applyNow() end,
  }
end

-- `classKey` makes each line a switch; without it the lines are only listed.
local function category(order, title, hex, entries, empty, classKey)
  local page = { args = {}, n = 0 }
  if #entries == 0 then page.args.none = { type = "description", fontSize = "medium", width = "full", order = 0, name = MUTED .. (empty or L["Nothing here."]) .. "|r" } end
  if classKey and #entries > 0 then
    -- The switch is saved for the spell (ruleOff.abilities is keyed by spell), so a row that lists some ranks still
    -- switches every rank. Said once above the rows, because the row text names ranks.
    page.args.scopeNote = { type = "description", fontSize = "medium", width = "full", order = 0,
      name = MUTED .. L["Each switch covers every rank of the spell, not only the ranks listed here."] .. "|r" }
  end
  for i, entry in ipairs(entries) do
    page.args["item" .. i] = classKey and abilityToggle(entry, classKey) or item(entry)
    page.args["item" .. i].order = i * 2 - 1
    if not classKey then -- read-only lines get a blank line between them; switches already have room
      page.args["gap" .. i] = { type = "description", fontSize = "small", width = "full", name = " ", order = i * 2 }
    end
  end
  return { type = "group", order = order, name = ("|cff%s%s|r (%d)"):format(hex, title, #entries), args = page.args }
end

-- Like `category`, but the lines sit in one inline box per group (All specs, then each spec).
local function groupedCategory(order, title, hex, groups, empty, classKey)
  local total, args = 0, {}
  for _, g in ipairs(groups) do total = total + #g.entries end
  if total == 0 then args.none = { type = "description", fontSize = "medium", width = "full", order = 0, name = MUTED .. (empty or L["Nothing here."]) .. "|r" } end
  for i, g in ipairs(groups) do
    local box = category(i, g.title, "ffffff", g.entries, nil, classKey)
    box.inline = true
    box.name = ("%s (%d)"):format(g.title, #g.entries)
    args["group" .. i] = box
  end
  return { type = "group", order = order, arg = groups, name = ("|cff%s%s|r (%d)"):format(hex, title, total), args = args }
end

local function classChoices(key, data)
  local page = newPage(L["Your choices"], 0, L["Your choices"],
    L["Tell the addon how you play. Untick anything to stop it being marked."])
  local specNames, order = { auto = L["Automatic"] }, { "auto" }
  local specKeys = sortedKeys(data.specs)
  table.sort(specKeys, function(a, b)
    local ta, tb = data.specs[a].tree or 0, data.specs[b].tree or 0
    if ta ~= tb then return ta < tb end
    return a < b
  end)
  for _, spec in ipairs(specKeys) do
    specNames[spec] = data.specs[spec].name or spec
    order[#order + 1] = spec
  end
  page:section("specHeader", L["My spec"])
  page:add("spec", {
    type = "select", width = 1.5, name = L["Which spec do you play?"],
    desc = L["Automatic works it out from your talents."],
    values = specNames, sorting = order,
    get = function()
      local p = profile()
      local pick = p and p.specOverride and p.specOverride[key]
      return specNames[pick] and pick or "auto"
    end,
    set = function(_, value)
      local p = profile()
      if not p then return end
      p.specOverride = p.specOverride or {}
      p.specOverride[key] = value ~= "auto" and value or nil
      applyNow()
    end,
  })
  local tags = sortedKeys(data.tagTiers)
  if #tags > 0 then
    page:section("tagHeader", L["Kinds of spell to mark"])
    for _, tag in ipairs(tags) do
      page:toggle("tag_" .. tag, TAG_LABELS[tag] or tag, withWorth(data.tagReasons and data.tagReasons[tag], key, "offTags", tag),
        function() return not isOff("tags", key, tag) end,
        function(_, value) setOff("tags", key, tag, not value); applyNow() end)
    end
  end
  return page:group()
end

-- The class page's own text: what each spec could keep, and how its spells are sorted.
-- Worked out with every rule on, whatever the player has switched off, up to the level 60 mount.
local OVERVIEW_COUNTS = {
  { "keep", L["Worth buying"], "33e633" }, { "optional", L["Optional"], "66e0cc" }, { "wait", L["Save your gold"], "ff3333" },
  { "low", L["Not worth buying yet"], "ffd100" }, { "skipped", L["Ranks to skip"], "66b3ff" },
}

function Options.ClassOverview(key, s)
  local at40, at60
  local function results()
    at40 = at40 or ns.Savings.Max(key, 40)
    at60 = at60 or ns.Savings.Max(key, 60)
    return at40, at60
  end
  local page = newPage(L["Overview"], 0, L["Overview"], L["What this class could keep, and how its spells are sorted."])
  page:section("specHeader", L["Savings by spec: level 40 / level 60"])
  for i, spec in ipairs(orderedSpecs(ns.Rules.GetClass(key))) do
    page:add("spec" .. i, { type = "description", fontSize = "medium", width = "full",
      name = function()
        local a, b = results()
        local x, y = a.specs[i], b.specs[i]
        if not (x and y) then return " " end
        return figure(spec.name, "ffffff", bigMoney(x.total) .. MUTED .. " / |r" .. bigMoney(y.total))
      end })
    page:gap()
  end
  page:section("countsHeader", L["How the spells are sorted"])
  for _, c in ipairs(OVERVIEW_COUNTS) do
    page:add("count_" .. c[1], { type = "description", fontSize = "medium", width = "full",
      name = figure(c[2], c[3], "|cffffffff" .. #s[c[1]] .. "|r") })
    page:gap()
  end
  page:note("priceNote", PRICE_NOTE)
  return page.args
end

function Options.Rules()
  local classes, classCount = {}, 0
  for _, key in ipairs((ns.Rules and ns.Rules.ListClasses and ns.Rules.ListClasses()) or {}) do
    local data = ns.Rules.GetClass(key)
    if data then
      local s = Options.ClassSummary(data)
      classCount = classCount + 1
      local revisionLine = ns.SkipRevision and (L["Ranks to skip follow skip list revision %d. You can change it on the Tuning page."]):format(s.revision) or nil
      classes[key] = {
        type = "group", order = classCount + 2, name = titleCase(key), childGroups = "tree",
        args = {
          choices = classChoices(key, data),
          keep = groupedCategory(101, L["Worth buying"], "33e633", s.keepGroups),
          optional = groupedCategory(102, L["Optional"], "66e0cc", s.optionalGroups),
          wait = groupedCategory(103, L["Save your gold"], "ff3333", s.waitGroups, nil, key),
          low = groupedCategory(104, L["Not worth buying yet"], "ffd100", s.lowGroups, nil, key),
          skipped = groupedCategory(105, L["Ranks to skip"], "66b3ff", s.skippedGroups, nil, key),
        },
      }
      for argKey, widget in pairs(Options.ClassOverview(key, s)) do classes[key].args[argKey] = widget end
      if revisionLine then
        classes[key].args.revisionLine = { type = "description", order = 1, fontSize = "medium", width = "full", name = MUTED .. revisionLine .. "|r" }
      end
    end
  end

  local intro = newPage(L["Classes"], 0, L["Classes"], L["Open a class to see what the addon marks and why. Tick or untick anything to decide what you're told about."])
  for key, widget in pairs(intro.args) do classes[key] = widget end
  return { type = "group", name = L["Classes (%d)"]:format(classCount), order = 3, childGroups = "tree", args = classes }
end

---------------------------------------------------------------------------
-- Milestones

local MOUNT_ICON = "Interface\\Icons\\Ability_Mount_RidingHorse"

local function playerClass()
  local ok, player = pcall(function() return ns.Adapter and ns.Adapter.ReadPlayer(_G) end)
  return ok and player and player.class or nil
end

-- The targets for the player's class, or the defaults when it can't be told.
local function milestoneTargets(class)
  if ns.Milestones and ns.Milestones.For then return ns.Milestones.For(class) end
  return (ns.Milestones and ns.Milestones.Defaults) or {}
end

function Options.MilestoneItems(class)
  local d = milestoneTargets(class or playerClass())
  local items = {}
  if d[40] then
    local detail = (L["%s for riding and your first mount."]):format(money((d[40].riding or 0) + (d[40].mount or 0)))
    if d[40].note then detail = detail .. " " .. d[40].note end
    items[#items + 1] = { name = L["Level 40 mount"], detail = detail }
  end
  if d[60] then
    local detail = (d[60].riding or 0) > 0
      and (L["%s for riding, plus %s for each epic mount."]):format(money(d[60].riding), money(d[60].mount))
      or (L["%s for an epic mount. No riding lesson is needed."]):format(money(d[60].mount))
    if d[60].note then detail = detail .. " " .. d[60].note end
    items[#items + 1] = { name = L["Level 60 mount"], detail = detail }
  end
  return items
end

function Options.MilestoneStatus()
  local ok, p = pcall(function() return ns.Context and ns.Context.Profile(_G) end)
  if not ok or not p then return L["Log in on a supported character to see your progress."] end
  local m = p.milestone or {}
  if m.state == "finished" then
    if ns.Settings and ns.Settings.StopAfter() == 40 then
      return L["You've bought your level 40 mount, the one you chose to stop at, so the addon has stopped warning you."]
    end
    return L["You've bought your level 60 mount, so the addon has stopped warning you."]
  end
  if m.current == 60 then return L["You're saving for your level 60 mount."] end
  return L["You're saving for your level 40 mount."]
end

-- "You have 12g of the 100g you need (12%)." for the mount being saved for; nil when it can't be worked out.
function Options.MilestoneProgress(env)
  env = env or _G
  if not (ns.Milestones and type(env.GetMoney) == "function") then return nil end
  local level, goal, cut = ns.Milestones.Target(env)
  if not level then return nil end
  local okMoney, have = pcall(env.GetMoney)
  if not okMoney or type(have) ~= "number" then return nil end
  local off = cut > 0 and (" " .. L["(%d%% off for your reputation and rank)"]:format(math.floor(cut * 100 + 0.5))) or ""
  if have >= goal then
    return "|cff33e633" .. L["You have %s. That's enough for your level %d mount."]:format(money(have), level) .. "|r" .. off
  end
  return (L["You have |cffffd100%s|r of the |cffffd100%s|r you need (%d%%)."]):format(
    money(have), money(goal), math.floor(have / goal * 100)) .. off
end

function Options.Milestones()
  local page = newPage(L["Milestones"], 5, L["Milestones"], L["Review both riding goals for this character."])
  page:add("status", { type = "description", fontSize = "medium", width = "full",
    name = function() return ACCENT .. Options.MilestoneStatus() .. "|r" end })
  page:add("progress", { type = "description", fontSize = "medium", width = "full",
    name = function() return Options.MilestoneProgress(_G) or " " end })

  page:section("mountsHeading", L["The mounts"])
  page:note("mountsHeadingHelp", L["Check your progress toward the cost of riding and a mount."])
  for i, entry in ipairs(Options.MilestoneItems()) do
    page:add("mount" .. i, item(entry, MOUNT_ICON))
    page:gap()
  end
  page:note("note", L["Prices are what the addon expects and may change."])

  -- The addon reads your riding skill to know when a mount is bought. If it gets that wrong, set it here.
  -- Per character: marking a mount here never changes another character.
  local function overridden(level)
    local c = ns.db and ns.db.char
    return c ~= nil and c.milestoneOverride ~= nil and c.milestoneOverride[level] == true
  end
  local function override(level, value)
    local c = ns.db and ns.db.char
    if not c then return end
    c.milestoneOverride = c.milestoneOverride or {}
    c.milestoneOverride[level] = value or nil
    applyNow()
  end
  page:section("fixHeading", L["Not right?"])
  page:text("fix", L["If the addon doesn't notice that you bought a mount, tell it here."])
  page:toggle("have40", L["I've already bought my level 40 mount"], nil,
    function() return overridden(40) end, function(_, value) override(40, value) end)
  page:toggle("have60", L["I've already bought my level 60 mount"], nil,
    function() return overridden(60) end, function(_, value) override(60, value) end)
  return page:group()
end

---------------------------------------------------------------------------
-- Tally

function Options.TallyLines()
  if ns.Tally and ns.Tally.Summary then
    local ok, lines = pcall(ns.Tally.Summary)
    if ok and lines then return lines end
  end
  return { L["The tally isn't available right now."] }
end

-- The tally's numbers, or nil when they can't be worked out yet.
local function tallyEntries()
  if not (ns.Tally and ns.Tally.Entries) then return nil, L["The tally isn't available right now."] end
  local ok, entries, message = pcall(ns.Tally.Entries)
  if not ok then return nil, L["The tally isn't available right now."] end
  return entries, message
end

local function amount(label, hex, key)
  return { type = "description", fontSize = "medium", width = "full",
    name = function()
      local entries, message = tallyEntries()
      if not entries then return key == "verified" and (MUTED .. (message or "") .. "|r") or " " end
      return figure(label, hex, money(entries[key]))
    end }
end

function Options.Tally()
  local page = newPage(L["Tally"], 6, L["Tally"], L["How much gold you've kept by waiting."])
  page:section("keptHeader", L["Kept"])
  page:note("keptHeaderHelp", L["Compare what you saved with what you can still buy."])
  page:add("verified", amount(L["Kept for sure"], "33e633", "verified"))
  page:note("verifiedNote", L["You skipped these and already learned a better version."])
  page:gap()
  page:add("projected", amount(L["Kept so far"], "ffd100", "projected"))
  page:note("projectedNote", L["Things you could buy right now but haven't."])
  page:gap()

  page:section("spentHeader", L["Spent anyway"])
  page:note("spentHeaderHelp", L["Review purchases you made after a warning."])
  page:add("spent", amount(L["Spent on things the addon marked"], "ff3333", "spentAgainst"))
  page:add("avoided", { type = "description", fontSize = "medium", width = "full",
    name = function()
      local entries = tallyEntries()
      if not entries then return " " end
      return "|cff33e633" .. L["Purchases you turned down:"] .. "|r    " .. L["%d, worth %s"]:format(entries.avoidedCount, money(entries.avoided))
    end })
  page:add("resets", { type = "description", fontSize = "medium", width = "full",
    name = function()
      local entries = tallyEntries()
      if not entries or #entries.resets == 0 then return " " end
      return table.concat(entries.resets, "\n")
    end })
  page:note("footer", L["Prices are the ones trainers showed you, or an estimate for spells you haven't seen priced. Turning a rule off only changes what is counted from then on."])

  page:section("resetHeader", L["Start over"])
  page:text("resetNote", L["Forgets trainer prices, purchases you turned down or made, and reset counts. Spell totals come from your spellbook, so they are worked out again."])
  page:add("reset", {
    type = "execute", name = L["Start the count over"],
    confirm = true, confirmText = L["Forget what the tally has recorded? Spell totals are worked out again from your spellbook."],
    func = function()
      local db = ns.db and ns.db.char
      if db then
        db.catalog, db.ledger, db.costCache = {}, {}, {}
        if ns.Tally then ns.Tally.Init(ns.db); ns.Tally.Reset() end
      end
    end,
  })
  return page:group()
end

---------------------------------------------------------------------------
-- What to watch

local MODE_CHOICES = { off = L["Off"], vendor = L["Vendor"], ah = L["Auction house"], both = L["Both"] }
local MODE_ORDER = { "off", "vendor", "ah", "both" }
local COIN = {
  g = "|TInterface\\MoneyFrame\\UI-GoldIcon:14:14:2:0|t " .. L["Gold"],
  s = "|TInterface\\MoneyFrame\\UI-SilverIcon:14:14:2:0|t " .. L["Silver"],
  c = "|TInterface\\MoneyFrame\\UI-CopperIcon:14:14:2:0|t " .. L["Copper"],
}
local COIN_UNIT = { g = 10000, s = 100, c = 1 }

local function minPrice()
  local p = profile()
  return p and p.minPrice or 0
end

-- The part of the minimum price shown in one box. Gold has no upper limit; silver and copper show 0-99.
function Options.PriceBox(copper, coin)
  copper = math.floor(copper or 0)
  if coin == "g" then return math.floor(copper / 10000) end
  if coin == "s" then return math.floor(copper / 100) % 100 end
  return copper % 100
end

-- The new minimum price after typing `text` into one box. Anything that is not a whole number of zero
-- or more leaves the price as it was. Silver and copper above 99 carry upward.
function Options.SetPriceBox(copper, coin, text)
  local digits = tostring(text or ""):match("^%s*(%d+)%s*$")
  if not digits then return copper end
  return copper - Options.PriceBox(copper, coin) * COIN_UNIT[coin] + tonumber(digits) * COIN_UNIT[coin]
end

local function priceBox(coin)
  return {
    type = "input", width = 0.6, name = COIN[coin],
    get = function() return tostring(Options.PriceBox(minPrice(), coin)) end,
    validate = function(_, value)
      if tostring(value or ""):match("^%s*%d+%s*$") then return true end
      return L["Enter a whole number, 0 or more."]
    end,
    set = function(_, value)
      local p = profile()
      if p then p.minPrice = Options.SetPriceBox(p.minPrice or 0, coin, value) end
      Options.Refresh()
    end,
  }
end

local function watchToggle(page, area, name, desc)
  return page:toggle("watch_" .. area, name, desc,
    function() return ns.Settings == nil or ns.Settings.Watching(area) end,
    function(_, value)
      if ns.Settings then ns.Settings.SetWatching(area, value) end
      applyNow()
    end)
end

function Options.Watch()
  local page = newPage(L["What to watch"], 2, L["What to watch"], L["Choose which kinds of spending Don't Do That keeps an eye on."])
  local categoriesOpen = false

  page:section("spellsHeader", L["Spells"])
  page:note("spellsHeaderHelp", L["Choose how to flag spells you can learn later."])
  watchToggle(page, "spells", L["Warn about spells I can wait on"], L["Class and pet trainer spells you won't need yet."])
  profileToggle(page, "filter", L["Add a Recommended filter to trainers"], L["Adds a Recommended choice to the trainer's Filter menu that hides what you can wait on."], "recommendedFilter")

  page:section("professionsHeader", L["Professions"])
  page:note("professionsHeaderHelp", L["Review the cost of learning a new profession."])
  watchToggle(page, "professions", L["Warn about professions I can wait on"], L["The first time you learn a new profession."])
  page:note("professionsNote", L["Asks once, the first time you learn a profession other than Fishing, Herbalism, Mining or Skinning. Leveling a profession costs gold at every step."])

  page:section("shoppingHeader", L["Shopping"])
  page:note("shoppingHeaderHelp", L["Set a price limit and choose which purchases to watch."])
  watchToggle(page, "shopping", L["Warn about things I buy"], L["Gear, bags, potions and other items at vendors and the auction house."])
  page:note("minNote", L["Purchases that cost less than this, in total, are never warned about."])
  page:add("minGold", priceBox("g"))
  page:add("minSilver", priceBox("s"))
  page:add("minCopper", priceBox("c"))
  page:add("showCategories", {
    type = "toggle", width = "full", name = L["Choose categories"],
    desc = L["Pick vendor, auction house, both or neither for each kind of item."],
    get = function() return categoriesOpen end,
    set = function(_, value) categoriesOpen = value end,
  })
  local categories = {}
  for i, info in ipairs(ns.ItemCategory.List) do
    categories[info.key] = {
      type = "select", width = 1.5, name = info.label, order = i,
      values = MODE_CHOICES, sorting = MODE_ORDER,
      get = function()
        local p = profile()
        return p and p.itemModes and p.itemModes[info.key] or "off"
      end,
      set = function(_, value)
        local p = profile()
        if p then p.itemModes = p.itemModes or {}; p.itemModes[info.key] = value end
      end,
    }
  end
  page:add("categories", { type = "group", inline = true, name = L["Warn me when I buy"], args = categories,
    hidden = function() return not categoriesOpen end })

  -- Items this character chose Always Allow for, from the purchase question. Built with the page: adding or
  -- removing one rebuilds the pages.
  page:section("allowedHeader", L["Always allowed on this character"])
  page:note("allowedHeaderHelp", L["Exempt individual items from purchase warnings."])
  -- The edit box takes shift-clicked links by itself.
  page:add("allowedAdd", { type = "input", width = 1.5, name = L["Allow an item"],
    desc = L["Click here, then shift-click an item or type its item ID."],
    get = function() return "" end,
    validate = function(_, value)
      return ns.ItemGuard.ParseItem(value) ~= nil or L["No item found. Shift-click an item or type its item ID."]
    end,
    set = function(_, value)
      ns.ItemGuard.AllowText(value)
      Options.Rebuild()
    end })
  local allowed = ns.ItemGuard and ns.ItemGuard.AllowedList() or {}
  -- Hidden by a function: the last item can end its 24 hours while the pages stay built.
  page:note("allowedNone", L["Choose Review exception and Always Allow on an item question, or add one above. It asks again only if the price more than doubles."]).hidden =
    function() return ns.ItemGuard ~= nil and #ns.ItemGuard.AllowedList() > 0 end
  for _, entry in ipairs(allowed) do
    -- Read when shown: a purchase can set the price, and a 24-hour allow can end, while the pages stay built.
    local gone = function() return not ns.ItemGuard.Allowed(entry.id) end
    -- The name has its own line, so its choice and Remove button stay under it at any window width.
    page:add("allowed_" .. entry.id, { type = "description", fontSize = "medium", width = "full", hidden = gone,
      name = function()
        local e = ns.ItemGuard.AllowedInfo(entry.id) or entry
        local notes = {}
        if e.price then notes[#notes + 1] = L["%s each"]:format(ns.UIHelpers.FormatMoney(e.price)) end
        if e.hoursLeft then notes[#notes + 1] = L["%dh left"]:format(e.hoursLeft) end
        return e.name .. (#notes > 0 and ("\n" .. MUTED .. table.concat(notes, ", ") .. "|r") or "")
      end,
      image = function() return entry.icon, ICON_SIZE, ICON_SIZE end })
    page:add("allowedTime_" .. entry.id, { type = "select", width = 0.8, name = "", hidden = gone,
      values = { always = L["Always"], day = L["For 24 hours"] }, sorting = { "always", "day" },
      get = function()
        local e = ns.ItemGuard.AllowedInfo(entry.id)
        return e and e.hoursLeft and "day" or "always"
      end,
      set = function(_, value) ns.ItemGuard.SetTimed(entry.id, value == "day") end })
    page:add("allowedRemove_" .. entry.id, { type = "execute", width = 0.6, name = L["Remove"], hidden = gone,
      func = function()
        ns.ItemGuard.Disallow(entry.id)
        Options.Rebuild()
      end })
  end

  page:section("otherHeader", L["Other"])
  page:note("otherHeaderHelp", L["Review additional sources of spending."])
  local function guardToggle(key, name, desc, hunterOnly)
    page:toggle("guard_" .. key, name, desc,
      function()
        local p = profile()
        return p == nil or p.guard == nil or p.guard[key] ~= false
      end,
      function(_, value)
        local p = profile()
        if p then p.guard = p.guard or {}; p.guard[key] = value end
      end)
    -- Hunter-only rows are hidden for other classes (display only; the saved value is kept).
    if hunterOnly then
      page.args["guard_" .. key].hidden = function() local c = playerClass(); return c ~= nil and c ~= "HUNTER" end
    end
  end
  guardToggle("bank", L["Buying a bank slot"], L["Each slot costs more than the last."])
  guardToggle("stable", L["Buying a stable slot"], L["Each slot costs more than the last."], true)
  guardToggle("cod", L["Paying for COD mail"], L["Asks before you pay to take a mailed item."])
  guardToggle("talent", L["Resetting talents"], L["Each reset costs more than the last."])
  guardToggle("pet", L["Resetting pet skills"], L["Each reset costs more than the last."], true)

  return page:group({ disabled = function() return not isOn("enabled") end })
end

-- Milestones and the tally, one after the other.
-- What following the addon's advice keeps, for this character's spec and settings. nil and a message when
-- it can't be worked out.
function Options.SavingsEntries(env)
  env = env or _G
  local ok, p = pcall(function() return ns.Context and ns.Context.Profile(env) end)
  if not ok or not p or not ns.Savings then return nil, L["Log in on a supported character to see your projected savings."] end
  local stop = ns.Settings and ns.Settings.StopAfter() or 60
  local cache = ns.db and ns.db.char and ns.db.char.costCache
  return recent("savings", function()
    local result = ns.Savings.Compute(p, stop, cache)
    result.stop = stop
    return result
  end)
end

function Options.Savings()
  local page = newPage(L["Projected savings"], 7, L["Projected savings"])
  local function row(label, hex, key, size)
    return { type = "description", fontSize = size or "medium", width = "full",
      name = function()
        local entries = Options.SavingsEntries()
        if not entries then return " " end
        return figure(label, hex, bigMoney(entries[key]))
      end }
  end
  page:add("intro", { type = "description", fontSize = "medium", width = "full",
    name = function()
      local entries, message = Options.SavingsEntries()
      if not entries then return MUTED .. message .. "|r" end
      return MUTED .. (L["What you'd keep by following the advice up to your level %d mount, for your spec and your settings.|r"]):format(entries.stop)
    end })
  page:section("totalHeader", L["You'd keep"])
  page:note("totalHeaderHelp", L["Estimated savings use trainer prices for this character."])
  page:add("total", { type = "description", fontSize = "large", width = "full",
    name = function()
      local entries = Options.SavingsEntries()
      return entries and bigMoney(entries.total) or " "
    end })
  page:section("fromHeader", L["Where it comes from"])
  page:note("fromHeaderHelp", L["Review estimated savings by source."])
  page:add("wait", row(L["Save your gold"], "ff3333", "wait"))
  page:note("waitNote", L["Spells you won't need until later."])
  page:gap()
  page:add("low", row(L["Not worth buying yet"], "ffd100", "low"))
  page:note("lowNote", L["Low-value spells that rarely help while leveling."])
  page:gap()
  page:add("skip", row(L["Ranks to skip"], "66b3ff", "skip"))
  page:note("skipNote", L["Ranks that are only a small upgrade over the one before."])
  page:gap()
  page:note("note", PRICE_NOTE .. " " .. L["Turning a rule off lowers this number."])
  return page:group()
end

function Options.Progress()
  local page = newPage(L["Progress"], 3, L["Progress"], L["How close you are to your mounts, and how much gold you've kept by waiting."])
  local milestones, savings, tally = Options.Milestones(), Options.Savings(), Options.Tally()
  -- The boxes already show their name, so the groups' own gold titles would repeat it.
  milestones.args.title, savings.args.title, tally.args.title = nil, nil, nil
  milestones.inline, milestones.order = true, 10
  savings.inline, savings.order = true, 15
  tally.inline, tally.order = true, 20
  page.args.milestones, page.args.savings, page.args.tally = milestones, savings, tally
  return page:group()
end

-- The game's Settings window (SettingsPanel, or the older InterfaceOptionsFrame), asked to close. True when one was found.
function Options.CloseGameSettings(env)
  env = env or _G
  for _, name in ipairs({ "SettingsPanel", "InterfaceOptionsFrame" }) do
    local frame = env[name]
    if type(frame) == "table" then
      if type(env.HideUIPanel) == "function" then pcall(env.HideUIPanel, frame)
      elseif type(frame.Hide) == "function" then pcall(frame.Hide, frame) end
      return true
    end
  end
  return false
end

function Options.Advanced()
  local page = newPage(L["Advanced"], 5, L["Advanced"], L["Fine controls. You never need these to use the addon."])
  page:section("scopeHeader", L["Where settings are kept"])
  page:text("scope", L["Settings are kept in one profile shared by all your characters. The tally, projected savings and the trainer prices seen are kept for each character. The debug recording is shared by your whole account."])
  local tuningGroup, debug = Options.Tuning(), Options.Debug()
  local classes = Options.Rules()
  tuningGroup.order, classes.order, debug.order = 20, 30, 40
  page.args.tuning, page.args.classes, page.args.debug = tuningGroup, classes, debug
  return page:group({ childGroups = "tree" })
end

---------------------------------------------------------------------------
-- Profiles

-- Read the saved tables directly. AceDB creates missing sections on first access.
function Options.ReadProfiles()
  local db, ts = ns.db, ns.TestSettings
  if not (db and db.sv and db.keys and db.keys.char and ts) then
    return nil, L["Profile management is unavailable."]
  end
  local sv, character, active = db.sv, db.keys.char, db:GetCurrentProfile()
  local char = (sv.char or {})[character]
  if active == ts.PROFILE or (char and char.testSettings) then
    return nil, L["Test settings are on. Choose Restore my settings on Home or type /ddt testsettings off."]
  end
  local used = { [active]=true, [character]=true, [ts.FALLBACK]=true }
  for owner, name in pairs(sv.profileKeys or {}) do
    used[owner], used[name] = true, true
  end
  for owner, data in pairs(sv.char or {}) do
    used[owner] = true
    local record = type(data) == "table" and data.testSettings
    if type(record) == "table" and record.profile then used[record.profile] = true end
  end
  local names, deletable = {}, {}
  for name, data in pairs(sv.profiles or {}) do
    if type(name) == "string" and name ~= "" and type(data) == "table" and name:lower() ~= ts.PROFILE:lower() then
      names[#names+1] = name
      if not (used[name] or name:find(" - ",1,true)) then deletable[name] = true end
    end
  end
  return {owner=db, active=active, character=character, default=ts.FALLBACK, names=names, deletable=deletable}
end

-- LTT owns confirmation. Recheck the raw destination and permissions at commit time.
function Options.ApplyProfile(op, key, from)
  local s, why = Options.ReadProfiles()
  if not s then return false, why end
  local invalid = L["This profile action is no longer available."]
  if from ~= s.active or type(key) ~= "string" or key == "" then return false, invalid end
  local db, saved = s.owner, false
  local lower = key:lower()
  if lower == ns.TestSettings.PROFILE:lower() then return false, invalid end
  for _, name in ipairs(s.names) do
    if name == key then saved = true end
    if op == "create" and name:lower() == lower then return false, invalid end
  end
  if op == "create" then
    if key:find("[%c|]") or key:find("^%s") or key:find("%s$") or not ns.TestSettings.ValidName(key)
        or lower == from:lower() or lower == s.character:lower() or lower == s.default:lower() then
      return false, invalid
    end
    for owner, name in pairs(db.sv.profileKeys or {}) do
      if owner:lower() == lower or name:lower() == lower then return false, invalid end
    end
    db:SetProfile(key)
  elseif op == "switch" and key ~= from and (saved or key == s.character or key == s.default) then
    db:SetProfile(key)
  elseif op == "reset" and key == from then
    db:ResetProfile()
  elseif op == "copy" and saved and key ~= from then
    db:CopyProfile(key)
  elseif op == "delete" and s.deletable[key] then
    db:DeleteProfile(key)
  else
    return false, invalid
  end
  return true
end

---------------------------------------------------------------------------
-- Debug

function Options.Debug()
  local page = newPage(L["Debug"], 7, L["Debug"],
    L["Collect a report to help diagnose a problem."])
  page:section("purchasesHeader", L["Purchases"])
  page:note("purchaseHelp", L["Include recent vendor and auction decisions in the report."])
  page:toggle("traceItems", L["Record item purchases"],
    L["Keeps the last 40 vendor and auction decisions, even across logins, and includes them in the report. Off by default."],
    function() local p = profile(); return p ~= nil and p.traceItems == true end,
    function(_, value) local p = profile(); if p then p.traceItems = value end end)

  page:section("recordingHeader", L["Recording"])
  page:note("recordingHelp", L["Turn recording on before repeating the problem. Turn it off when you finish."])
  page:toggle("logging", L["Enable debug recording"],
    L["Keeps a log of trainer windows, purchases and dialogs. Turn it on before the thing you want to report."],
    function() local p = profile(); return p ~= nil and p.debug == true end,
    function(_, value)
      local p = profile(); if p then p.debug = value end
      if ns.Log then ns.Log.Switch(value) end
      if ns.Chat then ns.Chat(value and L["debug on"] or L["debug off"]) end
    end)
  page:section("reportHeader", L["Report"])
  page:note("reportNote", L["Opens a window with everything the addon knows (also /ddt log). Press Ctrl+A, then Ctrl+C to copy it, and paste it where you're reporting the problem."])
  page:add("export", {
    type = "execute", name = L["Show debug report"],
    func = function() if ns.Export then ns.Export.Show() end end,
  })

  page:section("clearHeader", L["Clear"])
  page:note("clearNote", L["Empties the recording and the item purchase record. Your settings and tally are kept."])
  page:add("clear", {
    type = "execute", name = L["Clear recording"],
    confirm = true, confirmText = L["Clear the recording and the item purchase record?"],
    func = function()
      if ns.Log then ns.Log.ClearAll() end
      if ns.db and ns.db.global then ns.db.global.itemTrace = {} end
    end,
  })
  return page:group()
end

---------------------------------------------------------------------------
-- About

-- What the addon is for, said once at the top of About.
local PURPOSE = L["Keeps you from spending gold on things you don't need yet, so you can afford your level 40 and level 60 mounts."]

-- The commands, one row each: what to type, then what it does.
function Options.AboutCommands()
  return {
    { "/ddt", L["Open these settings at Home."] },
    { "/ddt settings <page>", L["Open a page: watch, progress, appearance, warnings, explanations, sound, advanced, classes, tuning, debug, about or profiles."] },
    { "/ddt status", L["Check the nudge, warnings, explanations and sound settings."] },
    { "/ddt demo", L["Show sample warnings. Nothing is bought."] },
    { "/ddt preview <name>", L["Show one sample, such as toast, warning or explanation."] },
    { "/ddt log", L["Show the debug report to copy and share."] },
    { "/ddt debug on", L["Record debug information while you repeat a problem."] },
    { "/ddt help", L["List every command. Try /ddt help appearance, rules or diagnostics."] },
  }
end

-- Sections of { heading, lines }. A line starting with "!" is a small gray note; one starting with "*" is a bullet.
function Options.AboutSections()
  local commands = {}
  for _, c in ipairs(Options.AboutCommands()) do commands[#commands + 1] = "*" .. c[1] .. "  " .. MUTED .. c[2] .. "|r" end
  return {
    { heading = L["What the marks mean"], lines = {
      "*|cffff3333(i)  " .. L["Save your gold"] .. "|r",
      "!" .. L["You won't need this until level 60. You'll hear a warning and be asked before you buy it."],
      "*|cffffd100(i)  " .. L["Not worth buying yet"] .. "|r",
      "!" .. L["A low-value spell. It's marked, but it never gets in your way."],
      "*|cff66b3ff(i)  " .. L["Optional"] .. "|r",
      "!" .. L["Handy now and then, but you can get by without it."],
    } },
    { heading = L["How to use it"], lines = {
      "*" .. L["Hover an (i) to see why, and what it costs. Click it to keep the message open."],
      "*" .. L["Use Recommended in the trainer's Filter menu to hide what you can wait on."],
      "*" .. L["Choose Review exception, then Always Allow to allow this item for this character."],
      "*" .. L["Open Progress to see the gold you've kept and how close you are to your mount."],
      "*" .. L["Type /ddt any time to open these settings."],
    } },
    { heading = L["Commands"], lines = (function()
      commands[#commands + 1] = "!" .. L["/ddt export still works and opens the same report as /ddt log."]
      return commands
    end)() },
    { heading = L["Good to know"], lines = {
      L["The addon only ever asks. You can always buy anything, and you can turn any part of it off."],
    } },
  }
end

-- The same content as plain lines.
function Options.AboutLines()
  local lines = { L["Don't Do That"], L["Version %s"]:format(tostring(ns.version or "unknown")), PURPOSE, "" }
  for _, section in ipairs(Options.AboutSections()) do
    lines[#lines + 1] = section.heading
    for _, line in ipairs(section.lines) do
      lines[#lines + 1] = line:sub(1, 1) == "*" and ("\226\128\162 " .. line:sub(2)) or (line:gsub("^!", ""))
    end
    lines[#lines + 1] = ""
  end
  return lines
end

-- The name large, the version small and gray, what the addon is for, then sections; the commands one per row.
function Options.About()
  local page = newPage(L["About"], 6, L["Don't Do That"])
  page:note("version", L["Version %s"]:format(tostring(ns.version or "unknown")))
  page:text("purpose", PURPOSE)
  for i, section in ipairs(Options.AboutSections()) do
    page:section("heading" .. i, section.heading)
    for j, line in ipairs(section.lines) do
      local first = line:sub(1, 1)
      local body = line
      if first == "!" then body = MUTED .. line:sub(2) .. "|r"
      elseif first == "*" then body = ACCENT .. "\226\128\162|r  " .. line:sub(2) end
      page:text("line" .. i .. "_" .. j, body)
    end
  end
  return page:group()
end

---------------------------------------------------------------------------
-- Pages and registration

function Options.Pages()
  return {
    { key = "home", group = Options.Home() },
    { key = "watch", group = Options.Watch() },
    { key = "progress", group = Options.Progress() },
    { key = "appearance", group = Options.Appearance() },
    { key = "advanced", group = Options.Advanced() },
    { key = "about", group = Options.About() },
  }
end

-- One window with every page in a tree (used by /ddt).
function Options.Root()
  local args = {}
  for _, page in ipairs(Options.Pages()) do args[page.key] = page.group end
  return { type = "group", name = TITLE, childGroups = "tree", args = args }
end

-- The game's AddOns list: the root entry is Home itself, and every other page is listed beneath it.
local ROOT_APP = APP .. "_parent" -- kept from earlier versions so the registration name stays stable
local function panelApp(key) return APP .. "_" .. key end
-- The pages listed beneath the root, in order, with the names the game's list shows.
local PANEL_PAGES = {
  { "watch", L["What to watch"] }, { "progress", L["Progress"] }, { "appearance", L["Appearance"] },
  { "advanced", L["Advanced"] }, { "profiles", L["Profiles"] }, { "about", L["About"] },
}

-- { appName = table } for the game's Settings window, built with the panel's titles. Home is the root.
local function launcher(id, title)
  return { type = "group", name = title, args = {
    open = { type = "execute", width = "full", name = L["Open %s"]:format(title),
      func = function() Options.CloseGameSettings(); Options.Open(id) end },
  } }
end

function Options.PanelTables()
  local panels = { [ROOT_APP] = launcher("home", TITLE) }
  for _, page in ipairs(PANEL_PAGES) do panels[panelApp(page[1])] = launcher(page[1], page[2]) end
  return panels
end

local registeredRoot, registry, sharedWindow, window, categories, panelTables
local function root() return registeredRoot end
local function settingsUI()
  return ns.LTTProvider and ns.LTTProvider(17, "NewSettingsRegistry", "NewSettingsWindow",
    "NewFormPage", "NewTabbedPage", "NewCommandList", "SetButtonStyle")
end

local section, appearanceTab
local function route(id)
  if id == "advancedSettings" or (Options.PATHS[id] and Options.PATHS[id][1]=="advanced") then return "advanced" end
  return Options.PATHS[id] and id or "home"
end

-- The registry preserves case-sensitive names. Only LTT draws the buttons and pages.
function Options.Register(addon)
  if addon then function addon:OpenOptions() return Options.Open() end end
  local ui = settingsUI()
  if not ui then return false end
  registeredRoot = Options.Root()
  registry = registry or ui.NewSettingsRegistry()
  panelTables = panelTables or Options.PanelTables()
  if not registry or not registry.Register(APP,root) then return false end
  for name,group in pairs(panelTables) do
    if not registry.Register(name,group) then return false end
  end
  if ns.Adapter then
    ns.Adapter.BindItemLink(_G,function()
      local form = window and window.form
      return form and form.Field("allowedAdd")
    end)
  end
  -- Game Settings can be absent. Slash commands stay available in that case.
  if not categories and ui.NewSettingsLauncher then
    local pages = {{id="home",key=ROOT_APP,title=TITLE}}
    for _,page in ipairs(PANEL_PAGES) do
      pages[#pages+1] = {id=route(page[1]),key=panelApp(page[1]),title=page[2],
        action=L["Open %s"]:format(page[2])}
    end
    local ok, result = pcall(function()
      return ui.NewSettingsLauncher(sharedWindow(ui),{app=APP,title=TITLE,
        action=L["Open %s"]:format(TITLE),categories=pages,open=Options.Open})
    end)
    if ok then categories = result end
  end
  return true
end

Options.Apply = applyNow

function Options.Refresh(profileChanged)
  if not registry then return false end
  -- Only a mounted form subscribes to registry changes. Profiles and other custom pages need a redraw.
  if window and not window.form and (profileChanged or window.id=="appearance") then
    window.Refresh()
  end
  local ok = registry.Notify(APP)
  for name in pairs(panelTables) do ok = registry.Notify(name) and ok end
  return ok or false
end

function Options.Rebuild()
  worthMemo, worthCount = {}, 0
  if not registeredRoot then return false end
  registeredRoot = Options.Root()
  return Options.Refresh()
end

-- Where each page sits in the /ddt window's tree.
Options.PATHS = {
  home = { "home" }, watch = { "watch" }, progress = { "progress" }, appearance = { "appearance" },
  warnings = { "appearance", "warnings" }, explanations = { "appearance", "explanations" }, sound = { "appearance", "sound" },
  advanced = { "advanced" }, profiles = { "profiles" }, tuning = { "advanced", "tuning" }, classes = { "advanced", "classes" }, debug = { "advanced", "debug" },
  about = { "about" },
}


function Options.Window() return window end

-- The registered groups remain the source of truth, including bounds and disabled states.
local function appearancePage(ui, id, args)
  local widgets
  local function disabled()
    if not isOn("enabled") then return L["Turn on Don't Do That first."] end
  end
  local function build(body, refresh)
    local result = { status = ui.NewStatus(body) }
    local function field(option, kind, help)
      return ui.NewFieldRow(body, {kind = kind, title = option.name, scope = profile, help = help,
        min = option.min, max = option.max, step = option.step, disabled = disabled, exact = kind == "range",
        get = option.get, set = function(v) option.set(nil, v) end})
    end
    local function actions(...)
      return assert(ui.NewForm(body,{{scope=profile,actions={...}}}))
    end
    if id == "sound" then
      local channels = {}
      for i, key in ipairs(CHANNEL_ORDER) do channels[i] = { id = key, title = CHANNEL_CHOICES[key] } end
      result.audio = assert(ui.NewSoundPicker(body, {
        sounds = function()
          local choices = {}
          for i, e in ipairs(soundEntries()) do choices[i] = {id = e.key, title = e.label} end
          choices[#choices+1] = {id="silent",title=L["Silent"],silent=true}
          return choices
        end,
        channels = channels, scope = profile, disabled = disabled, reflow = refresh,
        get = function(k)
          if k == "sound" and not args.alerts.get() then return "silent" end
          return args[k].get()
        end,
        set = function(k,v)
          if disabled() then return false end
          if k == "channel" then
            if not args.channel.disabled() then args.channel.set(nil,v) end
          else
            if v ~= "silent" then args.sound.set(nil,v) end
            args.alerts.set(nil,v ~= "silent")
          end
        end,
        play = function(key) return ns.Alert.PlaySound(key, alertSettings()) end,
        strings = {sound=args.sound.name, channel=args.channel.name, play=args.test.name, silent=L["Silent"],
          missing = L["Sound unavailable"], failed = L["Playback failed"] },
      }))
      result.soundHelp = assert(ui.NewForm(body,{{description=args.channel.desc},{description=args.soundNote.name}}))
      return result
    end
    local toast = id == "warnings"
    local preview
    if toast then
      local samples, selected, stack = ns.Demo.Samples(), "skip"
      result.example = assert(ui.NewFieldRow(body, {kind="choice",compact=true,title=L["Example"],
        choices={{id="skip",title=samples.skip.name},{id="defer",title=samples.defer.name}},scope=profile,
        get=function() return selected end, set=function(key)
          ns.Demo.Interrupt()
          selected=key
          refresh()
        end}))
      result.preview = actions({title=L["Show sample"],run=function()
        ns.Demo.Preview(isWarningStyle() and "warning" or "toast", true, selected)
      end})
      preview = function(parent,width)
        stack = stack or assert(ui.NewToastStack(parent,280,1))
        local style, verdict = ns.Toast.Appearance(), samples[selected]
        local item = ns.Toast.Item(ns.UIHelpers.Content(verdict,ns.Demo.SampleName(verdict)))
        stack.SetWidth(math.min(width,280*style.scale))
        assert(stack.Render({item},style.background,style.text,style.icon,style))
        return stack.height
      end
    else
      result.preview = actions({title=args.preview.name,run=args.preview.func})
    end
    local prefix = toast and "toast" or "explanation"
    local options = {background = args[prefix .. "Bg"], text = args[prefix .. "Text"], scale = args[prefix .. "Scale"]}
    local fields, strings = {icon = false, color = {disabled = disabled}}, {color = L["Background color"]}
    if toast then
      fields.icon = {min = 0, max = 100, step = 1, exact = true, disabled = disabled}
      strings.icon = L["Icon opacity"]
    end
    for k, opt in pairs(options) do
      fields[k] = {min = opt.min, max = opt.max, step = opt.step, exact = true, disabled = disabled}
      strings[k] = opt.name
    end
    if toast then strings.text = L["Text opacity"] end
    result.editor = assert(ui.NewAppearanceEditor(body, {fields = fields, strings = strings,
      scope = profile, move = false, resetPosition = false, preview = preview, previewTitle = L["Preview"],
      pick = true, previewColor = function(rgb, done) ns.Style.PreviewColor(prefix, rgb, done) end,
      get = function(k)
        if k == "color" then return ns.Style.Background(prefix) end
        if k == "icon" then return profile().toast.iconAlpha or options.text.get() end
        return options[k].get()
      end,
      set = function(k,v)
        if disabled() then return false end
        if options[k] then options[k].set(nil,v)
        else
          profile()[prefix][k == "color" and "color" or "iconAlpha"] = v
          ns.Style.PreviewColor(prefix, nil, true)
        end
      end,
    }))
    if toast then
      result.style = ui.NewChoiceCards(body, {
        {id = "toast", title = args.style.values.toast, description = L["A small, movable message."]},
        {id = "warning", title = args.style.values.warning, description = L["A large, centered message."]},
      }, function(key) return args.style.get() == key, disabled() end,
        function(key)
          ns.Demo.Interrupt()
          args.style.set(nil,key)
          refresh()
        end)
      result.chat = field(args.chat, "check", args.chat.desc)
      result.cooldown = field(args.cooldown, "range")
      result.cooldownHelp = assert(ui.NewForm(body,{{description=args.cooldownNote.name}}))
      result.position = actions({title=args.move.name,run=args.move.func},
        {title=args.resetPosition.name,run=args.resetPosition.func})
    end
    return result
  end
  return function(body, width, view)
    widgets = widgets or build(body,view.Refresh)
    local w, y = widgets, 0
    local function place(control, height)
      control.frame:ClearAllPoints()
      control.frame:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -y)
      y = y + height + 8
    end
    local function row(control)
      if not control then return end
      control.Refresh(width)
      place(control, control.Layout and control.Layout(width) or control.frame:GetHeight())
    end
    local note = args.messagesOff or args.marksOff
    local reason = disabled() or (note and not note.hidden() and note.name)
    place(w.status, w.status.Render(width, reason and "warning" or "info", L["Appearance"], reason or args.intro.name))
    row(w.style)
    row(w.example)
    if w.preview then
      local visible = not w.style or isWarningStyle()
      w.preview.frame:SetShown(visible)
      if visible then row(w.preview) end
    end
    if w.editor then
      local visible = not w.style or not isWarningStyle()
      for _, control in ipairs({w.editor,w.position}) do
        control.frame:SetShown(visible)
        if visible then row(control) end
      end
    end
    row(w.chat)
    row(w.audio)
    row(w.soundHelp)
    row(w.cooldown)
    row(w.cooldownHelp)
    view.OnLeave(function()
      ns.Demo.Interrupt()
      ns.Toast.CancelMove()
      ns.Style.PreviewColor("toast", nil, true)
      ns.Style.PreviewColor("explanation", nil, true)
    end, "preview")
    return y
  end
end

local function aboutPage(ui)
  local about, sections
  return function(body, width, view)
    if not about then
      about = assert(ui.NewAbout(body, math.max(width, 180), ns.LibThatThatPins, {
        libraries = L["Libraries"], embedded = L["Embedded"], active = L["Active"],
        missing = L["Missing"], older = L["Older"], newer = L["Newer"], matching = L["Matching"],
      }))
      about.toggle:HookScript("OnClick", function() view.Refresh() end)
      sections = {}
      for _, section in ipairs(Options.AboutSections()) do
        if section.heading ~= L["Commands"] then
          section.status = ui.NewStatus(body)
          sections[#sections+1] = section
        end
      end
    end
    about.title:SetWidth(width)
    about.detail:SetWidth(width)
    assert(about.Refresh(width))
    local y = about.height + 12
    for _, section in ipairs(sections) do
      local status = section.status
      status.frame:ClearAllPoints()
      status.frame:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -y)
      local text = table.concat(section.lines, "\n"):gsub("^[!*]", ""):gsub("\n[!*]", "\n")
      y = y + status.Render(width, "info", section.heading, text) + 8
    end
    return y
  end
end

local function cliPage(ui)
  local form
  return function(body,width)
    if not form then
      local commands=Options.AboutCommands()
      commands[#commands+1]={"/ddt export",L["Open the same report as /ddt log."]}
      form=assert(ui.NewForm(body,{
        {heading=L["Commands"]},
        {description=L["Enter commands in chat. Replace text in angle brackets with your own value."]},
        {create=function(parent) return assert(ui.NewCommandList(parent,commands)) end},
        {heading=L["Find the right command"]},
        {description=L["Use topic help for more options and examples."]},
        {create=function(parent) return assert(ui.NewCommandList(parent,{
          {"/ddt help appearance",L["Visual settings and valid values."]},
          {"/ddt help rules",L["Spending advice and class rules."]},
          {"/ddt help diagnostics",L["Recording, copying and clearing reports."]},
        })) end},
      }))
      form.frame:SetPoint("TOPLEFT")
    end
    return form.Refresh(width)
  end
end

-- Bind the registered options to shared widgets.
local function valueOf(v)
  if type(v) == "function" then return v() end
  return v
end

local function labelRow(ui, option)
  return function(parent)
    local item = {description=""}
    local text = assert(ui.NewForm(parent,{item}))
    return {frame = text.frame, Refresh = function(width)
      local name = valueOf(option.name)
      if name == " " or name == "" then return 0 end
      local icon = valueOf(option.image)
      item.description = (icon and ("|T" .. icon .. ":18|t ") or "") .. name
      return text.Refresh(width)
    end}
  end
end

-- Pool one subform per visible position. Rebind it when items change or expire.
local function allowedRows(ui, parent, disabled)
  local frame = ui.NewPanel(parent)
  local rows = {}
  local function create(id)
    local row = {id=id}
    local function scope() return row.id end
    local function option(prefix) return registeredRoot.args.watch.args[prefix .. row.id] end
    local form = assert(ui.NewForm(frame,{
      {create=labelRow(ui,{name=function() return option("allowed_").name() end,
        image=function() return option("allowed_").image() end})},
      {kind="choice",title=L["Duration"],disabled=disabled,scope=scope,
        choices={{id="always",title=L["Always"]},{id="day",title=L["For 24 hours"]}},
        get=function() return option("allowedTime_").get() end,
        set=function(v) option("allowedTime_").set(nil,v); Options.Refresh() end},
      {scope=scope,actions={{title=L["Remove"],disabled=disabled,run=function()
        option("allowedRemove_").func()
      end}}},
    }))
    row.form = form
    return row
  end
  return {frame=frame, Refresh=function(width)
    local y, n = 8, 0
    for _,entry in ipairs(ns.ItemGuard.AllowedList()) do
      if registeredRoot.args.watch.args["allowed_" .. entry.id] then
        n = n+1
        local row = rows[n] or create(entry.id)
        rows[n], row.id = row, entry.id
        local f = row.form.frame
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT",8,-y)
        f:Show()
        y = y + row.form.Refresh(width-16) + 8
      end
    end
    for i=n+1,#rows do rows[i].form.frame:Hide() end
    return n > 0 and y or 0
  end}
end

local function settingsForm(ui, id)
  local page, question
  local function build(view, group)
    local items = {}
    local function add(item, visible)
      item.visible = visible
      items[#items+1] = item
    end
    if id == "home" then
      add({create=function(parent)
        local status = assert(ui.NewStatus(parent))
        return {frame=status.frame, Refresh=function(w)
          if not isOn("enabled") then
            return status.Render(w, "warning", L["Warnings are paused."], L["Turn on Don't Do That first."])
          end
          return status.Render(w, "info", L["Progress"], Options.MilestoneProgress() or Options.MilestoneStatus())
        end}
      end})
    end
    local function append(key, opt, visible, disabled)
      local kind = opt.type
      if key == "allowedAdd" then
        add({bind={"watch","allowedAdd"},fieldKey="allowedAdd"})
      elseif kind == "header" then
        add({heading=opt.name}, visible)
      elseif kind == "description" then
        if opt.name ~= " " then add({create=labelRow(ui,opt)}, visible) end
      elseif kind == "execute" then
        local function run()
          if disabled() then return end
          if not opt.confirm then opt.func(); Options.Refresh(); return end
          local owner = profile()
          if id == "debug" and key == "clear" then
            local opened, prompt = ns.Log.AskClear(opt.confirmText, view.Guard(function()
              if not disabled() then opt.func(); Options.Refresh() end
            end),nil,view.frame)
            if opened then question = prompt
            elseif ns.Chat then ns.Chat(L["Cannot ask here. The log was kept. Try again."]) end
            return
          end
          question = question or assert(ui.NewConfirmation(view.frame))
          local summary = key == "resetAll" and resetSummary() or opt.confirmText
          question.Open({title=opt.name, summary=summary, label=L["Confirm"],
            reason=opt.desc or L["You cannot undo this action."], confirmTitle=opt.name, cancelTitle=L["Cancel"],
            confirm=view.Guard(function()
              if key == "resetAll" and resetSummary() ~= summary then return end
              if profile() == owner and not disabled() then opt.func(); Options.Refresh() end
            end)})
        end
        add({actions={{title=opt.name,run=run,disabled=disabled}}}, visible)
      elseif key == "nudge" then
        add({create=function(parent)
          return ui.NewChoiceCards(parent, NUDGE_CARDS, function(choice)
            return opt.get() == choice, disabled()
          end, function(choice) opt.set(nil,choice); Options.Refresh() end)
        end}, visible)
        add({create=labelRow(ui,{name=Options.CustomDetail})}, isCustom)
      elseif key == "minGold" then
        add({kind="money",arrows=true,title=L["Minimum total"],get=minPrice,scope=profile,disabled=disabled,
          strings={gold=L["Gold"],silver=L["Silver"],copper=L["Copper"],
            invalidGold=L["Enter a whole number, 0 or more."],invalidCoins=L["Silver and copper must each be 0–99."]},
          set=function(amount) profile().minPrice=amount; Options.Refresh() end}, visible)
      elseif key ~= "minSilver" and key ~= "minCopper" then
        local field = {title=opt.name,help=opt.desc,scope=profile,disabled=disabled,get=opt.get,
          set=function(v) opt.set(nil,v); Options.Refresh() end}
        if kind == "toggle" then
          field.kind = "check"
          local icon = valueOf(opt.image)
          if icon then field.title = "|T" .. icon .. ":18|t " .. field.title end
        elseif kind == "select" then
          field.kind, field.choices, field.compact = "choice", {}, true
          if key == "stopAfter" then field.title = L["Stop after"] end
          local keys, values = {}, valueOf(opt.values)
          for i, k in ipairs(valueOf(opt.sorting)) do
            keys[tostring(k)] = k
            field.choices[i] = {id=tostring(k),title=values[k]}
          end
          field.get = function() return tostring(opt.get()) end
          field.set = function(v) opt.set(nil,keys[v]); Options.Refresh() end
        else
          field.kind = "text"
          field.validate = function(v)
            local result = opt.validate(nil,v)
            return result == true, result
          end
        end
        if type(opt.desc) == "function" then
          -- LTT takes plain help text. Recompute savings when the form refreshes.
          add({create=function(parent)
            field.help = opt.desc()
            local row = assert(ui.NewFieldRow(parent,field))
            return {frame=row.frame, Refresh=function(width)
              field.help = opt.desc()
              local height = row.Refresh()
              if height and row.frame:GetWidth() == width then return height end
              return row.Layout(width)
            end}
          end}, visible)
        else
          add(field, visible)
        end
      end
    end
    local function walk(node, shown, blocked)
      local keys = sortedKeys(node.args)
      table.sort(keys,function(a,b)
        local x,y = node.args[a].order or 0,node.args[b].order or 0
        if x == y then return a < b end
        return x < y
      end)
      for _,key in ipairs(keys) do
        local opt = node.args[key]
        local function visible() return (not shown or shown()) and not valueOf(opt.hidden) end
        local function disabled()
          if (blocked and blocked()) or valueOf(node.disabled) or valueOf(opt.disabled) then
            if key == "resetAll" then return resetSummary() end
            return L["Turn on Don't Do That first."]
          end
        end
        if key == "title" or (key == "intro" and node == group and (id=="home" or id=="watch" or id=="progress")) or (node ~= group and key == "testBanner") or key:match("^allowed%a*_%d+$") then
          -- The shell already supplies the page title. Show the test banner only once.
        elseif opt.type ~= "group" then
          append(key,opt,visible,disabled)
          if key == "allowedNone" then
            add({create=function(parent) return allowedRows(ui,parent,disabled) end})
          elseif id == "home" and key == "banner" then
            add({actions={{title=L["Preview warning"],disabled=function()
              return disabled() or (not opt.get() and L["Show a message on screen"])
            end,run=function() ns.Demo.Preview(isWarningStyle() and "warning" or "toast", true) end}}})
          end
        elseif opt.inline then
          add({heading=opt.name}, visible)
          walk(opt,visible,disabled)
        end
      end
    end
    walk(group)
    if id == "tuning" then
      local args = registeredRoot.args.advanced.args
      add({heading=args.scopeHeader.name})
      add({description=args.scope.name})
    end
    return assert(ui.NewFormPage({id=id,title=group.name,app=APP,scope=profile,
      registry=registry,items=items,strings={failed=L["Could not open %s."]:format(group.name)}}))
  end
  return function(body,width,view)
    local group = registeredRoot
    for _,key in ipairs(Options.PATHS[id]) do group = group.args[key] end
    page = page or build(view,group)
    view.OnLeave(function()
      if question then question.Close() end
      if id == "home" then ns.Demo.Interrupt() end
    end,"settings")
    return page.render(body,width,view)
  end
end

-- Advanced stays in LTT's reserved Addon group. Subpages keep their direct slash
-- links and release drafts, focus and pending callbacks before another page opens.
local function advancedPage(ui)
  local pages, choices, current, tabs = {}, {}
  local function blocked(id)
    local group = registeredRoot.args.advanced.args[id]
    if valueOf(group.hidden) or valueOf(group.disabled) then return L["Unavailable"] end
  end
  local function leave()
    local old = current
    current = nil
    if not old then return end
    for _,finish in pairs(old.cleanup) do pcall(finish) end
    old.cleanup = {}
    old.frame:Hide()
  end
  return function(body,width,view,height)
    local groups = registeredRoot.args.advanced.args
    local key, first, count = section or "tuning", nil, 0
    for _,id in ipairs({"tuning","classes","debug"}) do
      local group = groups[id]
      if not valueOf(group.hidden) then
        count = count+1
        choices[count] = {id=id,title=group.name,disabledReason=blocked(id)}
        if not first and not choices[count].disabledReason then first=id end
      end
    end
    for i=#choices,count+1,-1 do choices[i]=nil end
    if blocked(key) then key=assert(first,"no available Advanced page") end
    section = key
    if not tabs then
      tabs=assert(ui.NewControl(body,{kind="tabs",tabStyle="underline",choices=choices,scope=profile,
        get=function() return section end,
        set=function(id)
          if tabs.frame:IsVisible() and not blocked(id) then Options.Open(id) end
        end}))
      tabs.frame:SetPoint("TOPLEFT")
    end
    tabs.frame:SetShown(count>1)
    local y = count>1 and tabs.Refresh(width)+8 or 0
    if not pages[key] then
      local frame, layers = ui.NewPanel(body)
      assert(ui.ApplySurface(layers,0,1,1))
      local child = {frame=frame,cleanup={}}
      child.view = {frame=view.frame, Refresh=view.Refresh, formLayout=view.formLayout,
        Guard=function(fn)
          local token = child.cleanup
          return view.Guard(function(...)
            if current==child and child.cleanup==token and not blocked(key) then return fn(...) end
          end)
        end,
        OnLeave=function(fn,name) child.cleanup[name or fn]=fn end}
      if key=="classes" then
        child.render = Options.ClassLedger(ui,playerClass(),function()
          return registeredRoot.args.advanced.args.classes.args
        end)
      else child.render = settingsForm(ui,key) end
      pages[key] = child
    end
    if current ~= pages[key] then
      leave()
      current=pages[key]
      view.ScrollToTop()
    end
    view.OnLeave(leave,"advanced")
    current.frame:SetPoint("TOPLEFT",0,-y)
    current.frame:SetWidth(width)
    current.frame:Show()
    local extent=current.render(current.frame,width,current.view,height-y)
    current.frame:SetHeight(math.max(1,extent))
    view.OnLeave(function() leave(); section=nil end,"advanced")
    return extent+y
  end
end

sharedWindow = function(ui)
  if window then return window end
  local pages = {}
  local root = registeredRoot
  for _, id in ipairs({"home","watch","progress","appearance","advanced","about"}) do
    if id == "about" then
      local ok, page = pcall(ui.NewProfilesPage,{read=Options.ReadProfiles, apply=Options.ApplyProfile})
      -- A reserved Profiles route lets LTT explain an unavailable provider without blocking other pages.
      pages[#pages+1] = ok and type(page)=="table" and page or {id="profiles",title=L["Profiles"]}
    end
    local path, group = Options.PATHS[id], root
    for _, key in ipairs(path) do group = group.args[key] end
    local page = { id = id, title = group.name, path = path, sub = #path > 1 }
    if id == "appearance" then
      local tabs = {}
      for _, key in ipairs({"warnings", "explanations", "sound"}) do
        local tab = group.args[key]
        tabs[#tabs+1] = {id=key, title=tab.name, render=appearancePage(ui,key,tab.args)}
      end
      page = assert(ui.NewTabbedPage({id=id, title=group.name, tabs=tabs, scope=profile,
        group=L["Display"], help=L["Customize purchase warnings and explanations."],
        get=function() return appearanceTab end, set=Options.Open}))
    elseif id == "about" and ns.LTTProvider(14, "NewAbout", "NewStatus", "LibraryVersions") then
      page.help = L["Version %s"]:format(tostring(ns.version or "unknown")) .. "  " .. PURPOSE
      page = assert(ui.NewTabbedPage({id=id,title=group.name,help=page.help,scope=profile,tabs={
        {id="summary",title=group.name,render=aboutPage(ui)},
        {id="cli",title=L["CLI"],render=cliPage(ui)},
      }}))
    elseif id == "advanced" then
      page.help = L["Fine-tune purchase advice or collect a problem report."]
      page.render, page.path = advancedPage(ui), nil
    else
      if id == "home" then page.group = L["Setup"] end
      page.help = group.args.intro and group.args.intro.name or PURPOSE
      page.render, page.path = settingsForm(ui,id), nil
    end
    pages[#pages + 1] = page
  end
  window = ui.NewSettingsWindow({
    formLayout={headings="rule",actions="flow",maxWidth=600}, personalProfiles=true,
    native = true, app = APP, title = TITLE, pages = pages, addonTitle = L["Addon"],
    icon = "Interface\\AddOns\\DontDoThat\\Media\\icon.tga",
    scope = function()
      local name, temporary = ns.TestSettings.Current(ns.db)
      if temporary then return L["Test settings"] end
      local db = ns.db
      local shown = name and ui.ProfileDisplayName and ui.ProfileDisplayName(name, db.keys and db.keys.char, db.sv and db.sv.profiles)
      return L["Profile: %s"]:format(shown or (name and ns.TestSettings.Shown(name)) or L["Unavailable"])
    end,
    recovery = {
      message = function(_, title) return L["Could not open %s."]:format(title) end,
      retry = L["Retry"],
      report = function(id, phase) ns.Log.Add("settings: %s failed during %s", id=="advanced" and section or id, phase) end,
    },
  })
  return window
end

-- Opens the /ddt window at a page (Home when none or an unknown one is given).
function Options.Open(pageName)
  local ui = settingsUI()
  if pageName=="profiles" and not (ui and ui.NewProfilesPage) then
    if ns.Chat then ns.Chat(L["Profile management is unavailable."]) end
    return false
  end
  if ui then
    local target = route(pageName)
    if Options.PATHS[target][1]=="appearance" then
      appearanceTab, target = Options.PATHS[target][2] or "warnings", "appearance"
    end
    if target=="advanced" then section = Options.PATHS[pageName] and Options.PATHS[pageName][2] or "tuning" end
    local ok, opened = pcall(function()
      if not registeredRoot and not Options.Register() then return false end
      return sharedWindow(ui).Open(target)
    end)
    if ok and opened then
      if ns.Log then ns.Log.Add("settings: shared window opened %s", Options.PATHS[pageName] and pageName or target) end
      return true
    end
  end
  if ns.Log then ns.Log.Add("settings: shared window unavailable") end
  if ns.Chat then ns.Chat(L["Could not open %s."]:format(TITLE)) end
  return false
end
