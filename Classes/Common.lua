-- Shared pieces for the class profiles: consumables and macro bodies every class uses.
local Muster = _G.Muster

local C = {}
Muster.Common = C

-- Best first: the macro uses the first one you carry.
C.BANDAGES = {14530, 14529, 8545, 8544, 6451, 6450, 3531, 3530} -- macros hold 255 characters
C.POTIONS  = {13446, 3928, 1710, 929, 858, 118}
C.DRINKS   = {8079, 8078, 8077, 3772, 2136, 2288, 5350, 8766, 1645, 1708, 1205, 1179, 159}
C.FOODS    = {22895, 8076, 8075, 1487, 1114, 1113, 5349, 8950, 4601, 4544, 4542, 4541, 4540}

function C.UseList(ids, target)
  local b = "#showtooltip"
  for _, id in ipairs(ids) do b = b .. "\n/use " .. (target or "") .. "item:" .. id end
  return b
end

-- Macros every class gets: bandage on yourself, potion, drink, food.
function C.Macros(prefix, list)
  list = list or {}
  list[prefix .. "Venda"]  = { always = true, body = function() return C.UseList(C.BANDAGES, "[@player] ") end }
  list[prefix .. "Pocion"] = { always = true, body = function() return C.UseList(C.POTIONS) end }
  list[prefix .. "Beber"]  = { always = true, body = function() return C.UseList(C.DRINKS) end }
  list[prefix .. "Comer"]  = { always = true, body = function() return C.UseList(C.FOODS) end }
  return list
end

-- Helpful spell: on your mouseover, else your friendly target, else yourself.
function C.Help(key)
  return { need = key, body = function(H)
    return "#showtooltip\n/cast [@mouseover,help,nodead][help,nodead][@player] " .. H.N(key) end }
end

-- Melee opener: starts auto attack too.
function C.Attack(key)
  return { need = key, body = function(H) return "#showtooltip\n/startattack\n/cast " .. H.N(key) end }
end
