-- Gamepads on a PC: Xbox, PlayStation and the Steam Controller, in WoW's native gamepad mode.
-- Like the Steam Deck, LT/L2 and RT/R2 act as Shift and Alt, so they reach the shift and alt pages.
--
-- Xbox and PlayStation pads have no back buttons, so buttons 9-12 are LB/L1 held + the four
-- buttons of 1-4 (LB emulates Ctrl). Next enemy moves to R3 and autorun to LB + d-pad up.
-- The Steam Controller (2026) has four grip buttons like the Deck: set them in Steam Input to
-- send 9, 0, - and = and they act as buttons 9-12, exactly as on the Deck.
local Muster = _G.Muster

local PAD_CVARS = {
  GamePadEnable = "1",
  GamePadEmulateShift = "PADLTRIGGER",
  GamePadEmulateAlt = "PADRTRIGGER",
  GamePadEmulateCtrl = "PADLSHOULDER",
  GamePadCursorAutoEnable = "0",
}

local PAD_BUTTONS = {
  {"PAD3", 1}, {"PAD4", 2}, {"PAD2", 3}, {"PADRSHOULDER", 4},                          -- X Y B RB
  {"PADDUP", 5}, {"PADDRIGHT", 6}, {"PADDDOWN", 7}, {"PADDLEFT", 8},                  -- d-pad
  {"CTRL-PAD3", 9}, {"CTRL-PAD4", 10}, {"CTRL-PAD2", 11}, {"CTRL-PADRSHOULDER", 12},  -- LB + X Y B RB
}

local PAD_ACTIONS = {
  {"PAD1", "JUMP"},                                      -- A / Cross
  {"PADRSTICK", "TARGETNEARESTENEMY"},                   -- R3: next enemy
  {"PADLSTICK", "INTERACTTARGET", "INTERACTMOUSEOVER"},  -- L3: interact with target
  {"CTRL-PADDUP", "TOGGLEAUTORUN"},                      -- LB + up: autorun
  {"PADFORWARD", "TOGGLEGAMEMENU"},                      -- Start / Options
  {"PADBACK", "TOGGLEWORLDMAP"},                         -- Back / Share: map
  {"ALT-PADBACK", "OPENALLBAGS"},                        -- RT + Back: bags
}

-- LB is a modifier on these pads, so whatever it did before (the Deck targets with it) goes
local PAD_CLEAR = { "PADLSHOULDER" }

-- Drawing shared by both pads: body, grips, triggers, and a strip below for LB + button
local function PadDiagram(dpadHigh, faceY, image)
  -- PlayStation: d-pad top left, left stick lower in the middle. Xbox: the other way round.
  local dX, dY = dpadHigh and 95 or 195, dpadHigh and 120 or 190
  local sX, sY = dpadHigh and 195 or 95, dpadHigh and 190 or 120 -- left stick
  return {
    image = image,
    shapes = {
      { x = 30,  y = 50,  w = 500, h = 170, r = 0.16, g = 0.16, b = 0.18 },  -- body
      { x = 20,  y = 150, w = 150, h = 110, r = 0.16, g = 0.16, b = 0.18 },  -- left grip
      { x = 390, y = 150, w = 150, h = 110, r = 0.16, g = 0.16, b = 0.18 },  -- right grip
      { x = 40,  y = 26,  w = 110, h = 12,  r = 0.30, g = 0.30, b = 0.32 },  -- LB / LT
      { x = 410, y = 26,  w = 110, h = 12,  r = 0.30, g = 0.30, b = 0.32 },  -- RB / RT
      { x = 60,  y = 268, w = 440, h = 50,  r = 0.12, g = 0.12, b = 0.13, a = 0.8 }, -- LB + buttons
      { x = sX - 22, y = sY - 22, w = 44, h = 44, r = 0.08, g = 0.08, b = 0.09 },     -- left stick
      { x = 343, y = 168, w = 44, h = 44, r = 0.08, g = 0.08, b = 0.09 },             -- right stick
    },
    buttons = {
      [1] = { x = 430, y = faceY }, [2] = { x = 465, y = faceY - 33 }, [3] = { x = 500, y = faceY }, -- left, top, right
      [4] = { x = 465, y = 18 },                                                                     -- RB
      [5] = { x = dX, y = dY - 33 }, [6] = { x = dX + 35, y = dY }, [7] = { x = dX, y = dY + 33 }, [8] = { x = dX - 35, y = dY },
      [9] = { x = 130, y = 302 }, [10] = { x = 230, y = 302 }, [11] = { x = 330, y = 302 }, [12] = { x = 430, y = 302 },
    },
  }
end

local function Actions(d, names)
  d.actions = {
    PAD1         = { x = 465, y = 147,      label = names.a },
    PADRSTICK    = { x = 365, y = 235,      label = "R3" },
    PADLSTICK    = { x = names.l3x, y = names.l3y, label = "L3" },
    PADBACK      = { x = 230, y = names.menuY, label = names.back },
    PADFORWARD   = { x = 330, y = names.menuY, label = names.start },
  }
  return d
