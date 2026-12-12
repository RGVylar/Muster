-- Muster UI: a minimap button (left click: options, right click: a quick menu that fits the device) and
-- three panels in Options > AddOns: Muster (actions and settings), Buttons (sheet and editor) and Share.
-- Every action button just runs a /muster command, so the UI and the commands always do the same thing.
local Muster = _G.Muster
local L = Muster.L

local function Run(cmd) Muster.Run(cmd) end

local function DB()
  local db = Muster.DB()
  db.minimap = db.minimap or { angle = 200, hide = false }
  return db
end

local BACKDROP = BackdropTemplateMixin and "BackdropTemplate" or nil

-- Profiles write names in both languages, "Batalla / Battle": keep the one for this client
local function OneLang(text)
  if type(text) ~= "string" then return text end
  local es, en = text:match("^(.-)%s+/%s+(.+)$")
  if not es then return text end
  local loc = GetLocale and GetLocale() or ""
  return (loc == "esES" or loc == "esMX") and es or en
end
Muster.OneLang = OneLang

local function StatusText()
  local name, token = UnitClass("player")
  local profile = token and Muster.classes[token]
  local pad = GetCVar and GetCVar("GamePadEnable") == "1"
  return L.UI_STATUS:format(name or "?", profile and (profile.basic and L.UI_PROFILE_BASIC or L.UI_PROFILE_OK) or L.UI_PROFILE_NO,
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
-- Main panel: what Muster detects, the everyday actions first, then grouped sections and settings.
-- Every button runs a /muster command; its tooltip shows which one, so the commands stay easy to learn.
---------------------------------------------------------------------------
local panel = CreateFrame("Frame")
panel.name = "Muster"
local category

-- A device's name in lists: the Deck's is "Deck controls", the hands-on choice
local function DevTitle(k)
  if k == "deck" then return L.DECK_CONTROLS end
  local dev = Muster.devices[k]
  return dev and dev.title or k
end
Muster.DevTitle = DevTitle

local function DeviceText()
  local d = Muster.Device()
  return d and DevTitle(d) or L.UI_DEV_NONE
end

---------------------------------------------------------------------------
-- The device question: the first /muster on a computer that is not the Deck, or /muster aparato
---------------------------------------------------------------------------
local picker = CreateFrame("Frame", "MusterDevicePicker", UIParent, BACKDROP)
picker:SetFrameStrata("DIALOG")
picker:SetPoint("CENTER", 0, 120)
picker:SetClampedToScreen(true)
picker:Hide()
if picker.SetBackdrop then
  picker:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
  })
end
tinsert(UISpecialFrames, "MusterDevicePicker") -- Escape closes it
do
  local x = CreateFrame("Button", nil, picker, "UIPanelCloseButton")
  x:SetPoint("TOPRIGHT", -6, -6)
  x:SetScript("OnClick", function() picker:Hide() end)
end
do
  local title = picker:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOP", 0, -20)
  title:SetText("Muster")
  local q = picker:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  q:SetPoint("TOP", title, "BOTTOM", 0, -8)
  q:SetWidth(250)
  picker.q = q
  picker.buttons = {}
end

