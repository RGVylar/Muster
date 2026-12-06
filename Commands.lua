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

-- /muster: class abilities on the bars + Naga keys
commands[""] = function()
  if InCombat() then return end
  local profile, missing = Muster.ApplyClass()
  if not profile then return end
  local dev, failed = Muster.BindDevice("naga")
  local className = UnitClass("player") or profile.token
  Muster.Print(L.PLACED:format(className, dev and (dev.title or dev.name) or "-"))
  if failed and #failed > 0 then Muster.Error(L.BIND_FAILED:format(table.concat(failed, ", "))) end
  if #missing > 0 then Muster.Print(L.MISSING:format(table.concat(missing, ", "))) end
end

commands.ui = function(arg)
  if InCombat() then return end
  Muster.ApplyLayout(arg ~= "" and arg or "home")
end
commands.uideck = function() commands.ui("deck") end -- old spelling

commands.check = function() Muster.Check() end
commands.mando = function(arg)
  if arg == "off" or arg == "no" or arg == "apagar" or arg == "desactivar" then
    if InCombat() then return end
    Muster.GamepadOff()
    Muster.Print(L.GAMEPAD_OFF)
    return
  end
  Keys("deck")
end
commands.gamepad = commands.mando
commands.keys = function(arg) Keys(arg) end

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

SLASH_MUSTER1 = "/muster"
SLASH_MUSTER2 = "/mu"
SLASH_MUSTER3 = "/naga" -- old name, kept out of habit
SlashCmdList.MUSTER = function(msg)
  msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  local cmd, arg = msg:match("^(%S*)%s*(.-)$")
  local fn = commands[cmd] or commands.help
  -- Runs a moment later, once the chat box has closed and cleared
  local function Go()
    local ok, err = pcall(fn, arg or "")
    ClearCursor()
    if not ok then Muster.Error(L.ERROR:format(tostring(err))) end
  end
  if C_Timer and C_Timer.After then C_Timer.After(0.1, Go) else Go() end
end
