-- Muster extras: undo, automatic device, new spells, bag macros, sharing.
-- Loaded after Core.lua and the profiles, before Commands.lua.
local Muster = _G.Muster
local L = Muster.L

local function DB()
  MusterDB = MusterDB or {}
  -- Muster only acts on its own (device detection, new spells) once you have used it.
  -- Older installs already set something up, so they count as used.
  if MusterDB.used == nil and (MusterDB.lastLayout or MusterDB.undo or MusterDB.overrides) then MusterDB.used = true end
  if MusterDB.auto == nil then MusterDB.auto = true end
  -- What you play with, per situation: pc, handheld (Deck on its own screen), docked (Deck on a TV or monitor)
  MusterDB.devices = MusterDB.devices or {}
  if MusterDB.device ~= nil then MusterDB.devices.pc = MusterDB.devices.pc or MusterDB.device; MusterDB.device = nil end
  -- Installs from before the device question already used the Naga setup at home
  if MusterDB.devices.pc == nil and MusterDB.lastLayout then MusterDB.devices.pc = "naga" end
  MusterDB.learn = MusterDB.learn or "ask" -- "ask", "auto" or "off"
  return MusterDB
end
Muster.DB = DB

---------------------------------------------------------------------------
-- Undo: a picture of bars, keys, gamepad settings and bar positions, taken before each change
---------------------------------------------------------------------------
-- Action slots Muster may touch: bar 1, the stance or form pages and the two side bars
local SLOTS = {}
for i = 1, 12 do SLOTS[#SLOTS + 1] = i end
for i = 49, 108 do SLOTS[#SLOTS + 1] = i end

local CVARS = { "GamePadEnable", "GamePadEmulateShift", "GamePadEmulateAlt", "GamePadEmulateCtrl",
  "GamePadCursorAutoEnable" }

local function DeviceKeys()
  local keys, seen = {}, {}
  local function add(k) if k and not seen[k] then seen[k] = true; keys[#keys + 1] = k end end
  for _, dev in pairs(Muster.devices) do
    for _, b in ipairs(dev.buttons or {}) do add(b[1]); add("SHIFT-" .. b[1]); add("ALT-" .. b[1]) end
    for _, a in ipairs(dev.actions or {}) do add(a[1]) end
  end
  return keys
end

function Muster.Snapshot()
  local snap = { actions = {}, bindings = {}, cvars = {}, bars = {} }
  for _, slot in ipairs(SLOTS) do
    local t, id = GetActionInfo(slot)
    if t == "macro" then
      snap.actions[slot] = { t = "macro", name = GetActionText(slot) }
    elseif t == "spell" or t == "item" then
      snap.actions[slot] = { t = t, id = id }
    end
  end
  for _, k in ipairs(DeviceKeys()) do snap.bindings[k] = GetBindingAction(k) or "" end
  for _, c in ipairs(CVARS) do snap.cvars[c] = GetCVar(c) end
  for _, e in ipairs(Muster.AllBars()) do
    local p = e[2].config and e[2].config.position
    if p then snap.bars[e[1]] = { point = p.point, x = p.x, y = p.y, scale = p.scale } end
  end
  DB().undo = snap
end

function Muster.Undo()
  local snap = DB().undo
  if not snap then Muster.Print(L.UNDO_NONE); return end
  for _, slot in ipairs(SLOTS) do
    PickupAction(slot); ClearCursor()
    local a = snap.actions[slot]
    if a then
      if a.t == "spell" then
        if C_Spell and C_Spell.PickupSpell then C_Spell.PickupSpell(a.id) else PickupSpell(a.id) end
      elseif a.t == "item" then
        if C_Item and C_Item.PickupItem then C_Item.PickupItem(a.id) else PickupItem(a.id) end
      elseif a.t == "macro" and a.name then
        local idx = GetMacroIndexByName(a.name)
        if idx and idx > 0 then PickupMacro(idx) end
      end
      if GetCursorInfo() then PlaceAction(slot) end
      ClearCursor()
    end
  end
  for k, action in pairs(snap.bindings) do
    if action == "" then SetBinding(k) else SetBinding(k, action) end
  end
  Muster.SaveAllBindings()
  for c, v in pairs(snap.cvars) do if v then pcall(SetCVar, c, v) end end
  for _, e in ipairs(Muster.AllBars()) do
    local p = snap.bars[e[1]]
    if p then Muster.SetPos(e[2], p.point, p.x, p.y, p.scale) end
  end
  DB().undo = nil
  Muster.Print(L.UNDO_DONE)
end

---------------------------------------------------------------------------
-- Where you are playing. Two questions, kept apart:
--   is this computer a Steam Deck? (its graphics chip says so, whatever the screen)
--   which screen? the Deck's own (1280x800) or a TV or monitor it is plugged into
-- giving three situations: "pc", "handheld" and "docked". Each remembers what you play with.
---------------------------------------------------------------------------
local function ScreenSize()
  local w, h = 0, 0
  if GetPhysicalScreenSize then w, h = GetPhysicalScreenSize() end
  return w, h
end

local function DeckScreen()
  local w, h = ScreenSize()
  return (w == 1280 and h == 800) or (w == 800 and h == 1280)
end

-- The Deck's chip is an AMD "Custom GPU 0405" (LCD) or "0932" (OLED); Linux drivers call them
-- Van Gogh and Sephiroth. nil when the game does not say.
local gpuDeck
local function GpuSaysDeck()
  if gpuDeck ~= nil then return gpuDeck or nil end
  local ok, list = pcall(function()
    return C_VideoOptions and C_VideoOptions.GetGxAdapterInfo and C_VideoOptions.GetGxAdapterInfo()
  end)
  gpuDeck = false
  if ok and type(list) == "table" then
    for _, a in ipairs(list) do
      local n = type(a) == "table" and tostring(a.name or ""):lower() or ""
      if n:find("custom gpu 0405") or n:find("custom gpu 0932") or n:find("van ?gogh")
        or n:find("sephiroth") or n:find("aerith") then gpuDeck = true end
    end
    if #list > 0 then return gpuDeck end
  end
  return nil
end
Muster.GpuSaysDeck = GpuSaysDeck

function Muster.IsDeck()
  local db = DB()
  if db.isDeck ~= nil then return db.isDeck end -- set by hand in Advanced
  if GpuSaysDeck() then return true end
  -- The game would not say: its own screen gives it away, and once seen it is remembered
  if DeckScreen() then db.deckSeen = true end
  return db.deckSeen and true or false
end

function Muster.Situation()
  if not Muster.IsDeck() then return "pc" end
  -- With auto detection off the Deck counts as handheld, as before
  if DeckScreen() or not DB().auto then return "handheld" end
  return "docked"
end

-- Old name, still used here and there: "deck" while playing the Deck in your hands
function Muster.DetectDevice()
  return Muster.Situation() == "handheld" and "deck" or "home"
end

-- What can be chosen where: the Deck's own controls only on a Deck
Muster.HOME_DEVICES = { "naga", "keyboard", "xbox", "ps", "steamcontroller" }
Muster.DECK_DEVICES = { "deck", "xbox", "ps", "steamcontroller", "keyboard", "naga" }
function Muster.Choices()
  return Muster.IsDeck() and Muster.DECK_DEVICES or Muster.HOME_DEVICES
end

-- What you play with now. The Deck in your hands needs no question; elsewhere nil means not chosen yet.
function Muster.Device()
  local sit = Muster.Situation()
  local d = DB().devices[sit]
  if d and Muster.devices[d] then return d end
  if sit == "handheld" then return "deck" end
end

function Muster.SetDevice(key)
  DB().devices[Muster.Situation()] = key
  if Muster.IsPad(key) then DB().pad = key end
end

function Muster.IsPad(name)
  local dev = name and Muster.devices[name]
  return dev and dev.pad and true or false
end

-- The screen layout for a device: the Naga's three blocks, one row for the keyboard, and a gamepad
-- drawn on screen for the pads (bigger on a TV or monitor, to be seen from the sofa)
function Muster.LayoutFor(dev)
  if dev == "keyboard" then return "keyboard" end
  if Muster.IsPad(dev) then return Muster.Situation() == "handheld" and "deck" or "pad" end
  return "home"
end

-- Graphics that go with the screen, only on a Deck
local SIT_GFX = { handheld = "graficos deck", docked = "graficos tv" }

-- Returns the list of /muster commands needed to match where you are, possibly empty, and the situation.
-- When the situation changed since last time everything is set up again (keys, bars, graphics).
function Muster.AutoDeviceCommands()
  local sit = Muster.Situation()
  local dev = Muster.Device()
  local cmds = {}
  if not dev then return cmds, sit end
  local db = DB()
  -- A computer that was already set up before situations existed: nothing to redo
  if db.lastSituation == nil and sit == "pc" then db.lastSituation = "pc" end
  if db.lastSituation ~= sit then
    db.lastSituation = sit
    cmds[#cmds + 1] = ""
    if SIT_GFX[sit] and db.autoGfx ~= false then cmds[#cmds + 1] = SIT_GFX[sit] end
    return cmds, sit
  end
  local want = Muster.LayoutFor(dev)
  local pad = GetCVar("GamePadEnable") == "1"
  if Muster.IsPad(dev) and not pad then cmds[#cmds + 1] = "mando" end
  -- With the Naga or the keyboard only the Deck's own gamepad mode is turned off: a pad you plug in stays on
  if not Muster.IsPad(dev) and pad and Muster.PadName() == "deck" then cmds[#cmds + 1] = "mando off" end
  -- Per character: each one has its own Bartender profile, so a new character gets the bars placed too
  local mine = db.charLayout and db.charLayout[Muster.CharKey()]
  if _G.Bartender4 and mine ~= want then cmds[#cmds + 1] = "ui " .. want end
  return cmds, sit
end

---------------------------------------------------------------------------
-- New spells: what the profile would place now that is not on the bars yet
---------------------------------------------------------------------------
-- Only fills empty slots or replaces another rank of the same spell, never something you put there.
function Muster.PendingUpdates()
  local _, token = UnitClass("player")
  local profile = Muster.classes[token or ""]
  if not profile then return {} end
  local H, list = Muster.Helpers(profile), {}
  for page, buttons in pairs(Muster.GetBars(profile)) do
    local first = Muster.FirstSlot(page)
    for btn, what in pairs(buttons) do
      local slot = first + btn - 1
      local t, id = GetActionInfo(slot)
      local p2 = what:sub(1, 2)
      if p2 ~= "m:" and p2 ~= "i:" and p2 ~= "s:" and what ~= "-" and profile.spells[what] then
        local best = H.Best(what)
        if best and not (t == "spell" and id == best) then
          local sameSpell = false
          if t == "spell" then for _, r in ipairs(profile.spells[what]) do if r == id then sameSpell = true end end end
          if not t or sameSpell then list[#list + 1] = { slot = slot, what = what, name = H.N(what) } end
        end
      elseif p2 == "m:" and not t then
        local def = profile.macros and profile.macros[what:sub(3)]
        if def and (def.always or H.Best(def.need)) then
          list[#list + 1] = { slot = slot, what = what, name = what:sub(3) }
        end
      end
    end
  end
  return list, profile
end

function Muster.ApplyUpdates(list, profile)
  local names, seen = {}, {}
  for _, u in ipairs(list) do
    if Muster.PlaceWhat(profile, u.slot, u.what) and not seen[u.name] then
      seen[u.name] = true; names[#names + 1] = u.name
    end
  end
  ClearCursor()
  if #names > 0 then Muster.Print(L.LEARN_PLACED:format(table.concat(names, ", "))) end
end

local function Names(list)
  local names, seen = {}, {}
  for _, u in ipairs(list) do if not seen[u.name] then seen[u.name] = true; names[#names + 1] = u.name end end
  return table.concat(names, ", ")
end

StaticPopupDialogs["MUSTER_LEARN"] = {
  text = "%s",
  button1 = YES or "Yes",
  button2 = NO or "No",
  OnAccept = function(self, data)
    if InCombatLockdown() then Muster.Print(L.COMBAT); return end
    Muster.ApplyUpdates(data.list, data.profile)
  end,
  timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

-- force: checking because the player asked (a button or /muster revisar), not on its own:
-- it runs even if Muster has not been used yet or new spells are set to "do nothing"
function Muster.CheckLearned(force)
  if InCombatLockdown() then if force then Muster.Print(L.COMBAT) end return end
  if not force and (not DB().used or DB().learn == "off") then return end
  local list, profile = Muster.PendingUpdates()
  if #list == 0 then if force then Muster.Print(L.LEARN_NONE) end return end
  if force and DB().learn == "off" then
    local dlg = StaticPopup_Show("MUSTER_LEARN", L.LEARN_ASK:format(Names(list)))
    if dlg then dlg.data = { list = list, profile = profile } end
    return
  end
  if DB().learn == "auto" then
    Muster.ApplyUpdates(list, profile)
  else
    local dlg = StaticPopup_Show("MUSTER_LEARN", L.LEARN_ASK:format(Names(list)))
    if dlg then dlg.data = { list = list, profile = profile } end
  end
end

---------------------------------------------------------------------------
-- Gamepads plugged in: which kind (by its maker), and what to do when one comes or goes.
-- DB().padSwitch: "ask" (default), "connect" (switch when plugged in), "use" (switch when you
-- press something on it) or "off".
---------------------------------------------------------------------------
local VENDORS = { [0x045E] = "xbox", [0x054C] = "ps", [0x28DE] = "valve" }

local function RawState(id)
  local g = C_GamePad
  if not (g and g.GetDeviceRawState) then return nil end
  local ok, s = pcall(g.GetDeviceRawState, id)
  return ok and type(s) == "table" and s or nil
end

-- "xbox", "ps", "steamcontroller" or "deck" for a gamepad id, and its name; nil if unknown
function Muster.PadKind(id)
  local s = RawState(id)
  if not s then return nil end
  local kind = VENDORS[s.vendorID or -1]
  local n = tostring(s.name or ""):lower()
  if not kind then
    if n:find("xbox") then kind = "xbox"
    elseif n:find("playstation") or n:find("dualsense") or n:find("dualshock") or n:find("wireless controller") then kind = "ps"
    elseif n:find("steam") then kind = "valve" end
  end
  -- Valve: the Deck's own controls while it is in your hands, a Steam Controller anywhere else
  if kind == "valve" then kind = Muster.Situation() == "handheld" and "deck" or "steamcontroller" end
  return kind, s.name
end

function Muster.ConnectedPads()
  local out, g = {}, C_GamePad
  if not (g and g.GetAllDeviceIDs) then return out end
  local ok, ids = pcall(g.GetAllDeviceIDs)
  for _, id in ipairs(ok and ids or {}) do
    local kind, name = Muster.PadKind(id)
    if kind then out[#out + 1] = { id = id, kind = kind, name = name } end
  end
  return out
end

local function SwitchToPad(p)
  local sit, cur = Muster.Situation(), Muster.Device()
  DB().prevDevice = DB().prevDevice or {}
  if cur and not Muster.IsPad(cur) then DB().prevDevice[sit] = cur end
  Muster.Run("aparato " .. p.kind)
end

local function PadTitle(kind)
  return Muster.DevTitle and Muster.DevTitle(kind) or kind
end

StaticPopupDialogs["MUSTER_PAD"] = {
  text = "%s",
  button1 = YES or "Yes",
  button2 = NO or "No",
  OnAccept = function(self, data) SwitchToPad(data) end,
  OnCancel = function(self, data, reason)
    -- No: not again until it is plugged in again
    if reason == "clicked" and data then DB().padDeclined = data.kind end
  end,
  timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

StaticPopupDialogs["MUSTER_PAD_GONE"] = {
  text = "%s",
  button1 = YES or "Yes",
  button2 = NO or "No",
  OnAccept = function(self, data) Muster.Run("aparato " .. data) end,
  timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

-- "use": watch the pad until a button or a stick moves, then switch
local watcher = CreateFrame("Frame")
watcher:Hide()
local watched, baseAxes, since = nil, nil, 0
watcher:SetScript("OnUpdate", function(self, elapsed)
  since = since + elapsed
  if since < 0.2 then return end
  since = 0
  local s = watched and RawState(watched.id)
  if not s then self:Hide(); return end
  local moved = false
  for _, b in pairs(s.rawButtons or {}) do if b then moved = true end end
  -- Axes are compared with how they were at rest: some triggers rest at -1, not 0
  for i, a in pairs(s.rawAxes or {}) do
    if baseAxes and baseAxes[i] and math.abs(a - baseAxes[i]) > 0.5 then moved = true end
  end
  if moved and not InCombatLockdown() then
    self:Hide()
    SwitchToPad(watched)
  end
end)

local function Watch(p)
  local s = RawState(p.id)
  watched, baseAxes, since = p, {}, 0
  for i, a in pairs(s and s.rawAxes or {}) do baseAxes[i] = a end
  watcher:Show()
end

-- A gamepad is there (plugged in now, or already at login): offer it, switch to it or watch it
function Muster.PadArrived()
  if not DB().used then return end
  local mode = DB().padSwitch or "ask"
  if mode == "off" or Muster.Situation() == "handheld" then return end
  local p = Muster.ConnectedPads()[1]
  if not p or Muster.Device() == p.kind then return end
  if mode == "connect" then SwitchToPad(p)
  elseif mode == "use" then Watch(p)
  elseif DB().padDeclined ~= p.kind then
    local dlg = StaticPopup_Show("MUSTER_PAD", L.PAD_ASK:format(PadTitle(p.kind)))
    if dlg then dlg.data = p end
  end
end

-- The gamepad you were playing with is gone: back to what you had before, asking unless set to switch
function Muster.PadLeft()
  watcher:Hide()
  DB().padDeclined = nil
  if not DB().used or #Muster.ConnectedPads() > 0 then return end
  local mode = DB().padSwitch or "ask"
  local sit, cur = Muster.Situation(), Muster.Device()
  local prev = DB().prevDevice and DB().prevDevice[sit]
  if mode == "off" or not prev or not Muster.IsPad(cur) or cur == "deck" then return end
  if mode == "ask" then
    local dlg = StaticPopup_Show("MUSTER_PAD_GONE", L.PAD_GONE_ASK:format(PadTitle(prev)))
    if dlg then dlg.data = prev end
  else
    Muster.Run("aparato " .. prev)
  end
end

---------------------------------------------------------------------------
-- Bag macros: refresh "always" macros (bandage, potion...) when the bags change
---------------------------------------------------------------------------
function Muster.RefreshMacros()
  if InCombatLockdown() then return end
  local _, token = UnitClass("player")
  local profile = Muster.classes[token or ""]
  if not (profile and profile.macros) then return end
  local H = Muster.Helpers(profile)
  for name, def in pairs(profile.macros) do
    local idx = GetMacroIndexByName(name)
    if def.always and idx and idx > 0 then
      local body = def.body(H)
      local _, _, current = GetMacroInfo(idx)
      if body and body ~= current then Muster.EnsureMacro(profile, H, name) end
    end
  end
end

---------------------------------------------------------------------------
-- Sharing: the editor's changes as one line of text
---------------------------------------------------------------------------
local function Enc(s) return (s:gsub("[%%;=,\n]", function(c) return ("%%%02X"):format(c:byte()) end)) end
local function Dec(s) return (s:gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)) end

function Muster.Export(token)
  if not token then
    local _, cls = UnitClass("player")
    local profile = Muster.classes[cls or ""]
    token = profile and Muster.ProfileKey(profile) or cls
  end
  local parts = {}
  for page, list in pairs(Muster.Overrides(token) or {}) do
    for btn, what in pairs(list) do parts[#parts + 1] = Enc(tostring(page)) .. "," .. btn .. "=" .. Enc(what) end
  end
  table.sort(parts)
  return "MUSTER1;" .. token .. ";" .. table.concat(parts, ";"), #parts
end

-- Returns the class token and how many changes were read, or nil and an error text
function Muster.Import(text)
  -- Trim only the ends: macro names may have spaces inside
  text = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
  local token, body = text:match("^MUSTER1;([%w_/]+);(.*)$")
  if not token then return nil, L.IMPORT_BAD end
  local o, n = {}, 0
  for item in body:gmatch("[^;]+") do
    local page, btn, what = item:match("^([^,]+),(%d+)=(.+)$")
    if not page then return nil, L.IMPORT_BAD end
    page = Dec(page)
    o[page] = o[page] or {}
    o[page][tonumber(btn)] = Dec(what)
    n = n + 1
  end
  MusterDB = MusterDB or {}
  MusterDB.overrides = MusterDB.overrides or {}
  MusterDB.overrides[token] = o
  return token, n
end

---------------------------------------------------------------------------
-- Capture: a picture of the bars, macros and keys you use now, to turn into a new class profile.
-- It only reads; it changes nothing.
---------------------------------------------------------------------------
local CAPTURE_SLOTS = {}
for i = 1, 12 do CAPTURE_SLOTS[#CAPTURE_SLOTS + 1] = i end
for i = 49, 120 do CAPTURE_SLOTS[#CAPTURE_SLOTS + 1] = i end

local CAPTURE_BINDINGS = { "ACTIONBUTTON", "MULTIACTIONBAR1BUTTON", "MULTIACTIONBAR2BUTTON" }

function Muster.Capture()
  local _, token = UnitClass("player")
  local parts = { "MUSTERCAP1", token or "?", GetLocale and GetLocale() or "?" }
  local macros = {}
  for _, slot in ipairs(CAPTURE_SLOTS) do
    local t, id = GetActionInfo(slot)
    if t == "spell" and id then
      parts[#parts + 1] = "a" .. slot .. "=s:" .. id
    elseif t == "item" and id then
      parts[#parts + 1] = "a" .. slot .. "=i:" .. id
    elseif t == "macro" then
      local name = GetActionText(slot)
      if name then
        parts[#parts + 1] = "a" .. slot .. "=m:" .. Enc(name)
        local idx = GetMacroIndexByName(name)
        if idx and idx > 0 then macros[name] = select(3, GetMacroInfo(idx)) end
      end
    end
  end
  for name, body in pairs(macros) do parts[#parts + 1] = "M" .. Enc(name) .. "=" .. Enc(body or "") end
  for _, prefix in ipairs(CAPTURE_BINDINGS) do
    for i = 1, 12 do
      local keys = { GetBindingKey(prefix .. i) }
      if #keys > 0 then
        for k = 1, #keys do keys[k] = Enc(keys[k]) end
        parts[#parts + 1] = "k" .. prefix .. i .. "=" .. table.concat(keys, ",")
      end
    end
  end
  return table.concat(parts, ";")
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local ev = CreateFrame("Frame")
local pendingLearn, lastBags = false, 0

local function Later(sec, fn) if C_Timer and C_Timer.After then C_Timer.After(sec, fn) else fn() end end

local function OnWorld()
  if not DB().used then return end
  -- WoW's Edit Mode puts the health frames back where it saved them at login: place them again
  if DB().lastLayout then Muster.ApplyFrames(DB().lastLayout) end
  if DB().auto then
    local cmds, sit = Muster.AutoDeviceCommands()
    if not Muster.Device() then
      -- First time with the Deck plugged into a screen: ask what you play with there
      if Muster.AskDevice then Muster.AskDevice() end
    elseif #cmds > 0 then
      Muster.Print(L.AUTO_DEVICE:format(L["SIT_" .. sit:upper()]))
      for _, c in ipairs(cmds) do Muster.Run(c) end
    end
  end
  Later(2, Muster.CheckLearned)
  Later(3, Muster.PadArrived)
end

ev:RegisterEvent("PLAYER_LOGIN")
pcall(ev.RegisterEvent, ev, "LEARNED_SPELL_IN_TAB")
pcall(ev.RegisterEvent, ev, "LEARNED_SPELL_IN_SKILL_LINE")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("BAG_UPDATE_DELAYED")
ev:RegisterEvent("DISPLAY_SIZE_CHANGED")
pcall(ev.RegisterEvent, ev, "GAME_PAD_CONNECTED")
pcall(ev.RegisterEvent, ev, "GAME_PAD_DISCONNECTED")
-- WoW's Edit Mode can put the target frame back in its saved place when it appears
ev:RegisterEvent("PLAYER_TARGET_CHANGED")
ev:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_LOGIN" then
    Later(5, OnWorld) -- give Bartender time to set up its bars
  elseif event == "DISPLAY_SIZE_CHANGED" then
    Later(1, OnWorld)
  elseif event == "GAME_PAD_CONNECTED" then
    Later(1, Muster.PadArrived)
  elseif event == "GAME_PAD_DISCONNECTED" then
    Later(1, Muster.PadLeft)
  elseif event == "LEARNED_SPELL_IN_TAB" or event == "LEARNED_SPELL_IN_SKILL_LINE" then
    if not pendingLearn then
      pendingLearn = true
      Later(1.5, function() pendingLearn = false; Muster.CheckLearned() end)
    end
  elseif event == "PLAYER_TARGET_CHANGED" then
    if DB().used and DB().lastLayout and not InCombatLockdown() then
      Later(0, function() Muster.ApplyFrames(DB().lastLayout) end)
    end
  elseif event == "PLAYER_REGEN_ENABLED" then
    Muster.RunQueued()
    if DB().used and DB().lastLayout then Muster.ApplyFrames(DB().lastLayout) end
  elseif event == "BAG_UPDATE_DELAYED" then
    local now = GetTime()
    if now - lastBags > 3 then lastBags = now; Later(0.5, Muster.RefreshMacros) end
  end
end)
