-- studio/cli.lua — the BENCH mini 3D studio command line.
--
--   luajit studio/cli.lua render   --script bench_ui.lua --out out.png [options]
--   luajit studio/cli.lua shot     --scene scenes/aura.lua --out aura.png
--   luajit studio/cli.lua probe    --script bench_ui.lua
--
-- Options: --w 960 --h 540 --samples 1 --frames 1 --t 1.5 --grid --nobloom --novignette

package.path = "./studio/?.lua;./?.lua;" .. package.path

local math3d = require("math3d")
local runtime = require("runtime")
local renderer = require("renderer")
local png = require("png")
local character = require("character")
local raster = require("raster")

local V3 = math3d.V3
local CFrame = math3d.CFrame
local Color3 = math3d.Color3

local function parseArgs(argv)
    local a = { _ = {} }
    local i = 1
    while i <= #argv do
        local k = argv[i]
        if k:sub(1, 2) == "--" then
            local key = k:sub(3)
            local nxt = argv[i + 1]
            if nxt and nxt:sub(1, 2) ~= "--" then
                a[key] = nxt
                i = i + 2
            else
                a[key] = true
                i = i + 1
            end
        else
            a._[#a._ + 1] = k
            i = i + 1
        end
    end
    return a
end

local function hex(c)
    return tonumber(c:gsub("#", ""), 16) or 0
end

------------------------------------------------------------------
-- scene assembly
------------------------------------------------------------------
local function setupCamera(world, opts)
    local target = opts.target
        or V3.new(tonumber(opts.tx or 0), tonumber(opts.ty or 3.2), tonumber(opts.tz or 0))
    local dist = tonumber(opts.dist or 21)
    local yaw = math.rad(tonumber(opts.yaw or 22))
    local pitch = math.rad(tonumber(opts.pitch or 8))
    local eye = V3.new(
        target.x + math.sin(yaw) * dist * math.cos(pitch),
        target.y + math.sin(pitch) * dist,
        target.z + math.cos(yaw) * dist * math.cos(pitch)
    )
    world.camera.CFrame = CFrame.lookAt(eye, target)
    if opts.fov then world.camera.FieldOfView = tonumber(opts.fov) end
    return eye, target
end

local function drawGround(world, buf, cam, color)
    -- shaded plane with a pool of light under the subject instead of a flat
    -- fill; the far edge dissolves into the sky gradient drawn behind it
    local base = color or Color3.fromRGB(26, 29, 42)
    local c0 = Color3.fromRGB(
        math.min(255, math.floor(base.R * 255) + 26),
        math.min(255, math.floor(base.G * 255) + 26),
        math.min(255, math.floor(base.B * 255) + 34))
    renderer.groundPlane(buf, cam, 0, tonumber(c0:ToHex() or "0x141a28", 16) or 0x141a28,
        0x0b0e18, tonumber(20), tonumber(105))
    return nil
end

-- soft radial contact shadow projected onto the ground plane
local function contactShadow(buf, cam, center, radius, alpha)
    local pts = {}
    local n = 48
    for i = 0, n do
        local a = 2 * math.pi * i / n
        local p = V3.new(center.x + math.cos(a) * radius, 0.02, center.z + math.sin(a) * radius)
        local sx, sy, z = renderer.project(cam, p)
        if sx then pts[#pts + 1] = { sx, sy, z } end
    end
    if #pts < 3 then return end
    local minX, maxX, minY, maxY = 1e9, -1e9, 1e9, -1e9
    for _, p in ipairs(pts) do
        minX = math.min(minX, p[1]); maxX = math.max(maxX, p[1])
        minY = math.min(minY, p[2]); maxY = math.max(maxY, p[2])
    end
    local cx, cy = (minX + maxX) / 2, (minY + maxY) / 2
    local rx, ry = (maxX - minX) / 2 + 1, (maxY - minY) / 2 + 1
    for py = math.floor(minY), math.ceil(maxY) do
        for px = math.floor(minX), math.ceil(maxX) do
            if px >= 0 and px < buf.w and py >= 0 and py < buf.h then
                local nx, ny = (px - cx) / rx, (py - cy) / ry
                local d2 = nx * nx + ny * ny
                if d2 <= 1 then
                    local idx = py * buf.w + px
                    local k = alpha * (1 - d2) * (1 - d2)
                    local c = buf.px[idx]
                    local dr, dg, db = math.floor(c / 65536) % 256, math.floor(c / 256) % 256, c % 256
                    buf.px[idx] = math.floor(dr * (1 - k)) * 65536
                        + math.floor(dg * (1 - k)) * 256
                        + math.floor(db * (1 - k))
                end
            end
        end
    end
end

local function renderScene(world, buf, opts)
    local cam = renderer.camera(world, buf.w, buf.h)
    buf:gradient(hex(opts.skyTop or "#101426"), hex(opts.skyBottom or "#2b2140"))
    if opts.ground ~= false then
        drawGround(world, buf, cam,
            Color3.fromRGB(tonumber(opts.groundR or 26), tonumber(opts.groundG or 29),
                tonumber(opts.groundB or 42)))
    end
    if opts.grid then
        renderer.drawGrid(buf, cam, tonumber(opts.gridExtent or 70),
            tonumber(opts.gridSpacing or 4), Color3.fromRGB(96, 126, 200), 0.34)
    end
    -- soft contact shadow goes on the ground before any geometry is drawn,
    -- so feet/tools correctly occlude it
    if opts.shadow then
        local sh = opts.shadow
        contactShadow(buf, cam, sh.center or V3.new(0, 0, 0),
            tonumber(sh.radius or 2.9), tonumber(sh.alpha or 0.62))
    end
    local parts = world:collectParts()
    -- --hide accepts a comma list of substrings matched against instance names
    if opts.hide then
        local needles = {}
        for n in tostring(opts.hide):gmatch("[^,]+") do needles[#needles + 1] = n:gsub("^%s+", ""):gsub("%s+$", "") end
        local kept = {}
        for _, p in ipairs(parts) do
            local name = p.Name or ""
            local parentName = p.Parent and p.Parent.Name or ""
            local drop = false
            for _, nd in ipairs(needles) do
                if (name:find(nd, 1, true) or parentName:find(nd, 1, true)) then drop = true break end
            end
            if not drop then kept[#kept + 1] = p end
        end
        parts = kept
    end
    -- --only is the inverse filter: render just the matching subtrees, which is
    -- how you isolate one FX instead of hunting it in a 1400-part scene
    if opts.only then
        local needles = {}
        for n in tostring(opts.only):gmatch("[^,]+") do needles[#needles + 1] = n:gsub("^%s+", ""):gsub("%s+$", "") end
        local kept = {}
        for _, p in ipairs(parts) do
            local name = p.Name or ""
            local parentName = p.Parent and p.Parent.Name or ""
            for _, nd in ipairs(needles) do
                if (name:find(nd, 1, true) or parentName:find(nd, 1, true)) then
                    kept[#kept + 1] = p
                    break
                end
            end
        end
        parts = kept
    end
    local camPos = cam.pos
    local opaque, transparent = {}, {}
    for _, p in ipairs(parts) do
        local pr = rawget(p, "_props")
        if (pr.Transparency or 0) > 0.02 then
            transparent[#transparent + 1] = p
        else
            opaque[#opaque + 1] = p
        end
    end
    -- opaque front-to-back (early z rejection), transparent back-to-front (correct blending)
    table.sort(opaque, function(a, b)
        local ca = rawget(a, "_props").CFrame.Position
        local cb = rawget(b, "_props").CFrame.Position
        return (ca - camPos).Magnitude < (cb - camPos).Magnitude
    end)
    table.sort(transparent, function(a, b)
        local ca = rawget(a, "_props").CFrame.Position
        local cb = rawget(b, "_props").CFrame.Position
        return (ca - camPos).Magnitude > (cb - camPos).Magnitude
    end)
    for _, p in ipairs(opaque) do
        renderer.drawPart(buf, cam, p)
    end
    for _, p in ipairs(transparent) do
        renderer.drawPart(buf, cam, p)
    end
    -- particle emitters declared by the scene/script become additive sprites
    if not opts.noparticles then
        local emitters = {}
        for _, inst in ipairs(world.workspace:GetDescendants()) do
            local cls = rawget(inst, "_class")
            if cls == "ParticleEmitter" or cls == "Sparkles" then
                emitters[#emitters + 1] = inst
            end
        end
        renderer.drawEmitters(buf, cam, emitters, world.time)
    end
    -- light pool cast by the aura onto the floor; anchors the subject to the
    -- ground instead of leaving it floating over a flat fill
    if opts.glowPool ~= false and not opts.hide and not opts.only then
        local root = world.character and world.character.origin or V3.new(0, 0, 0)
        raster.ellipse(buf, cam, V3.new(root.x, 0.03, root.z),
            V3.new(1, 0, 0), V3.new(0, 0, 1), tonumber(opts.poolRadius or 11),
            0.42, 0.30, 0.95, tonumber(opts.poolAlpha or 0.55), 1.9)
    end
    if not opts.nobloom then renderer.bloom(buf, 0.45, 170) end
    if not opts.novignette then renderer.vignette(buf, 0.38) end
    return cam
end

------------------------------------------------------------------
-- HUD overlay so screenshots are self-describing
------------------------------------------------------------------
local FONT = {
    ["0"] = { "111", "101", "101", "101", "111" },
    ["1"] = { "010", "110", "010", "010", "111" },
    ["2"] = { "111", "001", "111", "100", "111" },
    ["3"] = { "111", "001", "111", "001", "111" },
    ["4"] = { "101", "101", "111", "001", "001" },
    ["5"] = { "111", "100", "111", "001", "111" },
    ["6"] = { "111", "100", "111", "101", "111" },
    ["7"] = { "111", "001", "010", "010", "010" },
    ["8"] = { "111", "101", "111", "101", "111" },
    ["9"] = { "111", "101", "111", "001", "111" },
    ["A"] = { "010", "101", "111", "101", "101" },
    ["B"] = { "110", "101", "110", "101", "110" },
    ["C"] = { "011", "100", "100", "100", "011" },
    ["D"] = { "110", "101", "101", "101", "110" },
    ["E"] = { "111", "100", "110", "100", "111" },
    ["F"] = { "111", "100", "110", "100", "100" },
    ["G"] = { "011", "100", "101", "101", "011" },
    ["H"] = { "101", "101", "111", "101", "101" },
    ["I"] = { "111", "010", "010", "010", "111" },
    ["J"] = { "001", "001", "001", "101", "010" },
    ["K"] = { "101", "101", "110", "101", "101" },
    ["L"] = { "100", "100", "100", "100", "111" },
    ["M"] = { "101", "111", "111", "101", "101" },
    ["N"] = { "101", "111", "111", "111", "101" },
    ["O"] = { "010", "101", "101", "101", "010" },
    ["P"] = { "110", "101", "110", "100", "100" },
    ["Q"] = { "010", "101", "101", "111", "011" },
    ["R"] = { "110", "101", "110", "101", "101" },
    ["S"] = { "011", "100", "010", "001", "110" },
    ["T"] = { "111", "010", "010", "010", "010" },
    ["U"] = { "101", "101", "101", "101", "111" },
    ["V"] = { "101", "101", "101", "101", "010" },
    ["W"] = { "101", "101", "111", "111", "101" },
    ["X"] = { "101", "101", "010", "101", "101" },
    ["Y"] = { "101", "101", "010", "010", "010" },
    ["Z"] = { "111", "001", "010", "100", "111" },
    [" "] = { "000", "000", "000", "000", "000" },
    ["."] = { "000", "000", "000", "000", "010" },
    ["-"] = { "000", "000", "111", "000", "000" },
    [":"] = { "000", "010", "000", "010", "000" },
    ["/"] = { "001", "001", "010", "100", "100" },
}

local function textWidth(s, scale)
    return #s * 4 * scale
end

local function drawText(buf, s, x0, y0, scale, color)
    s = s:upper()
    local r, g, b = math.floor(color / 65536) % 256, math.floor(color / 256) % 256, color % 256
    for ci = 1, #s do
        local glyph = FONT[s:sub(ci, ci)] or FONT[" "]
        for gy = 1, 5 do
            local row = glyph[gy]
            for gx = 1, 3 do
                if row:sub(gx, gx) == "1" then
                    for sy = 0, scale - 1 do
                        for sx = 0, scale - 1 do
                            local px = x0 + (ci - 1) * 4 * scale + (gx - 1) * scale + sx
                            local py = y0 + (gy - 1) * scale + sy
                            if px >= 0 and px < buf.w and py >= 0 and py < buf.h then
                                buf.px[py * buf.w + px] = r * 65536 + g * 256 + b
                            end
                        end
                    end
                end
            end
        end
    end
end

local function panel(buf, x, y, w, h, color, alpha)
    local r, g, b = math.floor(color / 65536) % 256, math.floor(color / 256) % 256, color % 256
    for py = y, math.min(y + h - 1, buf.h - 1) do
        for px = x, math.min(x + w - 1, buf.w - 1) do
            if px >= 0 and py >= 0 then
                local idx = py * buf.w + px
                local d = buf.px[idx]
                local dr, dg, db = math.floor(d / 65536) % 256, math.floor(d / 256) % 256, d % 256
                buf.px[idx] = math.floor(dr + (r - dr) * alpha) * 65536
                    + math.floor(dg + (g - dg) * alpha) * 256
                    + math.floor(db + (b - db) * alpha)
            end
        end
    end
end

local function hud(buf, lines, title)
    panel(buf, 0, 0, buf.w, 26, 0x0a0d16, 0.72)
    drawText(buf, title or "BENCH 3D STUDIO", 10, 6, 3, 0x3EA6FF)
    local y = 40
    for _, line in ipairs(lines) do
        panel(buf, 8, y - 4, textWidth(line, 2) + 12, 18, 0x0a0d16, 0.55)
        drawText(buf, line, 14, y, 2, 0xe8ecff)
        y = y + 22
    end
end

------------------------------------------------------------------
-- commands
------------------------------------------------------------------
local function cmdShot(world, buf, opts)
    local yaw = math.rad(tonumber(opts.yaw or 22))
    setupCamera(world, opts)
    if not opts.noshadow then opts.shadow = { radius = 2.9, alpha = 0.62 } end
    local rig = character.buildR6(world, {
        origin = V3.new(0, 3, 0),
        scale = tonumber(opts.charScale or 1),
    })
    -- face the camera
    character.poseR6(rig, {
        phase = tonumber(opts.t or 0),
        walk = tonumber(opts.walk or 0),
        turn = yaw + math.rad(tonumber(opts.turn or 0)),
        headTurn = math.rad(tonumber(opts.headTurn or 0)),
    })
    local cam = renderScene(world, buf, opts)
    local info = {
        string.format("%dx%d", buf.w, buf.h),
        string.format("parts %d", #world:collectParts()),
        string.format("cam %.0f %.0f %.0f", cam.pos.x, cam.pos.y, cam.pos.z),
    }
    return true, info
end

local function studioApi(world)
    local mesh = require("mesh")
    return {
        mesh = mesh,
        addMesh = function(tris, o)
            return mesh.part(world, tris, o)
        end,
        world = world,
    }
end

local function cmdRender(world, buf, opts)
    setupCamera(world, opts)
    -- optional character so FX have something to attach to
    if not opts.nochar then
        local rig = character.buildR6(world, { origin = V3.new(0, 3, 0) })
    character.poseR6(rig, { phase = tonumber(opts.t or 0), walk = tonumber(opts.walk or 0) })
    world:attachCharacter(rig)
    end

    local scriptPath = opts.script
    if not scriptPath then error("render needs --script <file.lua>") end

    local env = runtime.env(world)
    env.Studio = studioApi(world)
    local chunk, err = loadfile(scriptPath)
    if not chunk then error("cannot load " .. scriptPath .. ": " .. tostring(err)) end
    setfenv(chunk, env)

    local t0 = os.clock()
    local ok, runErr = pcall(chunk)
    if not ok then
        io.stderr:write("script error: " .. tostring(runErr) .. "\n")
        if not opts.force then error("script failed; pass --force to render anyway") end
    end
    local loadMs = (os.clock() - t0) * 1000

    -- advance animation
    local frames = tonumber(opts.frames or 1)
    local dt = 1 / 60
    for _ = 1, frames do world:step(dt) end

    local cam = renderScene(world, buf, opts)
    local parts = world:collectParts()
    local lights, neon = 0, 0
    for _, p in ipairs(parts) do
        local pr = rawget(p, "_props")
        if pr.Material and pr.Material.Name == "Neon" then neon = neon + 1 end
    end
    local short = scriptPath:match("([^/]+)$") or scriptPath
    return true, {
        short,
        string.format("load %.0f ms", loadMs),
        string.format("parts %d", #parts),
        string.format("neon %d", neon),
    }
end

local function cmdProbe(world, opts)
    local scriptPath = opts.script
    if not scriptPath then error("probe needs --script <file.lua>") end
    local rig = character.buildR6(world, { origin = V3.new(0, 3, 0) })
    character.poseR6(rig, { phase = 0 })
    world:attachCharacter(rig)
    local env = runtime.env(world)
    env.Studio = studioApi(world)
    local chunk, err = loadfile(scriptPath)
    if not chunk then error("cannot load: " .. tostring(err)) end
    setfenv(chunk, env)
    local t0 = os.clock()
    local ok, runErr = pcall(chunk)
    print("script ok:", ok, runErr or "")
    print(string.format("load: %.1f ms", (os.clock() - t0) * 1000))
    for _ = 1, tonumber(opts.frames or 1) do world:step(1 / 60) end
    local parts = world:collectParts()
    print("renderable parts:", #parts)
    local byClass, byMat, byColor = {}, {}, {}
    for _, p in ipairs(parts) do
        local pr = rawget(p, "_props")
        byClass[p._class] = (byClass[p._class] or 0) + 1
        local m = pr.Material and pr.Material.Name or "?"
        byMat[m] = (byMat[m] or 0) + 1
        local c = pr.Color and pr.Color:ToHex() or "?"
        byColor[c] = (byColor[c] or 0) + 1
    end
    local function dump(t, label)
        local keys = {}
        for k in pairs(t) do keys[#keys + 1] = k end
        table.sort(keys, function(a, b) return t[a] > t[b] end)
        local out = {}
        for i = 1, math.min(#keys, 8) do out[#out + 1] = keys[i] .. "=" .. t[keys[i]] end
        print(label, table.concat(out, " "))
    end
    -- world bounds of everything the script created (skipping the ground plane)
    local lo = { x = 1e9, y = 1e9, z = 1e9 }
    local hi = { x = -1e9, y = -1e9, z = -1e9 }
    local radius = 0
    for _, p in ipairs(parts) do
        local pr = rawget(p, "_props")
        if p.Name ~= "StudioGround" then
            local c = pr.CFrame.Position
            local s2 = (pr.Size or V3.one) / 2
            local r = math.max(s2.x, math.max(s2.y, s2.z))
            radius = math.max(radius, math.sqrt(c.x * c.x + c.y * c.y + c.z * c.z) + r)
            lo.x, lo.y, lo.z = math.min(lo.x, c.x - s2.x), math.min(lo.y, c.y - s2.y), math.min(lo.z, c.z - s2.z)
            hi.x, hi.y, hi.z = math.max(hi.x, c.x + s2.x), math.max(hi.y, c.y + s2.y), math.max(hi.z, c.z + s2.z)
        end
    end
    if radius > 0 then
        print(string.format("bounds: x %.0f..%.0f  y %.0f..%.0f  z %.0f..%.0f  radius %.0f",
            lo.x, hi.x, lo.y, hi.y, lo.z, hi.z, radius))
    end
    dump(byClass, "classes:")
    dump(byMat, "materials:")
    dump(byColor, "colors:")
    return ok
end

------------------------------------------------------------------
-- main
------------------------------------------------------------------
local function main(argv)
    local opts = parseArgs(argv)
    local cmd = opts._[1] or "help"

    if cmd == "help" or cmd == "--help" then
        print([[
BENCH mini 3D studio

  luajit studio/cli.lua shot   --out out.png [--w 960 --h 540 --dist 21 --yaw 22 --pitch 8]
  luajit studio/cli.lua render --script bench_ui.lua --out out.png [--frames 5]
  luajit studio/cli.lua probe  --script bench_ui.lua

render options:
  --w/--h        resolution (default 960x540)
  --dist        camera distance from target (default 21)
  --tx/--ty/--tz camera target point (default 0, 3.2, 0)
  --ss          supersampling factor (default 2)
  --yaw/--pitch camera orbit in degrees
  --fov         field of view (default 60)
  --grid        draw ground grid
  --hide        comma list of name substrings to skip (e.g. BenchSky,Sun)
  --nobloom     skip bloom pass
  --novignette  skip vignette pass
  --nochar      do not spawn the test character
  --force       render even if the script errored
]])
        return
    end

    local world = runtime.createWorld()
    local w = tonumber(opts.w or 960)
    local h = tonumber(opts.h or 540)
    local ss = math.max(1, math.floor(tonumber(opts.ss or 2)))
    local buf = renderer.newBuffer(w * ss, h * ss)

    local _, hudLines
    if cmd == "shot" then
        _, hudLines = cmdShot(world, buf, opts)
    elseif cmd == "render" then
        _, hudLines = cmdRender(world, buf, opts)
    elseif cmd == "probe" then
        cmdProbe(world, opts)
        return
    else
        error("unknown command: " .. cmd)
    end

    local out = opts.out or "studio_out.png"
    local t0 = os.clock()
    -- resolve supersampling first so the HUD stays pixel crisp
    if ss > 1 then buf = renderer.downsample(buf, ss) end
    if hudLines and not opts.nohud then hud(buf, hudLines, opts.title) end
    png.write(out, buf.w, buf.h, buf.px)
    print(string.format("wrote %s (%dx%d, %dx ss) in %.0f ms", out, buf.w, buf.h, ss,
        (os.clock() - t0) * 1000))
end

main(arg or {})
