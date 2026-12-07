-- Graphics presets per device: /muster graficos deck | tv | max | antes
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

-- Everything as high as it goes, for a strong PC: the menu sliders at the top, for the open world
-- and for raids, plus the console settings people use to see more grass, objects and detail
-- further away than the menu allows. Opening System > Graphics and pressing Okay can lower some
-- of the console ones again; /muster graficos max puts them back.
local MAX = {
  -- Menu: overall quality and every slider at the top
  graphicsQuality = "10",
  RAIDgraphicsQuality = "10",
  graphicsViewDistance = "10",
  graphicsEnvironmentDetail = "10",
  graphicsGroundClutter = "10",
  graphicsShadowQuality = "5",
  graphicsLiquidDetail = "3",
  graphicsParticleDensity = "5",
  graphicsSSAO = "4",
  graphicsDepthEffects = "3",
  graphicsComputeEffects = "4",
  graphicsOutlineMode = "2",
  graphicsTextureResolution = "2",
  graphicsSpellDensity = "5",
  graphicsProjectedTextures = "1",
  raidGraphicsViewDistance = "10",
  raidGraphicsEnvironmentDetail = "10",
  raidGraphicsGroundClutter = "10",
  raidGraphicsShadowQuality = "5",
  raidGraphicsLiquidDetail = "3",
  raidGraphicsParticleDensity = "5",
  raidGraphicsSSAO = "4",
  raidGraphicsDepthEffects = "3",
  raidGraphicsComputeEffects = "4",
  raidGraphicsOutlineMode = "2",
  raidGraphicsTextureResolution = "2",
  raidGraphicsSpellDensity = "5",
  raidGraphicsProjectedTextures = "1",
  -- Console: more and denser grass, further away
  groundEffectDensity = "256",
  groundEffectDist = "450",
  groundEffectFade = "500",
  RAIDgroundEffectDensity = "256",
  RAIDgroundEffectDist = "450",
  -- Console: draw distance and objects that stay detailed further away
  farclip = "10000",
  horizonClip = "10000",
  RAIDfarclip = "10000",
  RAIDhorizonClip = "10000",
  lodObjectCullSize = "0",
  lodObjectMinSize = "0",
  lodObjectFadeScale = "200",
  doodadLodScale = "200",
  terrainLodDist = "1000",
  wmoLodDist = "1000",
  RAIDlodObjectCullSize = "0",
  RAIDterrainLodDist = "1000",
  RAIDwmoLodDist = "1000",
  -- Console: sharper textures at an angle, sharper shadows, more particles and weather
  textureFilteringMode = "5",
  shadowTextureSize = "4096",
  RAIDshadowTextureSize = "4096",
  particleDensity = "100",
  RAIDparticleDensity = "100",
  weatherDensity = "3",
  RAIDweatherDensity = "3",
  -- Full resolution; frames up to a 240 Hz screen (vsync off: use G-Sync or FreeSync)
  renderScale = "1",
  vsync = "0",
  useMaxFPS = "1",
  maxFPS = "237",
}

Muster.GRAPHICS = {
  deck = HANDHELD,                                -- Deck screen, 1280x800
  tv = With(HANDHELD, { renderScale = "0.77" }),  -- Deck docked to a 1080p screen: the 3D at 77 %, the UI sharp
  max = MAX,                                      -- strong PC: everything at the top
}
Muster.GRAPHICS.ultra = MAX
Muster.GRAPHICS.pc = MAX

-- Order matters: the overall quality first (it moves every slider), then the sliders (they move
-- the console settings under them), then the console settings, so nothing undoes what came after.
local function Rank(name)
  if name == "graphicsQuality" or name == "RAIDgraphicsQuality" then return 1 end
  if name:find("^graphics") or name:find("^raidGraphics") then return 2 end
  return 3
end

local function Ordered(preset)
  local keys = {}
  for k in pairs(preset) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b)
    local ra, rb = Rank(a), Rank(b)
    if ra ~= rb then return ra < rb end
    return a < b
  end)
  return keys
end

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
    for _, k in ipairs(Ordered(db.graphicsBefore)) do SetCV(k, db.graphicsBefore[k]) end
    db.graphicsBefore, db.graphics = nil, nil
    Muster.Print(L.GFX_RESTORED)
    return
  end
  local preset = Muster.GRAPHICS[name]
  if not preset then
    local names = {}
    for k, v in pairs(Muster.GRAPHICS) do if v ~= MAX or k == "max" then names[#names + 1] = k end end
    table.sort(names)
    Muster.Print(L.UNKNOWN:format(L.KIND_GRAPHICS, tostring(name), table.concat(names, ", ") .. ", antes"))
    return
  end
  -- Keep the values from before the first preset, once per setting: a setting no preset has
  -- touched yet still holds its own value, so it can be added later
  db.graphicsBefore = db.graphicsBefore or {}
  for _, p in pairs(Muster.GRAPHICS) do
    for k in pairs(p) do
      if db.graphicsBefore[k] == nil then db.graphicsBefore[k] = GetCV(k) end
    end
  end
  local failed = {}
  for _, k in ipairs(Ordered(preset)) do
    local ok = SetCV(k, preset[k])
    if not ok then failed[#failed + 1] = k end
  end
  db.graphics = name
  Muster.Print(L.GFX_DONE:format(name))
  if #failed > 0 then Muster.Error(L.BIND_FAILED:format(table.concat(failed, ", "))) end
end
