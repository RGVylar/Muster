-- TEMPLATE for a new class profile. This file is NOT loaded by the game.
--
-- 1. Copy it to Classes/<Class>.lua (for example Classes/Warrior.lua).
-- 2. Change the class token below: WARRIOR, PALADIN, HUNTER, ROGUE, PRIEST, SHAMAN, MAGE, WARLOCK, DRUID.
-- 3. Fill in spells, macros and bars.
-- 4. Add the file to Muster.toc, under "# Classes".
-- 5. Test it in game with /muster and /reload, then open a pull request (see CONTRIBUTING.md).
local Muster = _G.Muster

Muster.RegisterClass("WARRIOR", {
  -- spells: a short key of your choice -> every rank's spell ID, LOWEST FIRST.
  -- Muster places the highest rank the character knows. Use IDs, never names:
  -- names change with the client language, IDs do not. Find IDs on a database site
  -- for your client version, or in game with /dump C_Spell.GetSpellInfo("Spell name").
  spells = {
    heroic   = {78, 284, 285, 1608, 11564, 11565, 11566, 11567}, -- Heroic Strike
    charge   = {100, 6178, 11578},                               -- Charge
    rend     = {772, 6546, 6547, 6548, 11572, 11573, 11574},     -- Rend
  },

  -- macros (optional): name -> definition. Created per character, kept up to date on every /muster.
  --   need   = a spells key: the macro is only made once you know that spell
  --   always = true: always made (items, for example)
  --   icon   = optional icon name, default question mark (shows the spell with #showtooltip)
  --   body(H) returns the macro text. H.N("key") = spell name in the client's language,
  --   H.Best("key") = highest known rank ID, H.Known(id), H.Name(id).
  -- Keep names short and prefixed with the class or "N-", WoW limits macro names to 16 characters.
  macros = {
    ["W-Charge"] = { need = "charge", body = function(H)
        return "#showtooltip\n/startattack\n/cast " .. H.N("charge") end },
  },

  -- bars: page -> button number (1-12) -> what goes there.
  --   "key"     a spells key
  --   "m:Name"  a macro from the list above
  --   "i:12345" an item ID (only placed if you carry it)
  -- Pages: main (normal), stealth (rogue stealth, druid cat form, warrior battle stance...),
  -- shift (Shift + button), alt (Alt + button). A number is also accepted: the first action
  -- slot of the page, for example 85 for the second stance or form.
  -- Buttons you leave out stay empty. Think of the 12 buttons as a 3x4 grid:
  --    1  2  3
  --    4  5  6
  --    7  8  9
  --   10 11 12
  bars = {
    main = {
      [1] = "heroic", [2] = "m:W-Charge", [3] = "rend",
    },
    shift = {
      [1] = "i:6948", -- Hearthstone
    },
  },
})
