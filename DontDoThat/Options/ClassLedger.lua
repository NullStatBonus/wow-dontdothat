local _, ns = ...
local L, Options = ns.L, ns.Options

local advice = {
  {id="all", title=L["All advice"]},
  {id="skipped", title=L["Ranks to skip"]},
  {id="wait", title=L["Save your gold"]},
  {id="low", title=L["Not worth buying yet"]},
  {id="keep", title=L["Worth buying"]},
  {id="optional", title=L["Optional"]},
}

-- One row per spell and advice type. Keep separate reasons for each spec and rank.
function Options.LedgerRows(args)
  local rows, byID = {}, {}
  for i=2,#advice do
    local tab = advice[i]
    local category = args[tab.id]
    for n,group in ipairs(category.arg) do
      local options = category.args["group"..n].args
      for j,entry in ipairs(group.entries) do
        local id = tab.id .. ":" .. entry.id
        local row = byID[id]
        if not row then
          row = {id=id, kind=tab.id, advice=tab.title, name=entry.name, spell=entry.id,
            option=options["item"..j], tag=entry.tag, group=group.title, notes={}, numbers={}}
          byID[id], rows[#rows+1] = row, row
        end
        for _,rank in ipairs(entry.ranks or {}) do row.numbers[tonumber(rank)] = true end
        row.notes[#row.notes+1] = group.title .. (entry.detail and ("\n"..entry.detail) or "")
      end
    end
  end
  for _,row in ipairs(rows) do
    local ranks = {}
    for rank in pairs(row.numbers) do ranks[#ranks+1] = rank end
    table.sort(ranks)
    row.ranks = table.concat(ranks,", ")
    row.numbers = nil
    row.search = table.concat({row.name,row.advice,table.concat(row.notes," ")}," "):lower()
  end
  return rows
end

local function anchor(frame, parent, x, y)
  frame:ClearAllPoints()
  frame:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y)
end

local function label(ui,parent,text)
  local item = {description=text or ""}
  local form = assert(ui.NewForm(parent,{item}))
  return {frame=form.frame,Refresh=function(width,value)
    if value then item.description = value end
    return assert(form.Refresh(width))
  end}
end

local function place(control, parent, x, y, width)
  anchor(control.frame,parent,x,y)
  return assert(control.Refresh(width))
end

local function scope() return ns.db.profile end

-- Only the list's visible rows own buttons. Read the current binding on every click.
local function nameWidth(width)
  if width<260 then return width-16 end
  return width>=460 and math.floor((width-140)*.54) or width-140
end

local function spellList(ui, body, inspect, changed)
  local cells, measure = {}, label(ui,body)
  measure.frame:Hide()
  local function height(row, width)
    local icon = row.option.image()
    local rank = row.ranks ~= "" and L["Skip ranks %s"]:format(row.ranks) or ""
    local info = row.group
    if row.groupOff then info = info .. " · " .. L["Group off"] end
    row.caption = (icon and ("|T"..icon..":18|t ") or "") .. row.name .. "\n|cffb8babf" .. info .. "|r"
    row.extra = row.advice .. (rank ~= "" and ("\n"..rank) or "")
    if not row.option.set then row.extra = row.extra .. "\n" .. L["Read only"] end
    local available = width-140
    row.left = nameWidth(width)
    if width < 460 then row.caption = row.caption .. "\n|cffffd100" .. row.extra .. "|r" end
    local h = measure.Refresh(row.left,row.caption)
    if width >= 460 then h=math.max(h,measure.Refresh(available-row.left-6,row.extra)) end
    return math.max(42,h+14)+(width<260 and 32 or 0)
  end
  -- Bind to the public slot. Keep host controls outside the pooled button.
  local function bind(button,row,width,h)
    local c = cells[button]
    if not c then
      c={row=row,title=label(ui,button),info=label(ui,button)}
      cells[button]=c
      c.details = assert(ui.NewControl(button,{kind="button",title=L["Details"],
        run=function() inspect(c.row) end}))
      c.warn = assert(ui.NewControl(button,{kind="check",scope=function() return c.row end,
        get=function() return c.row.option.get and c.row.option.get() or false end,
        set=function(on)
          if c.row.option.set and c.owner==scope() then c.row.option.set(nil,on); changed() end
        end}))
    end
    c.row,c.owner = row,scope()
    local th = c.title.Refresh(row.left,row.caption)
    anchor(c.title.frame,button,8,width<260 and 6 or (h-th)/2)
    c.info.frame:SetShown(width>=460)
    if width>=460 then
      local ih=c.info.Refresh(width-146-row.left,row.extra)
      anchor(c.info.frame,button,14+row.left,(h-ih)/2)
    end
    c.warn.frame:SetShown(row.option.set~=nil)
    if row.option.set then place(c.warn,button,width-118,width<260 and h-32 or (h-30)/2,32) end
    place(c.details,button,width-78,width<260 and h-32 or (h-28)/2,74)
  end
  return assert(ui.NewList(body,{measure=height,bind=bind,empty=L["No matching spells. Clear the search or change the filters."],
    select=function(_,row) inspect(row) end}))
end

local function rulesForm(ui, body, args)
  local items = {{heading=args.specHeader.name}}
  local function note(option)
    items[#items+1] = {create=function(parent)
      local note = label(ui,parent)
      return {frame=note.frame,Refresh=function(width)
        return note.Refresh(width,type(option.name)=="function" and option.name() or option.name)
      end}
    end}
  end
  local i = 1
  while args["spec"..i] do note(args["spec"..i]); i=i+1 end
  note(args.priceNote)
  if args.revisionLine then note(args.revisionLine) end
  local choices = args.choices.args
  local tags = {}
  for key,option in pairs(choices) do
    if key:match("^tag_") then tags[#tags+1] = option end
  end
  table.sort(tags,function(a,b) return a.order<b.order end)
  if #tags>0 then items[#items+1] = {heading=choices.tagHeader.name} end
  for _,option in ipairs(tags) do
    items[#items+1] = {kind="check",scope=scope,title=option.name,get=option.get,
      set=function(on) option.set(nil,on); Options.Refresh() end}
    note({name=function() return option.desc() or "" end})
  end
  return assert(ui.NewForm(body,items))
end

function Options.ClassLedger(ui, player, groups)
  local classes = {}
  for _,key in ipairs(ns.Rules.ListClasses()) do
    classes[#classes+1] = {id=key,title=groups()[key].name}
  end
  if #classes==0 then
    local text
    return function(body,w)
      text = text or label(ui,body,L["No class rules are available."])
      return place(text,body,0,0,w)
    end
  end
  local class = player and groups()[player] and player or classes[1].id
  local tab, query, muted, sorted = "all","",false,false
  local controls, forms, specs = {}, {}, {}
  local list, drawer, footer, reason, toggle, current, selected
  local labels = {}
  local rows, source, owner, width, height
  local function display(offset)
    local visible, disabled, count = {}, {}, 0
    local needle = query:lower():match("^%s*(.-)%s*$")
    for _,row in ipairs(rows) do
      local off = row.option.get and not row.option.get()
      if off and not disabled[row.spell] then disabled[row.spell]=true; count=count+1 end
      local tag = row.tag and source.choices.args["tag_"..row.tag]
      row.groupOff = tag and not tag.get()
      if (tab=="all" or tab==row.kind) and (not muted or off) and row.search:find(needle,1,true) then
        visible[#visible+1] = row
      end
    end
    if sorted then
      table.sort(visible,function(a,b)
        if a.name==b.name then return a.id<b.id end
        return a.name<b.name
      end)
    end
    footer.Refresh(width,L["%d entries · %d spells muted"]:format(#visible,count))
    assert(list.Render(visible,width,height,offset))
  end
  local function inspect(row)
    if owner~=scope() or not list.frame:IsVisible() then return end
    controls.search.Blur()
    selected = row
    drawer.Open(row.id,row.name)
  end
  local function changed()
    display()
    Options.Refresh()
  end
  local function drawDetail(body,w,id)
    if current then current.frame:Hide() end
    reason = reason or label(ui,body)
    reason.frame:Hide()
    if toggle then toggle.frame:Hide() end
    if id=="rules" then
      forms[class] = forms[class] or rulesForm(ui,body,source)
      current = forms[class]
      current.frame:Show()
      return place(current,body,0,0,w)
    end
    local row = selected
    local lines = {"|cffffd100"..row.advice.."|r"}
    for i,note in ipairs(row.notes) do
      if i==1 and row.option.desc then
        note = row.group .. "\n" .. (row.option.desc() or "")
      end
      lines[#lines+1] = note
    end
    if row.groupOff then lines[#lines+1] = L["This group is off in Class rules. Your spell choice is kept."] end
    if row.option.get then
      lines[#lines+1] = L["This switch covers every rank of the spell."]
    else
      lines[#lines+1] = L["This reference entry has no warning switch."]
    end
    anchor(reason.frame,body,0,0)
    reason.frame:Show()
    local h = reason.Refresh(w,table.concat(lines,"\n\n"))+12
    if row.option.get then
      toggle = toggle or assert(ui.NewControl(body,{kind="toggle",title=L["Warn for this spell"],scope=scope,
        get=function() return selected.option.get() end,
        set=function(on) selected.option.set(nil,on); changed() end}))
      toggle.frame:Show()
      h = h+place(toggle,body,0,h,math.min(228,w))
    end
    return h
  end
  local function build(body,view)
    local function control(o) return assert(ui.NewControl(body,o)) end
    controls.class = control({kind="dropdown",title=L["Class"],choices=classes,get=function() return class end,
      set=function(key)
        class, query, tab, muted = key,"","all",false
        controls.search.Discard()
        view.Refresh()
      end})
    controls.search = control({kind="search",tip=L["Search spells or reasons"],get=function() return query end,
      set=function(value) query=value; display(0) end})
    local function choose(key) tab=key; display(0) end
    for _,kind in ipairs({"tabs","dropdown"}) do
      controls[kind] = control({kind=kind,choices=advice,minWidth=94,
        get=function() return tab end,set=choose})
    end
    controls.sort = control({kind="button",title=L["Spell · grouped"],run=function()
      sorted = not sorted
      controls.sort.SetText(sorted and L["Spell ↑"] or L["Spell · grouped"])
      display(0)
    end})
    controls.muted = control({kind="toggle",title=L["Warnings off only"],get=function() return muted end,
      set=function(on) muted=on; display(0) end})
    controls.rules = control({kind="button",title=L["Class rules"],run=function()
      controls.search.Blur()
      drawer.Open("rules",groups()[class].name.." · "..L["Class rules"])
    end})
    controls.restore = control({kind="button",title=L["Restore my settings"],run=function()
      local banner = groups().testBanner
      if not banner.hidden() then banner.args.restore.func() end
    end})
    footer = label(ui,body)
    for key,title in pairs({class=L["Class"],spec=L["Spec"],search=L["Search spells or reasons"],
        advice=L["Advice and ranks"],actions=L["Warn"].."     "..L["Details"]}) do
      labels[key] = label(ui,body,title)
    end
    list = spellList(ui,body,inspect,changed)
    drawer = assert(ui.NewDrawer(body,{rgb={0,0,0},back=L["Back"],render=drawDetail}))
  end
  local function specPicker(body)
    if not specs[class] then
      local option = source.choices.args.spec
      local choices = {}
      for _,key in ipairs(option.sorting) do choices[#choices+1]={id=key,title=option.values[key]} end
      specs[class] = assert(ui.NewControl(body,{kind="dropdown",title=L["Spec"],choices=choices,scope=scope,
        get=option.get,set=function(value) option.set(nil,value); changed() end}))
    end
    return specs[class]
  end
  return function(body,w,view,viewport)
    if not list then build(body,view) end
    local args = groups()[class].args
    local reset = owner~=scope() or source~=args
    if reset then
      drawer.Close()
      if owner~=scope() then query,tab,muted,sorted="", "all",false,false end
      owner,source=scope(),args
      rows = Options.LedgerRows(source)
      controls.search.Discard()
      controls.sort.SetText(sorted and L["Spell ↑"] or L["Spell · grouped"])
    end
    local c = controls
    local y = 0
    local testing = not groups().testBanner.hidden()
    c.restore.frame:SetShown(testing)
    if testing then y=place(c.restore,body,0,y,math.min(228,w))+8 end
    local wide = w>=520
    local half = math.min(228,wide and math.floor(w*.25) or math.floor((w-8)/2))
    local function caption(key,x,y,width)
      return place(labels[key],body,x,y,width)
    end
    local top = math.max(caption("class",0,y,half),caption("spec",half+8,y,half))
    if wide then top = math.max(top,caption("search",2*half+16,y,w-2*half-16)) end
    y=y+top+4
    local spec = specPicker(body)
    for _,picker in pairs(specs) do picker.frame:SetShown(picker==spec) end
    local h = math.max(place(c.class,body,0,y,half),place(spec,body,half+8,y,half))
    if wide then
      h = math.max(h,place(c.search,body,2*half+16,y,w-2*half-16))
    else
      y=y+h+6
      y=y+caption("search",0,y,w)+4
      h=place(c.search,body,0,y,w)
    end
    y=y+h+8
    c.tabs.frame:SetShown(w>=420)
    c.dropdown.frame:SetShown(w<420)
    y=y+place(w>=420 and c.tabs or c.dropdown,body,0,y,w>=420 and w or math.min(228,w))+6
    local sortWidth = math.min(150,w-156)
    local header = place(c.sort,body,0,y,sortWidth)
    local usable = w-28
    labels.advice.frame:SetShown(usable>=460)
    if usable>=460 then
      local x = nameWidth(usable)+14
      header=math.max(header,caption("advice",x,y+6,usable-x-132)+8)
    end
    header=math.max(header,caption("actions",usable-120,y+6,120)+8)
    y=y+header+4
    local foot = math.max(place(c.muted,body,0,0,math.min(228,w-134)),place(c.rules,body,0,0,126))
    width,height = w,math.max(118,viewport-y-foot-36)
    anchor(list.frame,body,0,y)
    display(reset and 0 or nil)
    y=y+height+6
    anchor(c.muted.frame,body,0,y)
    anchor(c.rules.frame,body,w-126,y)
    y=y+foot+4
    anchor(footer.frame,body,0,y)
    if drawer.frame:IsShown() then drawer.Refresh() end
    view.OnLeave(function()
      drawer.Close()
      c.search.Blur()
    end,"ledger")
    return y+footer.frame:GetHeight()+4
  end
end
