-- studio/renderer.lua — software rasterizer for the BENCH studio (pure Lua 5.1).
-- Consumes the runtime scene graph (BaseParts with Size/CFrame/Color/Material/Shape)
-- and produces RGB pixel buffers that studio/png.lua encodes.

local M = {}

local math3d = require("math3d")
local raster = require("raster")
local V3 = math3d.V3
local CFrame = math3d.CFrame
local floor, sqrt, min, max = math.floor, math.sqrt, math.min, math.max

------------------------------------------------------------------
-- tessellation
------------------------------------------------------------------
local function boxTris(part, props)
    local cf = props.CFrame or CFrame.new()
    local s = (props.Size or V3.one) / 2
    local v = {}
    local i = 0
    for _, sx in ipairs({ -1, 1 }) do
        for _, sy in ipairs({ -1, 1 }) do
            for _, sz in ipairs({ -1, 1 }) do
                i = i + 1
                v[i] = cf * V3.new(sx * s.x, sy * s.y, sz * s.z)
            end
        end
    end
    local faces = {
        { 1, 2, 4, 3 }, -- -X
        { 5, 7, 8, 6 }, -- +X
        { 1, 5, 6, 2 }, -- -Y
        { 3, 4, 8, 7 }, -- +Y
        { 1, 3, 7, 5 }, -- -Z
        { 2, 6, 8, 4 }, -- +Z
    }
    local out = {}
    for _, f in ipairs(faces) do
        local a, b, c, d = v[f[1]], v[f[2]], v[f[3]], v[f[4]]
        out[#out + 1] = { a, b, c }
        out[#out + 1] = { a, c, d }
    end
    return out
end

local function ballTris(part, props, lat, lon)
    local cf = props.CFrame or CFrame.new()
    local s = (props.Size or V3.one) / 2
    local grid = {}
    for i = 0, lat do
        local theta = math.pi * i / lat
        local row = {}
        for j = 0, lon do
            local phi = 2 * math.pi * j / lon
            row[j + 1] = cf * V3.new(
                s.x * math.sin(theta) * math.cos(phi),
                s.y * math.cos(theta),
                s.z * math.sin(theta) * math.sin(phi)
            )
        end
        grid[i + 1] = row
    end
    local out = {}
    for i = 1, lat do
        for j = 1, lon do
            local a, b = grid[i][j], grid[i][j + 1]
            local c, d = grid[i + 1][j + 1], grid[i + 1][j]
            out[#out + 1] = { a, b, c }
            out[#out + 1] = { a, c, d }
        end
    end
    return out
end

-- Roblox cylinders run along local X
local function cylinderTris(part, props, segs)
    local cf = props.CFrame or CFrame.new()
    local s = (props.Size or V3.one)
    local hx = s.x / 2
    local ry, rz = s.y / 2, s.z / 2
    local ring = {}
    for i = 0, segs do
        local a = 2 * math.pi * i / segs
        ring[i + 1] = V3.new(0, math.cos(a) * ry, math.sin(a) * rz)
    end
    local out = {}
    for i = 1, segs do
        local a, b = ring[i], ring[i + 1]
        local a1 = cf * (a + V3.new(hx, 0, 0))
        local a2 = cf * (a - V3.new(hx, 0, 0))
        local b1 = cf * (b + V3.new(hx, 0, 0))
        local b2 = cf * (b - V3.new(hx, 0, 0))
        out[#out + 1] = { a1, b1, b2 }
        out[#out + 1] = { a1, b2, a2 }
    end
    local c1 = cf * V3.new(hx, 0, 0)
    local c2 = cf * V3.new(-hx, 0, 0)
    for i = 1, segs do
        local a, b = ring[i], ring[i + 1]
        out[#out + 1] = { c1, cf * b, cf * a }
        out[#out + 1] = { c2, cf * a, cf * b }
    end
    return out
end

local function wedgeTris(part, props)
    local cf = props.CFrame or CFrame.new()
    local s = (props.Size or V3.one) / 2
    local v = {
        cf * V3.new(-s.x, -s.y, -s.z),
        cf * V3.new(s.x, -s.y, -s.z),
        cf * V3.new(s.x, -s.y, s.z),
        cf * V3.new(-s.x, -s.y, s.z),
        cf * V3.new(-s.x, s.y, s.z),
        cf * V3.new(s.x, s.y, s.z),
    }
    return {
        { v[1], v[2], v[3] }, { v[1], v[3], v[4] },
        { v[4], v[3], v[6] }, { v[4], v[6], v[5] },
        { v[1], v[4], v[5] },
        { v[2], v[6], v[3] },
        { v[1], v[5], v[6] }, { v[1], v[6], v[2] },
    }
end

-- A flat, very thin part (puddle, snow patch, decal) is drawn as a soft radial
-- plate: concentric rings whose per-vertex alpha fades out at the rim. Without
-- this the decals render as hard rectangular plates lying on the ground.
local function plateTris(props, rings, nseg)
    local cf = props.CFrame or CFrame.new()
    local s = (props.Size or V3.one) / 2
    rings = rings or 4
    local n = nseg or 24
    -- alpha profile: solid core, smooth dissolve into the ground at the rim
    local function fade(t)
        if t <= 0.35 then return 1 end
        local f = (t - 0.35) / 0.65
        if f >= 1 then return 0 end
        local e = 1 - f
        return e * e * (3 - 2 * e)
    end
    -- deterministic per-angle radius wobble: a puddle is a blob, not a quad,
    -- and the same wobble at every ring keeps the outline coherent
    local name = props.Name or "plate"
    local seed = 0
    for i = 1, #name do seed = seed + name:byte(i) * (i * 7 % 31 + 1) end
    local rim = {}
    for i = 1, n do
        local a = 2 * math.pi * (i - 1) / n
        local w = math.sin(a * 2 + seed * 0.37) * 0.09
            + math.sin(a * 3 - seed * 0.71) * 0.07
            + math.sin(a * 5 + seed * 1.13) * 0.05
        rim[i] = 1 + w
    end
    local grid = {}
    for r = 1, rings do
        local t = r / rings
        local row = {}
        for i = 1, n do
            local a = 2 * math.pi * (i - 1) / n
            local k = t * rim[i]
            row[i] = cf * V3.new(math.cos(a) * s.x * k, 0, math.sin(a) * s.z * k)
        end
        row.t = fade(t)
        grid[r] = row
    end
    local out = {}
    -- centre fan: a single hub vertex avoids the degenerate ring that used to
    -- leave a starburst artifact at the middle of every puddle
    local hub = cf * V3.new(0, 0, 0)
    local first = grid[1]
    for i = 1, n do
        local k = i % n + 1
        out[#out + 1] = { hub, first[k], first[i], alphas = { 1, first.t, first.t } }
    end
    for r = 1, rings - 1 do
        local inner, outer = grid[r], grid[r + 1]
        local ti, to = inner.t, outer.t
        for i = 1, n do
            local k = i % n + 1
            local a, b = inner[i], inner[k]
            local c, d = outer[k], outer[i]
            out[#out + 1] = { a, b, c, alphas = { ti, ti, to } }
            out[#out + 1] = { a, c, d, alphas = { ti, to, to } }
        end
    end
    return out
end

-- A tall translucent sheet (aurora curtain, sky veil): a single quad in the
-- part's local X/Y plane split into a grid, with alpha fading to zero at the
-- rim so the sheet dissolves into the sky instead of showing straight edges.
local function curtainTris(props, rings, cols)
    local cf = props.CFrame or CFrame.new()
    local s = (props.Size or V3.one) / 2
    rings, cols = rings or 3, cols or 40
    local function fade(u, v) -- u,v in -1..1
        local eu, ev = 1 - math.abs(u), 1 - math.abs(v)
        local e = math.min(1, eu * 2.2) * math.min(1, ev * 2.6)
        return e * e * (3 - 2 * e)
    end
    local grid = {}
    for r = 0, rings do
        local v = -1 + 2 * r / rings
        local row = {}
        for c = 0, cols do
            local u = -1 + 2 * c / cols
            row[c] = cf * V3.new(u * s.x, v * s.y, 0)
        end
        row.v = v
        grid[r] = row
    end
    local out = {}
    for r = 0, rings - 1 do
        local a, b = grid[r], grid[r + 1]
        for c = 0, cols - 1 do
            local u0 = -1 + 2 * c / cols
            local u1 = -1 + 2 * (c + 1) / cols
            local t00, t01 = fade(u0, a.v), fade(u1, a.v)
            local t10, t11 = fade(u0, b.v), fade(u1, b.v)
            out[#out + 1] = { a[c], a[c + 1], b[c + 1], alphas = { t00, t01, t11 } }
            out[#out + 1] = { a[c], b[c + 1], b[c], alphas = { t00, t11, t10 } }
        end
    end
    return out
end

local function meshTris(props)
    local tris = props._mesh
    local cf = props.CFrame or CFrame.new()
    local s = props.Size or V3.one
    local out = {}
    for i = 1, #tris do
        local t = tris[i]
        out[i] = {
            cf * (t[1] * s),
            cf * (t[2] * s),
            cf * (t[3] * s),
        }
    end
    return out
end

function M.tessellate(part)
    local ok, raw = pcall(rawget, part, "_props")
    local props = (ok and type(raw) == "table") and raw or part
    if props._tess then return props._tess end
    if props._mesh then
        props._tess = meshTris(props)
        return props._tess
    end

    local shape = props.Shape and props.Shape.Name or "Block"
    local class = props._class or part.ClassName or "Part"
    local size = props.Size or V3.one
    local biggest = max(size.x, max(size.y, size.z))
    local tiny = biggest < 0.5
    local huge = biggest > 24

    local tris
    if class == "WedgePart" then
        tris = wedgeTris(part, props)
    elseif shape == "Ball" then
        local lat = tiny and 8 or (huge and 20 or 12)
        tris = ballTris(part, props, lat, lat * 2)
    elseif shape == "Cylinder" then
        tris = cylinderTris(part, props, tiny and 12 or (huge and 28 or 18))
    elseif size.y <= 0.12 and min(size.x, size.z) >= 1.2 then
        -- very thin + wide: ground decal (puddle, snow patch) or a flat aura
        -- disc lying under the character. Long thin neon ribbons are 0.08 wide
        -- in one axis, so they still fall through to the box path.
        tris = plateTris(props, 4)
    elseif biggest > 40 and size.y <= 1.5 and min(size.x, size.z) >= 1.2 then
        -- huge, thin, horizontal neon sheet (aurora band, sky veil). It reads as
        -- a coloured glow cloud, so dissolve the rim in the X/Z plane; a finer
        -- rim fan keeps the falloff smooth at this size.
        tris = plateTris(props, 5, 48)
    elseif biggest > 40 and size.y > 1.5 and min(size.x, size.z) >= 1.2 then
        -- huge upright curtain: a sheet standing in the sky, not a box.
        tris = curtainTris(props, 3, 40)
    else
        tris = boxTris(part, props)
    end
    props._tess = tris
    return tris
end

------------------------------------------------------------------
-- camera
------------------------------------------------------------------
function M.camera(world, width, height)
    local props = rawget(world.camera, "_props")
    local cf = props.CFrame
    local fov = math.rad(props.FieldOfView or 60)
    return {
        pos = cf.Position,
        look = cf.LookVector,
        right = cf.RightVector,
        up = cf.UpVector,
        focal = (height / 2) / math.tan(fov / 2),
        w = width,
        h = height,
        cf = cf,
        fovDeg = props.FieldOfView or 60,
    }
end

------------------------------------------------------------------
-- shading
------------------------------------------------------------------
local LIGHT = V3.new(-0.42, 0.80, 0.43).Unit

local function shade(color, n, material)
    local c = color or { R = 1, G = 1, B = 1 }
    local d = n:Dot(LIGHT)
    local wrap = material == "SmoothPlastic" and 0.18 or 0.08
    local lambert = max(0, (d + wrap) / (1 + wrap))
    local rim = 1 - max(0, n:Dot(V3.new(0, 0.35, -1).Unit))
    local amb = 0.40
    local lit = amb + (1 - amb) * lambert
    return min(1, c.R * lit + rim * 0.05),
        min(1, c.G * lit + rim * 0.06),
        min(1, c.B * lit + rim * 0.08)
end

------------------------------------------------------------------
-- buffer
------------------------------------------------------------------
local Buffer = {}
Buffer.__index = Buffer

function M.newBuffer(w, h)
    local px, zb = {}, {}
    local total = w * h
    for i = 0, total - 1 do
        px[i] = 0
        zb[i] = 1e30
    end
    return setmetatable({ w = w, h = h, px = px, zb = zb }, Buffer)
end

function Buffer:clear(c)
    local px, zb = self.px, self.zb
    local total = self.w * self.h
    for i = 0, total - 1 do
        px[i] = c
        zb[i] = 1e30
    end
end

function Buffer:gradient(top, bottom)
    local px, w, h = self.px, self.w, self.h
    local tr, tg, tb = floor(top / 65536) % 256, floor(top / 256) % 256, top % 256
    local br, bg, bb = floor(bottom / 65536) % 256, floor(bottom / 256) % 256, bottom % 256
    for y = 0, h - 1 do
        local t = y / max(1, h - 1)
        -- ease the gradient so the horizon line reads
        local e = t * t * (3 - 2 * t)
        local r = floor(tr + (br - tr) * e + 0.5)
        local g = floor(tg + (bg - tg) * e + 0.5)
        local b = floor(tb + (bb - tb) * e + 0.5)
        local c = r * 65536 + g * 256 + b
        local base = y * w
        for x = 1, w do px[base + x] = c end
    end
end

------------------------------------------------------------------
-- drawing
------------------------------------------------------------------
function M.drawPart(buf, cam, part, opts)
    opts = opts or {}
    local ok, raw = pcall(rawget, part, "_props")
    local props = (ok and type(raw) == "table") and raw or part
    local color = props.Color or { R = 0.6, G = 0.6, B = 0.65 }
    local transparency = props.Transparency or 0
    local material = props.Material and props.Material.Name or "Plastic"
    local tris = M.tessellate(part)
    local alpha = 1 - transparency
    if alpha <= 0.01 then return 0 end
    local unlit = material == "Neon" or material == "ForceField"
    -- A tiny neon ball is a spark, not a mesh: at 2-4 screen pixels its 8x16
    -- facets collapse into an axis-aligned square. Draw a soft round glow.
    if unlit and (props.Shape and props.Shape.Name) == "Ball"
        and (props.Size and props.Size.x or 0) <= 1.2 and alpha > 0.2 then
        local c = props.CFrame.Position
        raster.sprite(buf, cam, c, (props.Size.x or 1) * 0.62,
            min(1, color.R * 1.05 + 0.08), min(1, color.G * 1.05 + 0.08),
            min(1, color.B * 1.05 + 0.08), alpha * 0.85, 1.4)
        return 1
    end
    local doubleSided = (transparency > 0.01) or (props._doubleSided == true)
    -- huge translucent neon sheets act as volumetric light, so soften their edges
    local biggest = math.max(props.Size and props.Size.x or 0,
        math.max(props.Size and props.Size.y or 0, props.Size and props.Size.z or 0))
    local smallest = math.min(props.Size and props.Size.x or 1e9,
        math.min(props.Size and props.Size.y or 1e9, props.Size and props.Size.z or 1e9))
    -- A flat, faint neon disc (aura ground glow, halo pool) is a light pool, not
    -- a solid cylinder: drawing its caps produces a hard-edged coloured plate.
    -- Render it as a radial falloff instead.
    if unlit and smallest <= 0.45 and biggest >= 4
        and (props.Shape and props.Shape.Name) == "Cylinder" then
        local cf = props.CFrame or CFrame.new()
        local ax, az
        if props.Size.x <= smallest then
            ax, az = cf.UpVector * (props.Size.y / 2), cf.LookVector * (props.Size.z / 2)
        elseif props.Size.y <= smallest then
            ax, az = cf.RightVector * (props.Size.x / 2), cf.LookVector * (props.Size.z / 2)
        else
            ax, az = cf.RightVector * (props.Size.x / 2), cf.UpVector * (props.Size.y / 2)
        end
        -- the aura authors its pool slightly under y=0 so a real baseplate hides
        -- it; in this open scene it has to sit on top of the floor instead
        local cpos = cf.Position
        if cpos.y < 0.02 then cpos = V3.new(cpos.x, 0.02, cpos.z) end
        -- an opaque disc (sky planet core) needs a firm middle and a fast rim
        -- falloff; a faint one (aura pool) needs the opposite
        local fall, discA = 2.1, alpha * 0.55
        if alpha > 0.85 then fall, discA = 0.75, alpha * 0.99 end
        raster.ellipse(buf, cam, cpos, ax, az, 1,
            min(1, color.R * 1.15 + 0.06), min(1, color.G * 1.15 + 0.06),
            min(1, color.B * 1.15 + 0.06), discA, fall)
        return 1
    end
    -- per-triangle edge fade is only meaningful on big single quads. On a
    -- tessellated plate the triangles are small, so fading every triangle's
    -- border would paint the whole mesh grid back into the sheet.
    local tessellated = tris[1] and tris[1].alphas ~= nil
    -- A huge faint ball is a distant glowing body, not a mesh we can see the
    -- inside of. Tessellated as triangles it shows its own wireframe seams
    -- (every shared edge blends twice), so draw it as a smooth billboard disc.
    if (props.Shape and props.Shape.Name) == "Ball" and biggest > 20 and alpha < 0.35 then
        local rad = biggest * 0.5
        raster.ellipse(buf, cam, props.CFrame.Position, cam.right, cam.up, rad,
            min(1, color.R * 1.05 + 0.04), min(1, color.G * 1.05 + 0.04),
            min(1, color.B * 1.05 + 0.06), alpha * 0.85, 1.5)
        return 1
    end
    local softEdge = unlit and transparency > 0.25 and biggest > 25 and not tessellated
    -- rain streaks / light shafts: long thin neon parts should read as glowing
    -- streaks, not as hard white rectangles
    local minDim = math.min(props.Size and props.Size.x or 0,
        math.min(props.Size and props.Size.y or 0, props.Size and props.Size.z or 0))
    local aspect = (minDim > 0) and (biggest / minDim) or 0
    -- A tiny neon block (rune tick mark) at this size only shows one lit face,
    -- which reads as a floating white card; it is a short streak, not a box.
    local tick = unlit and biggest <= 1.6 and aspect >= 2.6
    local streak = unlit and aspect >= 5 and biggest <= 12
    if streak or tick then
        -- A rain shaft / light beam is a glowing line, not a box. Its triangles
        -- are sub-pixel at any real distance, so the box path falls through to
        -- the wireframe stamp and the streak turns into a floating barcode.
        local cf = props.CFrame or CFrame.new()
        local size = props.Size
        local axis, len
        if size.z >= size.x and size.z >= size.y then
            axis, len = cf.LookVector, size.z
        elseif size.x >= size.y then
            axis, len = cf.RightVector, size.x
        else
            axis, len = cf.UpVector, size.y
        end
        local half = axis * (len * 0.5)
        local sr = min(1, color.R * 1.06 + 0.10)
        local sg = min(1, color.G * 1.06 + 0.10)
        local sb = min(1, color.B * 1.06 + 0.10)
        raster.line(buf, cam, cf.Position - half, cf.Position + half, sr, sg, sb, alpha * 0.85)
        -- a faint halo gives the line some thickness without turning it into
        -- a blob when the source part is a tiny rune tick
        local glow = tick and (minDim * 1.4 + 0.06) or (minDim * 3.2 + 0.28)
        raster.sprite(buf, cam, cf.Position, glow, sr, sg, sb,
            alpha * (tick and 0.16 or 0.30), 1.6)
        return 1
    end
    local drawn = 0

    -- A puddle is not a milky plate: at mid transparency you mostly see the dark
    -- ground through it and only the grazing far edge mirrors the sky. Roblox
    -- Glass gets a fresnel-ish response here so the wet-gloss decals sit on the
    -- floor instead of floating above it.
    local glassy = material == "Glass" and transparency > 0.3
    local isPlate = tessellated

    for i = 1, #tris do
        local tri = tris[i]
        local n = (tri[2] - tri[1]):Cross(tri[3] - tri[1]).Unit
        local facing = n:Dot(cam.pos - tri[1]) > 0
        if facing or doubleSided then
            local r, g, b
            if unlit then
                r = min(1, color.R * 1.06 + 0.10)
                g = min(1, color.G * 1.06 + 0.10)
                b = min(1, color.B * 1.06 + 0.10)
            elseif material == "Snow" or material == "Ice" then
                -- snow scatters light: near-white with only a faint cool shadow
                -- tint, otherwise it reads as a blue plate on a dark floor
                r, g, b = 0.97, 0.98, 1.0
            elseif material == "Glass" then
                -- a puddle is the floor plus a sheen, never an opaque sheet
                r, g, b = color.R * 0.55, color.G * 0.60, color.B * 0.72
            else
                r, g, b = shade(color, facing and n or (n * -1), material)
            end
            local partAlpha = alpha
            if unlit and isPlate and biggest > 40 then
                -- A translucent neon sheet (aurora veil, sky ribbon) is light,
                -- not surface. Stacking many overlapping ribbons at full alpha
                -- builds up to a solid white plank, so scale each one down and
                -- let the edges dissolve.
                partAlpha = alpha * (0.30 + 0.55 * math.min(1, alpha))
            end
            if glassy and isPlate then
                local cosv = math.abs(n:Dot((cam.pos - tri[1]).Unit))
                if cosv > 1 then cosv = 1 end
                local fres = 1 - cosv
                fres = fres * fres
                -- puddles barely tint what is under them; only the grazing rim
                -- picks up sky sheen (capped so a near puddle cannot turn into
                -- a solid blue slab)
                local k = 0.12 + 0.78 * fres
                if k > 0.5 then k = 0.5 end
                partAlpha = alpha * k
                local dk = 0.30 + 0.70 * fres
                r, g, b = r * dk * 0.75 + 0.06 * fres, g * dk * 0.75 + 0.08 * fres, b * dk * 0.6 + 0.16 * fres
            end
            -- decal plates carry per-vertex fade factors in 0..1; multiply into
            -- the part alpha so the rim dissolves into the ground
            local va
            if tri.alphas then
                va = { partAlpha * tri.alphas[1], partAlpha * tri.alphas[2], partAlpha * tri.alphas[3] }
            end
            raster.triangle(buf, cam, tri[1], tri[2], tri[3], r, g, b, partAlpha,
                -- only the faintest neon (glow shells, light shafts) is additive;
                -- solid neon parts stay alpha-blended or they blow out to white
                { stamp = opts.stamp, softEdge = softEdge, va = va,
                  softEdgeWidth = streak and 0.42 or nil,
                  additive = unlit and transparency > 0.6 })
            drawn = drawn + 1
        end
    end
    return drawn
end

------------------------------------------------------------------
-- particle emitters
------------------------------------------------------------------
-- The runtime cannot simulate Roblox's particle system, but the FX scripts
-- still declare emitters. Render them as animated additive sprites so a shot
-- shows the same visual weight the emitters add in game.
local function hashf(n, seed)
    local x = math.sin(n * 12.9898 + seed * 78.233) * 43758.5453
    return x - floor(x)
end

local function seqAt(seq, t, default)
    if type(seq) ~= "table" then return default end
    -- a bare Color3 (no sequence wrapper) is already the answer
    if seq.R ~= nil and seq.G ~= nil and seq.B ~= nil and not seq.keypoints and not seq.from then
        return seq
    end
    if seq.keypoints then
        local kps = seq.keypoints
        if #kps == 0 then return default end
        for i = 2, #kps do
            if t <= kps[i].Time then
                local a, b = kps[i - 1], kps[i]
                local span = b.Time - a.Time
                local f = span > 1e-6 and (t - a.Time) / span or 0
                if type(a.Value) == "table" then
                    return a.Value:Lerp(b.Value, f)
                end
                return a.Value + (b.Value - a.Value) * f
            end
        end
        return kps[#kps].Value
    end
    if type(seq.from) == "table" then
        return seq.from:Lerp(seq.to, t)
    end
    return (seq.from or 0) + ((seq.to or seq.from or 0) - (seq.from or 0)) * t
end

function M.drawEmitter(buf, cam, emitter, time)
    local props = rawget(emitter, "_props")
    if props.Enabled == false then return 0 end
    local parent = rawget(emitter, "_parent")
    if not parent then return 0 end
    local pprops = rawget(parent, "_props")
    if not pprops or not pprops.CFrame then return 0 end
    local base = pprops.CFrame.Position
    local psize = pprops.Size or V3.one
    local spread = math.max(psize.x, math.max(psize.y, psize.z)) * 0.5
    if spread < 0.05 then spread = 0.05 end

    local rate = props.Rate or 20
    local lifetime = props.Lifetime
    local life = 1
    if type(lifetime) == "table" then life = (lifetime.Min + lifetime.Max) * 0.5 end
    if life <= 0.01 then life = 1 end
    local count = floor(rate * life)
    if count < 1 then count = 1 end
    if count > 90 then count = 90 end

    local size = props.Size
    local speed = props.Speed
    local spd = 1
    if type(speed) == "table" then spd = (speed.Min + speed.Max) * 0.5 end

    local seed = 0
    for i = 1, #emitter.Name do seed = seed + emitter.Name:byte(i) * i end

    local drawn = 0
    for i = 1, count do
        local phase = hashf(i, seed)
        local age = ((time / life) + phase) % 1
        local ang = phase * 6.28318 + time * 0.6
        local rad = spread * (0.35 + hashf(i, seed + 1) * 1.1) * (1 + age * 1.6)
        local rise = (hashf(i, seed + 2) - 0.4) * spread + age * spd * life * 0.9
        local pos = V3.new(
            base.x + math.cos(ang) * rad,
            base.y + rise,
            base.z + math.sin(ang) * rad
        )
        local col = seqAt(props.Color, age, { R = 1, G = 1, B = 1 })
        if type(col) ~= "table" or col.R == nil then col = { R = 1, G = 1, B = 1 } end
        local tr = seqAt(props.Transparency, age, 0.4)
        if type(tr) ~= "number" then tr = 0.4 end
        local sz = seqAt(size, age, 0.4)
        if type(sz) ~= "number" then sz = 0.4 end
        local alpha = (1 - tr) * (1 - age * 0.7) * (props.LightEmission or 0.5)
        if alpha > 0.01 then
            if raster.sprite(buf, cam, pos, math.max(sz, 0.12) * 0.5, col.R, col.G, col.B, alpha, 1.7) then
                drawn = drawn + 1
            end
        end
    end
    return drawn
end

function M.drawEmitters(buf, cam, instances, time)
    local total = 0
    for _, inst in ipairs(instances) do
        local cls = rawget(inst, "_class")
        if cls == "ParticleEmitter" or cls == "Sparkles" then
            total = total + M.drawEmitter(buf, cam, inst, time)
        end
    end
    return total
end

-- radial-faded grid: segments dissolve toward the horizon instead of ending
-- on a hard square edge
function M.drawGrid(buf, cam, extent, spacing, color, alpha)
    extent = extent or 60
    spacing = spacing or 4
    local r, g, b = color.R, color.G, color.B
    local base = alpha or 0.28
    local y = 0.012
    local steps = 10
    local function seg(x1, z1, x2, z2)
        for i = 1, steps do
            local t0, t1 = (i - 1) / steps, i / steps
            local ax, az = x1 + (x2 - x1) * t0, z1 + (z2 - z1) * t0
            local bx, bz = x1 + (x2 - x1) * t1, z1 + (z2 - z1) * t1
            local mx, mz = (ax + bx) / 2, (az + bz) / 2
            local d = sqrt(mx * mx + mz * mz) / extent
            if d < 1 then
                local f = 1 - d
                raster.line(buf, cam, V3.new(ax, y, az), V3.new(bx, y, bz),
                    r, g, b, base * f * f)
            end
        end
    end
    for x = -extent, extent, spacing do
        seg(x, -extent, x, extent)
        seg(-extent, x, extent, x)
    end
end

function M.drawLine(buf, cam, a, b, r, g, bl, alpha)
    raster.line(buf, cam, a, b, r, g, bl, alpha)
end

function M.groundPlane(buf, cam, y, nearC, farC, r0, r1)
    raster.groundPlane(buf, cam, y, nearC, farC, r0, r1)
end

function M.project(cam, p)
    local x, y, z = raster.toCam(cam, p)
    if z <= 0.08 then return nil end
    return cam.w / 2 + (x * cam.focal) / z, cam.h / 2 - (y * cam.focal) / z, z
end

------------------------------------------------------------------
-- post-process
------------------------------------------------------------------
-- separable box blur on the bright pass, then additive glow
function M.bloom(buf, strength, threshold)
    strength = strength or 0.35
    threshold = threshold or 190
    local w, h, px = buf.w, buf.h, buf.px
    local bright = {}
    local any = false
    for i = 0, w * h - 1 do
        local c = px[i]
        local r, g, b = floor(c / 65536) % 256, floor(c / 256) % 256, c % 256
        local lum = (r * 0.3 + g * 0.59 + b * 0.11)
        if lum > threshold then
            local k = (lum - threshold) / (255 - threshold)
            bright[i] = { r * k, g * k, b * k }
            any = true
        else
            bright[i] = false
        end
    end
    if not any then return end

    local tmp = {}
    local rad = 3
    for y = 0, h - 1 do
        local row = y * w
        for x = 0, w - 1 do
            local ar, ag, ab, n = 0, 0, 0, 0
            local x0, x1 = max(0, x - rad), min(w - 1, x + rad)
            for xx = x0, x1 do
                local v = bright[row + xx]
                if v then
                    ar, ag, ab = ar + v[1], ag + v[2], ab + v[3]
                    n = n + 1
                end
            end
            if n > 0 then tmp[row + x] = { ar / n, ag / n, ab / n } else tmp[row + x] = false end
        end
    end
    for y = 0, h - 1 do
        local row = y * w
        for x = 0, w - 1 do
            local ar, ag, ab, n = 0, 0, 0, 0
            local y0, y1 = max(0, y - rad), min(h - 1, y + rad)
            for yy = y0, y1 do
                local v = tmp[yy * w + x]
                if v then
                    ar, ag, ab = ar + v[1], ag + v[2], ab + v[3]
                    n = n + 1
                end
            end
            if n > 0 then
                local idx = row + x
                local c = px[idx]
                local r, g, b = floor(c / 65536) % 256, floor(c / 256) % 256, c % 256
                local k = strength / n
                r = min(255, floor(r + ar * k + 0.5))
                g = min(255, floor(g + ag * k + 0.5))
                b = min(255, floor(b + ab * k + 0.5))
                px[idx] = r * 65536 + g * 256 + b
            end
        end
    end
end

function M.vignette(buf, amount)
    amount = amount or 0.35
    local w, h, px = buf.w, buf.h, buf.px
    local cx, cy = w / 2, h / 2
    local maxD = sqrt(cx * cx + cy * cy)
    for y = 0, h - 1 do
        local dy = y + 0.5 - cy
        for x = 0, w - 1 do
            local dx = x + 0.5 - cx
            local d = sqrt(dx * dx + dy * dy) / maxD
            local k = 1 - amount * d * d
            local idx = y * w + x
            local c = px[idx]
            px[idx] = floor((floor(c / 65536) % 256) * k) * 65536
                + floor((floor(c / 256) % 256) * k) * 256
                + floor((c % 256) * k)
        end
    end
end

-- box-filter downsample (supersampling resolve)
function M.downsample(src, factor)
    local w, h = math.floor(src.w / factor), math.floor(src.h / factor)
    local out = M.newBuffer(w, h)
    local n = factor * factor
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            local r, g, b = 0, 0, 0
            for sy = 0, factor - 1 do
                local srow = (y * factor + sy) * src.w
                for sx = 0, factor - 1 do
                    local c = src.px[srow + x * factor + sx]
                    r = r + floor(c / 65536) % 256
                    g = g + floor(c / 256) % 256
                    b = b + c % 256
                end
            end
            out.px[y * w + x] = floor(r / n + 0.5) * 65536
                + floor(g / n + 0.5) * 256
                + floor(b / n + 0.5)
        end
    end
    return out
end

function M.overlay(dst, src, alpha)
    alpha = alpha or 1
    for i = 0, dst.w * dst.h - 1 do
        local s = src.px[i]
        if s ~= 0 then
            local d = dst.px[i]
            local sr, sg, sb = floor(s / 65536) % 256, floor(s / 256) % 256, s % 256
            local dr, dg, db = floor(d / 65536) % 256, floor(d / 256) % 256, d % 256
            dst.px[i] = floor(dr + (sr - dr) * alpha) * 65536
                + floor(dg + (sg - dg) * alpha) * 256
                + floor(db + (sb - db) * alpha)
        end
    end
end

M._project = M.project

return M
