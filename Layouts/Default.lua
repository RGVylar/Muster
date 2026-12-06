-- Bartender4 layouts. Positions are Bartender's own (point on UIParent, x, y, optional scale).
-- x and y place the bar's TOP-LEFT corner relative to that point: Bartender bars grow right and down
-- from it. To centre a bar under BOTTOM, use x = -(its width) / 2.
-- A layout can start from another one with base = "name" and change only some bars.
-- clamp = true moves anything that falls off screen back inside afterwards.
-- center = true on a bar measures it after placing it and centres it horizontally on the screen.
-- rows = n sets how many rows of buttons an action bar has (12 buttons: 4 rows = 3 wide, 3 rows = 4 wide).
-- x and y count in the bar's own scale: a bar at scale 0.8 needs x / 0.8 and y / 0.8 to land at x, y.
local Muster = _G.Muster

Muster.RegisterLayout("home", {
  bars = {
    { module = "ActionBars", index = 1, point = "BOTTOM", x = -71,  y = 215, scale = 1, rows = 4 }, -- 3x4 Naga block
    { module = "ActionBars", index = 5, point = "BOTTOM", x = -262, y = 215, scale = 1, rows = 4 }, -- Shift layer, left
    { module = "ActionBars", index = 6, point = "BOTTOM", x = 120,  y = 215, scale = 1, rows = 4 }, -- Alt layer, right
    { module = "StatusTrackingBar",     point = "BOTTOM", x = -596, y = 36, center = true }, -- top edge: it hangs below y
    { module = "BagBar",                point = "BOTTOMRIGHT", x = -235, y = 40, scale = 0.7 },
  },
  clamp = true,
})

-- Steam Deck and gamepad play: a grid 4 wide and 3 high, one row per group of Deck buttons:
--   X  Y  B  RB  /  D^ D> Dv D<  /  L4 R4 L5 R5
-- The LT bar (left) and RT bar (right) the same at 80 %, close beside it. The XP bar stays centred.
Muster.RegisterLayout("deck", {
  base = "home",
  bars = {
    { module = "ActionBars", index = 1, point = "BOTTOM", x = -78,  y = 215, scale = 1,   rows = 3, center = true },
    { module = "ActionBars", index = 5, point = "BOTTOM", x = -266, y = 269, scale = 0.8, rows = 3 }, -- LT
    { module = "ActionBars", index = 6, point = "BOTTOM", x = 110,  y = 269, scale = 0.8, rows = 3 }, -- RT
  },
  clamp = true,
})
