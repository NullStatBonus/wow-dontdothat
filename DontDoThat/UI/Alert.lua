local addonName, ns = ...

local L = ns.L

local Alert = {}
ns.Alert = Alert

Alert.state = { last = {} }

-- Pure cooldown check. Records the firing time in state when it returns true.
function Alert.ShouldFire(actionKey, now, cooldown, state)
  if actionKey == nil or type(now) ~= "number" then return false end
  local last = state.last[actionKey]
  if last and now - last < (cooldown or 0) then return false end
  state.last[actionKey] = now
  return true
end

-- Returns kind, id for a sound key, or nil when it cannot be played here.
function Alert.Resolve(key)
  if ns.SoundList then return ns.SoundList.Resolve(key) end
  -- Without the full list (only the common sounds are known), look the key up directly.
  local sounds = ns.Sounds
  if not sounds then return nil end
  for _, e in ipairs(sounds.list) do
    if e.key == key then
      local id = e.id
      if id == nil and e.constName and type(_G.SOUNDKIT) == "table" then id = _G.SOUNDKIT[e.constName] end
      if id == nil then return nil end
      return e.kind, id
    end
  end
end

local CHANNELS = { Master = true, SFX = true, Music = true, Ambience = true, Dialog = true }
Alert.Channels = CHANNELS

local function playResolved(kind, id, channel)
  local fn = kind == "file" and _G.PlaySoundFile or _G.PlaySound
  if type(fn) ~= "function" then return false end
  local ok, willPlay = pcall(fn, id, CHANNELS[channel] and channel or "Master")
  return ok and willPlay ~= false
end

function Alert.PlaySound(key, settings)
  local channel = settings and settings.alertChannel
  local kind, id = Alert.Resolve(key)
  if kind and playResolved(kind, id, channel) then return true end
  return false
end

local function now()
  if type(_G.GetTime) == "function" then
    local ok, t = pcall(_G.GetTime)
    if ok and type(t) == "number" then return t end
  end
  return os.time()
end

-- Entry point for attempts (click to buy, prompt opening). Hover paths must never call this.
-- Returns true when an alert fired.
function Alert.Trigger(verdict, actionKey, settings, atTime)
  settings = settings or {}
  if type(verdict) ~= "table" then return false end
  -- alertTiers is given for rule verdicts (the player's chosen tiers); other callers alert on defer only.
  local tiers = settings.alertTiers
  if tiers then
    if not tiers[verdict.tier] then return false end
  elseif verdict.tier ~= "defer" then
    return false
  end
  -- The cooldown comes before the alerts toggle: the chat line ignores that toggle but not the cooldown.
  local at = atTime or now()
  if not Alert.ShouldFire(actionKey, at, settings.alertCooldown or 3, Alert.state) then
    return false
  end
  -- A real warning will fire: any demo or preview samples give way to it (a click that warns about nothing does not).
  if ns.Demo and ns.Demo.Interrupt then pcall(ns.Demo.Interrupt) end
  local sound = settings.alertsEnabled ~= false
  -- Older callers that omit the visual choice still get their previous master-switch behavior.
  local visual = settings.alertBanner == true or (settings.alertBanner == nil and sound)
  local name = verdict.name or actionKey
  local shown, muted = true, false
  if visual then shown, muted = Alert.ShowVisual(verdict, name) end
  -- A notice that could not be drawn is told in chat, even with the chat recap off.
  if settings.alertChat ~= false or not shown then pcall(Alert.ChatLine, verdict, name) end
  if sound and not muted then Alert.Cue(settings, at) end
  return sound or visual
end

-- The warning sound, once in the time between repeats, whatever was bought. The library never gets the sound: there, a
-- notice that waits or a more urgent one from another addon would hold it back or replace it.
function Alert.Cue(settings, at)
  local last = Alert.state.sound
  if last and at - last < (settings.alertCooldown or 3) then return false end
  local ok, played = pcall(Alert.PlaySound, settings.alertSound or (ns.Sounds and ns.Sounds.default), settings)
  if ok and played then Alert.state.sound = at end
  return ok and played or false
end

-- One chat line per warned attempt, kept even when a question or the on-screen message covers it.
function Alert.ChatLine(verdict, name)
  local frame = _G.DEFAULT_CHAT_FRAME
  if not (frame and frame.AddMessage) then return end
  local head, detail = ns.UIHelpers.BannerText(verdict, name)
  local text = head .. (detail ~= "" and (" " .. detail:gsub("\n", " ")) or "")
  if ns.Chat then return ns.Chat(text) end
  frame:AddMessage("|cffff3333" .. L["Don't Do That:"] .. "|r " .. text)
end

-- The on-screen message. Returns whether it was accepted, and whether the player muted this addon's notices.
function Alert.ShowVisual(verdict, name)
  if not (ns.Toast and ns.Toast.Show) then return false, false end
  local ok, shown, muted = pcall(ns.Toast.Show, verdict, name)
  return ok and shown == true, ok and muted == true
end
