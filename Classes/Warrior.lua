-- Warrior profile. NOT TESTED IN GAME YET: spell IDs are WoW Classic's; Forever may add or change some.
-- A warrior is always in a stance, so the 12 buttons change with it:
--   73 = Battle Stance, 85 = Defensive Stance, 97 = Berserker Stance (the warrior's stance bar pages).
-- See Classes/_Template.lua for what each field means.
local Muster = _G.Muster

-- Ranged attack: spell -> weapon subclass (2 = bows, 3 = guns, 16 = thrown, 18 = crossbows)
local RANGED = { {2764, 16}, {2480, 2}, {7918, 3}, {7919, 18} }

local function Ranged(H)
  local parts = {}
  for _, d in ipairs(RANGED) do
    local nm = H.Known(d[1]) and H.Name(d[1])
    if nm then
      local f = (C_Item and C_Item.GetItemSubClassInfo) or GetItemSubClassInfo
      local tipo = f and f(2, d[2])
      parts[#parts + 1] = (tipo and ("[equipped:" .. tipo .. "] ") or "") .. nm
    end
  end
  if #parts == 0 then return nil end
  return "#showtooltip\n/cast " .. table.concat(parts, "; ") .. "\n/startattack"
end

local function UseList(ids, target)
  local b = "#showtooltip"
  for _, id in ipairs(ids) do b = b .. "\n/use " .. (target or "") .. "item:" .. id end
  return b
end

Muster.RegisterClass("WARRIOR", {
  spells = {
    heroico    = {78, 284, 285, 1608, 11564, 11565, 11566, 11567, 25286}, -- Heroic Strike
    cargar     = {100, 6178, 11578},                                     -- Charge
    desgarrar  = {772, 6546, 6547, 6548, 11572, 11573, 11574},           -- Rend
    abrumar    = {7384, 7887, 11584, 11585},                             -- Overpower
    trueno     = {6343, 8198, 8204, 8205, 11580, 11581},                 -- Thunder Clap
    seccionar  = {1715, 7372, 7373},                                     -- Hamstring
    ejecutar   = {5308, 20658, 20660, 20661, 20662},                     -- Execute
    hender     = {7386, 7405, 8380, 11596, 11597},                       -- Sunder Armor
    desmoral   = {1160, 6190, 11554, 11555, 11556},                      -- Demoralizing Shout
    batalla    = {6673, 5242, 6192, 11549, 11550, 11551, 25289},         -- Battle Shout
    sangre     = {2687},                                                 -- Bloodrage
    provocar   = {355},                                                  -- Taunt
    revancha   = {6572, 6574, 7379, 11600, 11601, 25288},                -- Revenge
    bloqueo    = {2565},                                                 -- Shield Block
    azote      = {72, 1671, 1672},                                       -- Shield Bash
    rajar      = {845, 7369, 11608, 11609, 20569},                       -- Cleave
    muro       = {871},                                                  -- Shield Wall
    interceptar= {20252, 20616, 20617},                                  -- Intercept
    torbellino = {1680},                                                 -- Whirlwind
    embate     = {1464, 8820, 11604, 11605},                             -- Slam
    zurrar     = {6552, 6554},                                           -- Pummel
    rabia      = {18499},                                                -- Berserker Rage
    a_batalla  = {2457},                                                 -- Battle Stance
    a_defensa  = {71},                                                   -- Defensive Stance
    a_rabia    = {2458},                                                 -- Berserker Stance
    intimidar  = {5246},                                                 -- Intimidating Shout
    represalia = {20230},                                                -- Retaliation
    temeridad  = {1719},                                                 -- Recklessness
    desafio    = {1161},                                                 -- Challenging Shout
    aullido    = {12323},                                                -- Piercing Howl (talent)
  },

  macros = {
    ["W-Golpe"]     = { need = "heroico", body = function(H) return "#showtooltip\n/startattack\n/cast " .. H.N("heroico") end },
    ["W-Cargar"]    = { need = "cargar",  body = function(H) return "#showtooltip\n/startattack\n/cast " .. H.N("cargar") end },
    ["W-Venda"]     = { always = true, body = function() return UseList({6451, 6450, 3531, 3530, 2581, 1251}, "[@player] ") end },
    ["W-Pocion"]    = { always = true, body = function() return UseList({3928, 1710, 929, 858, 118}) end },
    ["W-Distancia"] = { always = true, body = Ranged },
  },

  -- Titles for the stance pages in the options sheet
  pageNames = { [73] = "Batalla / Battle", [85] = "Defensa / Defensive", [97] = "Rabia / Berserker" },

  bars = {
    main = {
      [1] = "m:W-Golpe", [2] = "m:W-Cargar", [3] = "desgarrar",
      [4] = "abrumar",   [5] = "trueno",     [6] = "seccionar",
      [7] = "ejecutar",  [8] = "hender",     [9] = "desmoral",
      [10] = "batalla",  [11] = "sangre",    [12] = "m:W-Distancia",
    },
    [73] = { -- Battle Stance
      [1] = "m:W-Golpe", [2] = "m:W-Cargar", [3] = "desgarrar",
      [4] = "abrumar",   [5] = "trueno",     [6] = "seccionar",
      [7] = "ejecutar",  [8] = "hender",     [9] = "desmoral",
      [10] = "batalla",  [11] = "sangre",    [12] = "m:W-Distancia",
    },
    [85] = { -- Defensive Stance
      [1] = "m:W-Golpe", [2] = "provocar",   [3] = "hender",
      [4] = "revancha",  [5] = "bloqueo",    [6] = "azote",
      [7] = "rajar",     [8] = "desmoral",   [9] = "muro",
      [10] = "batalla",  [11] = "sangre",    [12] = "m:W-Distancia",
    },
    [97] = { -- Berserker Stance
      [1] = "m:W-Golpe", [2] = "interceptar", [3] = "torbellino",
      [4] = "ejecutar",  [5] = "embate",      [6] = "zurrar",
      [7] = "seccionar", [8] = "hender",      [9] = "rabia",
      [10] = "batalla",  [11] = "sangre",     [12] = "m:W-Distancia",
    },
    shift = {
      [1] = "a_batalla", [2] = "a_defensa",  [3] = "a_rabia",
      [4] = "intimidar", [5] = "represalia", [6] = "temeridad",
      [7] = "desafio",   [8] = "aullido",
    },
    alt = {
      [1] = "m:W-Venda", [2] = "m:W-Pocion", [3] = "i:6948", -- 6948 = Hearthstone
    },
  },
})
