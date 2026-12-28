-- Hides who the "npc" unit is, as Forever can do in a dungeon. The game's type() says "string" for a hidden value, the
-- simulated client's says "table". Only the adapter sees the changed type(): the client itself needs the real one.
return function(ctx)
  local hidden, guid, name = {}, UnitGUID, UnitName
  local function hide(text)
    local value = secretwrap(text)
    hidden[value] = true
    return value
  end
  UnitGUID = function(unit) if unit == "npc" then return hide("Creature-0-0-0-0-1-1") end return guid(unit) end
  UnitName = function(unit) if unit == "npc" then return hide("Someone") end return name(unit) end
  local env = setmetatable({ type = function(v) return v ~= nil and hidden[v] and "string" or type(v) end }, { __index = _G })
  local A = ctx.ns.Adapter
  setfenv(A.ReadNpcId, env); setfenv(A.IsBeastTraining, env)
  ctx.ok(issecretvalue(UnitGUID("npc")) and issecretvalue(UnitName("npc")), "the client hides the NPC")
end
