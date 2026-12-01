-- tests/run_studio.lua — self-check for the mini 3D studio (studio/*.lua).
-- Run: luajit tests/run_studio.lua
-- Verifies: module load, PNG encode, near-plane clipping, mesh pipeline,
-- character rig, and that bench_ui.lua actually runs inside the sandbox.
package.path = "./studio/?.lua;./?.lua;" .. package.path

local math3d = require("math3d")
local runtime = require("runtime")
local renderer = require("renderer")
local raster = require("raster")
local png = require("png")
local mesh = require("mesh")
local character = require("character")

local V3 = math3d.V3
local CFrame = math3d.CFrame
local Color3 = math3d.Color3

local fails = 0
local function check(name, cond, extra)
    if cond then
        print(string.format("  %-40s OK%s", name, extra and ("  " .. extra) or ""))
    else
        fails = fails + 1
        print(string.format("  %-40s FAIL%s", name, extra and ("  " .. extra) or ""))
    end
end

print("== modules ==")
for _, mod in ipairs({ "math3d", "runtime", "renderer", "raster", "png", "mesh", "character" }) do
    check("require " .. mod, type(require(mod)) == "table")
end

print("== math ==")
local sum = V3.new(1, 2, 3) + V3.new(1, 1, 1)
check("Vector3 add", sum.x == 2 and sum.y == 3 and sum.z == 4, tostring(sum))
check("CFrame * Vector3", math.abs((CFrame.new(0, 0, 0) * V3.new(1, 0, 0)).x - 1) < 1e-9)
check("CFrame lookAt", (CFrame.lookAt(V3.new(0, 5, 10), V3.new(0, 0, 0)).LookVector.z < 0))
check("Color3 LERP/hex", Color3.fromRGB(255, 0, 0):ToHex() == "FF0000")

print("== PNG ==")
local buf = renderer.newBuffer(8, 8)
buf:clear(0x112233)
local path = "/data/user/0/ai.antigem/files/usr/tmp/opencode/studio_test.png"
png.write(path, 8, 8, buf.px)
local f = io.open(path, "rb")
local sig = f and f:read(8)
local hdr = f and f:read(21)
if f then f:close() end
check("png signature", sig == "\137PNG\r\n\26\n")
-- 4-byte length + "IHDR" + width + height + bitdepth/colortype/comp/filter/interlace
check("png IHDR 8x8", hdr and hdr:sub(5, 8) == "IHDR"
    and hdr:sub(9, 12) == "\0\0\0\8" and hdr:sub(13, 16) == "\0\0\0\8"
    and hdr:byte(17) == 8 and hdr:byte(18) == 2, hdr and #hdr or "nil")
os.remove(path)

print("== raster clipping ==")
local world = runtime.createWorld()
world.camera.CFrame = CFrame.lookAt(V3.new(0, 2, 3), V3.new(0, 2, 0))
local cam = renderer.camera(world, 200, 200)
local b2 = renderer.newBuffer(200, 200)
b2:clear(0x000000)
-- a triangle that straddles the near plane must still be visible
local tri = { V3.new(-2, 0, 2), V3.new(2, 0, 2), V3.new(0, 6, -8) }
local drew = raster.triangle(b2, cam, tri[1], tri[2], tri[3], 1, 0, 0, 1)
check("triangle behind camera is clipped+drawn", drew == true)
_ = tri[3]
-- fully behind the camera must draw nothing
local drew2 = raster.triangle(b2, cam, V3.new(0, 0, 5), V3.new(1, 0, 5), V3.new(0, 1, 5), 1, 1, 1, 1)
check("triangle behind camera skipped", drew2 == false)
check("additive sprite draws", raster.sprite(b2, cam, V3.new(0, 2, 0), 1, 1, 1, 1, 0.8) == true)

print("== render paths ==")
-- Every special-case tessellator must actually paint pixels; a silent fall
-- through to the wireframe stamp is what made rain read as a barcode.
local function drawCount(world, props, W, H)
    local b = renderer.newBuffer(W, H)
    b:clear(0x000000)
    local c = renderer.camera(world, W, H)
    local n = renderer.drawPart(b, c, props)
    local px = 0
    for i = 0, W * H - 1 do
        if b.px[i] ~= 0 then px = px + 1 end
    end
    return n, px
end
local wr = runtime.createWorld()
wr.camera.CFrame = CFrame.lookAt(V3.new(0, 3, 10), V3.new(0, 3, 0))
local Enum = runtime.Enum
local neon = Enum.Material.Neon
local block = Enum.PartType.Block
local ball = Enum.PartType.Ball
local cyl = Enum.PartType.Cylinder

local n1, p1 = drawCount(wr, { Name = "streak", Shape = block, Material = neon,
    Size = V3.new(0.05, 0.05, 3), CFrame = CFrame.new(0, 3, 0),
    Color = Color3.fromRGB(255, 255, 255), Transparency = 0.25 }, 120, 120)
check("rain streak paints a line", n1 == 1 and p1 > 20, p1 .. " px")

local n2, p2 = drawCount(wr, { Name = "tick", Shape = block, Material = neon,
    Size = V3.new(0.57, 0.18, 0.18), CFrame = CFrame.new(0, 3, 0),
    Color = Color3.fromRGB(255, 255, 180), Transparency = 0.49 }, 120, 120)
check("rune tick paints a mark", n2 == 1 and p2 > 6, p2 .. " px")

local n3, p3 = drawCount(wr, { Name = "spark", Shape = ball, Material = neon,
    Size = V3.new(0.21, 0.21, 0.21), CFrame = CFrame.new(0, 3, 0),
    Color = Color3.fromRGB(255, 255, 180), Transparency = 0.54 }, 120, 120)
check("tiny neon ball paints a dot", n3 == 1 and p3 > 3, p3 .. " px")

-- the aura authors a cylinder whose axis is X, then rotates it flat; a test
-- with an identity CFrame would put the disc edge-on and see nothing
local n4, p4 = drawCount(wr, { Name = "pool", Shape = cyl, Material = neon,
    Size = V3.new(0.05, 13.8, 13.8),
    CFrame = CFrame.new(0, -0.6, 0) * CFrame.Angles(0, 0, math.pi / 2),
    Color = Color3.fromRGB(200, 120, 255), Transparency = 0.84 }, 200, 160)
check("flat neon disc paints a pool", n4 == 1 and p4 > 500, p4 .. " px")

print("== meshes ==")
for _, name in ipairs({ "sphere", "cylinder", "cone", "torus", "capsule", "box", "plane", "sword" }) do
    local tris = mesh[name](12, 16, 0.2)
    check("mesh." .. name .. " triangle soup", type(tris) == "table" and #tris > 0,
        #tris .. " tris")
end

print("== character ==")
local w3 = runtime.createWorld()
local rig = character.buildR6(w3, { origin = V3.new(0, 3, 0) })
check("R6 has 6 limbs", rig.parts["Torso"] and rig.parts["Head"] and rig.parts["Left Arm"]
    and rig.parts["Right Arm"] and rig.parts["Left Leg"] and rig.parts["Right Leg"])
check("R6 canonical torso size", rig.parts["Torso"].Size.x == 2 and rig.parts["Torso"].Size.y == 2)
character.poseR6(rig, { phase = 0.5, walk = 1 })
check("pose walks (leg CFrame changed)", math.abs(rig.parts["Left Leg"].CFrame.Rotation.RightVector.y) > 0)
check("model renders parts", #w3:collectParts() >= 20, #w3:collectParts() .. " parts")

print("== bench_ui.lua in the sandbox ==")
local w4 = runtime.createWorld()
local rig4 = character.buildR6(w4, { origin = V3.new(0, 3, 0) })
w4:attachCharacter(rig4)
local env = runtime.env(w4)
local chunk, lerr = loadfile("bench_ui.lua")
if not chunk then
    check("load bench_ui.lua", false, tostring(lerr))
else
    setfenv(chunk, env)
    local ok, err = pcall(chunk)
    check("bench_ui.lua executes", ok, ok and "" or tostring(err))
    for _ = 1, 10 do w4:step(1 / 60) end
    local parts = w4:collectParts()
    check("bench_ui built 1000+ parts", #parts >= 1000, #parts .. " parts")

    local byParent = {}
    for _, p in ipairs(parts) do
        local pn = p.Parent and p.Parent.Name or "?"
        byParent[pn] = (byParent[pn] or 0) + 1
    end
    check("GIANT AURA V2 present", (byParent["GiantAuraRNGV2"] or 0) > 200,
        (byParent["GiantAuraRNGV2"] or 0) .. " parts")
    check("Saturn orb present", (byParent["SaturnOrbV3"] or 0) > 50,
        (byParent["SaturnOrbV3"] or 0) .. " parts")
    check("sky planet present", (byParent["BenchSkyPlanet"] or 0) > 100,
        (byParent["BenchSkyPlanet"] or 0) .. " parts")
    check("rain streaks present", (byParent["BenchRainUltra"] or 0) >= 90,
        (byParent["BenchRainUltra"] or 0) .. " parts")

    -- Roblox _G is a shared table separate from the chunk env, so an expansion
    -- looked up as _G[name] is nil. That silently emptied the AURA tab in v3.3;
    -- assert the UI is actually populated, not merely present.
    check("_G is not the chunk env", env._G ~= env)
    -- The script prints its own child counts; capture them. `pages` is a chunk
    -- local, so this is the only way to see them from outside. A MISSING
    -- expansion leaves AURA=2 / RENDER=9 and errors=17.
    local sc = (env._G and env._G.BenchSelfCheck) or {}
    local auraKids = sc.aura or -1
    local renderKids = sc.render or -1
    local expErrors = sc.errors or -1
    check("no expansion reported MISSING", expErrors == 0, expErrors .. " errors")
    check("AURA tab populated by expansions", auraKids >= 100, auraKids .. " children")
    check("RENDER tab populated by expansions", renderKids >= 150, renderKids .. " children")

    -- A tab can be full of children and still show nothing: the cosmetic
    -- category row hard-coded 0.25 per button, so adding the 5th category
    -- pushed it outside the parent and the AURA category was unreachable.
    local src = io.open("bench_ui.lua"):read("*a")
    check("cosmetic categories size from count, not a fixed 0.25",
        not src:find("Size = UDim2.new(0%.25, %-3, 1, 0)", 1)
            and src:find("cosTabW", 1, true) ~= nil,
        "cosTabW derived from #COS_CATS")

    -- rain must actually be animating in 3D, not parked at spawn
    local yBefore, yAfter, n = 0, 0, 0
    for _, p in ipairs(parts) do
        if p.Name:match("^RainStreak") then
            n = n + 1
            if n == 1 then yBefore = p.CFrame.Position.y end
        end
    end
    for _ = 1, 20 do w4:step(1 / 60) end
    for _, p in ipairs(w4:collectParts()) do
        if p.Name == "RainStreak1" then yAfter = p.CFrame.Position.y end
    end
    check("rain streaks move between frames", yBefore ~= yAfter,
        string.format("y %.1f -> %.1f", yBefore, yAfter))

    -- sky bodies must be far from the character (true sky bodies)
    local orb = w4.workspace:FindFirstChild("SaturnOrbV3", true)
    if orb then
        local acc, n = V3.new(0, 0, 0), 0
        for _, p in ipairs(orb:GetDescendants()) do
            if rawget(p, "_class") == "Part" then
                acc = acc + p.Position
                n = n + 1
            end
        end
        local charPos = rig4.parts["Torso"].Position
        local dist = n > 0 and (acc / n - charPos).Magnitude or 0
        check("Saturn orb sits in the sky", dist > 40,
            string.format("%.0f studs from character (%d parts)", dist, n))
    end
end

-- The costumes/preview initialiser touches a lot of engine surface (WorldModel,
-- ViewportFrame, humanoid rigs). On Delta X it threw, and because the AURA
-- page contents and the expansion updater were installed INSIDE it, the result
-- was: tabs drawn, AURA empty, zero effects in the world. It must now be
-- isolated: if it dies, expansions still run and FX still spawn.
print("")
print("== cosmetics initialiser failure isolation ==")
do
    local src = io.open("bench_ui.lua"):read("*a")
    local marker = "local function initCosmeticsAndMusic()\n"
    local at = src:find(marker, 1, true)
    check("initCosmeticsAndMusic is wrapped in pcall", at ~= nil
        and src:find("pcall(initCosmeticsAndMusic)", 1, true) ~= nil)
    check("expansions are invoked outside it",
        src:find("benchRunExpansions()", 1, true) ~= nil
            and src:find("function benchRunExpansions()", 1, true) ~= nil)

    -- splice with plain find: the marker contains "()" which are magic in Lua
    -- patterns, so string.gsub would silently match nothing.
    local broken = src
    if at then
        broken = src:sub(1, at - 1)
            .. marker
            .. "    error('simulated WorldModel failure')\n"
            .. src:sub(at + #marker)
    end
    local path = os.tmpname()
    local fh = assert(io.open(path, "w"))
    fh:write(broken)
    fh:close()

    local w5 = runtime.createWorld()
    local rig5 = character.buildR6(w5, { origin = V3.new(0, 3, 0) })
    w5:attachCharacter(rig5)
    local env5 = runtime.env(w5)
    local c5 = loadfile(path)
    os.remove(path)
    if not c5 then
        check("broken build loads", false, "compile error")
    else
        setfenv(c5, env5)
        local ok5, err5 = pcall(c5)
        check("chunk survives a failed cosmetics init", ok5, ok5 and "" or tostring(err5))
        for _ = 1, 6 do w5:step(1 / 60) end
        local sc5 = (env5._G and env5._G.BenchSelfCheck) or {}
        check("AURA still populated after init failure", (sc5.aura or -1) >= 100,
            tostring(sc5.aura) .. " children")
        check("expansions still loaded after init failure", (sc5.errors or -1) == 0,
            tostring(sc5.errors) .. " errors")
        check("FX still spawn after init failure", #w5:collectParts() >= 1000,
            #w5:collectParts() .. " parts")
    end
end

print("")
if fails == 0 then
    print("STUDIO RESULT: ALL CHECKS PASSED")
else
    print(string.format("STUDIO RESULT: %d FAILED", fails))
    os.exit(1)
end
