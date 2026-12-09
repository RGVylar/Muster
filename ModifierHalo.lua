-- Visual feedback for the Naga's Shift and Alt action-bar layers.
-- The halo is anchored to Bartender4 bars 5 and 6; it never changes bindings or actions.
local Muster = _G.Muster

local BLUE = { 0.25, 0.70, 1.00 }
local PURPLE = { 0.76, 0.43, 1.00 }
local PADDING = 7

local function MakeHalo(name, color)
  local f = CreateFrame("Frame", name, UIParent)
  f:SetFrameStrata("HIGH")
  f:SetFrameLevel(1000)
  f:SetClampedToScreen(true)
  f:Hide()

  local function Edge(layer, thickness, alpha)
    local edges = {}
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
      local t = f:CreateTexture(nil, "OVERLAY")
      t:SetColorTexture(color[1], color[2], color[3], alpha)
      if side == "TOP" then
        t:SetPoint("TOPLEFT", f, "TOPLEFT")
        t:SetPoint("TOPRIGHT", f, "TOPRIGHT")
        t:SetHeight(thickness)
      elseif side == "BOTTOM" then
        t:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT")
        t:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT")
        t:SetHeight(thickness)
      elseif side == "LEFT" then
        t:SetPoint("TOPLEFT", f, "TOPLEFT")
        t:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT")
        t:SetWidth(thickness)
      else
        t:SetPoint("TOPRIGHT", f, "TOPRIGHT")
        t:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT")
        t:SetWidth(thickness)
      end
      edges[#edges + 1] = t
    end
    return edges
  end

  -- A soft outer glow with a crisp, bright line on top.
  f.glow = Edge("glow", 8, 0.24)
  f.line = Edge("line", 2, 0.95)
  return f
end

local shiftHalo = MakeHalo("MusterShiftHalo", BLUE)
local altHalo = MakeHalo("MusterAltHalo", PURPLE)

local function CurrentLayout()
  local db = MusterDB
  if not db then return nil end
  local key = Muster.CharKey and Muster.CharKey()
  return (key and db.charLayout and db.charLayout[key]) or db.lastLayout
end

local function GetActionBar(index)
  local bartender = _G.Bartender4
  local module = bartender and bartender.GetModule and bartender:GetModule("ActionBars", true)
  return module and module.actionbars and module.actionbars[index]
end

local function AnchorHalo(halo, bar)
  local buttons = bar and bar.buttons
  local first, last = buttons and buttons[1], buttons and buttons[12]
  if not (first and last and first.GetObjectType and last.GetObjectType) then
    halo:Hide()
    return false
  end

  halo:ClearAllPoints()
  halo:SetPoint("TOPLEFT", first, "TOPLEFT", -PADDING, PADDING)
  halo:SetPoint("BOTTOMRIGHT", last, "BOTTOMRIGHT", PADDING, -PADDING)
  return true
end

local shiftReady, altReady = false, false

local function BindBars()
  if InCombatLockdown and InCombatLockdown() then return end
  shiftReady = AnchorHalo(shiftHalo, GetActionBar(5))
  altReady = AnchorHalo(altHalo, GetActionBar(6))
end

local function Update()
  local layout = CurrentLayout()
  -- These two separate layers are visible in Muster's home and keyboard layouts.
  -- On Deck/gamepad layouts the main bar pages instead, and bars 5/6 are hidden.
  local supported = layout == "home" or layout == "keyboard"
  local shiftBar, altBar = GetActionBar(5), GetActionBar(6)
  local shiftVisible = supported and shiftReady and shiftBar and shiftBar:IsShown()
  local altVisible = supported and altReady and altBar and altBar:IsShown()

  if shiftVisible and IsShiftKeyDown() then shiftHalo:Show() else shiftHalo:Hide() end
  if altVisible and IsAltKeyDown() then altHalo:Show() else altHalo:Hide() end
end

local function Refresh()
  if not shiftReady or not altReady then BindBars() end
  Update()
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("MODIFIER_STATE_CHANGED")
events:RegisterEvent("DISPLAY_SIZE_CHANGED")
events:RegisterEvent("UI_SCALE_CHANGED")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(_, event, addon)
  if event == "ADDON_LOADED" and addon ~= "Bartender4" and addon ~= "Muster" then return end
  if event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_ENTERING_WORLD"
    or event == "DISPLAY_SIZE_CHANGED" or event == "UI_SCALE_CHANGED"
    or event == "ADDON_LOADED" then
    local function delayed()
      BindBars()
      Update()
    end
    if C_Timer and C_Timer.After then C_Timer.After(0.5, delayed) else delayed() end
  else
    Update()
  end
end)

-- Keep the indicator in sync when /muster ui changes between home, keyboard and Deck layouts.
if hooksecurefunc and Muster.ApplyLayout then
  hooksecurefunc(Muster, "ApplyLayout", function()
    local function delayed()
      BindBars()
      Update()
    end
    if C_Timer and C_Timer.After then C_Timer.After(0.1, delayed) else delayed() end
  end)
end

-- Bartender can finish creating its buttons just after PLAYER_ENTERING_WORLD.
if C_Timer and C_Timer.After then
  C_Timer.After(2, Refresh)
  C_Timer.After(5, Refresh)
end
