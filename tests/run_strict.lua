-- STRICT TEST: run bench_ui.lua against a mock that rejects assignments to
-- members Roblox does not have (or will not let a script write).
--
-- Real Roblox hard-errors on `inst.NotARealProperty = x`, which kills the whole
-- chunk. Because the UI is built before the expansions run, that failure mode
-- looks exactly like "panel and tabs draw, AURA tab is empty, no FX in world".
-- The permissive mock can never catch it, so this test uses the API dump as the
-- authority and fails on any such write.
--
-- Regenerate the dump table with tests/gen_api_props.py when Roblox's API moves.

package.path = "./tests/?.lua;" .. package.path
local M = require("mock_roblox")
local ctx = M.install()

-- Pre-populate settings so applySettingsData works
local cos = {}
for _, k in ipairs({ "hat", "halo", "wizard", "wings", "dragonwings", "crown",
    "dragon", "firedragon", "trident", "thorhammer", "scythe", "orb", "cape",
    "starCrown", "energyOrb", "constellationAura", "neonHalo" }) do
    cos[k] = { enabled = true, mode = 1, distance = 4, height = 1.5, fireTrail = true, spin = 120, flap = 1.2 }
end
M.jsonData = {
    savedAt = 5,
    crosshair = { enabled = true, size = 80, spin = 180, rainbow = true, imageId = "12345", transparency = 0.1 },
    aim = { enabled = true, mode = 1 },
    esp = { enabled = true, box2d = true, box3d = true, tracer = true },
    orbit = { enabled = true, kind = 7, persistent = true, count = 10, radius = 8 },
    cosmetic = cos,
    gui = { font = 1, accent = {R=0,G=0.667,B=1}, bg={R=0.071,G=0.075,B=0.09}, border={R=0.173,G=0.184,B=0.216}, transparency=0, scale=1 },
    yt = { hub=false, hubX=0.62, hubY=0.68, volume=60, index=1, tracks={} },
    misc = { fogEnabled=false, thirdPerson=false, godMode=false, infiniteAmmo=false, antiAimDetect=false, moonPhase=0, timeScale=1, rainbowSpeed=1, showFPS=false },
}
getgenv().BenchUISettings = "stub"

local target = arg[1] or "bench_ui.lua"
local chunk, err = loadfile(target)
if not chunk then
    print("LOAD ERROR: " .. tostring(err)); os.exit(1)
end

-- Everything from here on runs with strict member checking on.
local env = getfenv(chunk)
M.enableStrict()
setfenv(chunk, env)

local ok, runErr = pcall(chunk)
print("CHUNK: " .. tostring(ok) .. " " .. tostring(runErr))

-- Drain all deferred init passes.
local q = M.deferred
for _ = 1, 8 do
    M.deferred = {}
    for _, f in ipairs(q) do pcall(f) end
    q = M.deferred
end

-- Drive the whole thing the way the game would.
local rs = ctx.run.RenderStepped
local frameErrors = 0
for _ = 1, 300 do
    local ok2, e2 = pcall(function() rs:Fire(1 / 60) end)
    if not ok2 then
        frameErrors = frameErrors + 1
        if frameErrors <= 5 then print("FRAME ERROR: " .. tostring(e2)) end
    end
end

-- Click every button (expansion cards live behind those callbacks).
local gui = ctx.playerGui
local clicked, clickErrors = 0, 0
for _, inst in ipairs(gui:GetDescendants()) do
    if inst:IsA("TextButton") then
        clicked = clicked + 1
        local ok3, e3 = pcall(function() inst.Activated:Fire() end)
        if not ok3 then
            clickErrors = clickErrors + 1
            if clickErrors <= 5 then
                print("CLICK ERROR on '" .. tostring(inst.Text or "") .. "': " .. tostring(e3))
            end
        end
        rs:Fire(1 / 60)
    end
end

local fails = M.strictSummary()
print(string.format("clicked %d buttons, frame errors %d, click errors %d", clicked, frameErrors, clickErrors))
print("STRICT FAIL COUNT: " .. #fails)
for _, f in ipairs(fails) do
    local why
    if f.tween and f.badType then
        why = "tween: " .. f.badType .. " expected, got " .. tostring(f.gotType)
    elseif f.tween then
        why = "tween: no such member"
    elseif f.badType then
        why = f.badType .. " expected, got " .. tostring(f.gotType)
    elseif f.badEnum then
        why = "no such enum"
    elseif f.badEnumItem then
        why = "no such enum item"
    elseif f.badClass then
        why = "no such class"
    elseif f.badService then
        why = "no such service"
    elseif f.read and f.readonly then
        why = "no such member (read)"
    elseif f.readonly then
        why = "read-only"
    else
        why = "no such member"
    end
    print(string.format("  STRICT: %s.%s (%s) @ %s", f.class, f.member, why, f.where))
end

local sc = env.BenchSelfCheck
print("SELFCHECK: AURA=" .. tostring(sc and sc.aura) ..
    " RENDER=" .. tostring(sc and sc.render) ..
    " errors=" .. tostring(sc and sc.errors))

local clean = ok and #fails == 0 and frameErrors == 0 and clickErrors == 0
    and #M.errors == 0 and sc and sc.aura and sc.aura > 0 and sc.render and sc.render > 0
if not clean then
    print("RESULT: FAIL")
    if #M.errors > 0 then
        print("SIGNAL ERRORS: " .. #M.errors)
        for i = 1, math.min(#M.errors, 10) do print("  - " .. M.errors[i]) end
    end
    os.exit(1)
end
print("RESULT: CLEAN")