-- The question changes with where you are: a computer, or the Deck plugged into a screen
function Muster.AskDevice()
  local q, list = picker.q, Muster.Choices()
  local sit = Muster.Situation()
  q:SetText(sit == "docked" and L.ASK_DEVICE_DOCKED or sit == "handheld" and L.ASK_DEVICE_HANDHELD or L.ASK_DEVICE)
  -- A gamepad that is plugged in gets "(connected)" next to its name
  local plugged = {}
  for _, pad in ipairs(Muster.ConnectedPads and Muster.ConnectedPads() or {}) do plugged[pad.kind] = true end
  local prev = q
  for i, key in ipairs(list) do
    local b = picker.buttons[i]
    if not b then
      b = CreateFrame("Button", nil, picker, "UIPanelButtonTemplate")
      b:SetSize(220, 24)
      picker.buttons[i] = b
    end
    b:ClearAllPoints()
    b:SetPoint("TOP", prev, "BOTTOM", 0, prev == q and -12 or -4)
    b:SetText(DevTitle(key) .. (plugged[key] and (" " .. L.PICK_CONNECTED) or ""))
    b:SetScript("OnClick", function() picker:Hide(); Run("aparato " .. key) end)
    b:Show()
    prev = b
  end
  for i = #list + 1, #picker.buttons do picker.buttons[i]:Hide() end
  picker:SetSize(290, 20 + 22 + 8 + q:GetStringHeight() + 12 + #list * 28 + 18)
  picker:Show()
end

-- What needs doing before Muster can work here, one line each; empty when all is fine
local function Problems()
  local out = {}
  if not _G.Bartender4 then out[#out + 1] = L.WARN_NO_BT:format(UnitName("player") or "?") end
  local _, token = UnitClass("player")
  if token and not Muster.classes[token] then out[#out + 1] = L.WARN_NO_CLASS end
  if not Muster.Device() then out[#out + 1] = L.WARN_NO_DEVICE end
  return table.concat(out, "\n")
end

-- Runs Muster.Check and returns what it printed, without the chat
local function CheckLines()
  local lines, oldPrint = {}, print
  print = function(...)
    local parts = {}
    for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
    lines[#lines + 1] = table.concat(parts, " ")
  end
  local ok = pcall(Muster.Check)
  print = oldPrint
  if not ok then return "" end
  return table.concat(lines, "\n"):gsub("|cff%x%x%x%x%x%x", ""):gsub("|r", "")
end

local function Section(parent, text, anchor, y)
  local h = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  h:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, y or -18)
  h:SetText(text)
  local line = parent:CreateTexture(nil, "ARTWORK")
  line:SetColorTexture(1, 0.82, 0, 0.25)
  line:SetHeight(1)
  line:SetPoint("LEFT", h, "RIGHT", 8, 0)
  line:SetPoint("RIGHT", parent, "RIGHT", -16, 0)
  return h
end

local refreshStatus

-- A row of buttons: { {text, cmd}, ... }. Returns the first button (to anchor what comes next).
local function Row(parent, anchor, items, width, height, y)
  local first, prev
  for _, it in ipairs(items) do
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, height or 24)
    if prev then b:SetPoint("LEFT", prev, "RIGHT", 8, 0)
    else b:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, y or -8) end
    b:SetText(it[1])
    local cmd, after = it[2], it[3]
    b:SetScript("OnClick", function()
      Run(cmd)
      if after then after() end
      C_Timer.After(0.3, function() if refreshStatus then refreshStatus() end end)
    end)
    b:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_TOP")
      GameTooltip:AddLine("/muster " .. cmd, 1, 1, 1)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    first = first or b
    prev = b
  end
  return first
end

do
  -- Everything sits in a scrolling area: with Advanced open it is taller than the options window
  local outer = panel
  local scroll = CreateFrame("ScrollFrame", nil, outer, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 0, -4)
  scroll:SetPoint("BOTTOMRIGHT", -28, 4)
  local panel = CreateFrame("Frame", nil, scroll)
  panel:SetSize(600, 700)
  scroll:SetScrollChild(panel)
  scroll:SetScript("OnSizeChanged", function(self, w) if w and w > 0 then panel:SetWidth(w) end end)
  outer.content = panel
  local sub = Title(panel, "Muster", L.UI_SUBTITLE)
  -- Only shown when something needs doing, with what to do
  local warn = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  warn:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -10)
  warn:SetPoint("RIGHT", panel, "RIGHT", -16, 0)
  warn:SetJustifyH("LEFT")
  warn:SetTextColor(1, 0.55, 0.2)
  refreshStatus = function()
    local t = Problems()
    warn:SetText(t)
    warn:SetHeight(t == "" and 1 or warn:GetStringHeight() + 2)
    if outer.showDevice then outer.showDevice() end
  end

  -- Everyday actions, big
  local main = Row(panel, warn, {
    { L.UI_PLACE_ALL, "" },
    { L.UI_UNDO, "deshacer" },
  }, 190, 30, -10)

  -- Device: what you play with on this computer. Choosing one sets keys, bars and gamepad for it.
  local hDev = Section(panel, L.UI_SEC_DEVICE, main, -16)
  local devLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  devLabel:SetPoint("TOPLEFT", hDev, "BOTTOMLEFT", 2, -12)
  devLabel:SetText(L.UI_PLAY_WITH)
  local devRadios = {}
  for _, k in ipairs(Muster.DECK_DEVICES) do
    local r = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    local label = r.text or r.Text
    if type(label) ~= "table" then
      label = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
      label:SetPoint("LEFT", r, "RIGHT", 4, 0)
    end
    label:SetText(DevTitle(k))
    r.label = label
    r:SetScript("OnClick", function()
      Run("aparato " .. k)
      C_Timer.After(0.3, function() if refreshStatus then refreshStatus() end end)
    end)
    r:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine("/muster aparato " .. k, 1, 1, 1); GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    devRadios[k] = r
  end
  local devNote = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  devNote:SetPoint("TOPLEFT", devLabel, "BOTTOMLEFT", 0, -12)
  local seeBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  seeBtn:SetSize(160, 22)
  seeBtn:SetPoint("LEFT", devNote, "RIGHT", 12, 0)
  seeBtn:SetText(L.UI_SEE_BUTTONS)
  seeBtn:SetScript("OnClick", function() if Muster.OpenSheet then Muster.OpenSheet() end end)
  outer.showDevice = function()
    local d = Muster.Device()
    for _, r in pairs(devRadios) do r:Hide(); r.label:Hide() end
    local prev, rowStart
    local list = Muster.Choices()
    for i, k in ipairs(list) do
      local r = devRadios[k]
      r:ClearAllPoints()
      -- Six choices (on a Deck) do not fit in one line: three and three
      if #list > 5 and i == 4 then r:SetPoint("TOPLEFT", rowStart, "BOTTOMLEFT", 0, -4); rowStart = r
      elseif prev then r:SetPoint("LEFT", prev.label, "RIGHT", 14, 0)
      else r:SetPoint("LEFT", devLabel, "RIGHT", 10, 0); rowStart = r end
      r:SetChecked(d == k)
      r:Show(); r.label:Show()
      prev = r
    end
    local sit = Muster.Situation()
    devNote:ClearAllPoints()
    devNote:SetPoint("TOPLEFT", devLabel, "BOTTOMLEFT", 0, rowStart and rowStart ~= devRadios[list[1]] and -40 or -12)
    devNote:SetText(L["UI_SIT_" .. sit:upper()])
  end

  -- Style of play: the class's styles as radio buttons, only for classes that have more than one
  local styleBox = CreateFrame("Frame", nil, panel)
  styleBox:SetPoint("TOPLEFT", devNote, "BOTTOMLEFT", 0, -6)
  styleBox:SetPoint("RIGHT", panel, "RIGHT", -16, 0)
  styleBox:SetHeight(1)
  local hStyle = Section(styleBox, L.UI_SEC_STYLE, styleBox, -4)
  hStyle:ClearAllPoints()
  hStyle:SetPoint("TOPLEFT", styleBox, "TOPLEFT", 0, -10)
  local styleDesc = styleBox:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  styleDesc:SetPoint("RIGHT", styleBox, "RIGHT", 0, 0)
  styleDesc:SetJustifyH("LEFT")
  local styleRadios = {}

  local function ShowStyle()
    local _, token = UnitClass("player")
    local profile = Muster.classes[token or ""]
    for _, r in ipairs(styleRadios) do r:Hide(); r.label:Hide() end
    if not (profile and profile.variants) then styleBox:SetHeight(1); styleBox:Hide(); return end
    local keys = {}
    for k in pairs(profile.variants) do keys[#keys + 1] = k end
    table.sort(keys)
    local cur = Muster.Variant(profile)
    local prev
    for i, key in ipairs(keys) do
      local r = styleRadios[i]
      if not r then
        r = CreateFrame("CheckButton", nil, styleBox, "UIRadioButtonTemplate")
        local label = r.text or r.Text
        if type(label) ~= "table" then
          label = styleBox:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
          label:SetPoint("LEFT", r, "RIGHT", 4, 0)
        end
        r.label = label
        styleRadios[i] = r
      end
      r:ClearAllPoints()
      if prev then r:SetPoint("LEFT", prev.label, "RIGHT", 20, 0)
      else r:SetPoint("TOPLEFT", hStyle, "BOTTOMLEFT", 0, -6) end
      r.label:SetText(OneLang(profile.variants[key].name or key))
      r:SetChecked(key == cur)
      r:SetScript("OnClick", function()
        Run("estilo " .. key)
        C_Timer.After(0.3, ShowStyle)
      end)
      r:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine("/muster estilo " .. key, 1, 1, 1); GameTooltip:Show()
      end)
      r:SetScript("OnLeave", function() GameTooltip:Hide() end)
      r:Show(); r.label:Show()
      prev = r
    end
    local d = cur and OneLang(profile.variants[cur].desc)
    styleDesc:ClearAllPoints()
    styleDesc:SetPoint("TOPLEFT", styleRadios[1], "BOTTOMLEFT", 2, -4)
    styleDesc:SetPoint("RIGHT", styleBox, "RIGHT", 0, 0)
    styleDesc:SetText(d or "")
    styleBox:SetHeight(d and 70 or 56)
    styleBox:Show()
  end

  -- Settings
  local hSet = Section(panel, L.UI_SEC_SETTINGS, styleBox, -14)
  local auto = Check(panel, L.UI_AUTO, hSet, -2, -4)
  auto:SetScript("OnClick", function(self) DB().auto = self:GetChecked() and true or false end)

  local modifierHighlights = Check(panel, L.UI_MODIFIER_HIGHLIGHTS, auto, 0, -4)
  modifierHighlights:SetScript("OnClick", function(self)
    DB().modifierHighlights = self:GetChecked() and true or false
    if Muster.RefreshModifierHighlights then Muster.RefreshModifierHighlights() end
  end)

  local learnLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  learnLabel:SetPoint("TOPLEFT", modifierHighlights, "BOTTOMLEFT", 4, -6)
  learnLabel:SetText(L.UI_LEARN)
  local radios, prevR = {}, nil
  local function ShowLearn() for m, r in pairs(radios) do r:SetChecked(DB().learn == m) end end
  for _, m in ipairs({ "ask", "auto", "off" }) do
    local r = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    if prevR then r:SetPoint("LEFT", prevR.label, "RIGHT", 16, 0)
    else r:SetPoint("TOPLEFT", learnLabel, "BOTTOMLEFT", 0, -6) end
    local label = r.text or r.Text
    if type(label) ~= "table" then
      label = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
      label:SetPoint("LEFT", r, "RIGHT", 4, 0)
    end
    label:SetText(L["MODE_" .. m:upper()])
    r.label = label
    r:SetScript("OnClick", function() DB().learn = m; ShowLearn() end)
    radios[m] = r
    prevR = r
  end

  local review = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  review:SetSize(160, 22)
  review:SetPoint("LEFT", prevR.label, "RIGHT", 20, 0)
  review:SetText(L.UI_REVIEW_SHORT)
  review:SetScript("OnClick", function() Run("revisar") end)
  review:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine("/muster revisar", 1, 1, 1); GameTooltip:Show()
  end)
  review:SetScript("OnLeave", function() GameTooltip:Hide() end)

  -- When a gamepad is plugged in
  local padLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
  padLabel:SetPoint("TOPLEFT", radios.ask, "BOTTOMLEFT", 0, -12)
  padLabel:SetText(L.UI_PAD_SWITCH)
  local padRadios, prevPR = {}, nil
  local function ShowPadSwitch() for m, r in pairs(padRadios) do r:SetChecked((DB().padSwitch or "ask") == m) end end
  for _, m in ipairs({ "ask", "connect", "use", "off" }) do
    local r = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    if prevPR then r:SetPoint("LEFT", prevPR.label, "RIGHT", 16, 0)
    else r:SetPoint("TOPLEFT", padLabel, "BOTTOMLEFT", 0, -6) end
    local label = r.text or r.Text
    if type(label) ~= "table" then
      label = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
      label:SetPoint("LEFT", r, "RIGHT", 4, 0)
    end
    label:SetText(L["PADSW_" .. m:upper()])
    r.label = label
    r:SetScript("OnClick", function()
      DB().padSwitch = m
      ShowPadSwitch()
      if m ~= "off" and Muster.PadArrived then Muster.PadArrived() end
    end)
    padRadios[m] = r
    prevPR = r
  end

  local frames = Check(panel, L.UI_FRAMES, padRadios.ask, -4, -8)
  frames:SetScript("OnClick", function(self)
    DB().moveFrames = self:GetChecked() and true or false
    if DB().moveFrames and DB().lastLayout then Muster.ApplyFrames(DB().lastLayout) end
  end)

  local hide = Check(panel, L.UI_HIDE_BTN, frames, 0, 0)
  hide:SetScript("OnClick", function(self) Muster.SetMinimapHidden(self:GetChecked()) end)
  outer.hide = hide

  -- Advanced, folded: what is rarely touched
  local advBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  advBtn:SetSize(150, 22)
  advBtn:SetPoint("TOPLEFT", hide, "BOTTOMLEFT", 4, -14)
  local adv = CreateFrame("Frame", nil, panel)
  adv:SetPoint("TOPLEFT", advBtn, "BOTTOMLEFT", 0, -4)
  adv:SetPoint("RIGHT", panel, "RIGHT", -16, 0)
  adv:SetHeight(200)
  local function ShowAdv(open)
    DB().advanced = open and true or false
    advBtn:SetText((open and "v " or "> ") .. L.UI_ADVANCED)
    if open then adv:Show() else adv:Hide() end
    -- The scrolling area is as tall as what is shown, from the title to the last line
    C_Timer.After(0, function()
      local top, last = panel:GetTop(), open and adv or advBtn
      local bottom = last:GetBottom()
      if top and bottom then panel:SetHeight(top - bottom + 30) end
    end)
  end
  advBtn:SetScript("OnClick", function() ShowAdv(not DB().advanced) end)

  local gfxLabel = adv:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  gfxLabel:SetPoint("TOPLEFT", adv, "TOPLEFT", 0, -6)
  gfxLabel:SetText(L.UI_SEC_GFX)
  local gfx = Row(adv, gfxLabel, {
    { L.UI_DEV_DECK, "graficos deck" },
    { L.UI_GFX_TV_SHORT, "graficos tv" },
    { L.UI_GFX_MAX_SHORT, "graficos max" },
    { L.UI_GFX_BEFORE_SHORT, "graficos antes" },
  }, 130, 22, -4)

  local toolsLabel = adv:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
  toolsLabel:SetPoint("TOPLEFT", gfx, "BOTTOMLEFT", 0, -10)
  toolsLabel:SetText(L.UI_TOOLS)
  local checkText
  local tools = Row(adv, toolsLabel, {
    { L.UI_RELOAD, "reload" },
    { L.UI_PAD_ON, "mando" },
    { L.UI_PAD_OFF, "mando off" },
  }, 130, 22, -4)
  local checkBtn = CreateFrame("Button", nil, adv, "UIPanelButtonTemplate")
  checkBtn:SetSize(130, 22)
  checkBtn:SetPoint("LEFT", tools, "RIGHT", 3 * (130 + 8) - 130, 0)
  checkBtn:SetText(L.UI_CHECK_SHORT)
  checkBtn:SetScript("OnClick", function() checkText:SetText(CheckLines()) end)
  checkBtn:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine("/muster check", 1, 1, 1); GameTooltip:Show()
  end)
  checkBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
  local isDeck = Check(adv, L.UI_IS_DECK, tools, -2, -6)
  isDeck:SetScript("OnClick", function(self)
    DB().isDeck = self:GetChecked() and true or false
    if refreshStatus then refreshStatus() end
  end)
  local autoGfx = Check(adv, L.UI_AUTO_GFX, isDeck, 0, 0)
  autoGfx:SetScript("OnClick", function(self) DB().autoGfx = self:GetChecked() and true or false end)
  outer.advChecks = function()
    isDeck:SetChecked(Muster.IsDeck())
    autoGfx:SetChecked(DB().autoGfx ~= false)
  end
  checkText = adv:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  checkText:SetPoint("TOPLEFT", autoGfx, "BOTTOMLEFT", 2, -6)
  checkText:SetPoint("RIGHT", adv, "RIGHT", 0, 0)
  checkText:SetJustifyH("LEFT")
  checkText:SetText("")

  outer:SetScript("OnShow", function()
    refreshStatus()
    auto:SetChecked(DB().auto)
    modifierHighlights:SetChecked(DB().modifierHighlights ~= false)
    hide:SetChecked(DB().minimap.hide)
    frames:SetChecked(DB().moveFrames ~= false)
    ShowLearn()
    ShowPadSwitch()
    ShowStyle()
    ShowAdv(DB().advanced)
    outer.advChecks()
    checkText:SetText("")
  end)
