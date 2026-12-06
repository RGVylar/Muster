-- Priest profile, BASIC: one way of playing, good for levelling and healing a group.
-- NOT TESTED IN GAME YET: spell IDs are WoW Classic's; Forever may add or change some.
-- Heals go to your mouseover, else your friendly target, else yourself.
-- If you play a priest, capture your bars in the Muster panel and share them.
local Muster = _G.Muster
local C = Muster.Common

local macros = C.Macros("P-")
macros["P-Cura"]     = C.Help("cura")
macros["P-Rapida"]   = C.Help("rapida")
macros["P-Escudo"]   = C.Help("escudo")
macros["P-Renovar"]  = C.Help("renovar")
macros["P-Disipar"]  = { need = "disipar", body = function(H)
  return "#showtooltip\n/cast [@mouseover,exists,nodead][exists,nodead][@player] " .. H.N("disipar") end }

Muster.RegisterClass("PRIEST", {
  basic = true,
  spells = {
    -- Lesser Heal -> Heal -> Greater Heal: the button always casts the best one you know
    cura        = {2050, 2052, 2053, 2054, 2055, 6063, 6064, 2060, 10963, 10964, 10965, 25314},
    rapida      = {2061, 9472, 9473, 9474, 10915, 10916, 10917},               -- Flash Heal
    escudo      = {17, 592, 600, 3747, 6065, 6066, 10898, 10899, 10900, 10901}, -- Power Word: Shield
    renovar     = {139, 6074, 6075, 6076, 6077, 6078, 10927, 10928, 10929, 25315}, -- Renew
    castigo     = {585, 591, 598, 984, 1004, 6060, 10933, 10934},              -- Smite
    dolor       = {589, 594, 970, 992, 2767, 10892, 10893, 10894},             -- Shadow Word: Pain
    explosion   = {8092, 8102, 8103, 8104, 8105, 8106, 10945, 10946, 10947},   -- Mind Blast
    fuego       = {14914, 15262, 15263, 15264, 15265, 15266, 15267, 15261},    -- Holy Fire
    alarido     = {8122, 8124, 10888, 10890},                                  -- Psychic Scream
    desvanecer  = {586, 9578, 9579, 9592, 10941, 10942},                       -- Fade
    disipar     = {527, 988},                                                  -- Dispel Magic
    varita      = {5019},                                                      -- Shoot (wand)
    entereza    = {1243, 1244, 1245, 2791, 10937, 10938},                      -- Power Word: Fortitude
    fuego_int   = {588, 7128, 602, 1006, 10951, 10952},                        -- Inner Fire
    oracion     = {596, 996, 10960, 10961, 25316},                             -- Prayer of Healing
    enfermedad  = {528, 552},                                                  -- Cure -> Abolish Disease
    tortura     = {15407, 17311, 17312, 17313, 17314, 18807},                  -- Mind Flay (talent)
    forma_somb  = {15473},                                                     -- Shadowform (talent)
    control     = {605, 10911, 10912},                                         -- Mind Control
    resucitar   = {2006, 2010, 10880, 10881, 20770},                           -- Resurrection
  },

  macros = macros,

  bars = {
    main = {
      [1] = "m:P-Cura",   [2] = "m:P-Rapida",  [3] = "m:P-Escudo",
      [4] = "m:P-Renovar", [5] = "castigo",    [6] = "dolor",
      [7] = "explosion",  [8] = "fuego",       [9] = "alarido",
      [10] = "desvanecer", [11] = "m:P-Disipar", [12] = "varita",
    },
    shift = {
      [1] = "entereza",  [2] = "fuego_int", [3] = "oracion",
      [4] = "enfermedad", [5] = "tortura",  [6] = "forma_somb",
      [7] = "resucitar", [8] = "control",
    },
    alt = {
      [1] = "m:P-Venda", [2] = "m:P-Pocion", [3] = "i:6948",
      [4] = "m:P-Beber", [5] = "m:P-Comer",
    },
  },
})
