-- Button shapes: lay out the 12 buttons of a Bartender action bar in any arrangement, not just a grid.
-- A layout bar with shape = "deck" places its buttons like the Steam Deck: d-pad on the left,
-- X Y B RB on the right, back buttons underneath. Bartender redraws its bars as grids now and then
-- (on login, when you change its options), so Muster puts the shape back after every redraw.
local Muster = _G.Muster

-- shape -> button number -> { column, row }, in button cells (fractions are fine)
Muster.SHAPES = {
  deck = {
    [5] = { 1, 0 },                                  -- D^
    [8] = { 0, 1 },  [6] = { 2, 1 },                 -- D<  D>
    [7] = { 1, 2 },                                  -- Dv
    [2] = { 6, 0 },                                  -- Y
    [4] = { 4, 1 },  [1] = { 5, 1 },  [3] = { 7, 1 }, -- RB  X  B
    [9] = { 0, 3.3 }, [11] = { 1, 3.3 },             -- L4 L5
    [12] = { 6, 3.3 }, [10] = { 7, 3.3 },            -- R5 R4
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

-- shapes: bar frame -> shape name. Bars not in it go back to Bartender's grid.
function Muster.ApplyShapes(shapes)
  local BT = _G.Bartender4
  local AB = BT and BT:GetModule("ActionBars", true)
  if not (AB and AB.actionbars) then return end
  for _, bar in pairs(AB.actionbars) do
    local want = shapes[bar]
    if not hooked[bar] and bar.UpdateButtonLayout then
      hooksecurefunc(bar, "UpdateButtonLayout", Place)
      hooked[bar] = true
    end
    if want then
      bar.musterShape = want
      Place(bar)
    elseif bar.musterShape then
      bar.musterShape = nil
      bar:UpdateButtonLayout()
    end
  end
end

-- Shapes of a layout, following its base: bar frame -> shape name
function Muster.LayoutShapes(layout, out)
  out = out or {}
  if layout.base and Muster.layouts[layout.base] then Muster.LayoutShapes(Muster.layouts[layout.base], out) end
  local BT = _G.Bartender4
  local AB = BT and BT:GetModule("ActionBars", true)
  for _, b in ipairs(layout.bars or {}) do
    if b.module == "ActionBars" and b.index and AB and AB.actionbars and AB.actionbars[b.index] then
      out[AB.actionbars[b.index]] = b.shape or false
    end
  end
  for frame, s in pairs(out) do if s == false then out[frame] = nil end end
  return out
end

-- After a /reload or login Bartender has drawn grids again: put back the last layout's shapes
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function()
  local name = MusterDB and MusterDB.lastLayout
  local layout = name and Muster.layouts[name]
  if not layout then return end
  local function go()
    if InCombatLockdown() then return end
    Muster.ApplyShapes(Muster.LayoutShapes(layout))
  end
  if C_Timer then C_Timer.After(1, go) else go() end
end)