end

---------------------------------------------------------------------------
-- Buttons panel: the device drawn with what each button does on the chosen layer.
-- It is also the editor: drag a spell, macro or item onto a button, right click to reset.
---------------------------------------------------------------------------
local sheet = CreateFrame("Frame")
sheet.name = L.UI_SHEET
sheet.parent = "Muster"

local ICON = 34
local sheetDevice -- "naga" or "deck"
local sheetPage   -- "main", "stealth", "shift", "alt" or a page number

-- The player's class profile and the key its changes are saved under (class, or class/style)
local function Profile()
  local _, token = UnitClass("player")
  local profile = Muster.classes[token or ""]
  return profile, profile and Muster.ProfileKey(profile) or token
end

local function PageLabel(page)
  local profile = Profile()
  local names = profile and profile.pageNames
  if names and names[page] then return OneLang(names[page]) end
  if page == "main" then return L.PAGE_MAIN end
  if page == "stealth" then return L.PAGE_STEALTH end
  local dev = Muster.devices[sheetDevice or "naga"] or {}
  if page == "shift" then return L.PAGE_SHIFT .. (dev.shiftLabel and (" (" .. dev.shiftLabel .. ")") or "") end
  if page == "alt" then return L.PAGE_ALT .. (dev.altLabel and (" (" .. dev.altLabel .. ")") or "") end
  return L.PAGE_SLOT:format(tonumber(page) or 0)
