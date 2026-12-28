local repoRoot = arg and arg[1] or "."
local initPath = repoRoot .. "/package/bin/x64/plugins/cyber_engine_tweaks/mods/NaxAutoLoot/init.lua"

local function loadInitWithEnv(env)
  if setfenv then
    local chunk, loadErr = loadfile(initPath)
    assert(chunk, "failed to load init.lua: " .. tostring(loadErr))
    setfenv(chunk, env)
    return chunk()
  end
  local chunk, loadErr = loadfile(initPath, "t", env)
  assert(chunk, "failed to load init.lua: " .. tostring(loadErr))
  return chunk()
end

local function makeRuntime(options)
  options = options or {}
  local events = {}
  local observers = {}
  local hotkeys = {}
  local inputs = {}
  local logged = {}
  local calls = { tick = 0, status = 0, newObject = 0, toggleEnabled = 0, toggleHighlights = 0, notifyPause = {} }
  local playerAttached = true
  local playerObj = {
    IsPlayer = function() return playerAttached end
  }

  local bridgeObj = {
    Tick = function(_, player)
      calls.tick = calls.tick + 1
      assert(player == playerObj, "Tick must receive Game.GetPlayer()")
      if options.tickError then
        error(options.tickError)
      end
      return options.tickResult or ""
    end,
    Status = function(_, player)
      calls.status = calls.status + 1
      assert(player == playerObj, "Status must receive Game.GetPlayer()")
      return options.statusResult or "Nax AutoLoot 1.2.0: ok"
    end,
    ToggleEnabled = function(_, player)
      calls.toggleEnabled = calls.toggleEnabled + 1
      assert(player == playerObj, "ToggleEnabled must receive Game.GetPlayer()")
      return "Nax AutoLoot: Disabled"
    end,
    ToggleHighlights = function(_, player)
      calls.toggleHighlights = calls.toggleHighlights + 1
      assert(player == playerObj, "ToggleHighlights must receive Game.GetPlayer()")
      return "Nax AutoLoot: Highlights ON"
    end,
    NotifyPause = function(_, player, isPaused)
      assert(player == playerObj, "NotifyPause must receive Game.GetPlayer()")
      table.insert(calls.notifyPause, isPaused)
    end
  }

  local env = {
    assert = assert,
    error = error,
    pcall = pcall,
    tostring = tostring,
    type = type,
    print = function(msg) table.insert(logged, msg) end,
    spdlog = {
      info = function(msg) table.insert(logged, msg) end
    },
    Game = {
      GetPlayer = function() return playerObj end
    },
    registerForEvent = function(name, fn)
      events[name] = fn
    end,
    registerHotkey = function(id, _, fn)
      hotkeys[id] = fn
    end,
    registerInput = function(id, _, fn)
      inputs[id] = fn
    end,
    NewObject = function(name)
      calls.newObject = calls.newObject + 1
      assert(name == "NaxAutoLoot.Runtime", "unexpected class: " .. tostring(name))
      if options.failNewObject then
        return nil
      end
      return bridgeObj
    end
  }

  if not options.omitObserve then
    env.Observe = function(target, method, fn)
      observers[target .. "." .. method] = fn
    end
  end

  local mod = loadInitWithEnv(env)
  return {
    mod = mod,
    env = env,
    events = events,
    observers = observers,
    hotkeys = hotkeys,
    inputs = inputs,
    logged = logged,
    calls = calls,
    playerObj = playerObj,
    setPlayerAttached = function(v) playerAttached = v end
  }
end

local function hasLog(logged, pattern)
  for _, entry in ipairs(logged) do
    if string.find(entry, pattern, 1, true) then
      return true
    end
  end
  return false
end

