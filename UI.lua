-- Muster UI: a minimap button (left click: options, right click: quick menu), a small menu and a panel in Options > AddOns.
-- Every button just runs a /muster command, so the UI and the commands always do the same thing.
local Muster = _G.Muster
local L = Muster.L

-- What the menu and the panel offer, in order. cmd is what you would type after /muster.
local ACTIONS = {
  { text = "UI_PLACE",   cmd = "" },
  { text = "UI_HOME",    cmd = "ui home" },
  { text = "UI_DECK",    cmd = "ui deck" },
  { text = "UI_CHECK",   cmd = "check" },
  { text = "UI_GAMEPAD", cmd = "mando" },
  { text = "UI_GAMEPAD_OFF", cmd = "mando off" },
  { text = "UI_NAGA",    cmd = "keys naga" },
  { text = "UI_LIST",    cmd = "list" },
}

local function Run(cmd) SlashCmdList.MUSTER(cmd) end

local function DB()
  MusterDB = MusterDB or {}
  MusterDB.minimap = MusterDB.minimap or { angle = 200, hide = false }
  return MusterDB
end

local BACKDROP = BackdropTemplateMixin and "BackdropTemplate" or nil

local function StatusText()
  local name, token = UnitClass("player")
  local profile = token and Muster.classes[token]
  local pad = GetCVar and GetCVar("GamePadEnable") == "1"
  return L.UI_STATUS:format(name or "?", profile and L.UI_PROFILE_OK or L.UI_PROFILE_NO,
    _G.Bartender4 and L.UI_YES or L.UI_NO, pad and L.UI_YES or L.UI_NO)
end

---------------------------------------------------------------------------
-- Panel in Options > AddOns
---------------------------------------------------------------------------
local panel = CreateFrame("Frame")
panel.name = "Muster"
local category

do
  local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText("Muster")

  local sub = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
  sub:SetPoint("RIGHT", panel, "RIGHT", -16, 0)
  sub:SetJustifyH("LEFT")
  sub:SetText(L.UI_SUBTITLE)

  local status = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  status:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -12)
  status:SetPoint("RIGHT", panel, "RIGHT", -16, 0)
  status:SetJustifyH("LEFT")
  panel.status = status

  local prev
  for i, a in ipairs(ACTIONS) do
    local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    b:SetSize(300, 24)
    if prev then b:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -6)
    else b:SetPoint("TOPLEFT", status, "BOTTOMLEFT", 0, -16) end
    b:SetText(L[a.text])
    local cmd = a.cmd
    b:SetScript("OnClick", function()
      Run(cmd)
      C_Timer.After(0.3, function() status:SetText(StatusText()) end)
    end)
    local hint = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    hint:SetPoint("LEFT", b, "RIGHT", 10, 0)
    hint:SetText("/muster " .. cmd)
    prev = b
  end

  local hide = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
  hide:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", -2, -16)
  local label = hide.Text or hide.text
  if type(label) ~= "table" then
    label = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("LEFT", hide, "RIGHT", 2, 0)
  end
  label:SetText(L.UI_HIDE_BTN)
  hide:SetScript("OnClick", function(self) Muster.SetMinimapHidden(self:GetChecked()) end)
  panel.hide = hide

  panel:SetScript("OnShow", function()
    status:SetText(StatusText())
    hide:SetChecked(DB().minimap.hide)
  end)
end

local function RegisterPanel()
  if Settings and Settings.RegisterCanvasLayoutCategory then
    category = Settings.RegisterCanvasLayoutCategory(panel, "Muster")
    Settings.RegisterAddOnCategory(category)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
  end
end

function Muster.OpenOptions()
  if category and Settings and Settings.OpenToCategory then
    Settings.OpenToCategory(category:GetID())
  elseif InterfaceOptionsFrame_OpenToCategory then
    InterfaceOptionsFrame_OpenToCategory(panel)
    InterfaceOptionsFrame_OpenToCategory(panel) -- the old frame needs it twice
  end
end

