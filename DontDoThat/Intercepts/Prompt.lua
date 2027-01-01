local addonName, ns = ...

-- The small pieces every guarded purchase shares (trainer, vendor, auction house, resets): the alert settings from
-- the saved profile, the sound-only copy used when a question is on screen, the notice shown when no question
-- can be shown, and the one-line chat notice when a guard switches itself off. One copy, so the guards cannot drift.
local Prompt = {}
ns.Prompt = Prompt

-- The alert module's settings, mapped from the saved profile.
function Prompt.AlertSettings()
  local p = (ns.db and ns.db.profile) or {}
  local a = p.alert or {}
  return { alertsEnabled = p.alerts ~= false, alertBanner = a.banner ~= false,
    alertSound = a.sound, alertCooldown = a.cooldown, alertChannel = a.channel,
    alertChat = a.chat ~= false }
end

-- A question says everything the notice would, so it gets the sound alone.
function Prompt.SoundOnly(settings)
  local copy = {}
  for k, v in pairs(settings) do copy[k] = v end
  copy.alertBanner = false
  return copy
end

-- When the question cannot be shown, the on-screen message still says what the sound did.
-- The attempt already printed its chat line, unless the recap is off and the notice cannot be drawn either.
function Prompt.NoticeInstead(settings, verdict, name)
  if settings.alertBanner and ns.Alert then
    local shown = ns.Alert.ShowVisual(verdict, name)
    if not shown and settings.alertChat == false then pcall(ns.Alert.ChatLine, verdict, name) end
  end
end

function Prompt.Say(text)
  if ns.Chat then return ns.Chat(text) end
  if _G.DEFAULT_CHAT_FRAME and _G.DEFAULT_CHAT_FRAME.AddMessage then
    pcall(_G.DEFAULT_CHAT_FRAME.AddMessage, _G.DEFAULT_CHAT_FRAME, text)
  end
end

-- A required question never grants permission when its renderer is unavailable.
-- Retrying the player's original action obtains fresh terms and opens a new decision.
function Prompt.Unavailable(settings, verdict)
  if ns.Log then ns.Log.Add("confirm: question unavailable, purchase deferred") end
  Prompt.NoticeInstead(settings, verdict, verdict.name)
  Prompt.Say(ns.L["The question could not open. Nothing was bought. Try the purchase again to review it."])
end