local function evaluate_init_and_tick_after_grace_window()
  local rt = makeRuntime({ tickResult = "collected stacks=2; dismantle requests=0" })
  assert(rt.mod.version == "1.2.0", "expected version 1.2.0")
  rt.events.onInit()
  assert(hasLog(rt.logged, "1.2.0 initialized"), "missing init log")

  rt.events.onUpdate(3.4)
  assert(rt.calls.tick == 0, "Tick ran before grace window completed")
  rt.events.onUpdate(0.2)
  assert(rt.calls.tick == 1, "Tick should run once grace + 0.5s elapsed")
  assert(hasLog(rt.logged, "collected stacks=2"), "Tick output should be logged")

  rt.events.onUpdate(0.49)
  assert(rt.calls.tick == 1, "Tick ran before 0.5s cadence")
  rt.events.onUpdate(0.02)
  assert(rt.calls.tick == 2, "Tick should run after 0.5s interval")
end

local function overlay_pauses_ticks_until_closed()
  local rt = makeRuntime()
  rt.events.onInit()
  rt.events.onUpdate(3.5)
  assert(rt.calls.tick == 1, "expected initial post-grace tick")

  rt.events.onOverlayOpen()
  rt.events.onUpdate(2.0)
  assert(rt.calls.tick == 1, "Tick must pause while overlay is open")

  rt.events.onOverlayClose()
  rt.events.onUpdate(0.5)
  assert(rt.calls.tick == 2, "Tick must resume after overlay closes")
end

local function player_reattach_resets_save_load_grace()
  local rt = makeRuntime()
  rt.events.onInit()
  rt.events.onUpdate(3.5)
  assert(rt.calls.tick == 1, "expected tick before reattach")

  local observer = rt.observers["PlayerPuppet.OnGameAttached"]
  assert(type(observer) == "function", "expected PlayerPuppet.OnGameAttached observer")
  observer(rt.playerObj)

  rt.events.onUpdate(3.4)
  assert(rt.calls.tick == 1, "grace reset must delay next tick until 3.5s elapses")
  rt.events.onUpdate(0.2)
  assert(rt.calls.tick == 2, "expected tick once refreshed grace period expires")
end

local function missing_observe_keeps_collection_active()
  local rt = makeRuntime({ omitObserve = true })
  rt.events.onInit()
  assert(hasLog(rt.logged, "Save-load timer observer unavailable"), "missing observer warning")
  rt.events.onUpdate(3.5)
  assert(rt.calls.tick == 1, "Tick must still run when Observe is absent")
end

local function tick_error_stops_runtime_and_reports_status()
  local rt = makeRuntime({ tickError = "simulated native failure" })
  rt.events.onInit()
  rt.events.onUpdate(3.5)
  assert(rt.calls.tick == 1, "expected one failed tick")
  rt.events.onUpdate(1.0)
  assert(rt.calls.tick == 1, "Tick must stop after an error")

  local status = rt.mod.Status()
  assert(string.find(status, "stopped:", 1, true), "Status must report stopped state")
  assert(string.find(status, "simulated native failure", 1, true), "Status must include error details")
end

local function missing_bridge_prevents_ticks_and_reports_status()
  local rt = makeRuntime({ failNewObject = true })
  rt.events.onInit()
  rt.events.onUpdate(5.0)
  assert(rt.calls.tick == 0, "Tick must not run when Runtime fails to instantiate")
  local status = rt.mod.Status()
  assert(string.find(status, "Could not load the redscript helper", 1, true), "Status must report missing helper")
end

local function shutdown_clears_bridge_and_stops_ticks()
  local rt = makeRuntime()
  rt.events.onInit()
  rt.events.onShutdown()
  rt.events.onUpdate(5.0)
  assert(rt.calls.tick == 0, "Tick must not run after shutdown")
  local status = rt.mod.Status()
  assert(string.find(status, "The mod was shut down", 1, true), "Status must report shutdown")
end

