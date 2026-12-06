-- Muster (antes NagaPicaro): /muster coloca habilidades y macros del picaro en la barra 1
-- Barra 1 normal = huecos 1-12 (teclas 1..=), barra 1 en sigilo = huecos 73-84.
-- Se puede volver a usar tras entrenar: solo coloca lo que ya conoces.

local S = {
  sigilo     = {1784, 1785, 1786, 1787},
  siniestro  = {1752, 1757, 1758, 1759, 1760, 8621, 11293, 11294},
  eviscerar  = {2098, 6760, 6761, 6762, 8623, 8624, 11299, 11300},
  picadillo  = {5171, 6774},
  shank      = {1329283, 1329549},
  ruptura    = {1943, 8639, 8640, 11273, 11274, 11275},
  punalada   = {53, 2589, 2590, 2591, 8721, 11279, 11280, 11281},
  patada     = {1766, 1767, 1768, 1769},
  gubia      = {1776, 1777, 8629, 11285, 11286},
  esfumarse  = {1856, 1857},
  evasion    = {5277},
  sprint     = {2983, 8696, 11305},
  emboscada  = {8676, 8724, 8725, 11267, 11268, 11269},
  garrote    = {703, 8631, 8632, 8633, 11289, 11290},
  golpebajo  = {1833},
  rinones    = {408, 8643},
  aporrear   = {6770, 2070, 11297},
  distraer   = {1725},
  robar      = {921},
  amago      = {1966, 6768, 8637, 11303},
  exponer    = {8647, 8649, 8650, 11197, 11198},
  ganzua     = {1804},
  trampas    = {2836},
}

-- Ataque a distancia: hechizo -> subclase de arma (2=arcos, 3=armas de fuego, 16=arrojadizas, 18=ballestas)
local DISTANCIA = { {2764, 16}, {2480, 2}, {7918, 3}, {7919, 18} }

local function Name(id)
  if C_Spell and C_Spell.GetSpellInfo then
    local i = C_Spell.GetSpellInfo(id); return i and i.name
  end
  return GetSpellInfo and (GetSpellInfo(id))
end

local function Known(id)
  return (IsPlayerSpell and IsPlayerSpell(id)) or (IsSpellKnown and IsSpellKnown(id))
end

local function Best(key)
  local list = S[key]
  for i = #list, 1, -1 do if Known(list[i]) then return list[i] end end
end

local function N(key) return Name(S[key][1]) or key end

local function Pickup(id)
  if C_Spell and C_Spell.PickupSpell then C_Spell.PickupSpell(id) else PickupSpell(id) end
end