end

-- Pages to offer: the profile's, in a fixed order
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

local RefreshSheet

local function Drop(btn, slot)
  if InCombatLockdown() then Muster.Print(L.COMBAT); ClearCursor(); return end
  local profile, token = Profile()
  local what = CursorWhat(profile)
  if not what then ClearCursor(); return end
  local o = Muster.Overrides(token or "?", true)
  local key = tostring(sheetPage)
  o[key] = o[key] or {}
  o[key][btn] = what
  PlaceAction(slot)
  ClearCursor()
  Muster.Print(L.EDIT_SAVED:format(btn, PageLabel(sheetPage)))
  RefreshSheet()
end

local function Reset(btn, slot)
  if InCombatLockdown() then Muster.Print(L.COMBAT); return end
  local profile, token = Profile()
  local o = Muster.Overrides(token or "?")
  local key = tostring(sheetPage)
  if o and o[key] then o[key][btn] = nil end
  local default = profile and profile.bars and profile.bars[sheetPage] and profile.bars[sheetPage][btn]
  if default then Muster.PlaceWhat(profile, slot, default)
  else PickupAction(slot); ClearCursor() end
  ClearCursor()
  Muster.Print(L.EDIT_RESET:format(btn, PageLabel(sheetPage)))
  RefreshSheet()
