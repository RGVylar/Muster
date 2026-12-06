-- Warlock profile, BASIC: one way of playing, good for levelling. NOT TESTED IN GAME YET:
-- spell IDs are WoW Classic's; Forever may add or change some. If you play a warlock, capture your
-- bars in the Muster panel and share them, that is how this profile gets better.
local Muster = _G.Muster
local C = Muster.Common

local macros = C.Macros("B-")
macros["B-Atacar"] = { always = true, icon = "ABILITY_GHOULFRENZY", body = function() return "/petattack" end }
macros["B-Piedra"] = { always = true, body = function()
  return C.UseList({19013, 19012, 9421, 19011, 19010, 5510, 19009, 19008, 5509, 19007, 19006, 5511, 19005, 19004, 5512}) end }

Muster.RegisterClass("WARLOCK", {
  basic = true,
  spells = {
    sombras     = {686, 695, 705, 1088, 1106, 7641, 11659, 11660, 11661, 25307}, -- Shadow Bolt
    inmolar     = {348, 707, 1094, 2941, 11665, 11667, 11668, 25309},          -- Immolate
    corrupcion  = {172, 6222, 6223, 7648, 11671, 11672, 25311},                -- Corruption
    agonia      = {980, 1014, 6217, 11711, 11712, 11713},                      -- Curse of Agony
    drenar_vida = {689, 699, 709, 7651, 11699, 11700},                         -- Drain Life
    dolor       = {5676, 17919, 17920, 17921, 17922, 17923},                   -- Searing Pain
    miedo       = {5782, 6213, 6215},                                          -- Fear
    espiral     = {6789, 17925, 17926},                                        -- Death Coil
    drenar_alma = {1120, 8288, 8289, 11675},                                   -- Drain Soul
    transfusion = {1454, 1455, 1456, 11687, 11688, 11689},                     -- Life Tap
    varita      = {5019},                                                      -- Shoot (wand)
    armadura    = {687, 696, 706, 1086, 11733, 11734, 11735},                  -- Demon Skin -> Demon Armor
    diablillo   = {688},                                                       -- Summon Imp
    abisario    = {697},                                                       -- Summon Voidwalker
    sucubo      = {712},                                                       -- Summon Succubus
    manafago    = {691},                                                       -- Summon Felhunter
    canalizar   = {755, 3698, 3699, 3700, 11693, 11694, 11695},                -- Health Funnel
    crear_piedra= {6201, 6202, 5699, 11729, 11730},                            -- Create Healthstone
    aullido     = {5484, 17928},                                               -- Howl of Terror
    desterrar   = {710, 18647},                                                -- Banish
    lluvia      = {5740, 6219, 11677, 11678},                                  -- Rain of Fire
    fuego_inf   = {1949, 11683, 11684},                                        -- Hellfire
  },

  macros = macros,

  bars = {
    main = {
      [1] = "sombras",     [2] = "inmolar",     [3] = "corrupcion",
      [4] = "agonia",      [5] = "drenar_vida", [6] = "dolor",
      [7] = "miedo",       [8] = "espiral",     [9] = "drenar_alma",
      [10] = "transfusion", [11] = "m:B-Atacar", [12] = "varita",
    },
    shift = {
      [1] = "armadura",  [2] = "diablillo", [3] = "abisario",
      [4] = "sucubo",    [5] = "manafago",  [6] = "canalizar",
      [7] = "crear_piedra", [8] = "aullido", [9] = "desterrar",
      [10] = "lluvia",   [11] = "fuego_inf",
    },
    alt = {
      [1] = "m:B-Venda", [2] = "m:B-Pocion", [3] = "i:6948",
      [4] = "m:B-Beber", [5] = "m:B-Comer",  [6] = "m:B-Piedra",
    },
  },
})
