-- Razer Naga (12 side buttons) in Synapse "Standard" mode: the buttons send 1-9, 0, - and =.
-- Without Synapse (Linux) they send the same keys. On a Spanish keyboard layout the
-- physical - and = keys type ' and ¡, so both names are bound.
local Muster = _G.Muster

Muster.RegisterDevice("naga", {
  title = "Razer Naga 12",
  -- What to print on each of the 12 buttons in the options sheet
  labels = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=" },
  -- Options sheet: a photo of the mouse with the icons on its 12 numbered keys. Photo: Media/CREDITS.md
  diagram = {
    image = "Interface\\AddOns\\Muster\\Media\\PadNaga",
    iconSize = 22,
    buttons = {
      [1] = { x = 395, y = 221 },  [2] = { x = 389, y = 185 },  [3] = { x = 377, y = 145 },
      [4] = { x = 423, y = 209 },  [5] = { x = 415, y = 173 },  [6] = { x = 405, y = 131 },
      [7] = { x = 450, y = 199 },  [8] = { x = 444, y = 162 },  [9] = { x = 428, y = 121 },
      [10] = { x = 474, y = 186 },  [11] = { x = 467, y = 153 },  [12] = { x = 457, y = 117 },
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

-- A plain keyboard: the same keys (the number row), with the bars in one row on screen
do
  local naga = Muster.devices.naga
  Muster.RegisterDevice("keyboard", {
    title = Muster.L.KEYBOARD,
    labels = naga.labels,
    buttons = naga.buttons,
    -- Drawing for the options sheet: a strip of keyboard with the number row
    diagram = (function()
      local d = {
        shapes = {
          { x = 14, y = 96,  w = 532, h = 128, r = 0.14, g = 0.14, b = 0.15 },             -- keyboard
          { x = 22, y = 104, w = 516, h = 112, r = 0.09, g = 0.09, b = 0.10 },             -- key bed
          { x = 30, y = 172, w = 80,  h = 34,  r = 0.20, g = 0.20, b = 0.22 },             -- Shift
          { x = 116, y = 172, w = 60, h = 34,  r = 0.20, g = 0.20, b = 0.22 },             -- Alt
        },
        buttons = {},
      }
      for i = 1, 12 do d.buttons[i] = { x = 38 + (i - 1) * 44, y = 138 } end
      return d
    end)(),
  })
end
