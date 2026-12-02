-- Run every suite in order and report a single verdict.
-- Usage: luajit tests/run_all.lua
local function run(cmd)
    local ok = os.execute(cmd)
    -- Lua 5.1 returns true/nil; 5.2+ returns an exit code.
    return not (ok == nil or ok == false or ok == 1 or ok == 256)
end

local fails = 0
local function check(name, cmd)
    local ok = run(cmd)
    print(string.format("%-10s %s", name, ok and "PASS" or "FAIL"))
    if not ok then fails = fails + 1 end
end

-- Keep the generated API tables honest: regenerate them when a dump is handy.
if os.getenv("APIDUMP") then
    run("python3 tools/gen_api_props.py " .. os.getenv("APIDUMP") ..
        " > tests/api_dump_props.lua")
    run("python3 tools/gen_api_props.py enums " .. os.getenv("APIDUMP") ..
        " > tests/api_dump_enums.lua")
end

-- The Luau harness cannot read files, so bench_ui.lua is wrapped as a module
-- that returns its source. Regenerate it every run so it can never go stale.
local regenerated = run("python3 tools/make_luau_fixture.py bench_ui.lua tests/_bench_src.lua >/dev/null 2>&1")
if not regenerated then
    print("warning: could not regenerate tests/_bench_src.lua (need python3)")
end

check("strict",   "luajit tests/run_strict.lua bench_ui.lua >/dev/null 2>&1")
check("neg_ctrl", "luajit tests/_neg_control.lua >/dev/null 2>&1")
check("tab_sim",  "luajit tests/run_tab_sim.lua >/dev/null 2>&1")
check("ui_check", "luajit tests/run_ui_check.lua >/dev/null 2>&1")
check("visual",   "luajit tests/run_visual_objs.lua >/dev/null 2>&1")
check("studio",   "luajit tests/run_studio.lua >/dev/null 2>&1")
check("obf",      "luajit tests/run_obf.lua >/dev/null 2>&1")
check("obf_bytes","luajit tests/verify_obf.lua bench_ui.lua bench_ui_obf.lua >/dev/null 2>&1")

-- Real-Luau pass: only when a luau binary is available.
local luau = os.getenv("LUAU") or "luau"
if regenerated and run(luau .. " --help >/dev/null 2>&1") then
    check("luau", luau .. " tests/run_luau.luau >/dev/null 2>&1")
else
    print("luau       SKIP (no luau binary; set LUAU=/path/to/luau)")
end

print(fails == 0 and "ALL SUITES PASS" or ("FAILED SUITES: " .. fails))
os.exit(fails == 0 and 0 or 1)
