-- Use a private global environment so the four load orders cannot affect other addon tests.
local function sandbox()
  local env = setmetatable({}, {__index = _G})
  env._G, env.LibStub = env, false
  local ns = {}
  local function load(name)
    local chunk = assert(loadfile("DontDoThat/Libs/" .. name))
    setfenv(chunk, env)("DontDoThat", ns)
  end
  load("LibStub/LibStub.lua")
  load("LibThatThat-1.0/Versions.lua")
  return ns, env.LibStub, function() load("LibThatThat-1.0/LibThatThat-1.0.lua") end
end

test("the embedded provider checks minor and method after late LibStub upgrades", function()
  local ns, stub, embed = sandbox()
  local major = "LibThatThat-1.0"
  falsy(ns.LTTProvider(14))
  stub:NewLibrary(major, 13)
  falsy(ns.LTTProvider(14))
  embed()
  local active = ns.LTTProvider(17,"NewControl", "FitPosition","NewSettingsLauncher","NewFormPage")
  truthy(active)
  local original = active.NewControl
  embed()
  eq(active.NewControl,original)
  local newer = stub:NewLibrary(major,18)
  newer.NewControl = nil
  falsy(ns.LTTProvider(14,"NewControl"))
  newer.NewControl = original
  embed()
  local _, minor = ns.LTTProvider(14,"NewControl")
  eq(minor,18)
end)

test("a newer host loaded first wins over the bundled provider", function()
  local ns, stub, embed = sandbox()
  local host = stub:NewLibrary("LibThatThat-1.0",18)
  host.NewControl = function() end
  embed()
  eq(ns.LTTProvider(14,"NewControl"),host)
  falsy(ns.LTTProvider(14,"NewSettingsWindow"))
end)
