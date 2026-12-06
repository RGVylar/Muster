-- Druid profile, BASIC: one way of playing, good for levelling. NOT TESTED IN GAME YET:
-- spell IDs are WoW Classic's; Forever may add or change some. The 12 buttons change with
-- your form: 73 = Cat Form, 97 = Bear Form (the druid's form bar pages). Heals go to your
-- mouseover, else your friendly target, else yourself. If you play a druid, capture your
-- bars in the Muster panel and share them, that is how this profile gets better.
local Muster = _G.Muster
local C = Muster.Common

local macros = C.Macros("D-")
macros["D-Cura"]     = C.Help("toque")
macros["D-Rejuv"]    = C.Help("rejuv")
macros["D-Recrec"]   = C.Help("recrec")
macros["D-Quitar"]   = C.Help("maldicion")
macros["D-Garra"]    = C.Attack("garra")
macros["D-Vapulear"] = C.Attack("vapulear")

Muster.RegisterClass("DRUID", {
  basic = true,
  spells = {
    colera      = {5176, 5177, 5178, 5179, 5180, 6780, 8905, 9912},            -- Wrath
    fuego_lunar = {8921, 8924, 8925, 8926, 8927, 8928, 8929, 9833, 9834, 9835}, -- Moonfire
    fuego_estelar = {2912, 8949, 8950, 8951, 9875, 9876, 25298},               -- Starfire
    toque       = {5185, 5186, 5187, 5188, 5189, 6778, 8903, 9758, 9888, 9889, 25297}, -- Healing Touch
    rejuv       = {774, 1058, 1430, 2090, 2091, 3627, 8910, 9839, 9840, 9841, 25299}, -- Rejuvenation
    recrec      = {8936, 8938, 8939, 8940, 8941, 9750, 9856, 9857, 9858},      -- Regrowth
    raices      = {339, 1062, 5195, 5196, 9852, 9853},                         -- Entangling Roots
    fuego_hadas = {770, 778, 9749, 9907},                                      -- Faerie Fire
    huracan     = {16914, 17401, 17402},                                       -- Hurricane
    maldicion   = {2782},                                                      -- Remove Curse
    oso         = {5487, 9634},                                                -- Bear Form -> Dire Bear Form
    gato        = {768},                                                       -- Cat Form
    -- Bear
    vapulear    = {6807, 6808, 6809, 8972, 9745, 9880, 9881},                  -- Maul
    flagelo     = {779, 780, 769, 9754, 9908},                                 -- Swipe
    grunido     = {6795},                                                      -- Growl
    rugido      = {99, 1735, 9490, 9747, 9898},                                -- Demoralizing Roar
    enfurecer   = {5229},                                                      -- Enrage
    azote       = {5211, 6798, 8983},                                          -- Bash
    carga       = {16979},                                                     -- Feral Charge (talent)
    hadas_feral = {16857, 17390, 17391, 17392},                                -- Faerie Fire (Feral) (talent)
    regenerar   = {22842, 22895, 22896},                                       -- Frenzied Regeneration
    -- Cat
    garra       = {1082, 3029, 5201, 9849, 9850},                              -- Claw
    aranazo     = {1822, 1823, 1824, 9904},                                    -- Rake
    triturar    = {5221, 6800, 8992, 9829, 9830},                              -- Shred
    mordisco    = {22568, 22827, 22828, 22829, 31018},                         -- Ferocious Bite
    destripar   = {1079, 9492, 9493, 9752, 9894, 9896},                        -- Rip
    tigre       = {5217, 6793, 9845, 9846},                                    -- Tiger's Fury
    acechar     = {5215, 6783, 9913},                                          -- Prowl
    devastar    = {6785, 6787, 9866, 9867},                                    -- Ravage
    abalanzar   = {9005, 9823, 9827},                                          -- Pounce
    carrera     = {1850, 9821},                                                -- Dash
    -- Shift
    marca       = {1126, 5232, 6756, 5234, 8907, 9884, 9885},                  -- Mark of the Wild
    espinas     = {467, 782, 1075, 8914, 9756, 9910},                          -- Thorns
    viaje       = {783},                                                       -- Travel Form
    acuatica    = {1066},                                                      -- Aquatic Form
    lechucico   = {24858},                                                     -- Moonkin Form (talent)
    estimular   = {29166},                                                     -- Innervate
    corteza     = {22812},                                                     -- Barkskin
    renacer     = {20484, 20739, 20742, 20747, 20748},                         -- Rebirth
    hibernar    = {2637, 18657, 18658},                                        -- Hibernate
    tranquilidad= {740, 8918, 9862, 9863},                                     -- Tranquility
    veneno      = {8946, 2893},                                                -- Cure -> Abolish Poison
  },

  macros = macros,

  -- Titles for the form pages in the options sheet
  pageNames = { [73] = "Gato / Cat", [97] = "Oso / Bear" },

  bars = {
    main = {
      [1] = "colera",      [2] = "fuego_lunar", [3] = "fuego_estelar",
      [4] = "m:D-Cura",    [5] = "m:D-Rejuv",   [6] = "m:D-Recrec",
      [7] = "raices",      [8] = "fuego_hadas", [9] = "huracan",
      [10] = "oso",        [11] = "gato",       [12] = "m:D-Quitar",
    },
    [73] = { -- Cat Form
      [1] = "m:D-Garra",   [2] = "aranazo",     [3] = "triturar",
      [4] = "mordisco",    [5] = "destripar",   [6] = "tigre",
      [7] = "acechar",     [8] = "devastar",    [9] = "abalanzar",
      [10] = "oso",        [11] = "gato",       [12] = "carrera",
    },
    [97] = { -- Bear Form
      [1] = "m:D-Vapulear", [2] = "flagelo",    [3] = "grunido",
      [4] = "rugido",      [5] = "enfurecer",   [6] = "azote",
      [7] = "carga",       [8] = "hadas_feral", [9] = "regenerar",
      [10] = "oso",        [11] = "gato",
    },
    shift = {
      [1] = "marca",       [2] = "espinas",     [3] = "viaje",
      [4] = "acuatica",    [5] = "lechucico",   [6] = "estimular",
      [7] = "corteza",     [8] = "renacer",     [9] = "hibernar",
      [10] = "tranquilidad", [11] = "veneno",   [12] = "m:D-Quitar",
    },
    alt = {
      [1] = "m:D-Venda", [2] = "m:D-Pocion", [3] = "i:6948",
      [4] = "m:D-Beber", [5] = "m:D-Comer",
    },
  },
})
