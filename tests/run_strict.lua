-- STRICT TEST: catch ALL runtime errors including those swallowed by pcall in main loop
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
    crosshair = { enabled=false, size=46, rotation=0, spin=0, rainbow=false, imageId="", transparency=0 },
}
getgenv().BenchUISettings = "stub"

local chunk, err = loadfile(arg[1] or "bench_ui.lua")
if not chunk then
    print("LOAD ERROR: " .. tostring(err)); os.exit(1)
end
local ok, runErr = pcall(chunk)
if not ok then
    print("RUNTIME ERROR (chunk): " .. tostring(runErr)); os.exit(1)
end
print("chunk ok")

-- Run deferred init functions
local totalDeferred = 0
for i = 1, 10 do
    local q = M.deferred
    M.deferred = {}
    for _, f in ipairs(q) do
        totalDeferred = totalDeferred + 1
        local ok2, e2 = pcall(f)
        if not ok2 then print("DEFERRED ERROR: " .. tostring(e2)) end
    end
end
print("deferred ran: " .. totalDeferred)

local rs = ctx.run.RenderStepped
-- Fire many frames to catch update loop errors (weather, aura, orbit, walk, fog, etc.)
local frameErrors = 0
for i = 1, 500 do
    local ok2, e2 = pcall(function() rs:Fire(1 / 60) end)
    if not ok2 then
        frameErrors = frameErrors + 1
        print("FRAME ERROR #" .. frameErrors .. ": " .. tostring(e2))
    end
end
print("frames fired: 500, frame errors: " .. frameErrors)

-- Collect errors from signal:Fire (aurora beams, etc.)
local sigErrors = #M.errors
if sigErrors > 0 then
    print("SIGNAL ERRORS: " .. sigErrors)
    for i = 1, math.min(sigErrors, 20) do
        print("  - " .. M.errors[i])
    end
else
    print("signal errors: 0")
end

-- Click every button to catch UI callback errors
local gui = ctx.playerGui
local clicked = 0
local clickErrors = 0
for _, inst in ipairs(gui:GetDescendants()) do
    if inst:IsA("TextButton") then
        clicked = clicked + 1
        local ok3, e3 = pcall(function() inst.Activated:Fire() end)
        if not ok3 then
            clickErrors = clickErrors + 1
            print("CLICK ERROR on button '" .. tostring(inst.Text or "") .. "': " .. tostring(e3))
        end
        rs:Fire(1 / 60)
    end
end
print("clicked " .. clicked .. " buttons, click errors: " .. clickErrors)

-- Also fire Input events to catch drag/swipe handlers
local uis = ctx.uis
for i = 1, 50 do
    pcall(function()
        uis.InputBegan:Fire({ UserInputType = 0, Position = {X=100,Y=100} }, false)
        uis.InputChanged:Fire({ UserInputType = 0, Position = {X=110,Y=100} }, false)
        uis.InputEnded:Fire({ UserInputType = 0, Position = {X=110,Y=100} }, false)
    end)
end

-- Final signal error check
local finalSig = #M.errors
if finalSig > sigErrors then
    print("NEW SIGNAL ERRORS after clicks: " .. (finalSig - sigErrors))
    for i = sigErrors + 1, math.min(finalSig, sigErrors + 20) do
        print("  - " .. M.errors[i])
    end
end

print("TOTAL ERRORS: frame=" .. frameErrors .. " click=" .. clickErrors .. " signal=" .. finalSig)
if frameErrors == 0 and clickErrors == 0 and finalSig == 0 then
    print("RESULT: CLEAN - no runtime errors detected")
else
    print("RESULT: HAS ERRORS - see above")
end
print("DONE")
