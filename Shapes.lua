-- The device drawn on screen, like the Naga's 3x4 grid at home.
-- shape = "deck" lays out a bar's 12 buttons like the Steam Deck: d-pad on the left, X Y B and RB
-- on the right, the back buttons underneath. A layout bar can also take:
--   paging = { shift = 5, alt = 6 }: while Shift (LT) or Alt (RT) is held, the bar shows that bar's
--            page, so one gamepad on screen shows each layer as you hold its trigger.
--   hidden = true: the bar is not drawn (its keys still work; bindings click hidden buttons too).
-- Muster keeps each bar's own paging and visibility the first time it changes them and puts them
-- back for a layout that does not set them, such as home.
local Muster = _G.Muster

-- shape -> button number -> { column, row }, in button cells
Muster.SHAPES = {
  deck = {
    [5]  = { 1, 0 },                                     -- D^
    [8]  = { 0, 1 }, [6] = { 2, 1 },                     -- D<  D>
    [7]  = { 1, 2 },                                     -- Dv
    [2]  = { 5, 0 }, [4] = { 6, 0 },                     -- Y  RB
    [1]  = { 4, 1 }, [3] = { 6, 1 },                     -- X  B   (A, jump, would be at 5,2)
    [9]  = { 0, 3.15 }, [11] = { 1, 3.15 },              -- L4 L5
    [12] = { 5, 3.15 }, [10] = { 6, 3.15 },              -- R5 R4
  },
}

local function Place(bar)
  local shape = bar.musterShape and Muster.SHAPES[bar.musterShape]
  if not (shape and bar.buttons) or InCombatLockdown() then return end
  local pad = (bar.GetPadding and bar:GetPadding()) or 2
  local w, h = bar.button_width or 36, bar.button_height or 36
  local maxc, maxr = 0, 0
  for i, button in ipairs(bar.buttons) do
    local cell = shape[i]
    if cell then
      button:ClearAllPoints()
      button:SetPoint("TOPLEFT", bar, "TOPLEFT", 5 + cell[1] * (w + pad), -3 - cell[2] * (h + pad))
      if cell[1] > maxc then maxc = cell[1] end
      if cell[2] > maxr then maxr = cell[2] end
    end
  end
  if bar.SetSize then bar:SetSize((maxc + 1) * (w + pad) - pad + 8, (maxr + 1) * (h + pad) - pad + 8) end
end

local hooked = {}

local function SetShape(bar, shape)
  if not hooked[bar] and bar.UpdateButtonLayout then
    hooksecurefunc(bar, "UpdateButtonLayout", Place)
    hooked[bar] = true
  end
  if shape then
    bar.musterShape = shape
    Place(bar)
  elseif bar.musterShape then
    bar.musterShape = nil
    bar:UpdateButtonLayout()
  end
end

-- Bartender keeps a profile per character, so what a bar was like before Muster is kept per character too
local function Before(index)
  local db = Muster.DB()
  db.barsBeforeChar = db.barsBeforeChar or {}
  local who = Muster.CharKey()
  if not db.barsBeforeChar[who] then
    -- Older versions kept one table for the whole account: the first character to come by takes it
    db.barsBeforeChar[who] = db.barsBefore or {}
    db.barsBefore = nil
  end
  return db.barsBeforeChar[who], tostring(index)
end

local function SetPaging(bar, index, paging)
  if not (bar.config and bar.config.states and bar.SetStateOption) then return end
  local saved, key = Before(index)
  local s = bar.config.states
  saved[key] = saved[key] or {}
  if paging then
    -- Keep the bar's own paging once (the visibility code may have created this entry already)
    if saved[key].pagingSaved == nil then
      saved[key].pagingSaved = true
      saved[key].enabled, saved[key].shift, saved[key].alt = s.enabled, s.shift, s.alt
    end
    s.enabled = true
    s.shift, s.alt = paging.shift or 0, paging.alt or 0
    bar:UpdateStates()
  elseif saved[key].pagingSaved then
    if saved[key].enabled ~= nil then s.enabled = saved[key].enabled end
    s.shift, s.alt = saved[key].shift or 0, saved[key].alt or 0
    saved[key].pagingSaved, saved[key].enabled, saved[key].shift, saved[key].alt = nil, nil, nil, nil
    bar:UpdateStates()
  end
end

local function SetHidden(bar, index, hidden)
  if not (bar.config and bar.config.visibility and bar.SetVisibilityOption) then return end
  local saved, key = Before(index)
  saved[key] = saved[key] or {}
  if hidden then
    if saved[key].always == nil then saved[key].always = bar.config.visibility.always or false end
    bar:SetVisibilityOption("always", true)
  elseif saved[key].always ~= nil then
    bar:SetVisibilityOption("always", saved[key].always or nil)
    saved[key].always = nil
  end
end

-- Settings of a layout's action bars, following its base: index -> bar entry
local function ActionBarEntries(layout, out)
  out = out or {}
  if layout.base and Muster.layouts[layout.base] then ActionBarEntries(Muster.layouts[layout.base], out) end
  for _, b in ipairs(layout.bars or {}) do
    if b.module == "ActionBars" and b.index then out[b.index] = b end
  end
  return out
end

-- A layout setting, following its base
local function Opt(layout, key)
  while layout do
    if layout[key] ~= nil then return layout[key] end
    layout = layout.base and Muster.layouts[layout.base]
  end
end

-- Bartender modules a layout may hide (hideModules); any of them is shown again by a layout that does not
Muster.HIDEABLE_MODULES = { "BlizzardArt" }

-- Shape, paging and visibility of every action bar for this layout.
-- hideOthers = true hides the action bars the layout does not list (a new character's Bartender
-- profile comes with bars 2-4 and the Blizzard art across the bottom of the screen).
function Muster.ApplyBarLooks(layout)
  local BT = _G.Bartender4
  local AB = BT and BT:GetModule("ActionBars", true)
  if not (AB and AB.actionbars) or InCombatLockdown() then return end
  local entries = ActionBarEntries(layout)
  local others = Opt(layout, "hideOthers")
  for index, bar in pairs(AB.actionbars) do
    local b = entries[index]
    SetShape(bar, b and b.shape)
    SetPaging(bar, index, b and b.paging)
    if b then SetHidden(bar, index, b.hidden) else SetHidden(bar, index, others and true or nil) end
  end
  local hide = {}
  for _, name in ipairs(Opt(layout, "hideModules") or {}) do hide[name] = true end
  for _, name in ipairs(Muster.HIDEABLE_MODULES) do
    local mod = BT:GetModule(name, true)
    if mod and mod.bar then SetHidden(mod.bar, "mod:" .. name, hide[name] or nil) end
  end
end

-- After a /reload or login Bartender draws grids again: put back the last layout's shapes
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function()
  local name = MusterDB and MusterDB.lastLayout
  local layout = name and Muster.layouts[name]
  if not layout then return end
  local function go()
    if InCombatLockdown() then return end
    local BT = _G.Bartender4
    local AB = BT and BT:GetModule("ActionBars", true)
    if not (AB and AB.actionbars) then return end
    local entries = ActionBarEntries(layout)
    for index, bar in pairs(AB.actionbars) do SetShape(bar, (entries[index] or {}).shape) end
  end
  if C_Timer then C_Timer.After(1, go) else go() end
end)