end

Muster.RegisterDevice("xbox", {
  title = "Xbox",
  pad = true,
  labels = { "X", "Y", "B", "RB", "D^", "D>", "Dv", "D<", "LB+X", "LB+Y", "LB+B", "LB+RB" },
  shiftLabel = "LT", altLabel = "RT",
  diagram = Actions(PadDiagram(false, 120, "Interface\\AddOns\\Muster\\Media\\PadXbox"), { a = "A", back = "View", start = "Menu", l3x = 95, l3y = 163, menuY = 75 }),
  note = "PAD_NOTE_XBOX",
  cvars = PAD_CVARS, buttons = PAD_BUTTONS, actions = PAD_ACTIONS, clear = PAD_CLEAR,
})

-- PlayStation shapes: the game's own gamepad icons where it has them, else a short text
local function Sym(shape, text)
  local atlas = "Gamepad_Shp_" .. shape .. "_64"
  local has = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas)
  return has and ("|A:" .. atlas .. ":14:14|a") or text
end
local CROSS, CIRCLE, SQUARE, TRIANGLE = Sym("Cross", "X"), Sym("Circle", "O"), Sym("Square", "Cu"), Sym("Triangle", "Tr")

Muster.RegisterDevice("ps", {
  title = "PlayStation",
  pad = true,
  -- WoW's names: PAD1 = bottom (Cross), PAD2 = right (Circle), PAD3 = left (Square), PAD4 = top (Triangle)
  labels = { SQUARE, TRIANGLE, CIRCLE, "R1", "D^", "D>", "Dv", "D<", "L1+" .. SQUARE, "L1+" .. TRIANGLE, "L1+" .. CIRCLE, "L1+R1" },
  shiftLabel = "L2", altLabel = "R2",
  padNames = {
    PAD1 = CROSS, PAD2 = CIRCLE, PAD3 = SQUARE, PAD4 = TRIANGLE,
    PADLSHOULDER = "L1", PADRSHOULDER = "R1", PADLTRIGGER = "L2", PADRTRIGGER = "R2",
    PADFORWARD = "Opt", PADBACK = "Sh",
  },
  diagram = Actions(PadDiagram(true, 120, "Interface\\AddOns\\Muster\\Media\\PadPlayStation"), { a = CROSS, back = "Share", start = "Options", l3x = 195, l3y = 235, menuY = 135 }),
  note = "PAD_NOTE_PS",
  cvars = PAD_CVARS, buttons = PAD_BUTTONS, actions = PAD_ACTIONS, clear = PAD_CLEAR,
})

-- Steam Controller: the Deck's bindings (it has the same buttons), drawn without a screen
local deck = Muster.devices.deck
Muster.RegisterDevice("steamcontroller", {
  title = "Steam Controller",
  pad = true,
  labels = deck.labels,
  shiftLabel = deck.shiftLabel, altLabel = deck.altLabel,
  diagram = {
    image = "Interface\\AddOns\\Muster\\Media\\PadSteamController",
    shapes = {
      { x = 30,  y = 40,  w = 500, h = 180, r = 0.20, g = 0.20, b = 0.22 },  -- body
      { x = 20,  y = 150, w = 140, h = 90,  r = 0.20, g = 0.20, b = 0.22 },  -- left grip
      { x = 400, y = 150, w = 140, h = 90,  r = 0.20, g = 0.20, b = 0.22 },  -- right grip
      { x = 175, y = 120, w = 80,  h = 80,  r = 0.10, g = 0.10, b = 0.11 },  -- left trackpad
      { x = 305, y = 120, w = 80,  h = 80,  r = 0.10, g = 0.10, b = 0.11 },  -- right trackpad
      { x = 40,  y = 30,  w = 110, h = 10,  r = 0.30, g = 0.30, b = 0.32 },  -- LB / LT
      { x = 410, y = 30,  w = 110, h = 10,  r = 0.30, g = 0.30, b = 0.32 },  -- RB / RT
      { x = 30,  y = 252, w = 500, h = 56,  r = 0.12, g = 0.12, b = 0.13, a = 0.8 }, -- grip buttons
    },
    buttons = deck.diagram.buttons,
    actions = {
      PAD1         = { x = 465, y = 142, label = "A" },
      PADLSHOULDER = { x = 95,  y = 19,  label = "LB" },
      PADLSTICK    = { x = 95,  y = 224, label = "L3" },
      PADRSTICK    = { x = 465, y = 224, label = "R3" },
      PADBACK      = { x = 230, y = 90,  label = "View" },
      PADFORWARD   = { x = 330, y = 90,  label = "Menu" },
    },
  },
  note = "PAD_NOTE_SC",
  cvars = deck.cvars, buttons = deck.buttons, actions = deck.actions,
})
