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

local function Update()
  local layout = CurrentLayout()
  -- These two separate layers are visible in Muster's home and keyboard layouts.
  -- On Deck/gamepad layouts the main bar pages instead, and bars 5/6 are hidden.
  local supported = layout == "home" or layout == "keyboard"
  local shiftBar, altBar = GetActionBar(5), GetActionBar(6)
  local shiftVisible = supported and shiftReady and shiftBar and shiftBar:IsShown()
  local altVisible = supported and altReady and altBar and altBar:IsShown()

  for i = 1, 12 do
    if shiftVisible and IsShiftKeyDown() then shiftHighlights[i]:Show() else shiftHighlights[i]:Hide() end
    if altVisible and IsAltKeyDown() then altHighlights[i]:Show() else altHighlights[i]:Hide() end
  end
