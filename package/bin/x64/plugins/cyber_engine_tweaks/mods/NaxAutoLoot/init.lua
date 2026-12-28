local mod = { version = "1.2.0" }
local bridge
local elapsed = 0
local overlay = false
local paused = false
local failure

local function log(message)
  local text = "[Nax AutoLoot] " .. message
  if spdlog and spdlog.info then
    spdlog.info(text)
  else
    print(text)
  end
end

function mod.Status()
  if failure then return "Nax AutoLoot is stopped: " .. failure end
  if not bridge then return "Nax AutoLoot is not initialized." end
  local ok, message = pcall(function() return bridge:Status(Game.GetPlayer()) end)
  if not ok then return "Nax AutoLoot diagnostic failed: " .. tostring(message) end
  local pauseSuffix = paused and " [paused]" or ""
  return "CET helper " .. mod.version .. pauseSuffix .. "; " .. tostring(message)
end

if type(registerHotkey) == "function" then
  registerHotkey("nax_autoloot_toggle", "Toggle automatic looting", function()
    if not bridge or failure then return end
    local ok, result = pcall(function() return bridge:ToggleEnabled(Game.GetPlayer()) end)
    if ok and result and result ~= "" then
      log(result)
    end
  end)

  registerHotkey("nax_autoloot_highlights", "Toggle loot highlights", function()
    if not bridge or failure then return end
    local ok, result = pcall(function() return bridge:ToggleHighlights(Game.GetPlayer()) end)
    if ok and result and result ~= "" then
      log(result)
    end
  end)
end

if type(registerInput) == "function" then
  registerInput("nax_autoloot_pause", "Hold to pause automatic looting", function(pressed)
    local nextPaused = pressed and true or false
    if nextPaused == paused then return end
    paused = nextPaused
    if bridge and not failure then
      pcall(function() bridge:NotifyPause(Game.GetPlayer(), paused) end)
    end
  end)
end

registerForEvent("onInit", function()
  elapsed = -3 -- Let the save and its inventories finish loading.
  bridge = nil
  paused = false
  failure = nil
  local ok, result = pcall(function() return NewObject("NaxAutoLoot.Runtime") end)
  if not ok or not result then
    failure = "Could not load the redscript helper: " .. tostring(result)
    log(failure)
    return
  end
  bridge = result
  -- Game hooks are initialized by CET during onInit, not when this file is
  -- first evaluated. The timer observer is optional; its failure must never
  -- prevent collection from being registered or started.
  local hooked, reason = pcall(function()
    assert(type(Observe) == "function", "Observe is unavailable")
    Observe("PlayerPuppet", "OnGameAttached", function(player)
      if player and player:IsPlayer() then
        elapsed = -3
        paused = false
      end
    end)
  end)
  if not hooked then log("Save-load timer observer unavailable: " .. tostring(reason)) end
  log(mod.version .. " initialized. Mod Settings > Nax AutoLoot.")
end)

registerForEvent("onOverlayOpen", function()
  overlay = true
  paused = false
end)

registerForEvent("onOverlayClose", function() overlay = false end)

registerForEvent("onUpdate", function(delta)
  if not bridge or failure or overlay or paused then return end
  elapsed = elapsed + delta
  if elapsed < 0.5 then return end
  elapsed = 0
  local ok, result = pcall(function() return bridge:Tick(Game.GetPlayer()) end)
  if not ok then
    failure = tostring(result)
    log("Stopped after an error: " .. failure)
  elseif result and result ~= "" then
    log(result)
  end
end)

registerForEvent("onShutdown", function()
  bridge = nil
  paused = false
  failure = "The mod was shut down."
end)

return mod
