-- Simulate real tab switching: click each tab, assert visible page contains expected sections
package.path = "./tests/?.lua;" .. package.path
local M = require("mock_roblox")
local ctx = M.install()
local chunk, err = loadfile("bench_ui.lua")
if not chunk then print("LOAD ERROR: " .. tostring(err)); os.exit(1) end
local ok, e = pcall(chunk)
if not ok then print("RUNTIME ERROR: " .. tostring(e)); os.exit(1) end
for i = 1, 8 do
    local q = M.deferred; M.deferred = {}
    for _, f in ipairs(q) do pcall(f) end
end

local all = ctx.playerGui:GetDescendants()
local tabs = {}
for _, inst in ipairs(all) do
    if inst:IsA("TextButton") then
        local t = tostring(inst.Text or ""):upper()
        for _, name in ipairs({"INFO","COMBAT","RENDER","AURA","COSMETIC","MUSIC","GUI"}) do
            if t == name and not tabs[name] then tabs[name] = inst end
        end
    end
end

local expected = {
    AURA = {
        "AURA RNG STYLE", "GIANT AURA RNG", "PREMIUM AURA V2", "SATURN ORB",
        "SATURN ORB V3", "ICE WINGS", "ANGEL WINGS", "VOID AURA",
    },
    RENDER = {
        "WEATHER SYSTEM", "WORLD FOG", "GROUND FOG", "BLOOM", "RAIN PUDDLES",
        "WEATHER SHADER V2", "WEATHER SHADER V3", "MINECRAFT FOG V2", "MINECRAFT FOG V3",
    },
    COSMETIC = { "PRESET SYSTEM", "PRESET CATALOGS", "ELITE PRESETS" },
    INFO = {}, COMBAT = {}, MUSIC = {}, GUI = {},
}

local function textsUnder(inst, out)
    out = out or {}
    for _, c in ipairs(inst:GetChildren()) do
        if c:IsA("TextLabel") then
            local t = tostring(c.Text or ""):upper()
            if t ~= "" then out[t] = true end
        end
        textsUnder(c, out)
    end
    return out
end

local failed = 0
for tabName, btn in pairs(tabs) do
    btn.Activated:Fire()
    -- find visible ScrollingFrames (pages)
    local visiblePages = {}
    for _, inst in ipairs(all) do
        if inst:IsA("ScrollingFrame") and inst.Visible then
            visiblePages[#visiblePages + 1] = inst
        end
    end
    local visibleTexts = {}
    for _, p in ipairs(visiblePages) do
        for t in pairs(textsUnder(p)) do visibleTexts[t] = true end
    end
    local want = expected[tabName] or {}
    local miss = {}
    for _, sect in ipairs(want) do
        local hit = false
        for t in pairs(visibleTexts) do
            if t:find(sect, 1, true) then hit = true; break end
        end
        if not hit then miss[#miss + 1] = sect end
    end
    local status = (#miss == 0) and "PASS" or "FAIL"
    if #miss > 0 then failed = failed + 1 end
    print(string.format("[%s] %s: %d visible page(s), %d/%d expected sections",
        status, tabName, #visiblePages, #want - #miss, #want))
    if #miss > 0 then
        for _, m in ipairs(miss) do print("    MISSING: " .. m) end
    end
end

print("TAB SIM RESULT: " .. (failed == 0 and "ALL PASS" or (failed .. " tab(s) failed")))
print("DONE")
