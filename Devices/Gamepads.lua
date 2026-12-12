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

-- Photo layouts (Media/PadXbox.tga, Media/PadPlayStation.tga): the real pad, photographed from the
-- front, with the four "LB/L1 held" buttons on a strip below. Positions are the centres of the real
-- buttons in the sheet's 560x330 space, spread a little so the 28-point icons do not overlap.
-- Photos: Xbox Series controller by uKER, DualSense by Xephuwu, both CC BY-SA 4.0 (Wikimedia Commons).
local STRIP = { [9] = { x = 130, y = 302 }, [10] = { x = 230, y = 302 }, [11] = { x = 330, y = 302 }, [12] = { x = 430, y = 302 } }
local function Photo(image, b, a)
  local buttons = {}
  for i = 1, 8 do buttons[i] = { x = b[i][1], y = b[i][2] } end
  for i, p in pairs(STRIP) do buttons[i] = p end
  local actions = {}
  for k, v in pairs(a) do actions[k] = { x = v[1], y = v[2], label = v[3] } end
  return { image = image, iconSize = 28, buttons = buttons, actions = actions }
end

local XBOX_PHOTO = Photo("Interface\\AddOns\\Muster\\Media\\PadXbox",
  { {355, 73}, {387, 38}, {424, 74}, {338, 14}, {240, 105}, {272, 138}, {240, 172}, {208, 138} },
  { PAD1 = {444, 116, "A"}, PADRSTICK = {348, 170, "R3"}, PADLSTICK = {150, 100, "L3"},
    PADBACK = {150, 22, "View"}, PADFORWARD = {290, 22, "Menu"} })

Muster.RegisterDevice("xbox", {
  title = "Xbox",
  pad = true,
  labels = { "X", "Y", "B", "RB", "D^", "D>", "Dv", "D<", "LB+X", "LB+Y", "LB+B", "LB+RB" },
  shiftLabel = "LT", altLabel = "RT",
  diagram = XBOX_PHOTO,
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
  diagram = Photo("Interface\\AddOns\\Muster\\Media\\PadPlayStation",
    { {374, 68}, {410, 33}, {448, 68}, {455, 14}, {146, 41}, {181, 76}, {146, 111}, {111, 76} },
    { PAD1 = {462, 129, CROSS}, PADRSTICK = {348, 165, "R3"}, PADLSTICK = {207, 165, "L3"},
      PADBACK = {62, 14, "Share"}, PADFORWARD = {318, 20, "Options"} }),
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
  -- Photo of the Steam Controller (2026), icons on the buttons you can see, arrows to the ones you can't
  diagram = {
    image = "Interface\\AddOns\\Muster\\Media\\PadSteamController",
    iconSize = 20,
    buttons = {
      [1] = { x = 350, y = 70 }, [2] = { x = 370, y = 59 }, [3] = { x = 386, y = 79 }, -- X Y B, on the buttons
      [4] = { x = 407, y = 12 },                                                      -- RB (arrow to the shoulder)
      [5] = { x = 212, y = 32 }, [6] = { x = 232, y = 49 }, [7] = { x = 209, y = 65 }, [8] = { x = 192, y = 48 }, -- d-pad
      [9] = { x = 130, y = 272 }, [11] = { x = 170, y = 272 }, [12] = { x = 400, y = 272 }, [10] = { x = 440, y = 272 }, -- grip buttons (arrows)
    },
    legend = { x = 14, y = 304, w = 532 }, -- fixed actions as one line of text
    actions = {
      PAD1         = { label = "A" },
      PADLSHOULDER = { label = "LB" },
      PADLSTICK    = { label = "L3" },
      PADRSTICK    = { label = "R3" },
      PADBACK      = { label = "View" },
      PADFORWARD   = { label = "Menu" },
    },
  },
  note = "PAD_NOTE_SC",
  cvars = deck.cvars, buttons = deck.buttons, actions = deck.actions,
})
