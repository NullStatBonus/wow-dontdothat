local addonName, ns = ...
local L = ns.L

-- One-click gold sinks that the game guards with an "Are you sure?" dialog: talent resets, pet-skill resets,
-- bank slots, stable slots and COD mail. When the game opens its dialog for one, this plays the warning sound
-- and shows its own Accept / Cancel question (the same kind as "Buy anyway?"), then puts the game's dialog
-- away. Accepting calls the same function the game's own Accept calls; cancelling does what the game's Cancel
-- does. Skipped and done purchases are counted.
--
-- Dialog and function names are from Blizzard's own source for this client:
--   CONFIRM_TALENT_WIPE -> ConfirmTalentWipe()    CONFIRM_PET_UNLEARN -> ConfirmPetUnlearn()
--   CONFIRM_BUY_BANK_SLOT -> PurchaseSlot()       CONFIRM_BUY_STABLE_SLOT -> BuyStableSlot()
--   COD_CONFIRMATION -> TakeInboxItem(mail, attachment)    COD_CONFIRMATION_AUTO_LOOT -> AutoLootMailItem(index)
-- If the client ever refuses our call (ADDON_ACTION_FORBIDDEN), our question switches off for the session and
-- the game's own dialog is left alone with a note added, so these are never impossible.
--
-- A kind supplies: popups (dialog names), label, title, advice, ask (the closing question), rises (the price goes
-- up each time), and how it ends: avoided(state, cost), performed(state, cost). Its price comes from the
-- game's event (`event`) or from price(env, data) read as the dialog opens. Accepting runs accept(env, data,
-- which), or the global named confirmFn. `done` lists the globals the game's Accept calls, to count a purchase.
local Resets = {}
ns.Resets = Resets

local MARK = L["Don't Do That:"]

