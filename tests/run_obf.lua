package.path = "./tests/?.lua;" .. package.path
local M = require("mock_roblox")
local ctx = M.install()
-- disable guard by ensuring game is userdata (mock does)
local chunk, err = loadfile("bench_ui_obf.lua")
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
print("DONE")
