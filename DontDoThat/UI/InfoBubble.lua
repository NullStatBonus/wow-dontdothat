local addonName, ns = ...

local Bubble = {}
ns.InfoBubble = Bubble

local pinned
local WIDTH, CLOSE = 300, 24
local SAMPLE = {} -- owner of a pinned sample

-- This named root only participates in the game's Escape list. LTT owns all paint.
local function buildPin()
  local ui = assert(ns.LTTProvider(17, "NewPanel", "NewStatus", "NewCloseButton", "ApplySurface"))
  local f = CreateFrame("Frame", "DontDoThatExplanation", UIParent)
  f:SetSize(WIDTH, 70)
  f:SetFrameStrata("TOOLTIP")
  f:SetClampedToScreen(true)
  local themes = ns.Style.Themes and ns.Style.Themes()
  -- Theme colors only: the explanation has its own size and opacity, and can have its own background color.
  local panel, layers = ui.NewPanel(f, ns.Style.Background("explanation"), themes and themes.Style({look=false}))
  panel:SetAllPoints(f)
  local status = assert(ui.NewStatus(panel))
  status.frame:SetPoint("TOPLEFT")
  layers.text = status.frame
  f.status, f.layers = status, layers
  assert(ui.NewCloseButton(panel, {onClose=function() f:Hide() end, closeStyle = ui.NewGlyph and "glyph" or nil}))
  f:SetScript("OnHide", function() f.owner = nil; ns.Style.SetEscape(f,false) end)
  f:Hide()
  return f
end

local function applyLook()
  if not pinned then return end
  local ui = assert(ns.LTTProvider(17,"ApplySurface"))
  local p = ns.Style.Profile()
  local look = ns.UIHelpers.Appearance(p and p.explanation)
  local rgb = ns.Style.Background("explanation")
  pinned.layers.fill:SetColorTexture(rgb[1],rgb[2],rgb[3],1)
  pinned:SetScale(look.scale)
  assert(ui.ApplySurface(pinned.layers,look.bg,look.text,look.text))
end

local function pin(owner, anchor, verdict, label)
  pinned = pinned or buildPin()
  local width=math.min(WIDTH,UIParent:GetWidth()/ns.UIHelpers.Appearance(
    ns.Style.Profile() and ns.Style.Profile().explanation).scale-12)
  local h=assert(pinned.status.Render(width-CLOSE,verdict.tier=="info" and "info" or "warning",
    label or verdict.name or ns.L["This purchase"],ns.UIHelpers.RichText(verdict)))
  pinned:SetSize(width,math.max(CLOSE+8,h))
  pinned:ClearAllPoints()
  if anchor then pinned:SetPoint("TOPLEFT", anchor, "BOTTOMRIGHT", 4, 0)
  else pinned:SetPoint("CENTER", UIParent, "CENTER", 0, 120) end
  applyLook()
  -- The game's Escape hides a real explanation (only while it is shown). A sample is left out: it is often opened
  -- from the settings window, which the same Escape would also close; the sample's own timeout or X ends it.
  ns.Style.SetEscape(pinned, owner ~= SAMPLE)
  pinned:Show()
  pinned.owner = owner
end

function Bubble.Dismiss()
  if pinned then pcall(pinned.Hide, pinned) end
end

-- Re-applies the explanation's background/text alpha and scale after a setting changed.
function Bubble.RefreshAppearance()
  pcall(applyLook)
end

-- Pins a sample explanation through the same drawing; a real click replaces it. label (e.g. "Sample: Frostbolt")
-- heads the text so the sample reads as one. A real explanation already pinned stays: no sample is shown.
function Bubble.ShowSample(verdict, anchor, label)
  if pinned and pinned.owner ~= nil and pinned.owner ~= SAMPLE and pinned:IsShown() then return false end
  return (pcall(pin, SAMPLE, anchor, verdict, label))
end

-- Dismisses the pinned explanation only when it is a sample.
function Bubble.DismissSample()
  if pinned and pinned.owner == SAMPLE then
    pcall(pinned.Hide, pinned)
    pinned.owner = nil
    return true
  end
  return false
end

function Bubble.IsSampleShown() return pinned ~= nil and pinned.owner == SAMPLE and pinned:IsShown() end

-- The library owns hover, action, focus and release. Bind against the visible trainer row.
local indicators = {}
function Bubble.Refresh(frame, verdict)
  local slot = indicators[frame]
  if not slot then return end
  if pinned and pinned.owner == frame and (not verdict or not slot.verdict or
    verdict.name ~= slot.verdict.name or verdict.reason ~= slot.verdict.reason or
    verdict.cost ~= slot.verdict.cost or verdict.tier ~= slot.verdict.tier) then Bubble.Dismiss() end
  slot.verdict = verdict
  local tip = ns.UIHelpers.TooltipText(verdict)
  if tip then
    slot.options.tip = tip
    slot.control.Refresh()
  end
end

function Bubble.Create(parent, verdict)
  local ok, result = pcall(function()
    local ui = assert(ns.LTTProvider(17,"NewControl"))
    local slot = {}
    slot.options = {kind="button",title="(i)",emphasis="plain",scope=function() return slot.verdict end,run=function()
      local frame = slot.control.frame
      if pinned and pinned.owner == frame then Bubble.Dismiss()
      elseif slot.verdict and frame:IsVisible() then pcall(pin,frame,frame,slot.verdict) end
    end}
    slot.control = assert(ui.NewControl(parent,slot.options))
    slot.control.Resize(30,20)
    local frame = slot.control.frame
    indicators[frame] = slot
    Bubble.Refresh(frame,verdict)
    return frame
  end)
  return ok and result or nil
end
