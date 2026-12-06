-- Muster UI: a minimap button (left click: options, right click: quick menu), a quick menu and
-- three panels in Options > AddOns: Muster (actions and settings), Buttons (sheet and editor) and Share.
-- Every action button just runs a /muster command, so the UI and the commands always do the same thing.
local Muster = _G.Muster
local L = Muster.L

-- What the menu and the panel offer, in order. cmd is what you would type after /muster.
local ACTIONS = {
  { text = "UI_PLACE",       cmd = "" },
  { text = "UI_HOME",        cmd = "ui home" },
  { text = "UI_DECK",        cmd = "ui deck" },
  { text = "UI_CHECK",       cmd = "check" },
  { text = "UI_GAMEPAD",     cmd = "mando" },
  { text = "UI_GAMEPAD_OFF", cmd = "mando off" },
  { text = "UI_NAGA",        cmd = "keys naga" },
  { text = "UI_UNDO",        cmd = "deshacer" },
  { text = "UI_LIST",        cmd = "list" },
}

local function Run(cmd) Muster.Run(cmd) end

local function DB()
  local db = Muster.DB()
  db.minimap = db.minimap or { angle = 200, hide = false }
  return db
end

local BACKDROP = BackdropTemplateMixin and "BackdropTemplate" or nil

local function StatusText()
  local name, token = UnitClass("player")
  local profile = token and Muster.classes[token]
  local pad = GetCVar and GetCVar("GamePadEnable") == "1"
  return L.UI_STATUS:format(name or "?", profile and L.UI_PROFILE_OK or L.UI_PROFILE_NO,
    _G.Bartender4 and L.UI_YES or L.UI_NO, pad and L.UI_YES or L.UI_NO)
end

local function Title(frame, text, help)
  local title = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText(text)
  local sub = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
  sub:SetPoint("RIGHT", frame, "RIGHT", -16, 0)
  sub:SetJustifyH("LEFT")
  sub:SetText(help)
  return sub
end

local function Check(parent, text, anchor, x, y)
  local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  cb:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", x, y)
  local label = cb.Text or cb.text
  if type(label) ~= "table" then
    label = parent:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("LEFT", cb, "RIGHT", 2, 0)
  end
  label:SetText(text)
  return cb
end

---------------------------------------------------------------------------
-- Main panel: actions and settings
---------------------------------------------------------------------------
local panel = CreateFrame("Frame")
panel.name = "Muster"
local category

