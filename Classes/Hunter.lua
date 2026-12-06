-- Hunter profile, with two styles of play (see variants). NOT TESTED IN GAME YET: spell IDs are WoW Classic's; Forever may add or change some.
-- See Classes/_Template.lua for what each field means.
local Muster = _G.Muster

local function UseList(ids, target)
  local b = "#showtooltip"
  for _, id in ipairs(ids) do b = b .. "\n/use " .. (target or "") .. "item:" .. id end
  return b
end

Muster.RegisterClass("HUNTER", {
  spells = {
    autodisparo = {75},                                                       -- Auto Shot
    arcano      = {3044, 14281, 14282, 14283, 14284, 14285, 14286, 14287},    -- Arcane Shot
    serpiente   = {1978, 13549, 13550, 13551, 13552, 13553, 13554, 13555, 25295}, -- Serpent Sting
    marca       = {1130, 14323, 14324, 14325},                                -- Hunter's Mark
    conmocion   = {5116},                                                     -- Concussive Shot
    multiple    = {2643, 14288, 14289, 14290, 25294},                         -- Multi-Shot
    raptor      = {2973, 14260, 14261, 14262, 14263, 14264, 14265, 14266},    -- Raptor Strike
    mangosta    = {1495, 14269, 14270, 14271},                                -- Mongoose Bite
    alas        = {2974, 14267, 14268},                                       -- Wing Clip
    apuntado    = {19434, 20900, 20901, 20902, 20903, 20904},                 -- Aimed Shot (talent)
    separacion  = {781, 14272, 14273},                                        -- Disengage
    halcon      = {13165, 14318, 14319, 14320, 14321, 14322, 25296},          -- Aspect of the Hawk
    mono        = {13163},                                                    -- Aspect of the Monkey
    guepardo    = {5118},                                                     -- Aspect of the Cheetah
    curar_masc  = {136, 3111, 3661, 3662, 13542, 13543, 13544},               -- Mend Pet
    llamar_masc = {883},                                                      -- Call Pet
    revivir     = {982},                                                      -- Revive Pet
    alimentar   = {6991},                                                     -- Feed Pet
    fingir      = {5384},                                                     -- Feign Death
    congelante  = {1499, 14310, 14311},                                       -- Freezing Trap
    inmolacion  = {13795, 14302, 14303, 14304, 14305},                        -- Immolation Trap
    escarcha    = {13809},                                                    -- Frost Trap
    rastrear    = {1494},                                                     -- Track Beasts
    rapido      = {3045},                                                     -- Rapid Fire
  },

  macros = {
    ["H-Raptor"]  = { need = "raptor", body = function(H) return "#showtooltip\n/startattack\n/cast " .. H.N("raptor") end },
    ["H-Atacar"]  = { always = true, icon = "ABILITY_HUNTER_PET_WOLF", body = function() return "/petattack" end },
    ["H-Venda"]   = { always = true, body = function() return UseList({6451, 6450, 3531, 3530, 2581, 1251}, "[@player] ") end },
    ["H-Pocion"]  = { always = true, body = function() return UseList({3928, 1710, 929, 858, 118}) end },
  },

  -- Two ways to play a hunter. "distancia" is the class's bars as they are; "cuerpo" moves the
  -- melee abilities and traps to the easy buttons. Switch with /muster estilo or the panel.
  defaultVariant = "distancia",
  variants = {
    distancia = { name = "A distancia / Ranged",
      desc = "Disparos y picaduras en los botones fáciles / Shots and stings on the easy buttons" },
    cuerpo = {
      name = "Cuerpo a cuerpo / Melee",
      desc = "Raptor, Mangosta y Cortar alas primero; trampas en Shift / Melee first, traps on Shift",
      bars = {
        main = {
          [1] = "m:H-Raptor",  [2] = "mangosta",   [3] = "alas",
          [4] = "serpiente",   [5] = "marca",      [6] = "separacion",
          [7] = "arcano",      [8] = "conmocion",  [9] = "autodisparo",
          [10] = "multiple",   [11] = "fingir",    [12] = "m:H-Atacar",
        },
        shift = {
          [1] = "congelante",  [2] = "inmolacion", [3] = "escarcha",
          [4] = "curar_masc",  [5] = "mono",       [6] = "halcon",
          [7] = "llamar_masc", [8] = "revivir",    [9] = "alimentar",
          [10] = "guepardo",   [11] = "apuntado",  [12] = "rastrear",
        },
      },
    },
  },

  bars = {
    main = {
      [1] = "autodisparo", [2] = "arcano",     [3] = "serpiente",
      [4] = "marca",       [5] = "conmocion",  [6] = "multiple",
      [7] = "m:H-Raptor",  [8] = "mangosta",   [9] = "alas",
      [10] = "apuntado",   [11] = "separacion", [12] = "m:H-Atacar",
    },
    shift = {
      [1] = "halcon",      [2] = "mono",        [3] = "guepardo",
      [4] = "curar_masc",  [5] = "llamar_masc", [6] = "revivir",
      [7] = "alimentar",   [8] = "fingir",      [9] = "congelante",
      [10] = "inmolacion", [11] = "escarcha",   [12] = "rastrear",
    },
    alt = {
      [1] = "m:H-Venda", [2] = "m:H-Pocion", [3] = "i:6948", -- 6948 = Hearthstone
      [4] = "rapido",
    },
  },
})
