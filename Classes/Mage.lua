-- Mage profile, BASIC: one way of playing, good for levelling. NOT TESTED IN GAME YET:
-- spell IDs are WoW Classic's; Forever may add or change some. If you play a mage, capture your
-- bars in the Muster panel and share them, that is how this profile gets better.
local Muster = _G.Muster
local C = Muster.Common

Muster.RegisterClass("MAGE", {
  basic = true,
  spells = {
    escarcha    = {116, 205, 837, 7322, 8406, 8407, 8408, 10179, 10180, 10181, 25304}, -- Frostbolt
    fuego       = {133, 143, 145, 3140, 8400, 8401, 8402, 10148, 10149, 10150, 10151, 25306}, -- Fireball
    explosion   = {2136, 2137, 2138, 8412, 8413, 10197, 10199},                  -- Fire Blast
    misiles     = {5143, 5144, 5145, 8416, 8417, 10211, 10212, 25345},           -- Arcane Missiles
    nova        = {122, 865, 6131, 10230},                                       -- Frost Nova
    cono        = {120, 8492, 10159, 10160, 10161},                              -- Cone of Cold
    contra      = {2139},                                                        -- Counterspell
    poli        = {118, 12824, 12825, 12826},                                    -- Polymorph
    arcana      = {1449, 8437, 8438, 8439, 10201, 10202},                        -- Arcane Explosion
    traslor     = {1953},                                                        -- Blink
    agostar     = {2948, 8444, 8445, 8446, 10205, 10206, 10207},                 -- Scorch
    varita      = {5019},                                                        -- Shoot (wand)
    armadura    = {168, 7300, 7301, 7302, 7320, 10219, 10220},                   -- Frost Armor -> Ice Armor
    armad_mago  = {6117, 22782, 22783},                                          -- Mage Armor
    intelecto   = {1459, 1460, 1461, 10156, 10157},                              -- Arcane Intellect
    agua        = {5504, 5505, 5506, 6127, 10138, 10139, 10140},                 -- Conjure Water
    comida      = {587, 597, 990, 6129, 10144, 10145, 28612},                    -- Conjure Food
    evocacion   = {12051},                                                       -- Evocation
    escudo_mana = {1463, 8494, 8495, 10191, 10192, 10193},                       -- Mana Shield
    bloque      = {11958},                                                       -- Ice Block (talent)
    ventisca    = {10, 6141, 8427, 10185, 10186, 10187},                         -- Blizzard
    llamas      = {2120, 2121, 8422, 8423, 10215, 10216},                        -- Flamestrike
    maldicion   = {475},                                                         -- Remove Lesser Curse
    caida       = {130},                                                         -- Slow Fall
  },

  macros = C.Macros("M-"),

  bars = {
    main = {
      [1] = "escarcha", [2] = "fuego",   [3] = "explosion",
      [4] = "misiles",  [5] = "nova",    [6] = "cono",
      [7] = "contra",   [8] = "poli",    [9] = "arcana",
      [10] = "traslor", [11] = "agostar", [12] = "varita",
    },
    shift = {
      [1] = "armadura", [2] = "intelecto", [3] = "agua",
      [4] = "comida",   [5] = "evocacion", [6] = "escudo_mana",
      [7] = "bloque",   [8] = "ventisca",  [9] = "llamas",
      [10] = "maldicion", [11] = "caida",  [12] = "armad_mago",
    },
    alt = {
      [1] = "m:M-Venda", [2] = "m:M-Pocion", [3] = "i:6948",
      [4] = "m:M-Beber", [5] = "m:M-Comer",
    },
  },
})
