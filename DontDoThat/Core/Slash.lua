local addonName, ns = ...
local L = ns.L

local addon = ns.addon

local function say(msg)
    if ns.Chat then ns.Chat(msg) else addon:Print(msg) end
end

local PAGES = { "home", "watch", "progress", "appearance", "theme", "notices", "warnings", "explanations", "sound", "advanced", "classes", "tuning", "debug", "about", "profiles" }
local STATUS_TOPICS = { "nudge", "warnings", "explanations", "sound" }
local HELP_TOPICS = { "appearance", "rules", "diagnostics" }
local PREVIEW_KINDS = { "toast", "mark", "tooltip", "explanation", "prompt" }

local function choices(list) return table.concat(list, ", ") end

local function oneOf(list, word)
    word = (word or ""):lower()
    for _, v in ipairs(list) do if v == word then return v end end
end

local function onOff(v) return v and "on" or "off" end

local function openPage(self, page)
    if ns.Options and ns.Options.Open then
        ns.Options.Open(page)
    elseif type(self.OpenOptions) == "function" then
        self:OpenOptions()
    else
        say(L["settings not available yet"])
    end
end

local function value(key, p)
    return (ns.Registry.Get(key, p))
end

-- Status lines per topic. Each reads current values and changes nothing.
local function statusLines(topic, p)
    local R = ns.Registry
    if topic == "nudge" then
        local n = ns.Settings.Nudge(p)
        local lines = { L["Nudge: %s (active profile)."]:format(n) }
        if n == "custom" then
            local t = ns.Settings.PromptTiers(p)
            lines[#lines + 1] = L["Custom: warnings %s, ask before buying %s, ask about expensive %s, low-value %s, informational %s."]:format(
                onOff(p.warnings ~= false), onOff(p.blockingConfirmations ~= false),
                onOff(t.defer), onOff(t.deferLow), onOff(t.info))
        end
        return lines
    elseif topic == "warnings" then
        return { L["Warnings: sound %s, message %s, chat record %s, toast background %s text %s scale %s, time between repeats %s seconds."]:format(
            value("alerts", p), value("appearance.message", p), value("appearance.chat", p),
            value("appearance.toast.background-opacity", p), value("appearance.toast.text-opacity", p), value("appearance.toast.scale", p), value("alert.cooldown", p)) }
    elseif topic == "explanations" then
        return { L["Explanations: background %s text %s scale %s."]:format(
            value("appearance.explanation.background-opacity", p), value("appearance.explanation.text-opacity", p),
            value("appearance.explanation.scale", p)) }
    else
        local a = p.alert or {}
        return { L["Sound: %s, saved cue %s, channel %s, once every %s seconds."]:format(
            value("alerts", p), tostring(a.sound), value("alert.channel", p), value("alert.cooldown", p)) }
    end
end

