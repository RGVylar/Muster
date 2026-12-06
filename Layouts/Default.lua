-- Bartender4 layouts. Positions are Bartender's own (point on UIParent, x, y, optional scale).
-- x and y place the bar's TOP-LEFT corner relative to that point: Bartender bars grow right and down
-- from it. To centre a bar under BOTTOM, use x = -(its width) / 2.
-- A layout can start from another one with base = "name" and change only some bars.
-- clamp = true moves anything that falls off screen back inside afterwards.
-- center = true on a bar measures it after placing it and centres it horizontally on the screen.
local Muster = _G.Muster

Muster.RegisterLayout("home", {
  bars = {
    { module = "ActionBars", index = 1, point = "BOTTOM", x = -71,  y = 215 }, -- 3x4 Naga block
    { module = "ActionBars", index = 5, point = "BOTTOM", x = -262, y = 215 }, -- Shift layer, left
    { module = "ActionBars", index = 6, point = "BOTTOM", x = 120,  y = 215 }, -- Alt layer, right
    { module = "StatusTrackingBar",     point = "BOTTOM", x = -596, y = 18, center = true }, -- centred by measuring it
    { module = "BagBar",                point = "BOTTOMRIGHT", x = -235, y = 40, scale = 0.7 },
  },
})

-- Steam Deck screen (1280x800, 16:10): the UI is narrower than on a 16:9 monitor.
Muster.RegisterLayout("deck", {
  base = "home",
  -- The home positions fit (the XP bar is 1192 wide, the Deck UI about 1229); clamp catches the rest.
  clamp = true,
})
