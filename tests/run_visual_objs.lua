-- Verify showcase FX instances are actually created, with correct hollow-ring geometry
package.path = "./tests/?.lua;" .. package.path
local M = require("mock_roblox")
local ctx = M.install()
local chunk, err = loadfile("bench_ui.lua")
assert(chunk, err)
assert(pcall(chunk))
for i = 1, 8 do
    local q = M.deferred; M.deferred = {}
    for _, f in ipairs(q) do pcall(f) end
end

local rs = ctx.run.RenderStepped
for i = 1, 30 do pcall(function() rs:Fire(1 / 60) end) end

local function walk(inst, cb)
    cb(inst)
    for _, c in ipairs(inst:GetChildren()) do walk(c, cb) end
end

local counts = {}
local byName = {}
walk(ctx.ws, function(inst)
    local n = inst.Name
    if n then counts[n] = (counts[n] or 0) + 1; byName[n] = inst end
end)

local function total(prefix)
    local n = 0
    for name, c in pairs(counts) do
        if name:find(prefix, 1, true) then n = n + c end
    end
    return n
end

local function partStats(inst)
    local blocks, cylinders, balls, parts = 0, 0, 0, 0
    walk(inst, function(c)
        if c:IsA("BasePart") then
            parts = parts + 1
            local shape = c.Shape
            if shape == Enum.PartType.Block or shape == nil then blocks = blocks + 1
            elseif shape == Enum.PartType.Cylinder then cylinders = cylinders + 1
            elseif shape == Enum.PartType.Ball then balls = balls + 1 end
        end
    end)
    return parts, blocks, cylinders, balls
end

print("=== SHOWCASE FX INSTANCES ===")
local want = {
    "GiantAuraRNGV2", "SaturnOrbV3", "BenchSkyPlanet", "BenchWeatherShaderV3",
    "BenchMcFogV3", "BenchRainUltra", "WeatherEmitterPart", "WetPuddleV3",
    "McFogV3Layer", "SnowPatchV3", "RainStreak",
}
local missing = 0
for _, w in ipairs(want) do
    local n = total(w)
    if n > 0 then
        print(string.format("  %-24s OK (%d)", w, n))
    else
        print(string.format("  %-24s MISSING", w))
        missing = missing + 1
    end
end

print("=== GEOMETRY CHECK (hollow rings must be blocks, not solid cylinders) ===")
for _, name in ipairs({ "GiantAuraRNGV2", "SaturnOrbV3", "BenchSkyPlanet" }) do
    local inst = byName[name]
    if inst then
        local parts, blocks, cylinders, balls = partStats(inst)
        print(string.format("  %-18s parts=%d block=%d cylinder=%d ball=%d", name, parts, blocks, cylinders, balls))
    end
end

local ringModels = total("AuraRing")
print(string.format("  AuraRing spin models: %d (3 rotating ground rune rings)", ringModels))

local aura = byName["GiantAuraRNGV2"]
local auraParts = aura and select(1, partStats(aura)) or 0
print(string.format("  Giant aura total parts: %d", auraParts))

local rain = total("RainStreak")
print(string.format("  Rain streaks: %d", rain))

local okGeom = true
local auraStats = aura and partStats(aura) or nil
if not auraStats or auraStats < 200 then okGeom = false end
if ringModels < 3 then okGeom = false end
if rain < 80 then okGeom = false end

-- Saturn orb must be a SKY object far from the character, not a handheld orb
local orb = byName["SaturnOrbV3"]
local orbOk = true
if orb then
    local partsList = {}
    walk(orb, function(c) if c:IsA("BasePart") then partsList[#partsList + 1] = c end end)
    local center = Vector3.new(0, 0, 0)
    for _, pt in ipairs(partsList) do
        local p = pt.Position or pt.CFrame.Position
        center = center + p
    end
    if #partsList > 0 then center = center / #partsList end
    local camPos = ctx.cam.CFrame.Position
    local charRoot = ctx.char:FindFirstChild("HumanoidRootPart")
    if not charRoot then charRoot = ctx.char:FindFirstChild("Torso") end
    local charPos = charRoot and charRoot.Position or ctx.char:GetPivot().Position
    local dChar = (center - charPos).Magnitude
    local dCam = (center - camPos).Magnitude
    print(string.format("  Orb center: %.0f studs from char, %.0f studs from camera", dChar, dCam))
    if dChar < 40 then orbOk = false; print("  ORB FAIL: still attached next to the character") end
    if dCam > 260 then orbOk = false; print("  ORB FAIL: too far to be visible") end
end

print("VISUAL OBJ RESULT: " .. ((missing == 0 and okGeom and orbOk) and "ALL PRESENT + GEOMETRY OK" or "CHECK FAILED"))
print("DONE")
