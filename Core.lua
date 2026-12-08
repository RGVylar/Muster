-- Muster core: the registries and the engine that applies class profiles, devices and layouts.
-- Profiles are plain data (Classes/, Devices/, Layouts/); you should not need to touch this file to add one.
local _, ns = ...
local L = ns.L

local Muster = { classes = {}, devices = {}, layouts = {}, L = L }
_G.Muster = Muster

-- This character, as Name-Realm (Bartender keeps a profile per character)
function Muster.CharKey()
  return (UnitName("player") or "?") .. "-" .. (GetRealmName and GetRealmName() or "?")
end

function Muster.Print(msg) print("|cffffcc00Muster:|r " .. msg) end
function Muster.Error(msg) print("|cffff4444Muster:|r " .. msg) end

function Muster.RegisterClass(token, profile) profile.token = token; Muster.classes[token] = profile end
function Muster.RegisterDevice(name, device) device.name = name; Muster.devices[name] = device end
function Muster.RegisterLayout(name, layout) layout.name = name; Muster.layouts[name] = layout end

-- Action bar pages: a class profile fills these by name. Each page is 12 action slots.
--   main    = bar 1 (slots 1-12), what the 12 buttons do normally
--   stealth = bar 1 while stealthed / in the first stance or form (slots 73-84)
--   shift   = Shift + button -> MultiBar "bottom right", Bartender bar 5 (slots 49-60)
--   alt     = Alt + button   -> MultiBar "bottom left", Bartender bar 6 (slots 61-72)
-- A page may also be given as its first slot number (for example 85 for the second form of a druid).
Muster.PAGES = { main = 1, stealth = 73, shift = 49, alt = 61 }

