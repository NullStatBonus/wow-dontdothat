local H=require("harness")

local function fresh(failure)
  local count, reply, ns = {0,0,0}, nil, {db={profile={}}}
  local function open(r)
    reply=r
    if failure=="throw" then error("presentation failed") end
    if failure then
      if r and r.cancel then r.cancel() end
      return nil,failure
    end
    return true
  end
  local lib = {
    NewConfirmation=function() return {Open=open,Close=function() end} end,
    NewWindow=function(o)
      truthy(o.decision)
      local view = {actions=o.actions,Open=open}
      function view.Close() o.closed(view) end
      function view.Click(i) view.actions[i].run(view) end
      return view
    end,
  }
  ns.LTTProvider=function() return lib end
  H.load("DontDoThat/UI/Helpers.lua", ns)
  H.load("DontDoThat/UI/ConfirmPopup.lua", ns)
  local function answer(i) return function() count[i]=count[i]+1 end end
  local function ask(item)
    return ns.ConfirmPopup.Ask({tier="defer",name="Item",reason="Review",surface="vendor"},
      answer(1),answer(2),item and answer(3) or nil)
  end
  return ns.ConfirmPopup,ask,count,function() return reply end,ns
end

for _,reason in ipairs({"throw","unavailable","busy"}) do
  test("unavailable approval never invokes a callback: "..reason,function()
    local _,ask,count,result=fresh(reason)
    local ok,why=ask()
    eq(not not ok,reason=="busy")
    if ok then eq(why,"busy") end
    result().confirm()
    result().cancel()
    eq(count,{0,0,0})
  end)
end

test("one deliberate cancel declines exactly once",function()
  local _,ask,count,result=fresh()
  truthy(ask())
  local q=result()
  eq(q.reasonFirst,true)
  eq(q.summary,nil)
  eq(q.reason,"Review")
  eq(q.confirmTitle,"Buy anyway")
  q.cancel(); q.cancel(); q.confirm()
  eq(count,{0,1,0})
end)

test("review exception and Back write nothing until explicit approval",function()
  local p,ask,count=fresh()
  truthy(ask(true))
  eq(p.item.actions[2].title,"Review exception")
  eq(p.item.actions[3].title,"Buy once")
  p.item.Click(2)
  p.review.Click(2)
  p.item.Click(2)
  eq(count,{0,0,0})
  eq(p.review.actions[3].title,"Always Allow")
  p.review.Click(3)
  p.review.Click(3)
  p.item.Click(1)
  eq(count,{0,0,1})
end)

test("a busy prompt keeps the first decision and clears neither",function()
  local _,ask,count,result=fresh()
  truthy(ask())
  local first=result()
  local ok,why=ask(true)
  truthy(ok); eq(why,"busy")
  eq(count,{0,0,0})
  first.confirm()
  eq(count,{1,0,0})
end)

test("merchant closed and profile switched make approval inert",function()
  local p,ask,count,_,ns=fresh()
  truthy(ask(true))
  p.item.Click(2)
  truthy(p.Close("vendor"))
  p.review.Click(3)
  truthy(ask(true))
  ns.db.profile={}
  p.item.Click(3)
  eq(count,{0,0,0})
end)
