package.path = "./tests/?.lua;" .. package.path
local M = require("mock_roblox")
local ctx = M.install()
-- disable guard by ensuring game is userdata (mock does)
local chunk, err = loadfile(os.getenv("OBF_PATH") or "bench_ui_obf.lua")
if not chunk then print("LOAD ERROR: " .. tostring(err)); os.exit(1) end
local ok, runErr = pcall(chunk)
if not ok then print("RUNTIME ERROR (chunk): " .. tostring(runErr)); os.exit(1) end
print("chunk ok")
for i = 1, 8 do
    local q = M.deferred
    M.deferred = {}
    for _, f in ipairs(q) do
        local ok2, e2 = pcall(f)
        if not ok2 then print("DEFERRED ERROR: " .. tostring(e2)) end
    end
end
local rs = ctx.run.RenderStepped
for i = 1, 30 do rs:Fire(1 / 60) end
print("frames ok")

-- the obf build must actually build the UI, not silently return
local function walk(inst, cb)
    cb(inst)
    for _, c in ipairs(inst:GetChildren()) do walk(c, cb) end
end
local scrolling, buttons = 0, 0
walk(ctx.playerGui, function(inst)
    if inst.ClassName == "ScrollingFrame" then scrolling = scrolling + 1 end
    if inst.ClassName == "TextButton" then buttons = buttons + 1 end
end)
print(string.format("obf UI: ScrollingFrames=%d buttons=%d", scrolling, buttons))

local failed = false
if scrolling < 7 then
    print("OBF FAIL: expected 7 tab pages, got " .. scrolling .. " (script likely returned early)")
    failed = true
end
if buttons < 50 then
    print("OBF FAIL: too few buttons, UI not built")
    failed = true
end
print(failed and "OBF RESULT: FAIL" or "OBF RESULT: PASS")
print("DONE")
