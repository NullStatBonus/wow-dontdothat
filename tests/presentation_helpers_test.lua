local H = require("harness")

local function fresh()
  local ns = {}
  H.load("DontDoThat/UI/Helpers.lua", ns)
  return ns.UIHelpers
end

test("presentation helpers: spacing and font role tokens", function()
  local U = fresh()
  eq({ U.SPACE, U.PAD, U.CONTENT_PAD, U.SECTION }, { 4, 8, 12, 16 })
  eq(U.FONTS, { supporting = "GameFontHighlightSmall", body = "GameFontHighlight", heading = "GameFontNormal" })
end)

test("presentation helpers: appearance percentages clamp to their ranges and default to 100", function()
  local U = fresh()
  eq(U.Appearance(nil), { bg = 1, text = 1, scale = 1 })
  eq(U.Appearance({ bgAlpha = 0, textAlpha = 80, scale = 150 }), { bg = 0, text = 0.8, scale = 1.5 })
  eq(U.Appearance({ bgAlpha = -1, textAlpha = 101, scale = 24 }), { bg = 1, text = 1, scale = 1 })
  eq(U.Appearance({ scale = 250 }).scale, 2.5); eq(U.Appearance({ scale = 25 }).scale, 0.25)
  eq(U.Appearance({ bgAlpha = "50" }).bg, 0.5)
end)
