-- Razer Naga (12 side buttons) in Synapse "Standard" mode: the buttons send 1-9, 0, - and =.
-- Without Synapse (Linux) they send the same keys. On a Spanish keyboard layout the
-- physical - and = keys type ' and ¡, so both names are bound.
local Muster = _G.Muster

Muster.RegisterDevice("naga", {
  title = "Razer Naga 12",
  -- What to print on each of the 12 buttons in the options sheet
  labels = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=" },
  -- { key, button number 1-12 }. Shift- and Alt- versions go to the shift and alt pages.
  buttons = {
    {"1", 1}, {"2", 2}, {"3", 3}, {"4", 4}, {"5", 5}, {"6", 6},
    {"7", 7}, {"8", 8}, {"9", 9}, {"0", 10},
    {"'", 11}, {"\194\161", 12}, -- ' and ¡ (Spanish layout)
    {"-", 11}, {"=", 12},
  },
})