local function reinit_recovers_after_shutdown_or_error()
  local options = { tickError = "boom" }
  local rt = makeRuntime(options)
  rt.events.onInit()
  rt.events.onUpdate(3.5)
  assert(string.find(rt.mod.Status(), "stopped:", 1, true), "expected failure after error")

  options.tickError = nil
  rt.events.onInit()
  rt.events.onUpdate(3.5)
  assert(rt.calls.tick == 2, "Tick must recover cleanly on subsequent onInit")
  assert(string.find(rt.mod.Status(), "CET helper 1.2.0", 1, true), "Status must report healthy state after reinit")
end

local function toggle_hotkey_invokes_bridge_toggle_enabled()
  local rt = makeRuntime()
  rt.events.onInit()
  local fn = rt.hotkeys["nax_autoloot_toggle"]
  assert(type(fn) == "function", "expected nax_autoloot_toggle hotkey")
  fn()
  assert(rt.calls.toggleEnabled == 1, "expected ToggleEnabled call")
  assert(hasLog(rt.logged, "Nax AutoLoot: Disabled"), "expected toggle confirmation log")
end

local function highlight_hotkey_invokes_bridge_toggle_highlights()
  local rt = makeRuntime()
  rt.events.onInit()
  local fn = rt.hotkeys["nax_autoloot_highlights"]
  assert(type(fn) == "function", "expected nax_autoloot_highlights hotkey")
  fn()
  assert(rt.calls.toggleHighlights == 1, "expected ToggleHighlights call")
  assert(hasLog(rt.logged, "Nax AutoLoot: Highlights ON"), "expected highlight confirmation log")
end

local function hold_to_pause_blocks_ticks_while_held_and_resumes_on_release()
  local rt = makeRuntime()
  rt.events.onInit()
  rt.events.onUpdate(3.5)
  assert(rt.calls.tick == 1, "expected initial tick")

  local inputFn = rt.inputs["nax_autoloot_pause"]
  assert(type(inputFn) == "function", "expected nax_autoloot_pause input")
  inputFn(true)
  assert(string.find(rt.mod.Status(), "[paused]", 1, true), "Status must show paused while held")
  rt.events.onUpdate(2.0)
  assert(rt.calls.tick == 1, "Tick must not run while hold-to-pause is active")

  inputFn(false)
  rt.events.onUpdate(0.5)
  assert(rt.calls.tick == 2, "Tick must resume after hold-to-pause is released")
  assert(#rt.calls.notifyPause == 2 and rt.calls.notifyPause[1] == true and rt.calls.notifyPause[2] == false, "expected pause/resume notifications")
end

local tests = {
  { "evaluate_init_and_tick_after_grace_window", evaluate_init_and_tick_after_grace_window },
  { "overlay_pauses_ticks_until_closed", overlay_pauses_ticks_until_closed },
  { "player_reattach_resets_save_load_grace", player_reattach_resets_save_load_grace },
  { "missing_observe_keeps_collection_active", missing_observe_keeps_collection_active },
  { "tick_error_stops_runtime_and_reports_status", tick_error_stops_runtime_and_reports_status },
  { "missing_bridge_prevents_ticks_and_reports_status", missing_bridge_prevents_ticks_and_reports_status },
  { "shutdown_clears_bridge_and_stops_ticks", shutdown_clears_bridge_and_stops_ticks },
  { "reinit_recovers_after_shutdown_or_error", reinit_recovers_after_shutdown_or_error },
  { "toggle_hotkey_invokes_bridge_toggle_enabled", toggle_hotkey_invokes_bridge_toggle_enabled },
  { "highlight_hotkey_invokes_bridge_toggle_highlights", highlight_hotkey_invokes_bridge_toggle_highlights },
  { "hold_to_pause_blocks_ticks_while_held_and_resumes_on_release", hold_to_pause_blocks_ticks_while_held_and_resumes_on_release },
}

for _, entry in ipairs(tests) do
  local name, fn = entry[1], entry[2]
  local ok, err = pcall(fn)
  if not ok then
    io.stderr:write("test-lifecycle.lua::" .. name .. " ... FAIL: " .. tostring(err) .. "\n")
    os.exit(1)
  end
  print("test-lifecycle.lua::" .. name .. " ... PASS")
end
