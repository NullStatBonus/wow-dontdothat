local H = require("harness")

local function fresh()
  local ns = {}
  H.load("DontDoThat/Data/Sounds.lua", ns)
  H.load("DontDoThat/UI/Helpers.lua", ns)
  H.load("DontDoThat/UI/Alert.lua", ns)
  return ns
end

local defer = { tier = "defer", cost = 12345, reason = "Rank 2 in 2 levels" }

test("ShouldFire: first attempt fires, repeat within cooldown does not", function()
  local ns = fresh()
  local st = { last = {} }
  truthy(ns.Alert.ShouldFire("a", 100, 5, st))
  falsy(ns.Alert.ShouldFire("a", 103, 5, st))
  truthy(ns.Alert.ShouldFire("a", 105, 5, st))
end)

test("ShouldFire: cooldown is per action", function()
  local ns = fresh()
  local st = { last = {} }
  truthy(ns.Alert.ShouldFire("a", 100, 5, st))
  truthy(ns.Alert.ShouldFire("b", 101, 5, st))
end)

test("ShouldFire: bad input does not fire", function()
  local ns = fresh()
  falsy(ns.Alert.ShouldFire(nil, 1, 5, { last = {} }))
  falsy(ns.Alert.ShouldFire("a", nil, 5, { last = {} }))
end)

test("Trigger fires sound and banner on attempt, then cooldown suppresses", function()
  local ns = fresh()
  local plays, banners = 0, 0
  ns.Alert.PlaySound = function() plays = plays + 1 end
  ns.AlertBanner = { Show = function() banners = banners + 1 end }
  truthy(ns.Alert.Trigger(defer, "spell:1", {}, 10))
  falsy(ns.Alert.Trigger(defer, "spell:1", {}, 11))
  eq(plays, 1); eq(banners, 1)
end)

test("hover is silent: nothing fires unless Trigger is called", function()
  local ns = fresh()
  local plays, banners = 0, 0
  ns.Alert.PlaySound = function() plays = plays + 1 end
  ns.AlertBanner = { Show = function() banners = banners + 1 end }
  -- The hover path (badge/tooltip/bubble) only formats text; it never calls Trigger.
  ns.UIHelpers.TooltipText(defer)
  ns.UIHelpers.TierStyle("defer")
  eq(plays, 0); eq(banners, 0)
end)

test("Trigger ignores non-defer tiers and respects the alerts toggle", function()
  local ns = fresh()
  ns.Alert.PlaySound = function() error("should not play") end
  falsy(ns.Alert.Trigger({ tier = "info" }, "x", {}, 1))
  falsy(ns.Alert.Trigger({ tier = "keep" }, "x", {}, 1))
  falsy(ns.Alert.Trigger(defer, "x", { alertsEnabled = false }, 1))
  falsy(ns.Alert.Trigger(nil, "x", {}, 1))
end)

test("Trigger survives a failing sound or banner", function()
  local ns = fresh()
  ns.Alert.PlaySound = function() error("boom") end
  ns.AlertBanner = { Show = function() error("boom") end }
  truthy(ns.Alert.Trigger(defer, "x", {}, 1))
end)

test("Resolve: unverified entries are unresolved; constant via guarded lookup", function()
  local ns = fresh()
  eq(ns.Alert.Resolve("nope"), nil)
  eq(ns.Alert.Resolve("nope"), nil)
  eq(ns.Alert.Resolve("raidwarning"), nil) -- no SOUNDKIT outside the game
  _G.SOUNDKIT = { RAID_WARNING = 8959 }
  local kind, id = ns.Alert.Resolve("raidwarning")
  _G.SOUNDKIT = nil
  eq(kind, "soundkit"); eq(id, 8959)
end)

