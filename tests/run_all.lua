-- Run every suite in order and report a single verdict.
-- Usage: luajit tests/run_all.lua
local suites = {
    { name = "strict",     cmd = "luajit tests/run_strict.lua bench_ui.lua" },
    { name = "tab_sim",    cmd = "luajit tests/run_tab_sim.lua" },
    { name = "ui_check",   cmd = "luajit tests/run_ui_check.lua" },
    { name = "visual",     cmd = "luajit tests/run_visual_objs.lua" },
    { name = "studio",     cmd = "luajit tests/run_studio.lua" },
    { name = "obf",        cmd = "luajit tests/run_obf.lua" },
    { name = "obf_bytes",  cmd = "luajit tests/verify_obf.lua bench_ui.lua bench_ui_obf.lua" },
    { name = "neg_ctrl",   cmd = "luajit tests/_neg_control.lua" },
}

local failed = 0
for _, s in ipairs(suites) do
    local ok = os.execute(s.cmd .. " >/dev/null 2>&1")
    -- os.execute returns true/nil in 5.1, or an exit code in 5.2+
    if ok == nil or ok == false or ok == 1 or ok == 256 then
        print(string.format("%-10s FAIL", s.name))
        failed = failed + 1
    else
        print(string.format("%-10s PASS", s.name))
    end
end
print(failed == 0 and "ALL SUITES PASS" or ("FAILED SUITES: " .. failed))
os.exit(failed == 0 and 0 or 1)
