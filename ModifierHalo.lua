-- Visual feedback for the Naga's Shift and Alt action-bar layers.
-- The halo is anchored to Bartender4 bars 5 and 6; it never changes bindings or actions.
local Muster = _G.Muster

-- Per-button modifier feedback for the Naga's Shift and Alt action-bar layers.
-- The overlays are separate UIParent frames, so we never alter protected action buttons.
local SHIFT_TINT = { 1.00, 0.78, 0.22 } -- warm gold, similar to the pressed-button highlight
local ALT_TINT = { 0.55, 0.72, 1.00 }   -- cool blue, clearly distinct from Shift
local HIGHLIGHT_TEXTURE = "Interface\\\\Buttons\\\\ButtonHilight-Square"

local function CreateButtonHighlights(prefix, tint)
  local highlights = {}
  for i = 1, 12 do
    local frame = CreateFrame("Frame", "Muster" .. prefix .. "Highlight" .. i, UIParent)
    frame:SetFrameStrata("HIGH")
    frame:SetFrameLevel(1000)
    frame:Hide()

    local texture = frame:CreateTexture(nil, "OVERLAY")
    texture:SetAllPoints(frame)
    texture:SetTexture(HIGHLIGHT_TEXTURE)
    texture:SetBlendMode("ADD")
    texture:SetVertexColor(tint[1], tint[2], tint[3], 1)
    texture:SetAlpha(0.9)
    highlights[i] = frame
  end
  return highlights
end

local shiftHighlights = CreateButtonHighlights("Shift", SHIFT_TINT)
local altHighlights = CreateButtonHighlights("Alt", ALT_TINT)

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

local function AnchorHighlights(highlights, bar)
  local buttons = bar and bar.buttons
  if not buttons then
    for i = 1, 12 do highlights[i]:Hide() end
    return false
  end

  local ready = true
  for i = 1, 12 do
    local button = buttons[i]
    local frame = highlights[i]
    if button and button.GetObjectType then
      frame:ClearAllPoints()
      frame:SetPoint("TOPLEFT", button, "TOPLEFT", -2, 2)
      frame:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 2, -2)
    else
      frame:Hide()
      ready = false
    end
  end
  return ready
end

local shiftReady, altReady = false, false

local function BindBars()
  if InCombatLockdown and InCombatLockdown() then return end
  shiftReady = AnchorHighlights(shiftHighlights, GetActionBar(5))
  altReady = AnchorHighlights(altHighlights, GetActionBar(6))
end

local function ButtonHasAction(button)
  if not button then return false end

  -- Bartender4 exposes the action slot on its action buttons. Read the
  -- secure attribute first, then the regular field used by some versions.
  local action = button.GetAttribute and button:GetAttribute("action")
  if not action then action = button.action end
  if type(action) ~= "number" then return false end

  -- HasAction is the most direct check; GetActionInfo is a compatible fallback.
  if HasAction then return HasAction(action) end
  if GetActionInfo then return GetActionInfo(action) ~= nil end
  return false
end

local function Update()
  local layout = CurrentLayout()
  -- These two separate layers are visible in Muster's home and keyboard layouts.
  -- On Deck/gamepad layouts the main bar pages instead, and bars 5/6 are hidden.
  local enabled = not (MusterDB and MusterDB.modifierHighlights == false)
  local supported = enabled and (layout == "home" or layout == "keyboard")
  local shiftBar, altBar = GetActionBar(5), GetActionBar(6)
  local shiftVisible = supported and shiftReady and shiftBar and shiftBar:IsShown()
  local altVisible = supported and altReady and altBar and altBar:IsShown()

  for i = 1, 12 do
    local shiftButton = shiftBar and shiftBar.buttons and shiftBar.buttons[i]
    local altButton = altBar and altBar.buttons and altBar.buttons[i]
    local shiftOccupied = ButtonHasAction(shiftButton)
    local altOccupied = ButtonHasAction(altButton)

    if shiftVisible and shiftOccupied and IsShiftKeyDown() then
      shiftHighlights[i]:Show()
    else
      shiftHighlights[i]:Hide()
    end

    if altVisible and altOccupied and IsAltKeyDown() then
      altHighlights[i]:Show()
    else
      altHighlights[i]:Hide()
    end
  end

end

local function Refresh()
  if not shiftReady or not altReady then BindBars() end
  Update()
end

-- Called by the options checkbox so changes take effect immediately.
Muster.RefreshModifierHighlights = Update

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("MODIFIER_STATE_CHANGED")
events:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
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
  elseif event == "ACTIONBAR_SLOT_CHANGED" then
    -- A spell/item was added, removed, or moved: refresh occupied-button state.
    Update()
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
