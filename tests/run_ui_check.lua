package.path = "./tests/?.lua;" .. package.path
local M = require("mock_roblox")
local ctx = M.install()
local chunk, err = loadfile("bench_ui.lua")
if not chunk then print("LOAD ERROR: " .. tostring(err)); os.exit(1) end
local ok, runErr = pcall(chunk)
if not ok then print("RUNTIME ERROR: " .. tostring(runErr)); os.exit(1) end
for i = 1, 8 do
    local q = M.deferred; M.deferred = {}
    for _, f in ipairs(q) do pcall(f) end
end

-- find tab buttons and pages via playerGui descendants
local tabs = {}
local pages = {}
for _, inst in ipairs(ctx.playerGui:GetDescendants()) do
    if inst:IsA("TextButton") then
        local t = tostring(inst.Text or "")
        if t == "INFO" or t == "COMBAT" or t == "RENDER" or t == "MUSIC" or t == "AURA" or t == "COSMETIC" or t == "GUI" then
            tabs[t] = inst
        end
    end
end

local wanted = {
    "giant aura rng", "premium aura", "saturn orb", "weather shader v2", "minecraft fog v2",
    "weather system", "world fog", "ground fog", "aura rng style", "trail fx", "hit flash",
    "ice wings", "fire wings", "lightning wings", "crystal crown", "void aura",
    "angel wings", "angel aura", "extra weather", "preset system", "preset catalogs",
    "elite presets", "rain puddles", "constellation", "bloom", "rainbow sky",
}
local found = {}
for _, inst in ipairs(ctx.playerGui:GetDescendants()) do
    local t = tostring(inst.Text or ""):lower()
    for _, w in ipairs(wanted) do
        if t:find(w, 1, true) then
            found[w] = true
        end
    end
end
print("=== UI SECTION CHECK ===")
for _, w in ipairs(wanted) do
    print(string.format("  %-28s %s", w, found[w] and "OK" or "MISSING"))
end
local tabsList = {}
for k, _ in pairs(tabs) do tabsList[#tabsList+1] = k end
table.sort(tabsList)
print("TABS: " .. table.concat(tabsList, " | "))
local count = 0
for _, v in pairs(found) do if v then count = count + 1 end end
print(string.format("FOUND %d/%d sections", count, #wanted))
print("DONE")
