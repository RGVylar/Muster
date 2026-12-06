-- Rogue profile. Made for a 12-button layout (Razer Naga side grid, or the Steam Deck gamepad).
-- See Classes/_Template.lua for what each field means.
local Muster = _G.Muster

-- Ranged attack: spell -> weapon subclass (2 = bows, 3 = guns, 16 = thrown, 18 = crossbows)
local RANGED = { {2764, 16}, {2480, 2}, {7918, 3}, {7919, 18} }

Muster.RegisterClass("ROGUE", {
  -- Every rank of each spell, lowest first: Muster uses the highest rank you know.
  spells = {
    sigilo     = {1784, 1785, 1786, 1787},                          -- Stealth
    siniestro  = {1752, 1757, 1758, 1759, 1760, 8621, 11293, 11294}, -- Sinister Strike
    eviscerar  = {2098, 6760, 6761, 6762, 8623, 8624, 11299, 11300}, -- Eviscerate
    picadillo  = {5171, 6774},                                       -- Slice and Dice
    shank      = {1329283, 1329549},                                 -- Shank (Forever)
    ruptura    = {1943, 8639, 8640, 11273, 11274, 11275},            -- Rupture
    punalada   = {53, 2589, 2590, 2591, 8721, 11279, 11280, 11281},  -- Backstab
    patada     = {1766, 1767, 1768, 1769},                           -- Kick
    gubia      = {1776, 1777, 8629, 11285, 11286},                   -- Gouge
    esfumarse  = {1856, 1857},                                       -- Vanish
    evasion    = {5277},                                             -- Evasion
    sprint     = {2983, 8696, 11305},                                -- Sprint
    emboscada  = {8676, 8724, 8725, 11267, 11268, 11269},            -- Ambush
    garrote    = {703, 8631, 8632, 8633, 11289, 11290},              -- Garrote
    golpebajo  = {1833},                                             -- Cheap Shot
    rinones    = {408, 8643},                                        -- Kidney Shot
    aporrear   = {6770, 2070, 11297},                                -- Sap
    distraer   = {1725},                                             -- Distract
    robar      = {921},                                              -- Pick Pocket
    amago      = {1966, 6768, 8637, 11303},                          -- Feint
    exponer    = {8647, 8649, 8650, 11197, 11198},                   -- Expose Armor
    ganzua     = {1804},                                             -- Pick Lock
    trampas    = {2836},                                             -- Detect Traps
    ceguera    = {2094},                                             -- Blind
    -- Talents (they appear on your bars only once you take them)
    hemorragia = {16511, 17347, 17348},                              -- Hemorrhage (Subtlety)
    fantasmal  = {14278},                                            -- Ghostly Strike (Subtlety)
    premedit   = {14183},                                            -- Premeditation (Subtlety)
    preparacion= {14185},                                            -- Preparation (Subtlety)
  },

  -- Macros are created per character. body(H) builds the text with spell names in the client's language.
  macros = {
    ["N-Golpe"]     = { need = "siniestro", body = function(H) return "#showtooltip\n/startattack\n/cast " .. H.N("siniestro") end },
    -- Main builder: Hemorrhage once you have the talent, Sinister Strike until then
    ["N-Constructor"] = { need = "siniestro", body = function(H)
        local key = H.Best("hemorragia") and "hemorragia" or "siniestro"
        return "#showtooltip\n/startattack\n/cast " .. H.N(key) end },
    ["N-Gubia"]     = { need = "gubia",     body = function(H) return "#showtooltip\n/stopattack\n/cast " .. H.N("gubia") end },
    ["N-Esfumarse"] = { need = "esfumarse", body = function(H) return "#showtooltip\n/stopattack\n/cast " .. H.N("esfumarse") end },
    ["N-Aporrear"]  = { need = "aporrear",  body = function(H) return "#showtooltip " .. H.N("aporrear") .. "\n/cast [@mouseover,harm,nodead][harm,nodead] " .. H.N("aporrear") end },
    ["N-Robar+Emb"] = { need = "emboscada", body = function(H) return "#showtooltip " .. H.N("emboscada") .. "\n/cast " .. H.N("robar") .. "\n/cast " .. H.N("emboscada") .. "\n/startattack" end },
    ["N-Bajo"]      = { need = "golpebajo", body = function(H) return "#showtooltip " .. H.N("golpebajo") .. "\n/cast " .. H.N("robar") .. "\n/cast " .. H.N("golpebajo") .. "\n/startattack" end },
    ["N-Venda"]     = { always = true, body = function()
        local b = "#showtooltip"
        for _, id in ipairs({6451, 6450, 3531, 3530, 2581, 1251}) do b = b .. "\n/use [@player] item:" .. id end
        return b end },
    ["N-Pocion"]    = { always = true, body = function()
        local b = "#showtooltip"
        for _, id in ipairs({3928, 1710, 929, 858, 118}) do b = b .. "\n/use item:" .. id end
        return b end },
    ["N-Distancia"] = { always = true, body = function(H)
        local parts = {}
        for _, d in ipairs(RANGED) do
          local id, sub = d[1], d[2]
          local nm = H.Known(id) and H.Name(id)
          if nm then
            local f = (C_Item and C_Item.GetItemSubClassInfo) or GetItemSubClassInfo
            local tipo = f and f(2, sub)
            parts[#parts + 1] = (tipo and ("[equipped:" .. tipo .. "] ") or "") .. nm
          end
        end
        if #parts == 0 then return nil end
        return "#showtooltip\n/cast " .. table.concat(parts, "; ") .. "\n/startattack"
      end },
  },

  -- Three ways to play. "nivel" is the class's bars as they are; the others only change some buttons.
  defaultVariant = "nivel",
  variants = {
    nivel = {
      name = "Subir de nivel / Leveling",
      desc = "Golpe siniestro y Eviscerar en los botones fáciles; sirve sin talentos / Sinister Strike based, works without talents",
    },
    sutileza = {
      name = "Sutileza / Subtlety",
      desc = "Golpe desde sigilo: Hemorragia (o Siniestro), Puñalada, Golpe fantasmal; Premeditación y Ceguera a mano / Stealth openers and Hemorrhage",
      bars = {
        main = {
          [1] = "m:N-Constructor", [2] = "eviscerar", [3] = "picadillo",
          [4] = "punalada",        [5] = "ruptura",   [6] = "fantasmal",
          [7] = "patada",          [8] = "m:N-Gubia", [9] = "ceguera",
          [10] = "exponer",        [11] = "rinones",  [12] = "m:N-Distancia",
        },
        stealth = {
          [1] = "m:N-Robar+Emb", [2] = "garrote",   [3] = "m:N-Bajo",
          [4] = "premedit",      [5] = "m:N-Aporrear", [6] = "robar",
          [7] = "patada",        [8] = "m:N-Gubia", [9] = "ceguera",
          [10] = "preparacion",  [11] = "rinones",  [12] = "distraer",
        },
        shift = {
          [1] = "sigilo",  [2] = "m:N-Esfumarse", [3] = "evasion",
          [4] = "sprint",  [5] = "preparacion",   [6] = "distraer",
          [7] = "trampas", [8] = "ganzua",
        },
      },
    },
    pvp = {
      name = "JcJ / PvP",
      desc = "Control primero: Riñones, Patada, Ceguera y Gubia en los botones fáciles; Esfumarse y Evasión a mano / Crowd control first",
      bars = {
        main = {
          [1] = "m:N-Golpe",      [2] = "eviscerar",     [3] = "rinones",
          [4] = "patada",         [5] = "ceguera",       [6] = "m:N-Gubia",
          [7] = "picadillo",      [8] = "ruptura",       [9] = "m:N-Esfumarse",
          [10] = "evasion",       [11] = "sprint",       [12] = "m:N-Distancia",
        },
        stealth = {
          [1] = "m:N-Bajo",       [2] = "m:N-Aporrear",  [3] = "garrote",
          [4] = "m:N-Robar+Emb",  [5] = "distraer",      [6] = "premedit",
          [7] = "patada",         [8] = "ceguera",       [9] = "m:N-Gubia",
          [10] = "evasion",       [11] = "sprint",       [12] = "preparacion",
        },
        shift = {
          [1] = "sigilo",  [2] = "m:N-Esfumarse", [3] = "evasion",
          [4] = "sprint",  [5] = "m:N-Aporrear",  [6] = "distraer",
          [7] = "trampas", [8] = "ganzua",        [9] = "exponer",
          [10] = "amago",
        },
      },
    },
  },

  -- Button number (1-12) -> what goes there. "m:" = macro, "i:" = item, anything else = a key of spells.
  bars = {
    main = {
      [1] = "m:N-Golpe", [2] = "eviscerar", [3] = "picadillo",
      [4] = "shank",     [5] = "ruptura",   [6] = "punalada",
      [7] = "patada",    [8] = "m:N-Gubia", [9] = "amago",
      [10] = "exponer",  [11] = "rinones",  [12] = "m:N-Distancia",
    },
    stealth = {
      [1] = "m:N-Robar+Emb", [2] = "garrote",   [3] = "m:N-Bajo",
      [4] = "m:N-Aporrear",  [5] = "distraer",  [6] = "robar",
      [7] = "patada",        [8] = "m:N-Gubia", [9] = "amago",
      [10] = "exponer",      [11] = "rinones",  [12] = "distraer",
    },
    shift = {
      [1] = "sigilo",  [2] = "m:N-Esfumarse", [3] = "evasion",
      [4] = "sprint",  [5] = "m:N-Aporrear",  [6] = "distraer",
      [7] = "trampas", [8] = "ganzua",
    },
    alt = {
      [1] = "m:N-Venda", [2] = "m:N-Pocion", [3] = "i:6948", -- 6948 = Hearthstone
    },
  },
})
