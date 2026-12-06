-- Paladin profile, BASIC: one way of playing, good for levelling. NOT TESTED IN GAME YET:
-- spell IDs are WoW Classic's; Forever may add or change some. Heals go to your mouseover,
-- else your friendly target, else yourself. If you play a paladin, capture your bars in the
-- Muster panel and share them, that is how this profile gets better.
local Muster = _G.Muster
local C = Muster.Common

local macros = C.Macros("Pa-")
macros["Pa-Sello"]     = C.Attack("rectitud")
macros["Pa-Luz"]       = C.Help("luz")
macros["Pa-Destello"]  = C.Help("destello")
macros["Pa-Purificar"] = C.Help("purificar")
macros["Pa-Proteger"]  = C.Help("proteccion")

Muster.RegisterClass("PALADIN", {
  basic = true,
  spells = {
    rectitud    = {21084, 20287, 20288, 20289, 20290, 20291, 20292, 20293},    -- Seal of Righteousness
    juicio      = {20271},                                                     -- Judgement
    cruzado     = {21082, 20162, 20305, 20306, 20307, 20308},                  -- Seal of the Crusader
    luz         = {635, 639, 647, 1026, 1042, 3472, 10328, 10329, 25292},      -- Holy Light
    destello    = {19750, 19939, 19940, 19941, 19942, 19943},                  -- Flash of Light
    martillo    = {853, 5588, 5589, 10308},                                    -- Hammer of Justice
    exorcismo   = {879, 5614, 5615, 10312, 10313, 10314},                      -- Exorcism
    consagrar   = {26573, 20116, 20922, 20923, 20924},                         -- Consecration
    colera      = {24275, 24274, 24239},                                       -- Hammer of Wrath
    escudo      = {498, 5573, 642, 1020},                                      -- Divine Protection -> Divine Shield
    manos       = {633, 2800, 10310},                                          -- Lay on Hands
    purificar   = {1152, 4987},                                                -- Purify -> Cleanse
    poderio     = {19740, 19834, 19835, 19836, 19837, 19838, 25291},           -- Blessing of Might
    sabiduria   = {19742, 19850, 19852, 19853, 19854, 25290},                  -- Blessing of Wisdom
    devocion    = {465, 10290, 643, 10291, 1032, 10292, 10293},                -- Devotion Aura
    reprension  = {7294, 10298, 10299, 10300, 10301},                          -- Retribution Aura
    proteccion  = {1022, 5599, 10278},                                         -- Blessing of Protection
    libertad    = {1044},                                                      -- Blessing of Freedom
    furia       = {25780},                                                     -- Righteous Fury
    mando       = {20375, 20915, 20918, 20919, 20920},                         -- Seal of Command (talent)
    redencion   = {7328, 10322, 10323, 10324, 20772},                          -- Redemption
  },

  macros = macros,

  bars = {
    main = {
      [1] = "m:Pa-Sello",  [2] = "juicio",        [3] = "cruzado",
      [4] = "m:Pa-Luz",    [5] = "m:Pa-Destello", [6] = "martillo",
      [7] = "exorcismo",   [8] = "consagrar",     [9] = "colera",
      [10] = "escudo",     [11] = "manos",        [12] = "m:Pa-Purificar",
    },
    shift = {
      [1] = "poderio",   [2] = "sabiduria", [3] = "devocion",
      [4] = "reprension", [5] = "m:Pa-Proteger", [6] = "libertad",
      [7] = "furia",     [8] = "mando",     [9] = "redencion",
    },
    alt = {
      [1] = "m:Pa-Venda", [2] = "m:Pa-Pocion", [3] = "i:6948",
      [4] = "m:Pa-Beber", [5] = "m:Pa-Comer",
    },
  },
})
