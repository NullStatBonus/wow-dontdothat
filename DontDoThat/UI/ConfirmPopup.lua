local addonName, ns = ...
local L = ns.L

local Popup = {}
ns.ConfirmPopup = Popup

local current

local function say(message)
  if ns.Chat then ns.Chat(message) end
end

local function answer(kind, data)
  if not data or current ~= data or data.opening then return end
  current = nil
  if data.view and not pcall(data.view.Close) then kind = "expired" end
  if data.owner ~= (ns.db and ns.db.profile) then kind = "expired" end
  if ns.Log then ns.Log.Add("popup: %s", kind) end
  local fn = data[kind]
  if not fn then return end
  local ok, err = pcall(fn)
  if not ok then
    if ns.Log then ns.Log.Add("popup: the %s step failed: %s", kind, tostring(err)) end
    say(L["That action failed. Review the offer and try again."])
  end
end

-- Ignore replies after merchant, trainer, auction house or profile changes.
function Popup.Expire()
  if current then answer("expired",current) end
end

function Popup.Close(surface)
  if not current or surface and current.surface ~= surface then return false end
  answer(surface and "expired" or "cancel", current)
  return true
end

local function showStep(ui, data, review)
  local key = review and "review" or "item"
  if Popup.factory ~= ui.NewWindow then
    Popup.item, Popup.review, Popup.factory = nil, nil, ui.NewWindow
  end
  if not Popup[key] then
    local detail, reason
    local function render(parent, width)
      if not current then return 0 end
      if not detail then
        detail, reason = assert(ui.NewStatus(parent)), assert(ui.NewStatus(parent))
        detail.frame:SetPoint("TOPLEFT")
      end
      local h = detail.Render(width, "warning", L["Save your gold"], current.text) + 12
      reason.frame:ClearAllPoints()
      reason.frame:SetPoint("TOPLEFT", 0, -h)
      return h + reason.Render(width, "info", review and L["Always Allow"] or L["Buy once"],
        review and L["Buy now and allow this item on this character, even if the purchase fails. Only a payment sets the remembered price. We ask again above twice that price."]
          or L["Buy only this offer. Review the exception to allow future purchases."])
    end
    local function choose(which)
      return function(view)
        local pending = current
        if not pending or pending.opening or pending.view ~= view then return end
        if which ~= "switch" then answer(which, pending); return end
        pending.view = nil
        view.Close()
        pending.opening=true
        local ok, shown = pcall(showStep, ui, pending, not review)
        pending.opening=nil
        if not ok or not shown then
          answer("expired", pending)
          say(L["The question could not open. Nothing was bought. Try the purchase again to review it."])
        end
      end
    end
    Popup[key] = assert(ui.NewWindow({title = review and L["Always allow this item?"] or L["Buy anyway?"],
      width = 470, height = 342, decision = true, render = render,
      actions = {
        { title = L["Cancel"], run = choose("cancel") },
        { title = review and L["Back"] or L["Review exception"], emphasis = "secondary", run = choose("switch") },
        { title = review and L["Always Allow"] or L["Buy once"], primary = true, run = choose(review and "allow" or "accept") },
      }, closed = function(view)
        if current and current.view == view then answer("cancel", current) end
      end }))
  end
  data.view = Popup[key]
  local shown, why = data.view.Open()
  if shown then current = data end
  return shown, why
end

local function present(data)
  local ui = ns.LTTProvider and ns.LTTProvider(17, data.allow and "NewWindow" or "NewConfirmation", "NewStatus")
  if not ui then return false end
  if data.allow then return showStep(ui, data, false) end
  if not Popup.trainer or Popup.confirmFactory ~= ui.NewConfirmation then
    Popup.trainer = assert(ui.NewConfirmation(_G.UIParent))
    Popup.confirmFactory = ui.NewConfirmation
  end
  data.view = Popup.trainer
  local shown, why = data.view.Open({
    title = data.title or L["Don't Do That"], summary = data.text, reasonFirst = data.title ~= nil,
    label = data.label or L["Warning"], reason = data.reason or L["Review this action before accepting."],
    confirmTitle = data.title and L["Buy anyway"] or L["Accept"], cancelTitle = L["Cancel"],
    confirm = function() answer("accept",data) end, cancel = function() answer("cancel",data) end,
  })
  return shown, why
end

function Popup.Show(text, onConfirm, onCancel, onAllow, options)
  if current then return false, "busy" end
  local data = options or {}
  data.text, data.accept, data.cancel, data.allow = text, onConfirm, onCancel, onAllow
  data.owner = ns.db and ns.db.profile
  current, data.opening = data, true
  local ok, shown, why = pcall(present, data)
  data.opening = nil
  if not ok or not shown then
    if current == data then current = nil end
    if data.view and why ~= "busy" then pcall(data.view.Close) end
    return false, why
  end
  if ns.Log then ns.Log.Add("popup: shown") end
  return true
end

-- "After this you'll have 61g of the 100g for your level 40 mount.", or nil when the player still has enough
-- after paying, or when the price, gold or goal is unknown.
function Popup.FundLine(cost, env)
  env = env or _G
  if type(cost) ~= "number" or cost <= 0 or not ns.Milestones or type(env.GetMoney) ~= "function" then return nil end
  local ok, level, goal = pcall(ns.Milestones.Target, env)
  if not (ok and level) then return nil end
  local okMoney, have = pcall(env.GetMoney)
  if not okMoney or type(have) ~= "number" then return nil end
  local left = math.max(have - cost, 0)
  if left >= goal then return nil end
  local money = ns.UIHelpers.FormatMoney
  return L["After this you'll have %s of the %s for your level %d mount."]:format(money(left), money(goal), level)
end

function Popup.Consequences(earn, fund)
  if earn and fund then return earn .. "\n" .. fund end
  return earn or fund
end

-- A lasting exception needs its own review step before approval.
function Popup.Ask(verdict, onConfirm, onCancel, onAllow, trainer)
  if current then
    if ns.Log then ns.Log.Add("popup: busy, second purchase deferred") end
    say(L["Answer the open question first. Then try this purchase again."])
    return true, "busy"
  end
  local head = ns.UIHelpers.BannerText(verdict)
  local reason = verdict and verdict.reason or ""
  local cost = verdict and verdict.cost
  local earn = ns.EarnBack and ns.EarnBack.Line(cost)
  local okFund, fund = pcall(Popup.FundLine, cost)
  fund = okFund and fund or nil
  if verdict.quantity and verdict.quantity > 1 then
    head = head .. "\n" .. L["Quantity: %d"]:format(verdict.quantity)
  end
  local summary = Popup.Consequences(earn, fund)
  if onAllow then
    summary = head .. "\n" .. reason .. (summary and "\n" .. summary or "")
  end
  local style = ns.UIHelpers.TierStyle and ns.UIHelpers.TierStyle(verdict.tier)
  local shown, why = Popup.Show(summary,
    onConfirm, onCancel, onAllow, {
      title = head, label = style and style.label, surface = trainer and "trainer" or verdict.surface,
      reason = reason ~= "" and reason or L["Save your gold"],
    })
  if why == "busy" then
    say(L["Answer the open question first. Then try this purchase again."])
    return true, why
  end
  return shown
end