end

-- The drawing area: device shapes, action-bar buttons and fixed actions (jump, interact...)
local canvas = CreateFrame("Frame", nil, sheet)
canvas:SetSize(560, 330)
local pool = { shapes = {}, buttons = {}, actions = {} }

local function Shape(i)
  local t = pool.shapes[i]
  if not t then t = canvas:CreateTexture(nil, "BACKGROUND"); pool.shapes[i] = t end
  return t
end

-- The device's picture (Media/Pad*.tga: 1024x1024, the drawing in the top 560x330 part)
local picture = canvas:CreateTexture(nil, "BACKGROUND", nil, -1)
picture:SetPoint("TOPLEFT", canvas, "TOPLEFT", 0, 0)
picture:SetSize(560, 330)
picture:SetTexCoord(0, 1, 0, 330 / 560)

local function SlotButton(i)
  local b = pool.buttons[i]
  if b then return b end
  b = CreateFrame("Button", nil, canvas)
  b:SetSize(ICON, ICON)
  b:SetFrameLevel(canvas:GetFrameLevel() + 2)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetAllPoints()
  b.key = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmallGray")
  b.key:SetPoint("TOPRIGHT", -1, -2)
  b.mark = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  b.mark:SetPoint("BOTTOMLEFT", 2, 1)
  b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b:SetScript("OnReceiveDrag", function(self) Drop(self.index, self.slot) end)
  b:SetScript("OnClick", function(self, mouse)
    if mouse == "RightButton" then Reset(self.index, self.slot)
    elseif GetCursorInfo() then Drop(self.index, self.slot) end
  end)
  b:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if HasAction(self.slot) then GameTooltip:SetAction(self.slot) else GameTooltip:AddLine("-") end
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  pool.buttons[i] = b
  return b
end

