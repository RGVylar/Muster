-- Muster slash commands: /muster, /mu and /naga (the old name).
local Muster = _G.Muster
local L = Muster.L

local function InCombat()
  if InCombatLockdown() then Muster.Print(L.COMBAT); return true end
end

local function Keys(name)
  if InCombat() then return end
  local dev, failed = Muster.BindDevice(name)
  if not dev then return end
  Muster.Print(L.KEYS_DONE:format(dev.title or dev.name) .. (dev.note and (" " .. L[dev.note]) or ""))
  if #failed > 0 then Muster.Error(L.BIND_FAILED:format(table.concat(failed, ", "))) end
end

local commands = {}

-- /muster: class abilities on the bars, the keys of your device and the bars on screen.
-- The first time (no device chosen and not on the Deck) it asks what you play with.
commands[""] = function()
  if InCombat() then return end
  local which = Muster.Device()
  if not which then
    if Muster.AskDevice then Muster.AskDevice() else Muster.Print(L.ASK_DEVICE_TEXT) end
    return
  end
  local profile, missing = Muster.ApplyClass()
  if not profile then return end
  local dev, failed
  if Muster.IsPad(which) then
    dev, failed = Muster.BindDevice(which)
  else
    -- The Deck's gamepad mode may have come over with the account settings
    if GetCVar("GamePadEnable") == "1" and Muster.PadName() == "deck" then Muster.GamepadOff() end
    dev, failed = Muster.BindDevice(which)
  end
  local className = UnitClass("player") or profile.token
  Muster.Print(L.PLACED:format(className, dev and (dev.title or dev.name) or "-"))
  if failed and #failed > 0 then Muster.Error(L.BIND_FAILED:format(table.concat(failed, ", "))) end
  if #missing > 0 then Muster.Print(L.MISSING:format(table.concat(missing, ", "))) end
  -- And the bars on screen for the device you are on: /muster sets up everything
  if _G.Bartender4 then Muster.ApplyLayout(Muster.LayoutFor(which)) else Muster.Print(L.NO_BT_HINT) end
end

-- /muster ui [home | keyboard | pad | deck]: without a name, the one for your device
commands.ui = function(arg)
  if InCombat() then return end
  Muster.ApplyLayout(arg ~= "" and arg or Muster.LayoutFor(Muster.Device() or "naga"))
end

-- /muster aparato [naga | teclado | xbox | ps | steamcontroller]: what you play with on this computer.
-- Without a name it shows the question. Choosing one sets everything up for it.
local DEVICE_ALIASES = { teclado = "keyboard", keyboard = "keyboard", naga = "naga", raton = "naga",
  ["ratón"] = "naga", xbox = "xbox", ps = "ps", playstation = "ps", dualsense = "ps",
  steamcontroller = "steamcontroller", steam = "steamcontroller", deck = "deck", steamdeck = "deck" }
commands.aparato = function(arg)
  if arg == "" then
    if Muster.AskDevice then Muster.AskDevice() end
    return
  end
  local key = DEVICE_ALIASES[arg]
  if key == "deck" and not Muster.IsDeck() then key = nil end
  if not key then Muster.Print(L.ASK_DEVICE_TEXT); return end
  if InCombat() then return end
  Muster.SetDevice(key)
  Muster.DB().lastSituation = Muster.Situation()
  Muster.Print(L.DEVICE_SET:format(Muster.devices[key].title or key))
  commands[""]()
end
commands.device = commands.aparato
commands.uideck = function() commands.ui("deck") end -- old spelling

commands.check = function() Muster.Check() end
-- /muster mando [off | deck | steamcontroller | xbox | ps]: binds the gamepad (the chosen one is remembered)
commands.mando = function(arg)
  if arg == "off" or arg == "no" or arg == "apagar" or arg == "desactivar" then
    if InCombat() then return end
    Muster.GamepadOff()
    Muster.Print(L.GAMEPAD_OFF)
    return
  end
  if arg == "playstation" or arg == "dualsense" then arg = "ps" end
  if arg ~= "" then
    local dev = Muster.devices[arg]
    if not (dev and dev.pad) then Muster.Print(L.NO_PAD:format(arg)); return end
    Muster.DB().pad = arg
  end
  Keys(Muster.PadName())
end
commands.gamepad = commands.mando
commands.keys = function(arg) Keys(arg) end