test("PlaySound never substitutes the default for an unresolved cue", function()
  local ns = fresh()
  local calls = {}
  _G.SOUNDKIT = { RAID_WARNING = 7 }
  _G.PlaySound = function(id, ch) calls[#calls + 1] = { id, ch }; return true end
  local ok = ns.Alert.PlaySound("nope", {})
  _G.SOUNDKIT, _G.PlaySound = nil, nil
  falsy(ok)
  eq(#calls, 0)
end)

test("PlaySound stays silent when playback reports failure, and never errors", function()
  local ns = fresh()
  _G.SOUNDKIT = { RAID_WARNING = 7 }
  _G.PlaySound = function() error("bad") end
  local ok = ns.Alert.PlaySound("raidwarning", {})
  _G.SOUNDKIT, _G.PlaySound = nil, nil
  falsy(ok)
  falsy(ns.Alert.PlaySound("nope", {}))
end)

test("Trigger can play the sound without the banner", function()
  local ns = fresh()
  local plays, banners = 0, 0
  ns.Alert.PlaySound = function() plays = plays + 1 end
  ns.AlertBanner = { Show = function() banners = banners + 1 end }
  truthy(ns.Alert.Trigger(defer, "spell:2", { alertBanner = false }, 10))
  eq(plays, 1); eq(banners, 0)
  truthy(ns.Alert.Trigger(defer, "spell:3", { alertBanner = true }, 10))
  eq(banners, 1)
end)

local function chatSpy()
  local lines = {}
  _G.DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) lines[#lines + 1] = text end }
  return lines
end

test("ShowVisual: warning style uses the large banner, anything else the toast", function()
  local ns = fresh()
  local toasts, banners = 0, 0
  ns.Toast = { Show = function() toasts = toasts + 1 end }
  ns.AlertBanner = { Show = function() banners = banners + 1 end }
  ns.Alert.ShowVisual(defer, "n", { alertStyle = "warning" })
  ns.Alert.ShowVisual(defer, "n", { alertStyle = "toast" })
  ns.Alert.ShowVisual(defer, "n", {})
  eq(banners, 1); eq(toasts, 2)
end)

test("chat line: one per attempt, even with alerts off; the cooldown still applies", function()
  local ns = fresh()
  local lines = chatSpy()
  ns.Alert.PlaySound = function() error("alerts are off") end
  ns.Toast = { Show = function() error("alerts are off") end }
  falsy(ns.Alert.Trigger(defer, "spell:9", { alertsEnabled = false }, 10))
  falsy(ns.Alert.Trigger(defer, "spell:9", { alertsEnabled = false }, 11))
  _G.DEFAULT_CHAT_FRAME = nil
  eq(#lines, 1)
  truthy(lines[1]:find("Rank 2 in 2 levels", 1, true), "names the reason")
end)

test("chat line: printed alongside a question (sound-only settings) and not when chat is off", function()
  local ns = fresh()
  local lines = chatSpy()
  ns.Alert.PlaySound = function() end
  ns.Alert.Trigger(defer, "a", { alertBanner = false }, 1)
  ns.Alert.Trigger(defer, "b", { alertChat = false }, 1)
  falsy(ns.Alert.Trigger({ tier = "keep" }, "c", {}, 1))
  _G.DEFAULT_CHAT_FRAME = nil
  eq(#lines, 1)
end)

test("sound, visual and chat switches are independent and share one cooldown", function()
  local ns = fresh()
  for _, sound in ipairs({true,false}) do
    for _, visual in ipairs({true,false}) do
      for _, chat in ipairs({true,false}) do
        local counts = {0,0,0}
        ns.Alert.PlaySound = function() counts[1]=counts[1]+1 end
        ns.Alert.ShowVisual = function() counts[2]=counts[2]+1 end
        ns.Alert.ChatLine = function() counts[3]=counts[3]+1 end
        local options = {alertsEnabled=sound,alertBanner=visual,alertChat=chat,alertCooldown=3}
        local key = tostring(sound)..tostring(visual)..tostring(chat)
        eq(ns.Alert.Trigger(defer,key,options,10), sound or visual)
        falsy(ns.Alert.Trigger(defer,key,options,11))
        ns.Alert.Trigger(defer,key,options,13)
        eq(counts,{sound and 2 or 0, visual and 2 or 0, chat and 2 or 0})
      end
    end
  end
end)

test("a shared notice gets the sound; a refused one falls back to the addon's own sound and one message", function()
  local ns = fresh()
  _G.SOUNDKIT = { RAID_WARNING = 7 }
  local plays, sounds, banners, answer = 0, {}, 0, true
  ns.Alert.PlaySound = function() plays = plays + 1 end
  ns.Toast = { Notices = function() return {} end, Show = function(_, _, sound) sounds[#sounds + 1] = sound or "none"; return answer end }
  ns.AlertBanner = { Show = function() banners = banners + 1 end }
  local set = { alertSound = "raidwarning", alertChannel = "SFX" }
  ns.Alert.Trigger(defer, "a", set, 10)
  eq(sounds, { { id = 7, channel = "SFX" } }); eq(plays, 0, "the notice plays it")
  ns.Alert.Trigger(defer, "b", { alertsEnabled = false, alertBanner = true }, 10)
  eq(sounds[2], "none", "sound off"); eq(plays, 0)
  ns.Alert.Trigger(defer, "c", { alertBanner = false, alertSound = "raidwarning" }, 10)
  eq(plays, 1, "a question takes the sound alone"); eq(#sounds, 2)
  ns.Alert.Trigger(defer, "d", { alertStyle = "warning", alertSound = "raidwarning" }, 10)
  eq(plays, 2, "the large warning is no notice"); eq(banners, 1)
  answer = false
  ns.Alert.Trigger(defer, "e", set, 10)
  _G.SOUNDKIT = nil
  eq(plays, 3); eq(banners, 2)
end)