local function ActionLabel(i)
  local f = pool.actions[i]
  if f then return f end
  f = CreateFrame("Frame", nil, canvas, BACKDROP)
  f:SetSize(78, 30)
  f:SetFrameLevel(canvas:GetFrameLevel() + 2)
  if f.SetBackdrop then
    f:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
      tile = true, tileSize = 8, edgeSize = 8, insets = { left = 2, right = 2, top = 2, bottom = 2 } })
    f:SetBackdropColor(0, 0, 0, 0.8)
  end
  f.text = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.text:SetPoint("TOPLEFT", 3, -3)
  f.text:SetPoint("BOTTOMRIGHT", -3, 3)
  f.text:SetWordWrap(true)
  pool.actions[i] = f
  return f
end

local legend = canvas:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
legend:SetJustifyH("LEFT")
legend:SetWordWrap(true)

local function BindingName(binding)
  return _G["BINDING_NAME_" .. binding] or binding
end

-- Draws a device with its diagram; falls back to a plain 3x4 grid for devices without one
local function DrawDevice(dev, page)
  local dia = dev.diagram or {
    buttons = {}, shapes = {},
  }
  if not dev.diagram then
    for i = 1, 12 do
      local r, c = math.floor((i - 1) / 3), (i - 1) % 3
      dia.buttons[i] = { x = 230 + c * 50, y = 40 + r * 50 }
    end
  end
  -- A picture replaces the flat shapes; the shapes stay for devices without one
  if dia.image then picture:SetTexture(dia.image); picture:Show() else picture:Hide() end
  local shapes = (not dia.image) and dia.shapes or {}
  for i, s in ipairs(shapes) do
    local t = Shape(i)
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", canvas, "TOPLEFT", s.x, -s.y)
    t:SetSize(s.w, s.h)
    t:SetColorTexture(s.r or 0.2, s.g or 0.2, s.b or 0.2, s.a or 1)
    t:Show()
  end
  for i = #shapes + 1, #pool.shapes do pool.shapes[i]:Hide() end

  local profile, token = Profile()
  local o = (Muster.Overrides(token or "?") or {})[tostring(page)] or {}
  local first = Muster.FirstSlot(page)
  local labels = dev.labels or {}
  local n = 0
  for i = 1, 12 do
    local pos = dia.buttons[i]
    if pos then
      n = n + 1
      local b = SlotButton(n)
      b.index, b.slot = i, first + i - 1
      b:SetSize(dia.iconSize or ICON, dia.iconSize or ICON) -- photos use smaller icons over the real buttons
      b:ClearAllPoints()
      b:SetPoint("CENTER", canvas, "TOPLEFT", pos.x, -pos.y)
      b.icon:SetTexture(GetActionTexture(b.slot) or "Interface\\Buttons\\UI-Quickslot")
      b.key:SetText(labels[i] or tostring(i))
      b.mark:SetText(o[i] and "*" or "")
      b:Show()
    end
  end
  for i = n + 1, #pool.buttons do pool.buttons[i]:Hide() end

  -- Fixed actions: boxes at their place, or (dia.legend) one line of text under the picture
  local k, parts = 0, {}
  for _, a in ipairs(dev.actions or {}) do
    local pos = dia.actions and dia.actions[a[1]]
    if pos and dia.legend then
      parts[#parts + 1] = "|cffffd100" .. (pos.label or a[1]) .. ":|r " .. BindingName(a[2])
    elseif pos then
      k = k + 1
      local f = ActionLabel(k)
      f:ClearAllPoints()
      f:SetPoint("CENTER", canvas, "TOPLEFT", pos.x, -pos.y)
      f.text:SetText((pos.label and (pos.label .. ": ") or "") .. BindingName(a[2]))
      f:Show()
    end
  end
  for i = k + 1, #pool.actions do pool.actions[i]:Hide() end
  if dia.legend and #parts > 0 then
    legend:ClearAllPoints()
    legend:SetPoint("TOPLEFT", canvas, "TOPLEFT", dia.legend.x, -dia.legend.y)
    legend:SetWidth(dia.legend.w or 532)
    legend:SetText(table.concat(parts, "   "))
    legend:Show()
  else
    legend:Hide()
  end
end

local tabs = {}

RefreshSheet = function()
  if not sheet:IsShown() then return end
  local profile = Profile()
  local pages = SheetPages(profile)
  local found = false
  for _, p in ipairs(pages) do if p == sheetPage then found = true end end
  if not found then sheetPage = pages[1] end
  -- Tabs as wide as their text, wrapping onto a new row before the panel's edge
  local width = (sheet:GetWidth() or 0) - 40
  if width < 300 then width = 600 end
  local x, row = 0, 0
  for i, page in ipairs(pages) do
    local t = tabs[i]
    if not t then
      t = CreateFrame("Button", nil, sheet, "UIPanelButtonTemplate")
      tabs[i] = t
    end
    t:SetText(PageLabel(page))
    local fs = t:GetFontString()
    local w = math.max(80, math.ceil((fs and fs:GetStringWidth() or 80) + 24))
    t:SetSize(w, 22)
    if x > 0 and x + w > width then x, row = 0, row + 1 end
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", sheet.tabAnchor, "BOTTOMLEFT", x, -8 - row * 26)
    x = x + w + 4
    t:SetScript("OnClick", function() sheetPage = page; RefreshSheet() end)
    if page == sheetPage then t:LockHighlight() else t:UnlockHighlight() end
    local tfs = t:GetFontString()
    if tfs then if page == sheetPage then tfs:SetTextColor(1, 1, 1) else tfs:SetTextColor(1, 0.82, 0) end end
    t:Show()
  end
  for i = #pages + 1, #tabs do tabs[i]:Hide() end
  canvas:ClearAllPoints()
  canvas:SetPoint("TOPLEFT", sheet.tabAnchor, "BOTTOMLEFT", 0, -8 - (row + 1) * 26 - 10)
  -- The device being shown, and a button to make it yours when it is not
  -- The device and page on show: lit and in white; the rest in the usual gold
  local function Mark(b, on)
    if on then b:LockHighlight() else b:UnlockHighlight() end
    local fs = b:GetFontString()
    if fs then if on then fs:SetTextColor(1, 1, 1) else fs:SetTextColor(1, 0.82, 0) end end
  end
  for k, b in pairs(sheet.devButtons or {}) do Mark(b, k == sheetDevice) end
  local mine = Muster.Device()
  local shown = Muster.devices[sheetDevice or "naga"]
  sheet.mineText:SetText(L.UI_YOUR_DEVICE:format(mine == "deck" and L.UI_DEV_DECK
    or (mine and Muster.devices[mine] and Muster.devices[mine].title) or L.UI_DEV_NONE))
  DrawDevice(shown or {}, sheetPage)
end

do
  local sub = Title(sheet, "Muster - " .. L.UI_SHEET, L.UI_SHEET_HELP)
  -- One button per device: the drawing and the key names follow it
  -- What you play with; the device buttons only show how another one would look
  -- (you change device in the main panel)
  sheet.mineText = sheet:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  sheet.mineText:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -10)
  local naga, prevD, rowFirst
  local devX = 0
  sheet.devButtons = {}
  for _, k in ipairs({ "naga", "keyboard", "deck", "steamcontroller", "xbox", "ps" }) do
    local b = CreateFrame("Button", nil, sheet, "UIPanelButtonTemplate")
    b:SetText(k == "naga" and L.UI_NAGA_KEYS or (Muster.devices[k] and Muster.devices[k].title) or k)
    local fs = b:GetFontString()
    local w = math.max(70, math.ceil((fs and fs:GetStringWidth() or 70) + 22))
    b:SetSize(w, 22)
    -- As wide as their text, on a second row once the drawing's width is used up
    if prevD and devX + w <= 560 then
      b:SetPoint("LEFT", prevD, "RIGHT", 4, 0)
      devX = devX + w + 4
    elseif prevD then
      b:SetPoint("TOPLEFT", rowFirst, "BOTTOMLEFT", 0, -4)
      rowFirst, devX = b, w + 4
    else
      b:SetPoint("TOPLEFT", sheet.mineText, "BOTTOMLEFT", 0, -12)
      rowFirst, devX = b, w + 4
    end
    b:SetScript("OnClick", function() sheetDevice = k; RefreshSheet() end)
    sheet.devButtons[k] = b
    naga = naga or b
    prevD = b
  end
  -- Page tabs go under the last row of devices
  sheet.tabAnchor = rowFirst
  canvas:SetPoint("TOPLEFT", rowFirst, "BOTTOMLEFT", 0, -44)

  -- Share: export and import your changes, or capture someone's bars to make a profile
  -- Title and help above the text box, the buttons under it (they ran off the panel beside it)
  local shareTitle = sheet:CreateFontString(nil, "ARTWORK", "GameFontNormal")
  shareTitle:SetPoint("TOPLEFT", canvas, "BOTTOMLEFT", 0, -12)
  shareTitle:SetText(L.UI_SHARE)
  local shareHelp = sheet:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  shareHelp:SetPoint("TOPLEFT", shareTitle, "BOTTOMLEFT", 0, -4)
  shareHelp:SetWidth(560)
  shareHelp:SetJustifyH("LEFT")
  shareHelp:SetText(L.UI_SHARE_HELP)
  local box = CreateFrame("EditBox", nil, sheet, "InputBoxTemplate")
  box:SetSize(554, 22)
  box:SetPoint("TOPLEFT", shareHelp, "BOTTOMLEFT", 6, -6)
  box:SetAutoFocus(false)
  box:SetMaxLetters(0)
  box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  local function Small(text, anchor, x, w)
    local b = CreateFrame("Button", nil, sheet, "UIPanelButtonTemplate")
    b:SetSize(w or 110, 22)
    if anchor == box then b:SetPoint("TOPLEFT", box, "BOTTOMLEFT", -6, -6)
    else b:SetPoint("LEFT", anchor, "RIGHT", x or 8, 0) end
    b:SetText(text)
    return b
  end
  local exp = Small(L.UI_EXPORT, box, 10)
  exp:SetScript("OnClick", function()
    local text, n = Muster.Export()
    if n == 0 then Muster.Print(L.EXPORT_EMPTY) end
    box:SetText(text); box:SetFocus(); box:HighlightText()
  end)
  local imp = Small(L.UI_IMPORT, exp)
  imp:SetScript("OnClick", function()
    local token, n = Muster.Import(box:GetText())
    if not token then Muster.Error(n) else Muster.Print(L.IMPORT_OK:format(n, token)) end
    RefreshSheet()
  end)
  local cap = Small(L.UI_CAPTURE_SHORT, imp)
  local function ShowCapture()
    box:SetText(Muster.Capture()); box:SetFocus(); box:HighlightText()
    Muster.Print(L.CAPTURE_DONE)
  end
  cap:SetScript("OnClick", ShowCapture)
  cap:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:AddLine(L.UI_CAPTURE_HELP, 1, 1, 1, true); GameTooltip:Show()
  end)
  cap:SetScript("OnLeave", function() GameTooltip:Hide() end)
  function Muster.ShowCapture()
    if Muster.OpenSheet then Muster.OpenSheet() end
    C_Timer.After(0.2, ShowCapture)
  end

  sheet:SetScript("OnShow", function()
    -- Open on your own device (the Deck on the Deck, the pad you use, the keyboard or the Naga)
    sheetDevice = sheetDevice or (Muster.DetectDevice() == "deck" and "deck") or Muster.Device()
      or (GetCVar("GamePadEnable") == "1" and Muster.PadName()) or "naga"
    RefreshSheet()
  end)
  sheet:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
  sheet:SetScript("OnEvent", function() RefreshSheet() end)
