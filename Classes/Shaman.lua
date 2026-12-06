-- Shaman profile, BASIC: one way of playing, good for levelling. NOT TESTED IN GAME YET:
-- spell IDs are WoW Classic's; Forever may add or change some. Heals go to your mouseover,
-- else your friendly target, else yourself. If you play a shaman, capture your bars in the
-- Muster panel and share them, that is how this profile gets better.
local Muster = _G.Muster
local C = Muster.Common

local macros = C.Macros("S-")
macros["S-Cura"]      = C.Help("ola")
macros["S-CuraMenor"] = C.Help("ola_menor")
macros["S-Choque"]    = C.Attack("tierra")

Muster.RegisterClass("SHAMAN", {
  basic = true,
  spells = {
    rayo        = {403, 529, 548, 915, 943, 6041, 10391, 10392, 15207, 15208}, -- Lightning Bolt
    tierra      = {8042, 8044, 8045, 8046, 10412, 10413, 10414},               -- Earth Shock
    llama       = {8050, 8052, 8053, 10447, 10448, 29228},                     -- Flame Shock
    escarcha    = {8056, 8058, 10472, 10473},                                  -- Frost Shock
    ola         = {331, 332, 547, 913, 939, 959, 8005, 10395, 10396, 25357},   -- Healing Wave
    ola_menor   = {8004, 8008, 8010, 10466, 10467, 10468},                     -- Lesser Healing Wave
    abrasador   = {3599, 6363, 6364, 6365, 10437, 10438},                      -- Searing Totem
    piedra      = {8071, 8154, 8155, 10406, 10407, 10408},                     -- Stoneskin Totem
    corriente   = {5394, 6375, 6377, 10462, 10463},                            -- Healing Stream Totem
    escudo      = {324, 325, 905, 945, 8134, 10431, 10432},                    -- Lightning Shield
    cadena      = {421, 930, 2860, 10605},                                     -- Chain Lightning
    tormenta    = {17364},                                                     -- Stormstrike (talent)
    muerdepiedras = {8017, 8018, 8019, 10399, 16314, 16315, 16316},            -- Rockbiter Weapon
    lengua      = {8024, 8027, 8030, 16339, 16341, 16342},                     -- Flametongue Weapon
    viento      = {8232, 8235, 10486, 16362},                                  -- Windfury Weapon
    fuerza      = {8075, 8160, 8161, 10442, 25361},                            -- Strength of Earth Totem
    mana        = {5675, 10495, 10496, 10497},                                 -- Mana Spring Totem
    toma_tierra = {8177},                                                      -- Grounding Totem
    temblor     = {8143},                                                      -- Tremor Totem
    nexo        = {2484},                                                      -- Earthbind Totem
    lobo        = {2645},                                                      -- Ghost Wolf
    purgar      = {370, 8012},                                                 -- Purge
    recuerdo    = {556},                                                       -- Astral Recall
    espiritu    = {2008, 20609, 20610, 20776, 20777},                          -- Ancestral Spirit
  },

  macros = macros,

  bars = {
    main = {
      [1] = "rayo",        [2] = "m:S-Choque",    [3] = "llama",
      [4] = "m:S-Cura",    [5] = "m:S-CuraMenor", [6] = "escarcha",
      [7] = "abrasador",   [8] = "piedra",        [9] = "corriente",
      [10] = "escudo",     [11] = "cadena",       [12] = "tormenta",
    },
    shift = {
      [1] = "muerdepiedras", [2] = "lengua",   [3] = "viento",
      [4] = "fuerza",      [5] = "mana",       [6] = "toma_tierra",
      [7] = "temblor",     [8] = "nexo",       [9] = "lobo",
      [10] = "purgar",     [11] = "recuerdo",  [12] = "espiritu",
    },
    alt = {
      [1] = "m:S-Venda", [2] = "m:S-Pocion", [3] = "i:6948",
      [4] = "m:S-Beber", [5] = "m:S-Comer",
    },
  },
})