---------------------------------------------------------------------------
-- Small menu (right click on the minimap button)
---------------------------------------------------------------------------
local menu = CreateFrame("Frame", "MusterMenu", UIParent, BACKDROP)
menu:SetFrameStrata("DIALOG")
menu:SetClampedToScreen(true)
menu:Hide()
if menu.SetBackdrop then
  menu:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 16,
    insets = { left = 4, right = 4, top = 4, bottom = 4 },
  })
  menu:SetBackdropColor(0, 0, 0, 0.9)
end
tinsert(UISpecialFrames, "MusterMenu") -- Escape closes it

do
  local items = {}
  for _, a in ipairs(ACTIONS) do items[#items + 1] = { text = L[a.text], cmd = a.cmd } end
  items[#items + 1] = { text = L.UI_OPTIONS, fn = function() Muster.OpenOptions() end }

  local title = menu:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  title:SetPoint("TOPLEFT", 10, -10)
  title:SetText("Muster")

  local prev = title
  for _, it in ipairs(items) do
    local b = CreateFrame("Button", nil, menu, "UIPanelButtonTemplate")
    b:SetSize(260, 22)
    b:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, prev == title and -6 or -4)
    b:SetText(it.text)
    b:SetScript("OnClick", function()
      menu:Hide()
      if it.fn then it.fn() else Run(it.cmd) end
    end)
    prev = b
  end
  menu:SetSize(280, 10 + 16 + 6 + #items * 26 + 10)
end

local function ToggleMenu(anchor)
  if menu:IsShown() then menu:Hide(); return end
  menu:ClearAllPoints()
  menu:SetPoint("TOPRIGHT", anchor, "BOTTOMLEFT", 0, 0)
  menu:Show()
end

---------------------------------------------------------------------------
-- Minimap button (no libraries; drag it around the minimap)
---------------------------------------------------------------------------
local button = CreateFrame("Button", "MusterMinimapButton", Minimap)
button:SetSize(31, 31)
button:SetFrameStrata("MEDIUM")
button:SetFrameLevel(8)
button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
button:RegisterForDrag("LeftButton")
button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

do
  local bg = button:CreateTexture(nil, "BACKGROUND")
  bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
  bg:SetSize(20, 20)
  bg:SetPoint("TOPLEFT", 7, -5)
  local icon = button:CreateTexture(nil, "ARTWORK")
  icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
  icon:SetSize(17, 17)
  icon:SetPoint("TOPLEFT", 7, -6)
  icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetSize(53, 53)
  border:SetPoint("TOPLEFT")
end

local function PlaceButton()
  local angle = math.rad(DB().minimap.angle or 200)
  local r = (Minimap:GetWidth() / 2) + 5
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * r, math.sin(angle) * r)
end

button:SetScript("OnDragStart", function(self)
  self:SetScript("OnUpdate", function()
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    DB().minimap.angle = math.deg(math.atan2(cy / scale - my, cx / scale - mx))
    PlaceButton()
  end)
end)
button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)

button:SetScript("OnClick", function(self, mouse)
  if mouse == "RightButton" then ToggleMenu(self) else menu:Hide(); Muster.OpenOptions() end
end)

button:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_LEFT")
  GameTooltip:AddLine("Muster")
  GameTooltip:AddLine(StatusText(), 1, 1, 1, true)
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(L.UI_TIP_LEFT, 0.8, 0.8, 0.8)
  GameTooltip:AddLine(L.UI_TIP_RIGHT, 0.8, 0.8, 0.8)
  GameTooltip:AddLine(L.UI_TIP_DRAG, 0.8, 0.8, 0.8)
  GameTooltip:Show()
end)
button:SetScript("OnLeave", function() GameTooltip:Hide() end)

function Muster.SetMinimapHidden(hidden)
  DB().minimap.hide = hidden and true or false
  if hidden then button:Hide() else button:Show(); PlaceButton() end
  if panel.hide then panel.hide:SetChecked(DB().minimap.hide) end
end

function Muster.ToggleMinimap()
  local hide = not DB().minimap.hide
  Muster.SetMinimapHidden(hide)
  Muster.Print(hide and L.MINIMAP_OFF or L.MINIMAP_ON)
end

-- Saved settings are ready on ADDON_LOADED
local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, _, addon)
  if addon ~= "Muster" then return end
  self:UnregisterEvent("ADDON_LOADED")
  RegisterPanel()
  Muster.SetMinimapHidden(DB().minimap.hide)
end)