end

---------------------------------------------------------------------------
-- Registering the panels
---------------------------------------------------------------------------
local function RegisterPanels()
  if Settings and Settings.RegisterCanvasLayoutCategory then
    category = Settings.RegisterCanvasLayoutCategory(panel, "Muster")
    if Settings.RegisterCanvasLayoutSubcategory then
      sheet.musterCategory = Settings.RegisterCanvasLayoutSubcategory(category, sheet, L.UI_SHEET)
    end
    Settings.RegisterAddOnCategory(category)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
    InterfaceOptions_AddCategory(sheet)
  end
end

-- The Buttons sheet, open on your device
function Muster.OpenSheet()
  sheetDevice = nil
  if sheet.musterCategory and Settings and Settings.OpenToCategory then
    Settings.OpenToCategory(sheet.musterCategory:GetID())
  elseif InterfaceOptionsFrame_OpenToCategory then
    InterfaceOptionsFrame_OpenToCategory(sheet)
    InterfaceOptionsFrame_OpenToCategory(sheet)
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
-- Quick menu (right click on the minimap button): only what fits where you are playing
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

local menuTitle = menu:CreateFontString(nil, "ARTWORK", "GameFontNormal")
menuTitle:SetPoint("TOPLEFT", 10, -10)
local menuButtons = {}

