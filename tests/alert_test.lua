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

test("Trigger fires sound and notice on attempt, then cooldown suppresses", function()
  local ns = fresh()
  local plays, notices = 0, 0
  ns.Alert.PlaySound = function() plays = plays + 1 end
  ns.Toast = { Show = function() notices = notices + 1; return true end }
  truthy(ns.Alert.Trigger(defer, "spell:1", {}, 10))
  falsy(ns.Alert.Trigger(defer, "spell:1", {}, 11))
  eq(plays, 1); eq(notices, 1)
end)

test("hover is silent: nothing fires unless Trigger is called", function()
  local ns = fresh()
  local plays, notices = 0, 0
  ns.Alert.PlaySound = function() plays = plays + 1 end
  ns.Toast = { Show = function() notices = notices + 1; return true end }
  -- The hover path (badge/tooltip/bubble) only formats text; it never calls Trigger.
  ns.UIHelpers.TooltipText(defer)
  ns.UIHelpers.TierStyle("defer")
  eq(plays, 0); eq(notices, 0)
end)

test("Trigger ignores non-defer tiers and respects the alerts toggle", function()
  local ns = fresh()
  ns.Alert.PlaySound = function() error("should not play") end
  falsy(ns.Alert.Trigger({ tier = "info" }, "x", {}, 1))
  falsy(ns.Alert.Trigger({ tier = "keep" }, "x", {}, 1))
  falsy(ns.Alert.Trigger(defer, "x", { alertsEnabled = false }, 1))
  falsy(ns.Alert.Trigger(nil, "x", {}, 1))
end)

test("Trigger survives a failing sound or notice", function()
  local ns = fresh()
  ns.Alert.PlaySound = function() error("boom") end
  ns.Toast = { Show = function() error("boom") end }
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

test("Trigger can play the sound without the notice", function()
  local ns = fresh()
  local plays, notices = 0, 0
  ns.Alert.PlaySound = function() plays = plays + 1 end
  ns.Toast = { Show = function() notices = notices + 1; return true end }
  truthy(ns.Alert.Trigger(defer, "spell:2", { alertBanner = false }, 10))
  eq(plays, 1); eq(notices, 0)
  truthy(ns.Alert.Trigger(defer, "spell:3", { alertBanner = true }, 10))
  eq(notices, 1)
end)

local function chatSpy()
  local lines = {}
  _G.DEFAULT_CHAT_FRAME = { AddMessage = function(_, text) lines[#lines + 1] = text end }
  return lines
end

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
  ns.Toast = { Show = function() return true end }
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
        ns.Alert.state.sound = nil
        ns.Alert.PlaySound = function() counts[1]=counts[1]+1 end
        ns.Alert.ShowVisual = function() counts[2]=counts[2]+1; return true, false end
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

-- Counts what one attempt produces. answer: what the notice returns (accepted, muted).
local function counted(answer)
  local ns = fresh()
  local seen = { sounds = 0, notices = 0, chat = 0, args = {} }
  ns.Alert.PlaySound = function() seen.sounds = seen.sounds + 1; return true end
  ns.Alert.ChatLine = function() seen.chat = seen.chat + 1 end
  ns.Toast = { Show = function(...) seen.notices = seen.notices + 1; seen.args = { n = select("#", ...), ... }; return answer[1], answer[2] end }
  return ns, seen, answer
end

test("one sound in the time between repeats, for all purchases; each new purchase still gets its notice and chat line", function()
  local ns, seen = counted({ true, false })
  local set = { alertCooldown = 3 }
  ns.Alert.Trigger(defer, "a", set, 10)
  eq(seen.args.n, 2, "the library never gets the sound")
  ns.Alert.Trigger(defer, "b", set, 11)
  ns.Alert.Trigger(defer, "a", set, 12)
  eq({ seen.sounds, seen.notices, seen.chat }, { 1, 2, 2 })
  ns.Alert.Trigger(defer, "c", set, 13)
  eq({ seen.sounds, seen.notices, seen.chat }, { 2, 3, 3 }, "the time is over")
  ns.Alert.Trigger(defer, "d", { alertCooldown = 3, alertBanner = false }, 14)
  eq(seen.sounds, 2, "a question right after shares the time")
end)

test("a muted, silent or unplayable warning does not use up the sound", function()
  local ns, seen, answer = counted({ true, true })
  ns.Alert.Trigger(defer, "a", {}, 10)
  eq({ seen.sounds, seen.chat }, { 0, 1 }, "muted")
  ns.Alert.Trigger(defer, "b", { alertsEnabled = false, alertBanner = true }, 10)
  answer[2] = false
  local play = ns.Alert.PlaySound
  ns.Alert.PlaySound = function() return false end
  ns.Alert.Trigger(defer, "c", {}, 10)
  ns.Alert.PlaySound = play
  ns.Alert.Trigger(defer, "d", {}, 10.5)
  eq(seen.sounds, 1)
end)

test("a notice that cannot be drawn leaves the sound and one chat line, even with the recap off", function()
  local ns, seen, answer = counted({ false, false })
  ns.Alert.Trigger(defer, "a", { alertChat = false }, 10)
  eq({ seen.sounds, seen.chat }, { 1, 1 })
  ns.Alert.Trigger(defer, "b", {}, 20)
  eq(seen.chat, 2, "never two lines")
  ns.Toast = nil
  ns.Alert.Trigger(defer, "c", { alertChat = false }, 30)
  eq({ seen.sounds, seen.chat }, { 3, 3 })
  ns.Alert.Trigger(defer, "d", { alertChat = false, alertBanner = false }, 40)
  eq(seen.chat, 3, "a question, or notices the player turned off, add no line")
end)