local function helpLines(topic)
    if topic == "appearance" then
        return {
            L["Appearance: how warnings look and sound."],
            L["/ddt settings appearance | warnings | explanations | sound  open that page"],
            L["/ddt set appearance.message on|off, appearance.chat on|off"],
            L["/ddt set appearance.toast.scale 25-250 (also background-opacity, text-opacity 0-100; same under appearance.explanation)"],
            L["/ddt demo  show a sample; /ddt preview [toast|mark|tooltip|explanation|prompt]"],
        }
    elseif topic == "rules" then
        return {
            L["Rules: what Don't Do That watches and how firmly it nudges."],
            L["/ddt set nudge mark|ask|everything; /ddt set watch.spells|watch.professions|watch.shopping on|off"],
            L["/ddt revision [number]  show or pick the skip list revision; /ddt test  dry run of a purchase"],
            L["/ddt settings watch | progress | advanced | classes"],
        }
    elseif topic == "diagnostics" then
        return {
            L["Diagnostics: for bug reports."],
            L["/ddt log  open the copyable report (/ddt export is the same, kept for compatibility)"],
            L["/ddt log clear  ask, then clear the recording (/ddt clear is the same)"],
            L["/ddt debug on|off; /ddt probe; /ddt trainerids [hover]; /ddt version"],
            L["/ddt status [%s]  show one part of the state"]:format(table.concat(STATUS_TOPICS, "|")),
            L["/ddt testsettings on|off  use a temporary profile with default settings, for testing"],
        }
    end
    -- The rows of About > CLI.
    local lines = {}
    for _, rows in ipairs({ ns.Options.AboutCommands(), ns.Options.AboutTopics() }) do
        for _, row in ipairs(rows) do lines[#lines + 1] = row[1] .. "  " .. row[2] end
    end
    return lines
end

function addon:HandleSlash(input)
    local words = {}
    for w in (input or ""):gmatch("%S+") do words[#words + 1] = w end
    local cmd = (table.remove(words, 1) or ""):lower()
    local n = #words
    local arg1 = words[1]
    local rest = table.concat(words, " "):lower()
    local p = self.db and self.db.profile

    if cmd == "clear" then cmd, arg1, n = "log", "clear", 1 end -- the old spelling of /ddt log clear

    local function surplus(max, usage)
        if n > max then
            say(usage)
            return true
        end
    end

    if cmd == "" then
        openPage(self, "home")
    elseif cmd == "settings" then
        if surplus(1, L["usage: /ddt settings [page]"]) then return end
        if arg1 == nil then return openPage(self, "home") end
        local page = oneOf(PAGES, arg1)
        if not page then say(L["Unknown page. Pages: %s"]:format(choices(PAGES))) return end
        openPage(self, page)
    elseif cmd == "status" then
        if surplus(1, L["usage: /ddt status [%s]"]:format(table.concat(STATUS_TOPICS, "|"))) then return end
        if not p then say(L["settings not available yet"]) return end
        if arg1 == nil then
            for _, t in ipairs(STATUS_TOPICS) do say(statusLines(t, p)[1]) end
            return
        end
        local topic = oneOf(STATUS_TOPICS, arg1)
        if not topic then say(L["Unknown status topic '%s'. Topics: %s."]:format(arg1, choices(STATUS_TOPICS))) return end
        for _, line in ipairs(statusLines(topic, p)) do say(line) end
    elseif cmd == "help" then
        if surplus(1, L["usage: /ddt help [%s]"]:format(table.concat(HELP_TOPICS, "|"))) then return end
        local topic
        if arg1 then
            topic = oneOf(HELP_TOPICS, arg1)
            if not topic then say(L["Unknown help topic '%s'. Topics: %s."]:format(arg1, choices(HELP_TOPICS))) return end
        end
        for _, line in ipairs(helpLines(topic)) do say(line) end
    elseif cmd == "get" then
        if surplus(1, L["usage: /ddt get [key]"]) then return end
        if arg1 == nil then
            if not p then say(L["settings not available yet"]) return end
            for _, key in ipairs(ns.Registry.Keys()) do say(("%s = %s"):format(key, value(key, p))) end
            return
        end
        local v, err = ns.Registry.Get(arg1, p)
        say(v and ("%s = %s"):format(arg1:lower(), v) or err)
    elseif cmd == "set" then
        if n ~= 2 then say(L["usage: /ddt set <key> <value>; /ddt get lists the keys"]) return end
        local v, e = ns.Registry.Set(arg1, words[2], p)
        if not v then say(e) return end
        say(("%s = %s"):format(arg1:lower(), v))
        -- A second line when the change reaches the notices of other addons too.
        local shared = ns.Toast and ns.Toast.SharedAnswer and ns.Toast.SharedAnswer(arg1:lower())
        if shared then say(shared) end
        ns.Registry.Refresh(e)
    elseif cmd == "demo" then
        if surplus(0, L["usage: /ddt demo"]) then return end
        if ns.Demo and ns.Demo.Run then ns.Demo.Run() else say(L["demo not available yet"]) end
    elseif cmd == "preview" then
        if surplus(1, L["usage: /ddt preview [%s]"]:format(table.concat(PREVIEW_KINDS, "|"))) then return end
        if arg1 and arg1:lower() == "warning" then say(ns.Registry.Retired["appearance.warning-style"]) return end
        local kind = arg1 and oneOf(PREVIEW_KINDS, arg1)
        if arg1 and not kind then say(L["Unknown preview '%s'. Kinds: %s."]:format(arg1, choices(PREVIEW_KINDS))) return end
        if not kind then say(L["Previews: %s"]:format(choices(PREVIEW_KINDS))) return end
        if ns.Demo and ns.Demo.Preview then ns.Demo.Preview(kind) else say(L["demo not available yet"]) end
    elseif cmd == "debug" then
        if n ~= 1 or (rest ~= "on" and rest ~= "off") then
            say(L["usage: /ddt debug on|off"])
            return
        end
        local on = (rest == "on")
        if p then
            p.debug = on
        end
        if ns.Log then
            ns.Log.Switch(on)
        end
        say(on and L["Debug recording is on. Type /ddt log to see the report."] or L["Debug recording is off."])
    elseif cmd == "testsettings" then
        if n ~= 1 or (rest ~= "on" and rest ~= "off") then
            say(L["usage: /ddt testsettings on|off"])
            return
        end
        if not (ns.TestSettings and self.db) then say(L["settings not available yet"]) return end
        ns.TestSettings.Command(self.db, self:TestSettingsDeps(), rest)
    elseif cmd == "log" or cmd == "export" then
        if cmd == "export" and surplus(0, L["usage: /ddt export (same as /ddt log)"]) then return end
        if cmd == "log" and surplus(1, L["usage: /ddt log [clear]"]) then return end
        if arg1 == nil then
            if ns.Export and type(ns.Export.Show) == "function" then
                if ns.Log and ns.Log.Command then
                    ns.Log.Command("log", { show = function() return ns.Export.Show() end })
                else ns.Export.Show() end
            else
                say(L["export not available yet"])
            end
        elseif arg1:lower() == "clear" then
            if not (ns.Log and type(ns.Log.ClearAll) == "function") then say(L["log not available yet"]) return end
            local function confirm(accept, cancel)
                return ns.Log.AskClear(L["The recorded events go away. Your settings, tally and purchase record stay."],
                    function() if accept() then say(L["Recording cleared."]) end end, cancel)
            end
            local asked
            if ns.Log.Command then asked = ns.Log.Command("log clear", { confirmClear = confirm })
            else asked = confirm(function() ns.Log.ClearAll(); return true end, function() end) end
            if not asked then say(L["Cannot ask here. The log was kept. Try /ddt log clear again."]) end
        else
            say(L["usage: /ddt log [clear]"])
        end
    elseif cmd == "probe" then
        if ns.Probe and ns.Export then
            ns.Export.Show({ probe = function() return ns.Probe.Run(nil, self.db and self.db.global.probe) end })
        else
            say(L["probe not available yet"])
        end
    elseif cmd == "trainerids" then
        -- With a trainer window open: can the addon get a spell ID for each row? Shows what every known method returns.
        if ns.Probe and ns.Export then
            local function show(withHover)
                ns.Export.Show({ probe = function()
                    local text = ns.Probe.TrainerIds()
                    if withHover then text = text .. "\n\n== hovered row ==\n" .. ns.Probe.HoveredSpell() end
                    return text
                end })
            end
            if rest == "hover" and _G.C_Timer then
                say("hover over a trainer row now; the report opens in 5 seconds")
                _G.C_Timer.After(5, function() show(true) end)
            else
                show(false)
            end
        else
            say("probe not available yet")
        end
    elseif cmd == "test" then
        -- Acts like a purchase of a deferred spell with your current settings, but buys nothing.
        say(L["test (build %s)"]:format(tostring(ns.build)))
        if ns.TrainerConfirm then ns.TrainerConfirm.Test(say) else say(L["test: not available yet"]) end
    elseif cmd == "revision" then
        -- The skip list revision: show it, or pick one. (rest was lowercased above; a number is unaffected.)
        for _, line in ipairs(ns.SkipRevision.Command(rest, self.db and self.db.profile)) do say(line) end
        if ns.Options and ns.Options.Rebuild and rest ~= "" then pcall(ns.Options.Rebuild) end
    elseif cmd == "version" then
        say(L["Don't Do That v%s (build %s)"]:format(tostring(ns.version), tostring(ns.build)))
    else
        say(L["Unknown command. Type /ddt help."])
    end
end

addon:RegisterChatCommand("ddt", "HandleSlash")
addon:RegisterChatCommand("dontdothat", "HandleSlash")
