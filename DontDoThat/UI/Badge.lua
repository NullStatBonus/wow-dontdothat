local _, ns = ...
local Badge, marks = {}, {}
ns.Badge = Badge

function Badge.Attach(parent, verdict)
  if not parent then return end
  local ui = ns.LTTProvider and ns.LTTProvider(17,"NewIconOverlay")
  if not ui then return end
  local style = verdict and verdict.tier ~= "keep" and ns.UIHelpers.TierStyle(verdict.tier)
  if not style then
    if marks[parent] then marks[parent].Clear() end
    return
  end
  marks[parent] = marks[parent] or ui.NewIconOverlay(parent)
  local mark = marks[parent]
  if mark and mark.Update({color=style.color,opacity=1,tint=false,corner=true,
    badge="!",description=style.label}) then return mark end
end