-- /muster estilo [name]: shows the class's styles, or picks one and places it
commands.estilo = function(arg)
  local _, token = UnitClass("player")
  local profile = Muster.classes[token or ""]
  if not (profile and profile.variants) then Muster.Print(L.NO_VARIANTS); return end
  if arg == "" then
    local names = {}
    for key, v in pairs(profile.variants) do
      names[#names + 1] = (key == Muster.Variant(profile) and "> " or "") .. key .. " (" .. (v.name or key) .. ")"
    end
    table.sort(names)
    Muster.Print(L.VARIANTS:format(table.concat(names, ", ")))
    return
  end
  if not profile.variants[arg] then Muster.Print(L.NO_VARIANT:format(arg)); return end
  if InCombat() then return end
  Muster.SetVariant(token, arg)
  Muster.Print(L.VARIANT_SET:format(profile.variants[arg].name or arg))
  commands[""]()
end
commands.style = commands.estilo
commands.variante = commands.estilo

commands.list = function()
  Muster.Print(L.LIST:format(table.concat(Muster.Sorted(Muster.classes), ", "),
    table.concat(Muster.Sorted(Muster.devices), ", "), table.concat(Muster.Sorted(Muster.layouts), ", ")))
end

commands.help = function()
  for _, line in ipairs(L.HELP) do print("|cffffcc00Muster|r " .. line) end
end

-- Panel and minimap button (UI.lua)
commands.options = function() if Muster.OpenOptions then Muster.OpenOptions() end end
commands.opciones = commands.options
commands.config = commands.options
commands.panel = commands.options
commands.minimap = function() if Muster.ToggleMinimap then Muster.ToggleMinimap() end end

commands.reload = function() ReloadUI() end
commands.recargar = commands.reload

commands.capturar = function()
  if Muster.ShowCapture then Muster.ShowCapture() else print(Muster.Capture()) end
end
commands.capture = commands.capturar

commands.deshacer = function() Muster.Undo() end
commands.undo = commands.deshacer

commands.auto = function(arg)
  local db = Muster.DB()
  if arg == "off" or arg == "no" then db.auto = false
  elseif arg == "on" or arg == "si" or arg == "sí" then db.auto = true
  else
    local cmds, want = Muster.AutoDeviceCommands()
    Muster.Print(L.AUTO_STATE:format(db.auto and L.UI_YES or L.UI_NO, L["SIT_" .. Muster.Situation():upper()]))
    return
  end
  Muster.Print(L.AUTO_STATE:format(db.auto and L.UI_YES or L.UI_NO, L["SIT_" .. Muster.Situation():upper()]))
end

commands.aprender = function(arg)
  local db = Muster.DB()
  if arg == "auto" or arg == "ask" or arg == "off" then db.learn = arg end
  Muster.Print(L.LEARN_STATE:format(L["MODE_" .. db.learn:upper()]))
  if arg == "" then Muster.CheckLearned(true) end
end
commands.learn = commands.aprender

-- /muster revisar: look now for spells you know that the profile would place, and offer them
commands.revisar = function() Muster.CheckLearned(true) end
commands.review = commands.revisar

commands.graficos = function(arg) Muster.ApplyGraphics(arg ~= "" and arg or "deck") end
commands.graphics = commands.graficos

-- Commands that change bars, keys or settings: undo can bring back what was there,
-- and in combat they wait until it ends.
local CHANGES = { [""] = true, ui = true, uideck = true, mando = true, gamepad = true, keys = true,
  aparato = true, device = true,
  deshacer = true, undo = true, estilo = true, style = true, variante = true }

local queue = {}

local function Dispatch(msg)
  msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  local cmd, arg = msg:match("^(%S*)%s*(.-)$")
  local fn = commands[cmd] or commands.help
  if CHANGES[cmd] and InCombatLockdown() then
    queue[#queue + 1] = msg
    Muster.Print(L.QUEUED)
    return
  end
  local ok, err = pcall(function()
    if CHANGES[cmd] then Muster.DB().used = true end
    if CHANGES[cmd] and cmd ~= "deshacer" and cmd ~= "undo" then pcall(Muster.Snapshot) end
    fn(arg or "")
  end)
  ClearCursor()
  if not ok then Muster.Error(L.ERROR:format(tostring(err))) end
end

-- Runs a /muster command from code (buttons, automatic device) exactly like typing it
function Muster.Run(msg) Dispatch(msg) end

function Muster.RunQueued()
  if #queue == 0 then return end
  local list = queue
  queue = {}
  for _, msg in ipairs(list) do Dispatch(msg) end
end

SLASH_MUSTER1 = "/muster"
SLASH_MUSTER2 = "/mu"
SLASH_MUSTER3 = "/naga" -- old name, kept out of habit
SlashCmdList.MUSTER = function(msg)
  -- Runs a moment later, once the chat box has closed and cleared
  if C_Timer and C_Timer.After then C_Timer.After(0.1, function() Dispatch(msg) end) else Dispatch(msg) end
end
