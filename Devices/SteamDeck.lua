-- Steam Deck (or any gamepad) in WoW's native gamepad mode.
-- LT and RT act as real Shift and Alt (CVars), so SHIFT-/ALT- bindings reach the shift and alt pages.
-- The Deck's back buttons L4 R4 L5 R5 are set in Steam Input to send 9, 0, - and =,
-- which the "naga" device already binds to buttons 9-12.
local Muster = _G.Muster

Muster.RegisterDevice("deck", {
  pad = true,
  title = "Steam Deck",
  -- What to print on each of the 12 buttons in the options sheet (9-12 = back buttons via Steam Input)
  labels = { "X", "Y", "B", "RB", "D^", "D>", "Dv", "D<", "L4", "R4", "L5", "R5" },
  shiftLabel = "LT", altLabel = "RT",
  -- Drawing for the options sheet (560x330 canvas, x/y = centre of each button, from the top left)
  diagram = {
    image = "Interface\\AddOns\\Muster\\Media\\PadDeck",
    shapes = {
      { x = 10,  y = 40,  w = 540, h = 200, r = 0.18, g = 0.18, b = 0.20 }, -- body
      { x = 165, y = 55,  w = 230, h = 150, r = 0.04, g = 0.04, b = 0.05 }, -- screen
      { x = 40,  y = 30,  w = 110, h = 10,  r = 0.30, g = 0.30, b = 0.32 }, -- LB / LT
      { x = 410, y = 30,  w = 110, h = 10,  r = 0.30, g = 0.30, b = 0.32 }, -- RB / RT
      { x = 30,  y = 252, w = 500, h = 56,  r = 0.12, g = 0.12, b = 0.13, a = 0.8 }, -- back buttons
    },
    buttons = {
      [1] = { x = 430, y = 105 }, [2] = { x = 465, y = 72 }, [3] = { x = 500, y = 105 }, -- X Y B
      [4] = { x = 470, y = 19 },                                                       -- RB
      [5] = { x = 95, y = 72 }, [6] = { x = 130, y = 105 }, [7] = { x = 95, y = 138 }, [8] = { x = 60, y = 105 }, -- d-pad
      [9] = { x = 70, y = 280 }, [11] = { x = 125, y = 280 }, [12] = { x = 435, y = 280 }, [10] = { x = 490, y = 280 }, -- L4 L5 R5 R4
    },
    actions = {
      PAD1         = { x = 465, y = 142, label = "A" },
      PADLSHOULDER = { x = 95,  y = 19,  label = "LB" },
      PADLSTICK    = { x = 150, y = 216, label = "L3" },
      PADRSTICK    = { x = 410, y = 216, label = "R3" },
      PADBACK      = { x = 230, y = 225, label = "Select" },
      PADFORWARD   = { x = 330, y = 225, label = "Start" },
    },
  },
  note = "DECK_NOTE", -- locale key printed after binding
  cvars = {
    GamePadEnable = "1",
    GamePadEmulateShift = "PADLTRIGGER",
    GamePadEmulateAlt = "PADRTRIGGER",
    GamePadEmulateCtrl = "none",
    GamePadCursorAutoEnable = "0",
  },
  buttons = {
    {"PAD3", 1}, {"PAD4", 2}, {"PAD2", 3}, {"PADRSHOULDER", 4}, -- X Y B RB
    {"PADDUP", 5}, {"PADDRIGHT", 6}, {"PADDDOWN", 7}, {"PADDLEFT", 8}, -- d-pad
  },
  -- { key, binding, fallback binding... }
  actions = {
    {"PAD1", "JUMP"},                                      -- A
    {"PADLSHOULDER", "TARGETNEARESTENEMY"},                -- LB: next enemy
    {"PADLSTICK", "INTERACTTARGET", "INTERACTMOUSEOVER"},  -- L3: interact with target
    {"PADRSTICK", "TOGGLEAUTORUN"},                        -- R3: autorun
    {"PADFORWARD", "TOGGLEGAMEMENU"},                      -- Start
    {"PADBACK", "TOGGLEWORLDMAP"},                         -- Select: map
    {"ALT-PADBACK", "OPENALLBAGS"},                        -- RT + Select: bags
  },
})