do
  local sub = Title(panel, "Muster", L.UI_SUBTITLE)
  local status = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  status:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -12)
  status:SetPoint("RIGHT", panel, "RIGHT", -16, 0)
  status:SetJustifyH("LEFT")

  local prev
  for _, a in ipairs(ACTIONS) do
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

  local auto = Check(panel, L.UI_AUTO, prev, -2, -16)
  auto:SetScript("OnClick", function(self) DB().auto = self:GetChecked() and true or false end)

  local learnLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  learnLabel:SetPoint("TOPLEFT", auto, "BOTTOMLEFT", 4, -12)
  learnLabel:SetText(L.UI_LEARN)
  local learn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  learn:SetSize(260, 22)
  learn:SetPoint("LEFT", learnLabel, "RIGHT", 8, 0)
  local MODES = { "ask", "auto", "off" }
  local function ShowLearn() learn:SetText(L["MODE_" .. DB().learn:upper()]) end
  learn:SetScript("OnClick", function()
    local cur = 1
    for i, m in ipairs(MODES) do if m == DB().learn then cur = i end end
    DB().learn = MODES[cur % #MODES + 1]
    ShowLearn()
  end)

  local hide = Check(panel, L.UI_HIDE_BTN, learnLabel, -4, -12)
  hide:SetScript("OnClick", function(self) Muster.SetMinimapHidden(self:GetChecked()) end)
  panel.hide = hide

  panel:SetScript("OnShow", function()
    status:SetText(StatusText())
    auto:SetChecked(DB().auto)
    hide:SetChecked(DB().minimap.hide)
    ShowLearn()
  end)
end

---------------------------------------------------------------------------
-- Buttons panel: what each button does now, and the editor (drag to change, right click to reset)
---------------------------------------------------------------------------
local sheet = CreateFrame("Frame")
sheet.name = L.UI_SHEET
sheet.parent = "Muster"

local ICON, GAP = 34, 4
local sheetDevice -- "naga" or "deck"

local function PageLabel(page)
  local _, token = UnitClass("player")
  local profile = Muster.classes[token or ""]
  local names = profile and profile.pageNames
  if names and names[page] then return names[page] end
  if page == "main" then return L.PAGE_MAIN end
  if page == "stealth" then return L.PAGE_STEALTH end
  local dev = Muster.devices[sheetDevice or "naga"] or {}
  if page == "shift" then return L.PAGE_SHIFT .. (dev.shiftLabel and (" (" .. dev.shiftLabel .. ")") or "") end
  if page == "alt" then return L.PAGE_ALT .. (dev.altLabel and (" (" .. dev.altLabel .. ")") or "") end
  return L.PAGE_SLOT:format(tonumber(page) or 0)
end

-- Pages to show: the profile's, in a fixed order
local function SheetPages(profile)
  local set = { main = true, shift = true, alt = true }
  if profile then for page in pairs(Muster.GetBars(profile)) do set[page] = true end end
  local out = {}
  for _, p in ipairs({ "main", "stealth" }) do if set[p] then out[#out + 1] = p end end
  local nums = {}
  for p in pairs(set) do if type(p) == "number" then nums[#nums + 1] = p end end
  table.sort(nums)
  for _, p in ipairs(nums) do out[#out + 1] = p end
  for _, p in ipairs({ "shift", "alt" }) do out[#out + 1] = p end
  return out
end

local function Profile()
  local _, token = UnitClass("player")
  return Muster.classes[token or ""], token
end

-- What is on the cursor, as a Muster "what"
local function CursorWhat(profile)
  local t, a, _, c = GetCursorInfo()
  if t == "spell" then
    local id = c or a
    if profile then
      for key, ranks in pairs(profile.spells) do
        for _, r in ipairs(ranks) do if r == id then return key end end
      end
    end
    return "s:" .. tostring(id)
  elseif t == "macro" then
    local name = GetMacroInfo(a)
    return name and ("m:" .. name)
  elseif t == "item" then
    return "i:" .. tostring(a)
  end
end

local grids = {}
local RefreshSheet

local function Drop(page, btn, slot)
  if InCombatLockdown() then Muster.Print(L.COMBAT); ClearCursor(); return end
  local profile, token = Profile()
  local what = CursorWhat(profile)
  if not what then ClearCursor(); return end
  local o = Muster.Overrides(token or "?", true)
  local key = tostring(page)
  o[key] = o[key] or {}
  o[key][btn] = what
  PlaceAction(slot)
  ClearCursor()
  Muster.Print(L.EDIT_SAVED:format(btn, PageLabel(page)))
  RefreshSheet()
end

local function Reset(page, btn, slot)
  if InCombatLockdown() then Muster.Print(L.COMBAT); return end
  local profile, token = Profile()
  local o = Muster.Overrides(token or "?")
  local key = tostring(page)
  if o and o[key] then o[key][btn] = nil end
  local default = profile and profile.bars and profile.bars[page] and profile.bars[page][btn]
  if default then Muster.PlaceWhat(profile, slot, default)
  else PickupAction(slot); ClearCursor() end
  ClearCursor()
  Muster.Print(L.EDIT_RESET:format(btn, PageLabel(page)))
  RefreshSheet()
end

local function MakeGrid(parent)
  local g = CreateFrame("Frame", nil, parent)
  g:SetSize(3 * (ICON + GAP), 4 * (ICON + GAP) + 18)
  g.title = g:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  g.title:SetPoint("TOPLEFT", 0, 0)
  g.buttons = {}
  for i = 1, 12 do
    local b = CreateFrame("Button", nil, g)
    b:SetSize(ICON, ICON)
    local row, col = math.floor((i - 1) / 3), (i - 1) % 3
    b:SetPoint("TOPLEFT", col * (ICON + GAP), -18 - row * (ICON + GAP))
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.key = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmallGray")
    b.key:SetPoint("TOPRIGHT", -1, -2)
    b.mark = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    b.mark:SetPoint("BOTTOMLEFT", 2, 1)
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b.index = i
    b:SetScript("OnReceiveDrag", function(self) Drop(g.page, self.index, self.slot) end)
    b:SetScript("OnClick", function(self, mouse)
      if mouse == "RightButton" then Reset(g.page, self.index, self.slot)
      elseif GetCursorInfo() then Drop(g.page, self.index, self.slot) end
    end)
    b:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      if HasAction(self.slot) then GameTooltip:SetAction(self.slot) else GameTooltip:AddLine("-") end
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    g.buttons[i] = b
  end
  return g
end

RefreshSheet = function()
  if not sheet:IsShown() then return end
  local profile, token = Profile()
  local o = Muster.Overrides(token or "?") or {}
  local dev = Muster.devices[sheetDevice or "naga"] or {}
  local labels = dev.labels or {}
  local pages = SheetPages(profile)
  for i, page in ipairs(pages) do
    local g = grids[i] or MakeGrid(sheet)
    grids[i] = g
    local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
    g:ClearAllPoints()
    g:SetPoint("TOPLEFT", sheet.anchor, "BOTTOMLEFT", col * (3 * (ICON + GAP) + 40), -16 - row * (4 * (ICON + GAP) + 40))
    g.page = page
    g.title:SetText(PageLabel(page))
    local first = Muster.FirstSlot(page)
    local changed = o[tostring(page)] or {}
    for b = 1, 12 do
      local btn = g.buttons[b]
      btn.slot = first + b - 1
      btn.icon:SetTexture(GetActionTexture(btn.slot) or "Interface\\Buttons\\UI-Quickslot")
      btn.key:SetText(labels[b] or tostring(b))
      btn.mark:SetText(changed[b] and "*" or "")
    end
    g:Show()
  end
  for i = #pages + 1, #grids do grids[i]:Hide() end
end

do
  local sub = Title(sheet, "Muster - " .. L.UI_SHEET, L.UI_SHEET_HELP)
  local naga = CreateFrame("Button", nil, sheet, "UIPanelButtonTemplate")
  naga:SetSize(120, 22)
  naga:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -10)
  naga:SetText(L.UI_NAGA_KEYS)
  naga:SetScript("OnClick", function() sheetDevice = "naga"; RefreshSheet() end)
  local deck = CreateFrame("Button", nil, sheet, "UIPanelButtonTemplate")
  deck:SetSize(120, 22)
  deck:SetPoint("LEFT", naga, "RIGHT", 8, 0)
  deck:SetText(L.UI_DECK_KEYS)
  deck:SetScript("OnClick", function() sheetDevice = "deck"; RefreshSheet() end)
  sheet.anchor = naga

  sheet:SetScript("OnShow", function()
    sheetDevice = sheetDevice or (Muster.DetectDevice() == "deck" and "deck" or "naga")
    RefreshSheet()
  end)
  sheet:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
  sheet:SetScript("OnEvent", function() RefreshSheet() end)
end

---------------------------------------------------------------------------
-- Share panel: export and import the editor's changes
---------------------------------------------------------------------------
local share = CreateFrame("Frame")
share.name = L.UI_SHARE
share.parent = "Muster"

do
  local sub = Title(share, "Muster - " .. L.UI_SHARE, L.UI_SHARE_HELP)
  local box = CreateFrame("EditBox", nil, share, "InputBoxTemplate")
  box:SetSize(560, 24)
  box:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 6, -16)
  box:SetAutoFocus(false)
  box:SetMaxLetters(0)
  box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

  local exp = CreateFrame("Button", nil, share, "UIPanelButtonTemplate")
  exp:SetSize(140, 22)
  exp:SetPoint("TOPLEFT", box, "BOTTOMLEFT", -6, -10)
  exp:SetText(L.UI_EXPORT)
  exp:SetScript("OnClick", function()
    local text, n = Muster.Export()
    if n == 0 then Muster.Print(L.EXPORT_EMPTY) end
    box:SetText(text)
    box:SetFocus()
    box:HighlightText()
  end)

  local imp = CreateFrame("Button", nil, share, "UIPanelButtonTemplate")
  imp:SetSize(140, 22)
  imp:SetPoint("LEFT", exp, "RIGHT", 8, 0)
  imp:SetText(L.UI_IMPORT)
  imp:SetScript("OnClick", function()
    local token, n = Muster.Import(box:GetText())
    if not token then Muster.Error(n) else Muster.Print(L.IMPORT_OK:format(n, token)) end
  end)
end

---------------------------------------------------------------------------
-- Registering the panels
---------------------------------------------------------------------------
local function RegisterPanels()
  if Settings and Settings.RegisterCanvasLayoutCategory then
    category = Settings.RegisterCanvasLayoutCategory(panel, "Muster")
    if Settings.RegisterCanvasLayoutSubcategory then
      Settings.RegisterCanvasLayoutSubcategory(category, sheet, L.UI_SHEET)
      Settings.RegisterCanvasLayoutSubcategory(category, share, L.UI_SHARE)
    end
    Settings.RegisterAddOnCategory(category)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
    InterfaceOptions_AddCategory(sheet)
    InterfaceOptions_AddCategory(share)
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

local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end
button:SetScript("OnDragStart", function(self)
  self:SetScript("OnUpdate", function()
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    DB().minimap.angle = math.deg(atan2(cy / scale - my, cx / scale - mx))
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
  RegisterPanels()
  Muster.SetMinimapHidden(DB().minimap.hide)
end)