local KINDS = {
  talent = {
    guard = "talent", popups = { "CONFIRM_TALENT_WIPE" }, confirmFn = "ConfirmTalentWipe", event = "CONFIRM_TALENT_WIPE", label = L["Talent reset"],
    title = L["Reset your talents?"], ask = L["Reset anyway?"], rises = true,
    advice = L["Resetting costs gold, and more each time you do it. Only do it if you really need to."],
    warnOnly = true, -- resets only warn: the game's dialog stays up with our note and a sound
    avoided = function(state, cost) ns.Ledger.RecordRespecAvoided(state, nil, cost) end,
    performed = function(state, cost) ns.Ledger.RecordRespecPerformed(state, nil, cost) end,
  },
  pet = {
    guard = "pet", popups = { "CONFIRM_PET_UNLEARN" }, confirmFn = "ConfirmPetUnlearn", event = "CONFIRM_PET_UNLEARN", label = L["Pet skill reset"],
    -- Forever has no pet-unlearn dialog or call: the pet trainer opens CONFIRM_TALENT_WIPE with pet text, and its Accept
    -- runs ConfirmTalentWipe (seen in the export). onPopupShown tells the two apart by the dialog text.
    warnOnly = true,
    done = { "ConfirmPetUnlearn", "ConfirmTalentWipe" },
    title = L["Take every skill off your pet?"], ask = L["Reset anyway?"], rises = true,
    advice = L["Taking skills off your pet costs gold, and more each time. Only do it if you really need to."],
    avoided = function(state, cost) ns.Ledger.RecordPetResetAvoided(state, nil, cost) end,
    performed = function(state, cost) ns.Ledger.RecordPetResetPerformed(state, nil, cost) end,
  },
  bank = {
    -- Forever sells bank tabs (CONFIRM_BUY_BANK_TAB, data { bankType }) and there is no PurchaseSlot. The client blocks
    -- our call to C_Bank.PurchaseBankTab ("blocked: UNKNOWN()" in the export), so there our question cannot buy; the
    -- game's dialog stays up with our note on it and a sound (usable below), and the game's own Accept buys.
    guard = "bank", popups = { "CONFIRM_BUY_BANK_SLOT", "CONFIRM_BUY_BANK_TAB" },
    done = { "PurchaseSlot", "C_Bank.PurchaseBankTab" }, label = L["Bank slot"],
    title = L["Buy another bank slot?"], ask = L["Buy anyway?"], rises = true,
    advice = L["Bank slots cost gold, and more each time. Only buy one if you really need the space."],
    price = function(env, data)
      local bank = env.C_Bank
      if type(bank) == "table" and type(bank.FetchNextPurchasableBankTabData) == "function" and type(data) == "table"
        and data.bankType ~= nil then
        local ok, info = pcall(bank.FetchNextPurchasableBankTabData, data.bankType)
        if ok and type(info) == "table" and type(info.tabCost) == "number" then return info.tabCost end
      end
      return type(env.BankFrame) == "table" and env.BankFrame.nextSlotCost or nil
    end,
    usable = function(env) return type(env.PurchaseSlot) == "function" end,
    accept = function(env) env.PurchaseSlot() end,
    avoided = function(state, cost) ns.Ledger.RecordItemAvoided(state, cost) end,
    performed = function(state, cost) ns.Ledger.RecordItemPerformed(state, cost) end,
  },
  stable = {
    guard = "stable", popups = { "CONFIRM_BUY_STABLE_SLOT" }, done = { "BuyStableSlot", "C_StableInfo.BuyStableSlot" }, label = L["Stable slot"],
    title = L["Buy another stable slot?"], ask = L["Buy anyway?"], rises = true,
    advice = L["Stable slots cost gold, and more each time. Only buy one if you really need to keep another pet."],
    price = function(env)
      local f = env.GetNextStableSlotCost or (type(env.C_StableInfo) == "table" and env.C_StableInfo.GetNextStableSlotCost)
      if type(f) ~= "function" then return nil end
      local ok, cost = pcall(f)
      return ok and cost or nil
    end,
    -- Forever moved the stable calls into C_StableInfo; the globals are gone there.
    accept = function(env)
      local f = env.BuyStableSlot or (type(env.C_StableInfo) == "table" and env.C_StableInfo.BuyStableSlot)
      if type(f) == "function" then f() end
    end,
    avoided = function(state, cost) ns.Ledger.RecordItemAvoided(state, cost) end,
    performed = function(state, cost) ns.Ledger.RecordItemPerformed(state, cost) end,
  },
  cod = {
    guard = "cod", popups = { "COD_CONFIRMATION", "COD_CONFIRMATION_AUTO_LOOT" },
    done = { "TakeInboxItem", "AutoLootMailItem" }, label = L["COD mail"],
    title = L["Pay for this mail?"], ask = L["Pay anyway?"], rises = false,
    advice = L["Paying a COD costs gold. Only pay it if you really want what's in the mail."],
    -- Auto-loot (shift-click) passes the mail index as data; the open mail is only the last one opened.
    price = function(env, data, which)
      if which == "COD_CONFIRMATION_AUTO_LOOT" and type(data) == "number" and type(env.GetInboxHeaderInfo) == "function" then
        local ok, _, _, _, _, _, cod = pcall(env.GetInboxHeaderInfo, data)
        if ok and type(cod) == "number" then return cod end
      end
      return type(env.OpenMailFrame) == "table" and env.OpenMailFrame.cod or nil
    end,
    warnOnly = true,
    avoided = function(state, cost) ns.Ledger.RecordItemAvoided(state, cost) end,
    performed = function(state, cost) ns.Ledger.RecordItemPerformed(state, cost) end,
  },
}

local KIND_OF = {}
for key, kind in pairs(KINDS) do
  for _, which in ipairs(kind.popups) do KIND_OF[which] = key end
end

local pending, shownFrame, lastQuote, seen = {}, {}, {}, {}
local disabledReason
local accepting -- true while our Accept runs the game's call; a block then is ours (the client names it UNKNOWN())

function Resets.Reset() pending, shownFrame, lastQuote, seen, disabledReason = {}, {}, {}, {}, nil end
function Resets.DisabledReason() return disabledReason end

local function ledgerState()
  return ns.db and ns.db.char and ns.db.char.ledger
end

local function profile()
  return (ns.db and ns.db.profile) or {}
end

local function active(kind)
  if profile().enabled == false or profile().warnings == false then return false end
  if kind and kind.guard and (profile().guard or {})[kind.guard] == false then return false end
  if ns.Context and not ns.Context.Saving(_G) then return false end
  return true
