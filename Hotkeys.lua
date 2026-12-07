-- Short hotkey text on the action buttons of Bartender4 (LibActionButton-1.0).
-- Gamepad bindings such as SHIFT-PAD3 do not fit on a button and showed as "S...".
-- With gamepad mode on, a button shows its gamepad button ("X", also on the LT and RT bars);
-- otherwise its keyboard key,
-- so the Naga keys still show at home even if the gamepad is also bound.
local Muster = _G.Muster

local PAD_NAMES = {
  PAD1 = "A", PAD2 = "B", PAD3 = "X", PAD4 = "Y", PAD5 = "P5", PAD6 = "P6",
  PADLSHOULDER = "LB", PADRSHOULDER = "RB", PADLTRIGGER = "LT", PADRTRIGGER = "RT",
  PADLSTICK = "L3", PADRSTICK = "R3",
  PADDUP = "D^", PADDDOWN = "Dv", PADDLEFT = "D<", PADDRIGHT = "D>",
  PADFORWARD = "St", PADBACK = "Sel", PADSYSTEM = "Sys", PADSOCIAL = "Soc",
  PADPADDLE1 = "P1", PADPADDLE2 = "P2", PADPADDLE3 = "P3", PADPADDLE4 = "P4",
}

-- The names of the gamepad in use (PlayStation pads say L1, R1, [] ... instead of LB, RB, X ...)
local function PadNames(base)
  local dev = Muster.PadName and Muster.devices[Muster.PadName()]
  return (dev and dev.padNames and dev.padNames[base]) or PAD_NAMES[base]
end

local function CVar(name)
  if C_CVar and C_CVar.GetCVar then return C_CVar.GetCVar(name) end
  return GetCVar and GetCVar(name)
end

local function GamepadOn() return CVar("GamePadEnable") == "1" end

-- "SHIFT-PAD3" -> modifiers {"SHIFT"}, base "PAD3"
local function Split(key)
  local mods = {}
  local base = key
  while true do
    local m, rest = base:match("^(%u+)%-(.+)$")
    if not m or (m ~= "SHIFT" and m ~= "ALT" and m ~= "CTRL" and m ~= "META") then break end
    mods[#mods + 1] = m
    base = rest
  end
  return mods, base
end

local function IsPad(key)
  local _, base = Split(key)
  return PAD_NAMES[base] ~= nil or (base:match("^PAD") ~= nil)
end

-- The trigger that emulates each modifier, as set by /muster mando
local MOD_CVARS = { SHIFT = "GamePadEmulateShift", ALT = "GamePadEmulateAlt", CTRL = "GamePadEmulateCtrl" }

-- Only the base button: the side bars already say which trigger they are (left LT, right RT),
-- and "X" fits their smaller buttons where "LT+X" did not.
-- Ctrl is the exception: on Xbox and PlayStation pads LB / L1 held gives buttons 9-12 ("LB+X").
local function ShortPad(key)
  local allMods, base = Split(key)
  local parts = {}
  for _, m in ipairs(allMods) do
    if m == "CTRL" then
      local pad = CVar(MOD_CVARS.CTRL)
      parts[#parts + 1] = (pad and pad ~= "none" and PadNames(pad)) or "C"
    end
  end
  parts[#parts + 1] = PadNames(base) or base:gsub("^PAD", "")
  return table.concat(parts, "+")
end

-- Of all keys bound to a command, the one to show
local function Pick(...)
  local padKey, kbKey
  for i = 1, select("#", ...) do
    local k = select(i, ...)
    if k then
      if IsPad(k) then padKey = padKey or k else kbKey = kbKey or k end
    end
  end
  if GamepadOn() then return padKey or kbKey end
  return kbKey or padKey
end

local function Short(key)
  if IsPad(key) then return ShortPad(key) end
  local KB = LibStub and LibStub("LibKeyBound-1.0", true)
  return KB and KB:ToShortKey(key) or key
end

-- In gamepad mode, buttons that only have a keyboard key (9-12 on the Deck: its back buttons send
-- 9 0 - = through Steam Input) show the label the "deck" device gives them, such as L4.
local function DeviceLabel(target, key)
  if not (target and key and GamepadOn() and not IsPad(key)) then return nil end
  local deck = Muster.devices and Muster.devices[Muster.PadName and Muster.PadName() or "deck"]
  if not (deck and deck.labels) then return nil end
  local mods, base = Split(key)
  local i = tonumber(target:match("BUTTON(%d+)$") or "")
  if not i or i < 9 then return nil end
  for _, b in ipairs(deck.buttons or {}) do if b[2] == i then return nil end end -- it has a pad key
  local label = deck.labels[i]
  if not label then return nil end
  return label
end

local function GetHotkey(self)
  local name = ("CLICK %s:%s"):format(self:GetName(), self.config.keyBoundClickButton)
  local target = self.config.keyBoundTarget or name
  local key = Pick(GetBindingKey(target))
  if not key and self.config.keyBoundTarget then target = name; key = Pick(GetBindingKey(name)) end
  if key then return DeviceLabel(target, key) or Short(key) end
end

local LAB, installed

local function Refresh()
  if not (LAB and installed) then return end
  for button in pairs(LAB:GetAllButtons()) do
    if button.HotKey and button.config then
      local key = button:GetHotkey()
      if not key or key == "" or (button.config.hideElements and button.config.hideElements.hotkey) then
        button.HotKey:SetText(RANGE_INDICATOR)
        button.HotKey:Hide()
      else
        button.HotKey:SetText(key)
        button.HotKey:Show()
      end
    end
  end
end
Muster.RefreshHotkeys = Refresh

-- Every LibActionButton button shares one method table: replace its GetHotkey once
local function Install()
  if installed then return true end
  LAB = LibStub and LibStub("LibActionButton-1.0", true)
  if not LAB then return false end
  local button = next(LAB:GetAllButtons())
  local mt = button and getmetatable(button)
  local methods = mt and type(mt.__index) == "table" and mt.__index
  if not (methods and methods.GetHotkey) then return false end
  methods.GetHotkey = GetHotkey
  installed = true
  Refresh()
  return true
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("UPDATE_BINDINGS")
pcall(ev.RegisterEvent, ev, "CVAR_UPDATE")
ev:SetScript("OnEvent", function(_, event, name)
  if not installed then
    -- Bartender creates its buttons on login; try again a moment later if they are not there yet
    if not Install() and C_Timer then C_Timer.After(2, Install) end
    return
  end
  if event == "CVAR_UPDATE" and name and not tostring(name):find("GamePad") then return end
  if C_Timer then C_Timer.After(0, Refresh) else Refresh() end
end)
