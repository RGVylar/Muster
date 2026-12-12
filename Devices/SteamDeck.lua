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
  -- Options sheet (560x330 canvas, x/y = centre of each icon, from the top left): a photo of the
  -- whole Deck: icons on the buttons you can see, arrows to the ones you can't. Photo: Media/CREDITS.md
  diagram = {
    image = "Interface\\AddOns\\Muster\\Media\\PadDeck",
    iconSize = 18,
    buttons = {
      [1] = { x = 500, y = 55 }, [2] = { x = 518, y = 39 }, [3] = { x = 538, y = 55 }, -- X Y B, on the buttons
      [4] = { x = 545, y = 13 },                                                      -- RB (arrow to the shoulder)
      [5] = { x = 47, y = 40 }, [6] = { x = 66, y = 59 }, [7] = { x = 47, y = 76 }, [8] = { x = 30, y = 59 }, -- d-pad
      [9] = { x = 40, y = 268 }, [11] = { x = 80, y = 268 }, [12] = { x = 480, y = 268 }, [10] = { x = 520, y = 268 }, -- L4 L5 R5 R4 (arrows)
    },
    legend = { x = 14, y = 304, w = 532 }, -- fixed actions as one line of text
    actions = {
      PAD1         = { label = "A" },
      PADLSHOULDER = { label = "LB" },
      PADLSTICK    = { label = "L3" },
      PADRSTICK    = { label = "R3" },
      PADBACK      = { label = "Select" },
      PADFORWARD   = { label = "Start" },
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
