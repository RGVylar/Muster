-- Bartender4 layouts. Positions are Bartender's own (point on UIParent, x, y, optional scale).
-- x and y place the bar's TOP-LEFT corner relative to that point: Bartender bars grow right and down
-- from it. To centre a bar under BOTTOM, use x = -(its width) / 2.
-- A layout can start from another one with base = "name" and change only some bars.
-- hideOthers = true hides the action bars the layout does not list; hideModules = { "BlizzardArt" }
-- hides those Bartender modules (Shapes.lua). A base layout's values count unless changed.
-- clamp = true moves anything that falls off screen back inside afterwards.
-- center = true on a bar measures it after placing it and centres it horizontally on the screen.
-- rows = n sets how many rows of buttons an action bar has (12 buttons: 4 rows = 3 wide, 3 rows = 4 wide).
-- shape, paging and hidden: see Shapes.lua.
-- x and y count in the bar's own scale: a bar at scale 0.8 needs x / 0.8 and y / 0.8 to land at x, y.
local Muster = _G.Muster

Muster.RegisterLayout("home", {
  bars = {
    -- paging: Shift and Alt do not change the centre block at home (they use the side blocks)
    { module = "ActionBars", index = 1, point = "BOTTOM", x = -71,  y = 215, scale = 1, rows = 4,
      paging = { shift = 0, alt = 0 } }, -- 3x4 Naga block
    { module = "ActionBars", index = 5, point = "BOTTOM", x = -262, y = 215, scale = 1, rows = 4 }, -- Shift layer, left
    { module = "ActionBars", index = 6, point = "BOTTOM", x = 120,  y = 215, scale = 1, rows = 4 }, -- Alt layer, right
    { module = "StatusTrackingBar",     point = "BOTTOM", x = -596, y = 36, center = true }, -- top edge: it hangs below y
    { module = "BagBar",                point = "BOTTOMRIGHT", x = -235, y = 40, scale = 0.7 },
    -- The game menu buttons go above the bags: left in the middle they sit under the Naga block
    { module = "MicroMenu",             point = "BOTTOMRIGHT", x = -235, y = 80, scale = 0.7 },
  },
  -- Your health beside the Shift block and the target's beside the Alt block, never under them
  frames = {
    { name = "PlayerFrame", point = "TOPRIGHT", bar = { module = "ActionBars", index = 5, button = 1 }, rel = "TOPLEFT",  x = -10, y = 0 },
    { name = "TargetFrame", point = "TOPLEFT",  bar = { module = "ActionBars", index = 6, button = 3 }, rel = "TOPRIGHT", x = 10,  y = 0 },
  },
  -- Only the three blocks: no bars 2-4 and no Blizzard art with its empty slots along the bottom
  hideOthers = true,
  hideModules = { "BlizzardArt" },
  clamp = true,
})

-- Keyboard: the number row as one row of 12 in the middle, Shift and Alt layers above it
Muster.RegisterLayout("keyboard", {
  base = "home",
  bars = {
    { module = "ActionBars", index = 1, point = "BOTTOM", x = -228, y = 95,  scale = 1, rows = 1,
      paging = { shift = 0, alt = 0 }, center = true },
    { module = "ActionBars", index = 5, point = "BOTTOM", x = -228, y = 140, scale = 1, rows = 1, center = true }, -- Shift
    { module = "ActionBars", index = 6, point = "BOTTOM", x = -228, y = 185, scale = 1, rows = 1, center = true }, -- Alt
  },
  frames = {
    { name = "PlayerFrame", point = "TOPRIGHT", bar = { module = "ActionBars", index = 6, button = 1 },  rel = "TOPLEFT",  x = -10, y = 0 },
    { name = "TargetFrame", point = "TOPLEFT",  bar = { module = "ActionBars", index = 6, button = 12 }, rel = "TOPRIGHT", x = 10,  y = 0 },
  },
})

-- Steam Deck: one gamepad drawn on screen, like the Naga grid at home (Shapes.lua):
--      D^             Y  RB
--   D<    D>       X     B
--      Dv
--   L4 L5          R5 R4
-- Holding LT (Shift) or RT (Alt) switches it to that layer's abilities, so the LT and RT bars
-- are hidden; their keys still work. /muster ui (home) brings back the three Naga grids.
Muster.RegisterLayout("deck", {
  base = "home",
  bars = {
    { module = "ActionBars", index = 1, point = "BOTTOM", x = -133, y = 215, scale = 1,
      shape = "deck", paging = { shift = 5, alt = 6 }, center = true },
    { module = "ActionBars", index = 5, point = "BOTTOM", x = -262, y = 215, hidden = true }, -- LT layer
    { module = "ActionBars", index = 6, point = "BOTTOM", x = 120,  y = 215, hidden = true }, -- RT layer
  },
  -- The LT and RT bars are hidden here, so the health frames go beside the drawn gamepad
  frames = {
    { name = "PlayerFrame", point = "TOPRIGHT", bar = { module = "ActionBars", index = 1 }, rel = "TOPLEFT",  x = -10, y = 0 },
    { name = "TargetFrame", point = "TOPLEFT",  bar = { module = "ActionBars", index = 1 }, rel = "TOPRIGHT", x = 10,  y = 0 },
  },
  clamp = true,
})

-- A gamepad on a TV or monitor (a pad on a computer, or the Deck plugged in): the same drawn gamepad
-- as the Deck, bigger, to be seen from the sofa. x and y count in the bar's scale (see the top).
Muster.RegisterLayout("pad", {
  base = "deck",
  bars = {
    { module = "ActionBars", index = 1, point = "BOTTOM", x = -133, y = 207, scale = 1.4,
      shape = "deck", paging = { shift = 5, alt = 6 }, center = true },
  },
})
