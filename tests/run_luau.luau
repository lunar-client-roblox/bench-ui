-- Run bench_ui.lua on REAL Luau (the VM Roblox uses), not luajit.
--
-- luajit accepts a few constructs Luau rejects, so "it parses" is not proof.
-- This harness builds the same engine surface as the other suites but executes
-- the script inside a sandbox environment under the actual Luau VM, which is
-- where a language-level difference would show up.
--
-- The Luau CLI sandbox has a read-only `_G`/`math` and no `loadfile`/`io`, so
-- the environment is assembled explicitly and handed to the chunk with setfenv.
--
-- Usage: luau tests/run_luau.luau
local CHUNK_LIMIT = 200

-- Load the source string FIRST: requiring a module from inside another
-- module's init is ambiguous in Luau's CLI require(), and this one is huge.
local okSrc, source = pcall(require, "./_bench_src")
local M = require("./mock_roblox")
local ctx = M.install()

local cos = {}
for _, k in ipairs({ "hat", "halo", "wizard", "wings", "dragonwings", "crown",
    "dragon", "firedragon", "trident", "thorhammer", "scythe", "orb", "cape",
    "starCrown", "energyOrb", "constellationAura", "neonHalo" }) do
    cos[k] = { enabled = true, mode = 1, distance = 4, height = 1.5, fireTrail = true, spin = 120, flap = 1.2 }
end
M.jsonData = {
    savedAt = 5,
    crosshair = { enabled = false, size = 46, rotation = 0, spin = 0, rainbow = false, imageId = "", transparency = 0 },
    aim = { enabled = true, mode = 1 },
    esp = { enabled = true, box2d = true, box3d = true, tracer = true },
    orbit = { enabled = true, kind = 7, persistent = true, count = 10, radius = 8 },
    cosmetic = cos,
    gui = { font = 1, accent = { R = 0, G = 0.667, B = 1 }, bg = { R = 0.071, G = 0.075, B = 0.09 }, border = { R = 0.173, G = 0.184, B = 0.216 }, transparency = 0, scale = 1 },
    yt = { hub = false, hubX = 0.62, hubY = 0.68, volume = 60, index = 1, tracks = {} },
    misc = { fogEnabled = false, thirdPerson = false, godMode = false, infiniteAmmo = false, antiAimDetect = false, moonPhase = 0, timeScale = 1, rainbowSpeed = 1, showFPS = false },
}
M.globals.getgenv().BenchUISettings = "stub"

-- The Luau CLI cannot read files, so the source arrives as a generated module
-- (tools/make_luau_fixture.py). Regenerate it after editing bench_ui.lua.
if not okSrc or type(source) ~= "string" then
    print("LOAD ERROR: run tools/make_luau_fixture.py first (" .. tostring(source) .. ")")
    os.exit(1)
end

local chunk, err = loadstring(source, "bench_ui.lua")
if not chunk then
    print("PARSE ERROR: " .. tostring(err))
    os.exit(1)
end

-- Sandbox: the script sees the mocked engine surface plus the Lua standard
-- library, exactly as an executor would expose it. M.globals holds the engine
-- globals the mock installed; the standard library comes from _G. _G inside
-- the chunk must be this same table, so getgenv()/shared state behaves like
-- Roblox (a separate shared table, not the script environment).
local env = setmetatable({}, { __index = _G })
for k, v in pairs(M.globals) do env[k] = v end
env._G = env
setfenv(chunk, env)

M.enableStrict()
local ok, runErr = pcall(chunk)
print("CHUNK: " .. tostring(ok) .. " " .. tostring(runErr))

local q = M.deferred
for _ = 1, 8 do
    M.deferred = {}
    for _, f in ipairs(q) do pcall(f) end
    q = M.deferred
end

-- Drive the whole thing the way the game would: frames, respawn, another
-- player joining, touch drags, and every button. See tests/drive_session.lua.
local drive = require("./drive_session")
local frameErrors, clickErrors, eventErrors, handles, clicked = drive(M, ctx)

local fails = M.strictSummary()
print(string.format("clicked %d, frame errors %d, click errors %d, event errors %d, %d input handles",
    clicked, frameErrors, clickErrors, eventErrors, handles))
print("STRICT FAIL COUNT: " .. #fails)
for _, f in ipairs(fails) do
    print(string.format("  STRICT: %s.%s @ %s", f.class, f.member, f.where))
end

local sc = env.BenchSelfCheck
print("SELFCHECK: AURA=" .. tostring(sc and sc.aura) ..
    " RENDER=" .. tostring(sc and sc.render) ..
    " errors=" .. tostring(sc and sc.errors))

-- Per-frame and per-click callback errors are captured inside signal:Fire,
-- so they never reach `pcall(chunk)`. Missing them made "frame errors 0"
-- meaningless; assert on the captured list too.
if #M.errors > 0 then
    print("SIGNAL ERRORS: " .. #M.errors)
    for i = 1, math.min(#M.errors, 10) do print("  - " .. M.errors[i]) end
end

if not ok or #fails > 0 or frameErrors > 0 or clickErrors > 0
    or eventErrors > 0 or #M.errors > 0 then
    print("RESULT: FAIL")
    os.exit(1)
end
print("RESULT: CLEAN")