-- Macros: cuerpo generado con los nombres en el idioma del cliente
local MACROS = {
  ["N-Golpe"]     = { need = "siniestro", body = function() return "#showtooltip\n/startattack\n/cast " .. N("siniestro") end },
  ["N-Gubia"]     = { need = "gubia",     body = function() return "#showtooltip\n/stopattack\n/cast " .. N("gubia") end },
  ["N-Esfumarse"] = { need = "esfumarse", body = function() return "#showtooltip\n/stopattack\n/cast " .. N("esfumarse") end },
  ["N-Aporrear"]  = { need = "aporrear",  body = function() return "#showtooltip " .. N("aporrear") .. "\n/cast [@mouseover,harm,nodead][harm,nodead] " .. N("aporrear") end },
  ["N-Robar+Emb"] = { need = "emboscada", body = function() return "#showtooltip " .. N("emboscada") .. "\n/cast " .. N("robar") .. "\n/cast " .. N("emboscada") .. "\n/startattack" end },
  ["N-Venda"]    = { always = true, body = function()
      local b = "#showtooltip"
      for _, id in ipairs({6451, 6450, 3531, 3530, 2581, 1251}) do b = b .. "\n/use [@player] item:" .. id end
      return b end },
  ["N-Pocion"]    = { always = true, body = function()
      local b = "#showtooltip"
      for _, id in ipairs({3928, 1710, 929, 858, 118}) do b = b .. "\n/use item:" .. id end
      return b end },
  ["N-Distancia"] = { always = true, body = function()
      local parts = {}
      for _, d in ipairs(DISTANCIA) do
        local id, sub = d[1], d[2]
        local nm = Known(id) and Name(id)
        if nm then
          local f = (C_Item and C_Item.GetItemSubClassInfo) or GetItemSubClassInfo
          local tipo = f and f(2, sub)
          parts[#parts + 1] = (tipo and ("[equipped:" .. tipo .. "] ") or "") .. nm
        end
      end
      if #parts == 0 then return nil end
      return "#showtooltip\n/cast " .. table.concat(parts, "; ") .. "\n/startattack"
    end },
  ["N-Bajo"]      = { need = "golpebajo", body = function() return "#showtooltip " .. N("golpebajo") .. "\n/cast " .. N("robar") .. "\n/cast " .. N("golpebajo") .. "\n/startattack" end },
}

-- Botón del Naga -> qué va. "m:" = macro, resto = hechizo. Varias opciones = la primera que conozcas.
local NORMAL = {
  [1]="m:N-Golpe", [2]="eviscerar", [3]="picadillo",
  [4]="shank",     [5]="ruptura",   [6]="punalada",
  [7]="patada",    [8]="m:N-Gubia", [9]="amago",
  [10]="exponer",  [11]="rinones",  [12]="m:N-Distancia",
}
local SIGILO = {
  [1]="m:N-Robar+Emb", [2]="garrote",   [3]="m:N-Bajo",
  [4]="m:N-Aporrear",  [5]="distraer",  [6]="robar",
  [7]="patada",        [8]="m:N-Gubia", [9]="amago",
  [10]="exponer",      [11]="rinones",  [12]="distraer",
}
-- Capa SHIFT (barra 5 de Bartender, huecos 49-60), a la izquierda
local SHIFT = {
  [1]="sigilo",  [2]="m:N-Esfumarse", [3]="evasion",
  [4]="sprint",  [5]="m:N-Aporrear",  [6]="distraer",
  [7]="trampas", [8]="ganzua",
}
-- Capa ALT (barra 6 de Bartender, huecos 61-72), a la derecha
local ALT = {
  [1]="m:N-Venda", [2]="m:N-Pocion", [3]="i:6948",
}

-- Teclas del Naga con teclado espanol: 1..0 ' y el signo de exclamacion invertido
local KEYS = {"1","2","3","4","5","6","7","8","9","0","'","\194\161"}

local function EnsureMacro(mname)
  local def = MACROS[mname]
  if not def.always and not Best(def.need) then return nil end
  local body = def.body()
  if not body then return nil end
  local idx = GetMacroIndexByName(mname)
  if idx and idx > 0 then
    EditMacro(idx, mname, "INV_MISC_QUESTIONMARK", body)
  else
    idx = CreateMacro(mname, "INV_MISC_QUESTIONMARK", body, true)
  end
  return (idx and idx > 0) and idx or nil
end

local function Place(slot, what, missing)
  ClearCursor()
  if what:sub(1, 2) == "i:" then
    local item = tonumber(what:sub(3))
    if (C_Item and C_Item.GetItemCount and C_Item.GetItemCount(item) or GetItemCount(item)) == 0 then return end
    if C_Item and C_Item.PickupItem then C_Item.PickupItem(item) else PickupItem(item) end
  elseif what:sub(1, 2) == "m:" then
    local idx = EnsureMacro(what:sub(3))
    if not idx then missing[#missing + 1] = what:sub(3); return end
    PickupMacro(idx)
  else
    local id = Best(what)
    if not id then missing[#missing + 1] = N(what); return end
    Pickup(id)
  end
  if GetCursorInfo() then PlaceAction(slot) end
  ClearCursor()
end

local function Run()
  if InCombatLockdown() then print("|cffffcc00Muster:|r sal de combate primero."); return end
  local missing = {}
  for btn = 1, 12 do PickupAction(btn); ClearCursor(); PickupAction(72 + btn); ClearCursor() end
  for btn, what in pairs(NORMAL) do Place(btn, what, missing) end
  for btn, what in pairs(SIGILO) do Place(72 + btn, what, missing) end
  for btn = 1, 12 do PickupAction(48 + btn); ClearCursor(); PickupAction(60 + btn); ClearCursor() end
  for btn, what in pairs(SHIFT) do Place(48 + btn, what, missing) end
  for btn, what in pairs(ALT) do Place(60 + btn, what, missing) end
  local function Bind(k, i)
    SetBinding(k, "ACTIONBUTTON" .. i)
    SetBinding("SHIFT-" .. k, "MULTIACTIONBAR2BUTTON" .. i)
    SetBinding("ALT-" .. k, "MULTIACTIONBAR1BUTTON" .. i)
  end
  for i, k in ipairs(KEYS) do Bind(k, i) end
  -- El Naga (Synapse) manda - y = en los botones 11 y 12
  Bind("-", 11); Bind("=", 12)
  -- En Forever SaveBindings/GetCurrentBindingsSet pueden no existir o estar en C_KeyBindings
  local KB = C_KeyBindings or {}
  local getSet = GetCurrentBindingsSet or KB.GetCurrentBindingsSet
  local save = SaveBindings or KB.SaveBindings
  local set = (getSet and getSet()) or 1
  if save then save(set) end
  ClearCursor()
  local seen, list = {}, {}
  for _, m in ipairs(missing) do if not seen[m] then seen[m] = true; list[#list + 1] = m end end
  print("|cffffcc00Muster:|r barras y teclas colocadas: centro normal/sigilo, izquierda Shift, derecha Alt.")
  if #list > 0 then
    print("|cffffcc00Muster:|r aun no conoces: " .. table.concat(list, ", ") .. ". Entrena y vuelve a escribir /muster.")
  end
end

-- /muster ui: coloca las barras de Bartender desde dentro del juego
local function SetPos(bar, point, x, y, scale)
  if not (bar and bar.config and bar.config.position and bar.LoadPosition) then return false end
  local p = bar.config.position
  p.point, p.x, p.y = point, x, y
  if scale then p.scale = scale end
  bar:LoadPosition()
  return true
end

local function UI()
  if InCombatLockdown() then print("|cffffcc00Muster:|r sal de combate primero."); return end
  local BT = _G.Bartender4
  if not BT then print("|cffffcc00Muster:|r no encuentro Bartender4."); return end
  local ok = 0
  local AB = BT:GetModule("ActionBars", true)
  if AB and AB.actionbars then
    if SetPos(AB.actionbars[1], "BOTTOM", -71, 215) then ok = ok + 1 end
    if SetPos(AB.actionbars[5], "BOTTOM", -262, 215) then ok = ok + 1 end
    if SetPos(AB.actionbars[6], "BOTTOM", 120, 215) then ok = ok + 1 end
  end
  local SB = BT:GetModule("StatusTrackingBar", true)
  if SB and SetPos(SB.bar, "BOTTOM", -596, 18) then ok = ok + 1 end
  local BB = BT:GetModule("BagBar", true)
  if BB and SetPos(BB.bar, "BOTTOMRIGHT", -235, 40, 0.7) then ok = ok + 1 end
  print("|cffffcc00Muster:|r barras recolocadas (" .. ok .. "/5).")
end

-- Pantalla de la Deck (1280x800, 16:10): la UI mide menos de ancho que en casa.
-- Todas las barras de Bartender que se usan, con un nombre legible
local function AllBars()
  local BT, list = _G.Bartender4, {}
  if not BT then return list end
  local AB = BT:GetModule("ActionBars", true)
  if AB and AB.actionbars then
    for i, bar in pairs(AB.actionbars) do list[#list + 1] = { "Barra " .. i, bar } end
  end
  for name, mod in BT:IterateModules() do
    if mod.bar then list[#list + 1] = { name, mod.bar } end
  end
  return list
end

-- Cuanto se sale un marco de la pantalla (en unidades de UIParent). 0 = cabe
local function Overflow(f)
  if not (f and f.IsShown and f:IsShown() and f:GetLeft()) then return nil end
  local k = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
  local W, H = UIParent:GetWidth(), UIParent:GetHeight()
  local l, r, b, t = f:GetLeft() * k, f:GetRight() * k, f:GetBottom() * k, f:GetTop() * k
  local dx = (l < 0 and -l) or (r > W and W - r) or 0
  local dy = (b < 0 and -b) or (t > H and H - t) or 0
  return dx, dy
end

-- Mete dentro de la pantalla las barras de Bartender que se salgan
local function Clamp()
  local moved = {}
  for _, e in ipairs(AllBars()) do
    local bar = e[2]
    local dx, dy = Overflow(bar)
    if dx and (dx ~= 0 or dy ~= 0) and bar.config and bar.config.position then
      local p = bar.config.position
      p.x, p.y = p.x + dx + (dx > 0 and 4 or dx < 0 and -4 or 0), p.y + dy + (dy > 0 and 4 or dy < 0 and -4 or 0)
      bar:LoadPosition()
      moved[#moved + 1] = e[1]
    end
  end
  return moved
end

-- /muster ui deck: las mismas barras que en casa y, despues, lo que se salga se mete dentro
local function UIDeck()
  UI()
  local BT = _G.Bartender4
  local SB = BT and BT:GetModule("StatusTrackingBar", true)
  -- La barra de experiencia va centrada abajo, bajo el bloque del Naga
  if SB then SetPos(SB.bar, "BOTTOM", 0, 18) end
  local moved = Clamp()
  print("|cffffcc00Muster:|r perfil Deck aplicado" .. (#moved > 0 and (". Recolocadas: " .. table.concat(moved, ", ")) or "") .. ". En casa vuelve con /muster ui.")
end

-- /muster check: dice que se sale de la pantalla (barras y marcos de Blizzard/addons)
local CHECK_FRAMES = { "PlayerFrame", "TargetFrame", "FocusFrame", "MinimapCluster", "ChatFrame1",
  "ObjectiveTrackerFrame", "QuestWatchFrame", "BuffFrame", "CastingBarFrame", "PlayerCastingBarFrame",
  "MicroMenuContainer", "BagsBar", "MainStatusTrackingBarContainer", "Questie_BaseFrame", "RXPFrame",
  "TomTomCrazyArrow" }

local function Check()
  local W, H = UIParent:GetWidth(), UIParent:GetHeight()
  print(("|cffffcc00Muster:|r pantalla %dx%d px, UI %.0fx%.0f, escala %.2f"):format(
    GetPhysicalScreenSize and select(1, GetPhysicalScreenSize()) or 0, GetPhysicalScreenSize and select(2, GetPhysicalScreenSize()) or 0,
    W, H, UIParent:GetEffectiveScale()))
  local bad = 0
  local function test(name, f)
    local dx, dy = Overflow(f)
    if dx and (dx ~= 0 or dy ~= 0) then
      bad = bad + 1
      print(("  |cffff4444se sale:|r %s (%.0f horizontal, %.0f vertical)"):format(name, math.abs(dx), math.abs(dy)))
    end
  end
  for _, e in ipairs(AllBars()) do test(e[1], e[2]) end
  for _, n in ipairs(CHECK_FRAMES) do test(n, _G[n]) end
  print("|cffffcc00Muster:|r " .. (bad == 0 and "todo cabe en pantalla." or (bad .. " marco(s) fuera. Prueba /muster ui deck.")))
end

-- /muster mando: botones del mando de la Deck -> las mismas barras que el Naga.
-- LT y RT hacen de Shift y Alt de verdad (CVars de WoW), asi SHIFT-/ALT- llevan a las barras 5 y 6.
-- Los botones traseros L4 R4 L5 R5 los manda Steam Input como teclas 9 0 - =, que ya asigna /muster.
local PAD_SLOTS = {
  PAD3 = 1, PAD4 = 2, PAD2 = 3, PADRSHOULDER = 4,          -- X Y B RB
  PADDUP = 5, PADDRIGHT = 6, PADDDOWN = 7, PADDLEFT = 8,   -- cruceta
}
local PAD_ACTIONS = {
  { "PAD1", "JUMP" },                                  -- A: saltar
  { "PADLSHOULDER", "TARGETNEARESTENEMY" },            -- LB: siguiente enemigo
  { "PADLSTICK", "INTERACTTARGET", "INTERACTMOUSEOVER" }, -- L3: interactuar con el objetivo
  { "PADRSTICK", "TOGGLEAUTORUN" },                    -- R3: correr automatico
  { "PADFORWARD", "TOGGLEGAMEMENU" },                  -- Start: menu
  { "PADBACK", "TOGGLEWORLDMAP" },                     -- Select: mapa
  { "ALT-PADBACK", "OPENALLBAGS" },                    -- RT + Select: bolsas
}

local function Mando()
  if InCombatLockdown() then print("|cffffcc00Muster:|r sal de combate primero."); return end
  for k, v in pairs({ GamePadEnable = "1", GamePadEmulateShift = "PADLTRIGGER",
                      GamePadEmulateAlt = "PADRTRIGGER", GamePadEmulateCtrl = "none",
                      GamePadCursorAutoEnable = "0" }) do
    pcall(SetCVar, k, v)
  end
  for key, i in pairs(PAD_SLOTS) do
    SetBinding(key, "ACTIONBUTTON" .. i)
    SetBinding("SHIFT-" .. key, "MULTIACTIONBAR2BUTTON" .. i)
    SetBinding("ALT-" .. key, "MULTIACTIONBAR1BUTTON" .. i)
  end
  local failed = {}
  for _, a in ipairs(PAD_ACTIONS) do
    local ok = SetBinding(a[1], a[2])
    if not ok and a[3] then ok = SetBinding(a[1], a[3]) end
    if not ok then failed[#failed + 1] = a[1] .. "=" .. a[2] end
  end
  local KB = C_KeyBindings or {}
  local getSet = GetCurrentBindingsSet or KB.GetCurrentBindingsSet
  local save = SaveBindings or KB.SaveBindings
  if save then save((getSet and getSet()) or 1) end
  print("|cffffcc00Muster:|r mando listo. LT = capa Shift (izquierda), RT = capa Alt (derecha), L3 interactuar, R3 correr.")
  if #failed > 0 then print("|cffff4444Muster:|r no se pudo asignar: " .. table.concat(failed, ", ")) end
end

SLASH_MUSTER1 = "/muster"
SLASH_MUSTER2 = "/mu"
SLASH_MUSTER3 = "/naga" -- nombre antiguo, se mantiene por costumbre
SlashCmdList.MUSTER = function(msg)
  msg = (msg or ""):lower():gsub("%s+", "")
  -- Si algo falla, se avisa en el chat en vez de cortar el comando (eso dejaba el texto sin borrar)
  local fn = (msg == "ui") and UI or (msg == "uideck") and UIDeck or (msg == "check") and Check or (msg == "mando") and Mando or Run
  -- Se ejecuta un instante despues, cuando el chat ya se ha cerrado y limpiado
  local function Go()
    local ok, err = pcall(fn)
    ClearCursor()
    if not ok then print("|cffff4444Muster error:|r " .. tostring(err)) end
  end
  if C_Timer and C_Timer.After then C_Timer.After(0.1, Go) else Go() end
end
