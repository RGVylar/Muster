-- Razer Naga (12 side buttons) in Synapse "Standard" mode: the buttons send 1-9, 0, - and =.
-- Without Synapse (Linux) they send the same keys. On a Spanish keyboard layout the
-- physical - and = keys type ' and ¡, so both names are bound.
local Muster = _G.Muster

Muster.RegisterDevice("naga", {
  title = "Razer Naga 12",
  -- What to print on each of the 12 buttons in the options sheet
  labels = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=" },
  -- Drawing for the options sheet: the side of the mouse with its 3x4 grid
  diagram = {
    image = "Interface\\AddOns\\Muster\\Media\\PadNaga",
    shapes = {
      { x = 190, y = 8,  w = 180, h = 314, r = 0.14, g = 0.14, b = 0.15 }, -- mouse body
      { x = 208, y = 62, w = 144, h = 196, r = 0.07, g = 0.07, b = 0.08 }, -- side plate
    },
    buttons = {
      [1] = { x = 235, y = 88 },  [2] = { x = 280, y = 88 },  [3] = { x = 325, y = 88 },
      [4] = { x = 235, y = 133 }, [5] = { x = 280, y = 133 }, [6] = { x = 325, y = 133 },
      [7] = { x = 235, y = 178 }, [8] = { x = 280, y = 178 }, [9] = { x = 325, y = 178 },
      [10] = { x = 235, y = 223 }, [11] = { x = 280, y = 223 }, [12] = { x = 325, y = 223 },
    },
  },
  -- { key, button number 1-12 }. Shift- and Alt- versions go to the shift and alt pages.
  buttons = {
    {"1", 1}, {"2", 2}, {"3", 3}, {"4", 4}, {"5", 5}, {"6", 6},
    {"7", 7}, {"8", 8}, {"9", 9}, {"0", 10},
    {"'", 11}, {"\194\161", 12}, -- ' and ¡ (Spanish layout)
    {"-", 11}, {"=", 12},
  },
})
