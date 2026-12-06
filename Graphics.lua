-- Graphics presets per device: /muster graficos deck | tv | antes
-- Graphics settings live in each computer's own Config.wtf, so a preset applied on the Steam Deck
-- never changes the PC. Before the first change Muster keeps the old values, and "antes" (before)
-- puts them back.
local Muster = _G.Muster
local L = Muster.L

-- Cheaper settings for the Steam Deck: the costly effects off, distance and detail a step down.
local HANDHELD = {
  graphicsShadowQuality = "1",
  graphicsSSAO = "0",
  graphicsDepthEffects = "0",
  graphicsComputeEffects = "0",
  graphicsEnvironmentDetail = "3",
  graphicsGroundClutter = "2",
  graphicsViewDistance = "3",
  graphicsLiquidDetail = "1",
  graphicsParticleDensity = "2",
  sunShafts = "0",
  volumeFogLevel = "0",
  vsync = "0",
  maxFPS = "60",
  renderScale = "1",
}

local function With(base, changes)
  local t = {}
  for k, v in pairs(base) do t[k] = v end
  for k, v in pairs(changes) do t[k] = v end
  return t
end

Muster.GRAPHICS = {
  deck = HANDHELD,                                -- Deck screen, 1280x800
  tv = With(HANDHELD, { renderScale = "0.77" }),  -- Deck docked to a 1080p screen: the 3D at 77 %, the UI sharp
}

local function GetCV(name)
  if C_CVar and C_CVar.GetCVar then return C_CVar.GetCVar(name) end
  return GetCVar(name)
end

local function SetCV(name, value)
  if C_CVar and C_CVar.SetCVar then return pcall(C_CVar.SetCVar, name, value) end
  return pcall(SetCVar, name, value)
end

function Muster.ApplyGraphics(name)
  local db = Muster.DB()
  if name == "antes" or name == "before" or name == "restore" then
    if not db.graphicsBefore then Muster.Print(L.GFX_NONE); return end
    for k, v in pairs(db.graphicsBefore) do SetCV(k, v) end
    db.graphicsBefore, db.graphics = nil, nil
    Muster.Print(L.GFX_RESTORED)
    return
  end
  local preset = Muster.GRAPHICS[name]
  if not preset then
    local names = {}
    for k in pairs(Muster.GRAPHICS) do names[#names + 1] = k end
    table.sort(names)
    Muster.Print(L.UNKNOWN:format(L.KIND_GRAPHICS, tostring(name), table.concat(names, ", ") .. ", antes"))
    return
  end
  -- Keep the values from before the first preset, once
  if not db.graphicsBefore then
    db.graphicsBefore = {}
    for k in pairs(Muster.GRAPHICS.tv) do db.graphicsBefore[k] = GetCV(k) end
  end
  local failed = {}
  for k, v in pairs(preset) do
    local ok = SetCV(k, v)
    if not ok then failed[#failed + 1] = k end
  end
  db.graphics = name
  Muster.Print(L.GFX_DONE:format(name))
  if #failed > 0 then Muster.Error(L.BIND_FAILED:format(table.concat(failed, ", "))) end
end