end

-- For /ddt export: which kinds are on, and what each showed when its dialog last opened this session.
function Resets.Status()
  local out = { switchedOffBy = disabledReason or "no" }
  for key, kind in pairs(KINDS) do
    out[key] = { on = active(kind), lastSeen = seen[key] or L["not seen this session"] }
  end
  return out
end

-- Our own question is used unless the player turned off "Ask before buying" or the client refused us once.
local function ownDialog()
  return not disabledReason and profile().blockingConfirmations ~= false
end

local function question(kind, cost)
  local price
  if type(cost) == "number" and cost > 0 then
    price = (L["This costs %s%s."]):format(ns.UIHelpers.FormatMoney(cost), kind.rises and L[", and the price goes up each time"] or "")
  else
    price = kind.rises and L["This costs gold, and more each time."] or L["This costs gold."]
  end
  local earn = ns.EarnBack and ns.EarnBack.Line(cost)
  return (L["%s\n\n%s You'll want that gold for your mount.%s\n\n%s"]):format(kind.title, price,
    earn and ("\n\n" .. earn) or "", kind.ask)
end

local function textObject(frame)
  if type(frame.text) == "table" then return frame.text end
  if type(frame.GetName) == "function" then
    local name = frame:GetName()
    if name and type(_G[name .. "Text"]) == "table" then return _G[name .. "Text"] end
  end
end

local function findFrame(env, which)
  if type(env.StaticPopup_Visible) == "function" then
    local ok, _, frame = pcall(env.StaticPopup_Visible, which)
    if ok and type(frame) == "table" then return frame end
  end
  for i = 1, 4 do
    local frame = env["StaticPopup" .. i]
    if type(frame) == "table" and frame.which == which then return frame end
  end
end

-- Fallback when our question cannot be used: leave the game's dialog and add our note to it.
local function annotate(env, frame, kind, which)
  local text = textObject(frame)
  if not text then return end
  local current = text:GetText()
  if not current then return end
  if current:find(MARK, 1, true) then return true end
  text:SetText(current .. "\n\n|cffff3333" .. MARK .. "|r " .. kind.advice)
  if type(env.StaticPopup_Resize) == "function" then pcall(env.StaticPopup_Resize, frame, which) end
  return true
end

-- One OnHide hook per frame; the frame remembers which kind it shows now (the game reuses frames for several dialogs).
local function countSkippedWhenClosed(key, frame)
  frame.dontdothatKey = key
  if frame.dontdothatResets or type(frame.HookScript) ~= "function" then return end
  frame.dontdothatResets = true
  pcall(frame.HookScript, frame, "OnHide", function(self)
    local key, kind = self.dontdothatKey, KINDS[self.dontdothatKey]
    -- Only the game's own dialog (pending == true) counts; our question hiding the reused frame is not a decline.
    if kind and pending[key] == true and shownFrame[key] == self then
      pending[key] = nil
      shownFrame[key] = nil
      local state = ledgerState()
      if state then kind.avoided(state, lastQuote[key]) end
      if ns.Log then ns.Log.Add("reset: %s skipped", kind.label) end
    end
  end)
end

