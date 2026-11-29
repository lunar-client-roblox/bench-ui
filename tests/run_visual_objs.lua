-- Verify showcase FX instances are actually created and updated in the mock world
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

-- fire frames so lazy builders run
local rs = ctx.run.RenderStepped
for i = 1, 30 do pcall(function() rs:Fire(1 / 60) end) end

local want = {
    "GiantAuraRNGV2", "SaturnOrbV3", "BenchWeatherShaderV3",
    "BenchMcFogV3", "WeatherEmitterPart", "WetPuddleV3", "McFogV3Layer", "SnowPatchV3",
}
local all = {}
for _, inst in ipairs(ctx.playerGui:GetDescendants()) do all[#all + 1] = inst end
-- also scan workspace/fx folder via descendants of the player (mock keeps everything under Player)
local function scan(inst, out)
    if inst.Name then out[inst.Name] = (out[inst.Name] or 0) + 1 end
    for _, c in ipairs(inst:GetChildren()) do scan(c, out) end
end
local names = {}
scan(ctx.ws, names)
for _, inst in ipairs(all) do scan(inst, names) end

print("=== SHOWCASE FX INSTANCES ===")
local missing = 0
for _, w in ipairs(want) do
    local n = 0
    for name, count in pairs(names) do
        if name:find(w, 1, true) then n = n + count end
    end
    if n > 0 then
        print(string.format("  %-24s OK (%d instance%s)", w, n, n == 1 and "" or "s"))
    else
        print(string.format("  %-24s MISSING", w))
        missing = missing + 1
    end
end

-- count aura parts (rings/runes/beams) under GiantAuraRNGV2
local auraParts = 0
local function countUnder(inst, cb)
    for _, c in ipairs(inst:GetChildren()) do cb(c); countUnder(c, cb) end
end
for name, _ in pairs(names) do
    if name:find("GiantAuraRNGV2", 1, true) then
        -- find the model by name via a fresh scan
    end
end
local function findByName(inst, n, out)
    if inst.Name and inst.Name:find(n, 1, true) then out[#out + 1] = inst end
    for _, c in ipairs(inst:GetChildren()) do findByName(c, n, out) end
end
local found = {}
findByName(ctx.ws, "GiantAuraRNGV2", found)
for _, m in ipairs(found) do
    countUnder(m, function(c)
        if c:IsA("Part") then auraParts = auraParts + 1 end
    end)
end
print(string.format("  Giant aura ring/rune/beam parts: %d", auraParts))

print("VISUAL OBJ RESULT: " .. (missing == 0 and "ALL PRESENT" or (missing .. " missing")))
print("DONE")