local menuMode -- nil: the main list; "device": the device choice

local BuildMenu

local function MenuItems()
  if menuMode == "device" then
    local items, cur = {}, Muster.Device()
    for _, k in ipairs(Muster.Choices()) do
      items[#items + 1] = { (k == cur and "> " or "") .. DevTitle(k), "aparato " .. k }
    end
    items[#items + 1] = { "< " .. L.UI_BACK, nil, function() menuMode = nil; BuildMenu(); menu:Show() end }
    return items
  end
  local items = {
    { L.UI_PLACE_ALL, "" },
    { L.UI_UNDO, "deshacer" },
  }
  -- Other styles of play, if the class has them
  local _, token = UnitClass("player")
  local profile = Muster.classes[token or ""]
  if profile and profile.variants then
    local cur, keys = Muster.Variant(profile), {}
    for k in pairs(profile.variants) do keys[#keys + 1] = k end
    table.sort(keys)
    for _, k in ipairs(keys) do
      if k ~= cur then items[#items + 1] = { L.UI_STYLE:format(profile.variants[k].name or k), "estilo " .. k } end
    end
  end
  items[#items + 1] = { L.UI_DEVICE_MENU:format(DeviceText()), nil, function() menuMode = "device"; BuildMenu(); menu:Show() end }
  -- On the Deck the graphics change with the screen; elsewhere they live in Advanced
  if Muster.IsDeck() then
    items[#items + 1] = { L.UI_GFX_DECK, "graficos deck" }
    items[#items + 1] = { L.UI_GFX_TV, "graficos tv" }
  end
  items[#items + 1] = { L.UI_OPTIONS, nil, function() Muster.OpenOptions() end }
  return items
end

BuildMenu = function()
  menuTitle:SetText("Muster - " .. DeviceText())
  local items = MenuItems()
  local prev = menuTitle
  for i, it in ipairs(items) do
    local b = menuButtons[i]
    if not b then
      b = CreateFrame("Button", nil, menu, "UIPanelButtonTemplate")
      b:SetSize(260, 22)
      menuButtons[i] = b
    end
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, prev == menuTitle and -6 or -4)
    b:SetText(it[1])
    b:SetScript("OnClick", function()
      menu:Hide()
      if it[3] then it[3]() else Run(it[2]) end
    end)
    b:Show()
    prev = b
  end
  for i = #items + 1, #menuButtons do menuButtons[i]:Hide() end
  menu:SetSize(280, 10 + 16 + 6 + #items * 26 + 10)
end

local function ToggleMenu(anchor)
  if menu:IsShown() then menu:Hide(); return end
  menuMode = nil
  BuildMenu()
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
  icon:SetTexture("Interface\\AddOns\\Muster\\Media\\Icon")
  icon:SetSize(18, 18)
  icon:SetPoint("TOPLEFT", 7, -6)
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