-- quiet: a dialog on screen already carries the warning (our question, or our note on the game's), so a
-- toast would only repeat it, half hidden behind the dialog. The sound and chat line still fire.
local function verdictFor(key, kind)
  return { tier = "defer", name = kind.label, cost = lastQuote[key], reason = kind.advice }
end

local function warn(key, kind, quiet)
  if not (ns.Alert and ns.Prompt) then return end
  local settings = ns.Prompt.AlertSettings()
  if quiet then settings.alertBanner = false end
  pcall(ns.Alert.Trigger, verdictFor(key, kind), "reset:" .. key, settings)
end

-- The price is either already known from the game's event, or read from the game now.
local function takeQuote(env, key, kind, which, data)
  if kind.price then
    local ok, cost = pcall(kind.price, env, data, which)
    lastQuote[key] = ok and type(cost) == "number" and cost or nil
  end
  -- Forever sends only the talent-wipe event, and its fee rises each time: always take the latest quote.
  if key == "pet" and which == "CONFIRM_TALENT_WIPE" then lastQuote.pet = lastQuote.talent end
  seen[key] = { dialog = which, price = lastQuote[key] or "unknown" }
end

local function present(env, key, kind, which, data)
  if pending[key] then
    -- The game opened its dialog again while ours (or our note on the first) is up: keep the second one guarded too.
    if pending[key] == "own" then
      if type(env.StaticPopup_Hide) == "function" then pcall(env.StaticPopup_Hide, which) end
    else
      takeQuote(env, key, kind, which, data)
      local frame = findFrame(env, which)
      if frame then
        shownFrame[key] = frame
        pcall(annotate, env, frame, kind, which)
        pcall(countSkippedWhenClosed, key, frame)
      end
    end
    return
  end
  pending[key] = true
  takeQuote(env, key, kind, which, data)
  local useOwn = ownDialog() and not kind.warnOnly and (not kind.price or lastQuote[key] ~= nil)
    and (not kind.usable or kind.usable(env, data))

  if useOwn then
    warn(key, kind, true)
    local quoted = lastQuote[key]
    local function release()
      if pending[key] == "own" then pending[key], shownFrame[key] = nil, nil end
    end
    local shown = ns.ConfirmPopup.Show(question(kind, quoted),
      function()
        if pending[key] ~= "own" then return end
        if kind.price then
          local ok, price = pcall(kind.price, env, data, which)
          if not ok or price ~= quoted then
            release()
            ns.Prompt.Say(L["The offer changed. Check the new price and try again."])
            return
          end
        end
        if ns.Log then ns.Log.Add("reset: %s accepted", kind.label) end
        local ok, err
        if kind.accept then
          accepting = true
          ok, err = pcall(kind.accept, env, data, which)
          accepting = false
        else
          local fn = env[kind.confirmFn]
          if type(fn) ~= "function" then
            release()
            return
          end
          ok, err = pcall(fn)
        end
        if not ok and ns.Log then ns.Log.Add("reset: %s call failed: %s", kind.label, tostring(err)) end
        -- Our question is closed. If the game's function never ran (blocked or failed), a reopened dialog must stay.
        release()
      end,
      function()
        if pending[key] ~= "own" then return end
        release()
        local state = ledgerState()
        if state then kind.avoided(state, lastQuote[key]) end
        if ns.Log then ns.Log.Add("reset: %s skipped", kind.label) end
        if kind.afterCancel then pcall(kind.afterCancel, env) end
      end, nil, {expired = release})
    if shown then
      pending[key] = "own"
      shownFrame[key] = nil -- hiding the game's frame now is not the player declining
      -- Ours is up, so put the game's away. Hiding it does not run its Cancel.
      if type(env.StaticPopup_Hide) == "function" then pcall(env.StaticPopup_Hide, which) end
      return
    end
  end

  -- Our question could not be used: keep the game's dialog, note the warning on it, and count how it ends.
  local frame = findFrame(env, which)
  local noted = false
  if frame then
    shownFrame[key] = frame
    local ok, done = pcall(annotate, env, frame, kind, which)
    noted = ok and done == true
    pcall(countSkippedWhenClosed, key, frame)
  else
    pending[key] = nil
  end
  -- After our question was tried, the sound and the chat line already went out. Only the notice is still missing, and
  -- only when the game's dialog has no note either.
  if not useOwn then
    warn(key, kind, noted)
  elseif not noted and ns.Prompt then
    pcall(ns.Prompt.NoticeInstead, ns.Prompt.AlertSettings(), verdictFor(key, kind), kind.label)
  end
end

-- The part of a client string before its first %s, used to recognise the dialog text in any language.
local function stem(str)
  if type(str) ~= "string" then return end
  local head = str:match("^[^%%]*"):gsub("^%s+", ""):gsub("%s+$", "")
  if #head >= 8 then return head:lower() end
end

-- Is this CONFIRM_TALENT_WIPE really the pet trainer's? The dialog text is compared with the client's own
-- pet-unlearn string, so it works in every language.
local function isPetWipe(env, which)
  local frame = findFrame(env, which)
  local text = frame and textObject(frame)
  local current = text and type(text.GetText) == "function" and text:GetText()
  if type(current) ~= "string" then return false end
  current = current:lower()
  local pet = stem(env.CONFIRM_PET_UNLEARN_COST) or stem(env.CONFIRM_PET_UNLEARN)
  -- A client without either string keeps the old English check rather than losing pet resets.
  if not pet and type(env.PET) == "string" and env.PET ~= "" then pet = env.PET:lower() end
  return current:find(pet or "pet", 1, true) ~= nil
end

local function onPopupShown(env, which, data)
  local key = KIND_OF[which]
  if key == "talent" and isPetWipe(env, which) then key = "pet" end
  local kind = key and KINDS[key]
  if not kind or not active(kind) then return end
  if ns.Log then ns.Log.Add("reset: the game's %s dialog opened", kind.label) end
  if ns.Log and type(data) == "table" then -- what the game passed, so a new client's dialog shape can be read from a report
    local keys = {}
    for k, v in pairs(data) do keys[#keys + 1] = tostring(k) .. "=" .. tostring(v) end
    table.sort(keys)
    ns.Log.Add("reset: %s data: %s", which, table.concat(keys, " "))
  end
  -- The price arrives by event (or is read from the game) around the same moment; give it a frame so our text
  -- can include it.
  if type(env.C_Timer) == "table" and type(env.C_Timer.After) == "function" then
    pcall(env.C_Timer.After, 0, function() pcall(present, env, key, kind, which, data) end)
  else
    present(env, key, kind, which, data)
  end
end

-- The game's own function ran (from its Accept or from ours): count the purchase as done.
local function onConfirmed(key)
  if not pending[key] then return end
  pending[key] = nil
  shownFrame[key] = nil
  local state = ledgerState()
  if state then KINDS[key].performed(state, lastQuote[key]) end
  if ns.Log then ns.Log.Add("reset: %s done", KINDS[key].label) end
end

local function refuse(env, func)
  disabledReason = "blocked: " .. tostring(func)
  for k, v in pairs(pending) do if v == "own" then pending[k] = nil end end
  if ns.Log then ns.Log.Add("reset: our question switched off (%s)", disabledReason) end
  ns.Prompt.Say(L["this game version won't let it confirm these for you. Try again; it will add a warning to the game's own question instead."])
end

function Resets.Enable(eventTarget, env)
  env = env or _G
  if type(env.hooksecurefunc) ~= "function" then return false end

  if type(env.StaticPopup_Show) == "function" then
    pcall(env.hooksecurefunc, "StaticPopup_Show", function(which, _, _, data)
      local ok, err = pcall(onPopupShown, env, which, data)
      if not ok and ns.Log then ns.Log.Add("reset: dialog check failed: %s", tostring(err)) end
    end)
  end
  local watched = {}
  for key, kind in pairs(KINDS) do
    local fns = kind.done or { kind.confirmFn }
    for _, name in ipairs(fns) do
      watched[name] = true
      local owner, fname = name:match("^(.-)%.(.+)$") -- "C_StableInfo.BuyStableSlot"
      if fname then watched[fname] = true end -- the client may name the blocked call without its table
      if owner then
        if type(env[owner]) == "table" and type(env[owner][fname]) == "function" then
          pcall(env.hooksecurefunc, env[owner], fname, function() pcall(onConfirmed, key) end)
        end
      elseif type(env[name]) == "function" then
        pcall(env.hooksecurefunc, name, function() pcall(onConfirmed, key) end)
      end
    end
    -- The quoted price arrives with the event; remember it for the dialog and the count.
    if kind.event then
      pcall(eventTarget.RegisterEvent, eventTarget, kind.event, function(_, cost)
        if type(cost) == "number" then lastQuote[key] = cost end
      end)
    end
  end
  for _, event in ipairs({ "ADDON_ACTION_FORBIDDEN", "ADDON_ACTION_BLOCKED" }) do
    pcall(eventTarget.RegisterEvent, eventTarget, event, function(_, who, func)
      if who == addonName and (accepting or watched[func]) then refuse(env, func) end
    end)
  end
  return true
end