local function Sorted(t)
  local out = {}
  for k in pairs(t) do out[#out + 1] = k end
  table.sort(out)
  return out
end
Muster.Sorted = Sorted

---------------------------------------------------------------------------
-- Spells, items and macros
---------------------------------------------------------------------------
local function SpellName(id)
  if C_Spell and C_Spell.GetSpellInfo then
    local i = C_Spell.GetSpellInfo(id); return i and i.name
  end
  return GetSpellInfo and (GetSpellInfo(id))
end

local function Known(id)
  return (IsPlayerSpell and IsPlayerSpell(id)) or (IsSpellKnown and IsSpellKnown(id))
end

local function PickupSpellID(id)
  if C_Spell and C_Spell.PickupSpell then C_Spell.PickupSpell(id) else PickupSpell(id) end
end

-- Helpers handed to a profile's macro bodies: H.N("key") gives the spell name in the client's language.
local function Helpers(profile)
  local H = { Name = SpellName, Known = Known }
  function H.Best(key)
    local list = profile.spells[key]
    if not list then return nil end
    for i = #list, 1, -1 do if Known(list[i]) then return list[i] end end
  end
  function H.N(key)
    local list = profile.spells[key]
    -- The best rank you know (lists may join several spells, Lesser Heal -> Heal -> Greater Heal)
    return (list and SpellName(H.Best(key) or list[1])) or key
  end
  return H
end

local function EnsureMacro(profile, H, mname)
  local def = profile.macros and profile.macros[mname]
  if not def then return nil end
  if not def.always and not H.Best(def.need) then return nil end
  local body = def.body(H)
  if not body then return nil end
  local icon = def.icon or "INV_MISC_QUESTIONMARK"
  local idx = GetMacroIndexByName(mname)
  if idx and idx > 0 then
    EditMacro(idx, mname, icon, body)
  else
    idx = CreateMacro(mname, icon, body, true)
  end
  return (idx and idx > 0) and idx or nil
end

-- what: "key" = spell from profile.spells, "m:Name" = macro, "i:12345" = item,
-- "s:12345" = one exact spell ID (set with the in-game editor), "-" = leave empty
local function Place(profile, H, slot, what, missing)
  ClearCursor()
  if what == "-" then return end
  if what:sub(1, 2) == "s:" then
    local id = tonumber(what:sub(3))
    if not (id and Known(id)) then missing[#missing + 1] = (id and SpellName(id)) or what; return end
    PickupSpellID(id)
  elseif what:sub(1, 2) == "i:" then
    local item = tonumber(what:sub(3))
    if (C_Item and C_Item.GetItemCount and C_Item.GetItemCount(item) or GetItemCount(item)) == 0 then return end
    if C_Item and C_Item.PickupItem then C_Item.PickupItem(item) else PickupItem(item) end
  elseif what:sub(1, 2) == "m:" then
    local idx = EnsureMacro(profile, H, what:sub(3))
    if not idx and not (profile.macros and profile.macros[what:sub(3)]) then
      idx = GetMacroIndexByName(what:sub(3)) -- a macro of your own, set with the editor
      if idx == 0 then idx = nil end
    end
    if not idx then missing[#missing + 1] = what:sub(3); return end
    PickupMacro(idx)
  else
    local id = H.Best(what)
    if not id then missing[#missing + 1] = H.N(what); return end
    PickupSpellID(id)
  end
  if GetCursorInfo() then PlaceAction(slot) end
  ClearCursor()
end

Muster.Helpers = Helpers
Muster.EnsureMacro = EnsureMacro
Muster.SpellName = SpellName
Muster.Known = Known

-- Changes made with the in-game editor, per class: MusterDB.overrides[token][page][button] = what
function Muster.Overrides(token, create)
  MusterDB = MusterDB or {}
  MusterDB.overrides = MusterDB.overrides or {}
  if create and not MusterDB.overrides[token] then MusterDB.overrides[token] = {} end
  return MusterDB.overrides[token]
end

-- Styles: a class can be played in more than one way. profile.variants = { key = { name, bars } };
-- a style's bars only list the buttons that change from the class's bars ("-" empties a button).
-- The chosen style is kept per class in MusterDB.variants; profile.defaultVariant is the first choice.
function Muster.Variant(profile)
  if not (profile and profile.variants) then return nil end
  local v = MusterDB and MusterDB.variants and MusterDB.variants[profile.token]
  if v and profile.variants[v] then return v end
  return profile.defaultVariant
end

function Muster.SetVariant(token, key)
  MusterDB = MusterDB or {}
  MusterDB.variants = MusterDB.variants or {}
  MusterDB.variants[token] = key
end

-- Key for the editor's changes: the class, plus the style when it has styles ("HUNTER/melee")
function Muster.ProfileKey(profile)
  local v = Muster.Variant(profile)
  return v and (profile.token .. "/" .. v) or profile.token
end

local function MergeBars(bars, from)
  for page, list in pairs(from or {}) do
    local key = tonumber(page) or page
    bars[key] = bars[key] or {}
    for b, w in pairs(list) do bars[key][tonumber(b) or b] = w end
  end
end

-- The profile's bars, then its chosen style, then the player's own changes on top
function Muster.GetBars(profile)
  local bars = {}
  MergeBars(bars, profile.bars)
  local v = Muster.Variant(profile)
  if v then MergeBars(bars, profile.variants[v].bars) end
  for page, list in pairs(Muster.Overrides(Muster.ProfileKey(profile)) or {}) do
    local key = tonumber(page) or page
    bars[key] = bars[key] or {}
    for b, w in pairs(list) do bars[key][tonumber(b) or b] = w end
  end
  return bars
end

function Muster.FirstSlot(page) return Muster.PAGES[page] or tonumber(page) end

-- Places one thing in one action slot. Returns true if something was placed.
function Muster.PlaceWhat(profile, slot, what)
  local missing = {}
  PickupAction(slot); ClearCursor()
  Place(profile, Helpers(profile), slot, what, missing)
  return #missing == 0
end

-- Places the player's class profile on the bars. Returns the profile and the list of things not known yet.
function Muster.ApplyClass(token)
  token = token or select(2, UnitClass("player"))
  local profile = Muster.classes[token or ""]
  if not profile then Muster.Print(L.NO_PROFILE:format(token or "?")); return nil end
  if profile.basic and not Muster.basicWarned then Muster.basicWarned = true; Muster.Print(L.BASIC_PROFILE) end
  local H, missing = Helpers(profile), {}
  local bars = Muster.GetBars(profile)
  for page in pairs(bars) do
    local first = Muster.FirstSlot(page)
    for i = 0, 11 do PickupAction(first + i); ClearCursor() end
  end
  for page, list in pairs(bars) do
    local first = Muster.FirstSlot(page)
    for btn, what in pairs(list) do Place(profile, H, first + btn - 1, what, missing) end
  end
  ClearCursor()
  local seen, list = {}, {}
  for _, m in ipairs(missing) do if not seen[m] then seen[m] = true; list[#list + 1] = m end end
  return profile, list
end

---------------------------------------------------------------------------
-- Devices: key bindings
---------------------------------------------------------------------------
local function SaveAllBindings()
  -- In Forever SaveBindings/GetCurrentBindingsSet may be missing or live in C_KeyBindings
  local KB = C_KeyBindings or {}
  local getSet = GetCurrentBindingsSet or KB.GetCurrentBindingsSet
  local save = SaveBindings or KB.SaveBindings
  if save then save((getSet and getSet()) or 1) end
end

-- Binds a device: each button -> its slot on bar 1, plus SHIFT- and ALT- for the side bars.
-- Returns the device and the list of actions that could not be bound, or nil if unknown.
-- Adds a modifier to a key in WoW's order (ALT-CTRL-SHIFT-): "SHIFT" + "CTRL-PAD3" -> "CTRL-SHIFT-PAD3"
local MOD_ORDER = { "ALT", "CTRL", "SHIFT" }
local function WithMod(mod, key)
  local have, base = { [mod] = true }, key
  while true do
    local m, rest = base:match("^(%u+)%-(.+)$")
    if not (m == "ALT" or m == "CTRL" or m == "SHIFT") then break end
    have[m], base = true, rest
  end
  local out = ""
  for _, m in ipairs(MOD_ORDER) do if have[m] then out = out .. m .. "-" end end
  return out .. base
end
Muster.WithMod = WithMod

-- The gamepad in use: the device you play with when it is a pad, else the last pad chosen (Deck by default)
function Muster.PadName()
  local d = Muster.Device and Muster.Device()
  if d and Muster.devices[d] and Muster.devices[d].pad then return d end
  local p = MusterDB and MusterDB.pad
  if p and Muster.devices[p] and Muster.devices[p].pad then return p end
  return "deck"
end

function Muster.BindDevice(name)
  local dev = Muster.devices[name]
  if not dev then
    Muster.Print(L.UNKNOWN:format(L.KIND_DEVICE, tostring(name), table.concat(Sorted(Muster.devices), ", ")))
    return nil
  end
  for k, v in pairs(dev.cvars or {}) do pcall(SetCVar, k, v) end
  for _, key in ipairs(dev.clear or {}) do SetBinding(key) end
  for _, b in ipairs(dev.buttons or {}) do
    local key, i = b[1], b[2]
    SetBinding(key, "ACTIONBUTTON" .. i)
    SetBinding(WithMod("SHIFT", key), "MULTIACTIONBAR2BUTTON" .. i)
    SetBinding(WithMod("ALT", key), "MULTIACTIONBAR1BUTTON" .. i)
  end
  local failed = {}
  for _, a in ipairs(dev.actions or {}) do
    local ok = false
    for j = 2, #a do
      ok = SetBinding(a[1], a[j])
      if ok then break end
    end
    if not ok then failed[#failed + 1] = a[1] .. "=" .. a[2] end
  end
  SaveAllBindings()
  return dev, failed
end
Muster.SaveAllBindings = SaveAllBindings

-- Turns WoW's gamepad mode off again (for example at home, after using the Steam Deck).
-- The gamepad bindings stay; they do nothing without gamepad mode.
function Muster.GamepadOff()
  pcall(SetCVar, "GamePadEnable", "0")
  pcall(SetCVar, "GamePadEmulateShift", "none")
  pcall(SetCVar, "GamePadEmulateAlt", "none")
end

---------------------------------------------------------------------------
-- Layouts: Bartender4 bar positions
---------------------------------------------------------------------------
local function BarFrame(module, index)
  local BT = _G.Bartender4
  local mod = BT and BT:GetModule(module, true)
  if not mod then return nil end
  if index then return mod.actionbars and mod.actionbars[index] end
  return mod.bar
end

local function SetPos(bar, point, x, y, scale, rows)
  if not (bar and bar.config and bar.config.position and bar.LoadPosition) then return false end
  local p = bar.config.position
  p.point, p.x, p.y = point, x, y
  if scale then p.scale = scale end
  if rows and bar.SetRows then bar:SetRows(rows) end
  bar:LoadPosition()
  return true
end

-- Every Bartender bar in use, with a readable name
local function AllBars()
  local BT, list = _G.Bartender4, {}
  if not BT then return list end
  local AB = BT:GetModule("ActionBars", true)
  if AB and AB.actionbars then
    for i, bar in pairs(AB.actionbars) do list[#list + 1] = { "Bar " .. i, bar } end
  end
  for name, mod in BT:IterateModules() do
    if mod.bar then list[#list + 1] = { name, mod.bar } end
  end
  return list
end

-- How far a frame sticks out of the screen, in UIParent units. 0, 0 = it fits
local function Overflow(f)
  if not (f and f.IsShown and f:IsShown()) then return nil end
  -- A Bartender bar is a 1x1 anchor; its real size is the overlay, which follows the content
  local m = (f.overlay and f.overlay.GetLeft and f.overlay:GetLeft()) and f.overlay or f
  if not m:GetLeft() then return nil end
  local k = m:GetEffectiveScale() / UIParent:GetEffectiveScale()
  local W, H = UIParent:GetWidth(), UIParent:GetHeight()
  local l, r, b, t = m:GetLeft() * k, m:GetRight() * k, m:GetBottom() * k, m:GetTop() * k
  local dx = (l < 0 and -l) or (r > W and W - r) or 0
  local dy = (b < 0 and -b) or (t > H and H - t) or 0
  return dx, dy
end

-- Moves every Bartender bar that sticks out back inside the screen
local function Clamp()
  local moved = {}
  for _, e in ipairs(AllBars()) do
    local bar = e[2]
    local dx, dy = Overflow(bar)
    if dx and (dx ~= 0 or dy ~= 0) and bar.config and bar.config.position then
      local p = bar.config.position
      p.x = p.x + dx + (dx > 0 and 4 or dx < 0 and -4 or 0)
      p.y = p.y + dy + (dy > 0 and 4 or dy < 0 and -4 or 0)
      bar:LoadPosition()
      moved[#moved + 1] = e[1]
    end
  end
  return moved
end

-- Centres a bar horizontally by measuring it, whatever its width or the screen size
function Muster.CenterBar(bar)
  local m = bar and bar.overlay
  if not (m and m.GetLeft and m:GetLeft() and bar.config and bar.config.position) then return end
  local k = m:GetEffectiveScale() / UIParent:GetEffectiveScale()
  local dx = UIParent:GetWidth() / 2 - (m:GetLeft() + m:GetRight()) / 2 * k
  if math.abs(dx) > 0.5 then
    bar.config.position.x = bar.config.position.x + dx
    bar:LoadPosition()
  end
end

local function ApplyBars(layout, done)
  if layout.base and Muster.layouts[layout.base] then ApplyBars(Muster.layouts[layout.base], done) end
  for _, b in ipairs(layout.bars or {}) do
    local frame = BarFrame(b.module, b.index)
    if SetPos(frame, b.point, b.x, b.y, b.scale, b.rows) then
      done[frame] = true
      if b.center then Muster.CenterBar(frame) end
    end
  end
end

-- Blizzard frames placed next to the bars (player and target health): frames = { { name, point,
-- bar = { module, index }, rel, x, y } }. A layout with base gets the base's frames, its own win.
local function CollectFrames(layout, out)
  if layout.base and Muster.layouts[layout.base] then CollectFrames(Muster.layouts[layout.base], out) end
  for _, f in ipairs(layout.frames or {}) do out[f.name] = f end
end

function Muster.ApplyFrames(name)
  if (MusterDB and MusterDB.moveFrames == false) or InCombatLockdown() then return end
  local layout = Muster.layouts[name or ""]
  if not layout then return end
  local list = {}
  CollectFrames(layout, list)
  for fname, f in pairs(list) do
    local frame = _G[fname]
    local anchor = f.bar and BarFrame(f.bar.module, f.bar.index)
    -- Anchor to one of the bar's buttons when asked: a Bartender bar frame can be wider than its buttons
    local target = anchor
    if anchor and f.bar.button and anchor.buttons and anchor.buttons[f.bar.button] then
      target = anchor.buttons[f.bar.button]
    elseif anchor and anchor.overlay then
      -- The bar frame itself is 1x1 at its top-left corner: its real size is the overlay
      -- (hidden while the bars are locked, but still placed and sized)
      target = anchor.overlay
    end
    if frame and anchor and anchor:IsShown() then
      pcall(function()
        frame:ClearAllPoints()
        frame:SetPoint(f.point, target, f.rel, f.x or 0, f.y or 0)
      end)
    end
  end
end

function Muster.ApplyLayout(name)
  local layout = Muster.layouts[name]
  if not layout then
    Muster.Print(L.UNKNOWN:format(L.KIND_LAYOUT, tostring(name), table.concat(Sorted(Muster.layouts), ", ")))
    return
  end
  if not _G.Bartender4 then Muster.Print(L.NO_BARTENDER); return end
  local done, n = {}, 0
  -- Shape, paging and visibility first, so that centring measures the bars as they will look
  if Muster.ApplyBarLooks then Muster.ApplyBarLooks(layout) end
  ApplyBars(layout, done)
  MusterDB = MusterDB or {}
  MusterDB.lastLayout = name
  MusterDB.charLayout = MusterDB.charLayout or {}
  MusterDB.charLayout[Muster.CharKey()] = name
  for _ in pairs(done) do n = n + 1 end
  local msg = L.LAYOUT_DONE:format(name, n)
  if layout.clamp then
    local moved = Clamp()
    if #moved > 0 then msg = msg .. " " .. L.MOVED:format(table.concat(moved, ", ")) end
  end
  Muster.ApplyFrames(name)
  if name == "deck" then msg = msg .. " " .. L.BACK_HOME end
  Muster.Print(msg)
end

-- Blizzard and addon frames also checked by /muster check
Muster.CHECK_FRAMES = { "PlayerFrame", "TargetFrame", "FocusFrame", "MinimapCluster", "ChatFrame1",
  "ObjectiveTrackerFrame", "QuestWatchFrame", "BuffFrame", "CastingBarFrame", "PlayerCastingBarFrame",
  "MicroMenuContainer", "BagsBar", "MainStatusTrackingBarContainer", "Questie_BaseFrame", "RXPFrame",
  "TomTomCrazyArrow" }

Muster.AllBars = AllBars
Muster.SetPos = SetPos

function Muster.Check()
  local W, H = UIParent:GetWidth(), UIParent:GetHeight()
  local pw, ph = 0, 0
  if GetPhysicalScreenSize then pw, ph = GetPhysicalScreenSize() end
  Muster.Print(L.SCREEN:format(pw, ph, W, H, UIParent:GetEffectiveScale()))
  local bad = 0
  local function test(name, f)
    local dx, dy = Overflow(f)
    if dx and (dx ~= 0 or dy ~= 0) then
      bad = bad + 1
      print(L.OFF_SCREEN:format(name, math.abs(dx), math.abs(dy)))
    end
  end
  for _, e in ipairs(AllBars()) do test(e[1], e[2]) end
  for _, n in ipairs(Muster.CHECK_FRAMES) do test(n, _G[n]) end
  Muster.Print(bad == 0 and L.ALL_FIT or L.N_OFF:format(bad))
end
