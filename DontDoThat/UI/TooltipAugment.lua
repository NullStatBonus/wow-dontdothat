local addonName, ns = ...

-- These verdicts belong to a quoted row, not every tooltip for this item ID.
-- Keep the section local so other addons do not render their global item sections twice.
local sections, factory
local Tip = {}
ns.TooltipAugment = Tip

-- Adds the warning line to a tooltip. Returns true if a line was added.
function Tip.Augment(tooltip, verdict)
  local text = ns.UIHelpers.TooltipText(verdict)
  if not text or not tooltip or not tooltip.AddLine then return false end
  local style = ns.UIHelpers.TierStyle(verdict.tier)
  local c = style.color
  local ok = pcall(function()
    local ui = ns.LTTProvider and ns.LTTProvider(14, "NewTooltipSections")
    if ui and factory ~= ui.NewTooltipSections then
      sections = ui.NewTooltipSections()
      sections.Register(addonName, "quote", 10, function(v)
        local parts = ns.UIHelpers.TooltipParts(v)
        return {heading = parts.heading, rows = {{label = parts.reason or parts.heading}}, status = parts.cost}
      end)
      factory = ui.NewTooltipSections
    end
    if not ui or not sections.Render(tooltip, verdict, false) then
      tooltip:AddLine(text, c[1], c[2], c[3], true)
    end
    if tooltip.Show then tooltip:Show() end
  end)
  return ok
end
