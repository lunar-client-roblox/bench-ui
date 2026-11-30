-- studio/mesh.lua — procedural meshes + Wavefront OBJ import.
-- Meshes are triangle soups in LOCAL space attached to a part; the renderer
-- transforms them by the part CFrame, so PivotTo/moving parts keeps working.
-- Pure Lua 5.1.

local M = {}

local math3d = require("math3d")
local runtime = require("runtime")
local V3 = math3d.V3
local CFrame = math3d.CFrame
local Color3 = math3d.Color3

------------------------------------------------------------------
-- part factory
------------------------------------------------------------------
-- opts: { size=Vector3, cframe=CFrame, color=Color3, material=Enum.Material,
--         transparency=0..1, name=string, parent=Instance, doubleSided=bool }
function M.part(world, tris, opts)
    opts = opts or {}
    local inst = runtime.new("MeshPart", {
        Name = opts.name or "Mesh",
        Size = opts.size or V3.one,
        CFrame = opts.cframe or CFrame.new(),
        Color = opts.color or Color3.fromRGB(200, 200, 210),
        Material = opts.material or runtime.Enum.Material.SmoothPlastic,
        Transparency = opts.transparency or 0,
        Anchored = true,
        CanCollide = false,
        CanQuery = false,
        CanTouch = false,
        CastShadow = false,
    }, opts.parent or world.workspace)
    local props = rawget(inst, "_props")
    props._mesh = tris
    props._doubleSided = opts.doubleSided or false
    props._tess = nil
    return inst
end

------------------------------------------------------------------
-- primitives (all unit-ish, centred on origin, radius 0.5)
------------------------------------------------------------------
function M.sphere(lat, lon)
    lat = lat or 16
    lon = lon or 24
    local grid = {}
    for i = 0, lat do
        local theta = math.pi * i / lat
        local row = {}
        for j = 0, lon do
            local phi = 2 * math.pi * j / lon
            row[j + 1] = V3.new(
                0.5 * math.sin(theta) * math.cos(phi),
                0.5 * math.cos(theta),
                0.5 * math.sin(theta) * math.sin(phi)
            )
        end
        grid[i + 1] = row
    end
    local tris = {}
    for i = 1, lat do
        for j = 1, lon do
            local a, b = grid[i][j], grid[i][j + 1]
            local c, d = grid[i + 1][j + 1], grid[i + 1][j]
            tris[#tris + 1] = { a, b, c }
            tris[#tris + 1] = { a, c, d }
        end
    end
    return tris
end

function M.cylinder(segs, capped)
    segs = segs or 20
    local tris = {}
    local ring = {}
    for i = 0, segs do
        local a = 2 * math.pi * i / segs
        ring[i + 1] = { math.cos(a) * 0.5, math.sin(a) * 0.5 }
    end
    for i = 1, segs do
        local a, b = ring[i], ring[i + 1]
        local a1, a2 = V3.new(a[1], -0.5, a[2]), V3.new(a[1], 0.5, a[2])
        local b1, b2 = V3.new(b[1], -0.5, b[2]), V3.new(b[1], 0.5, b[2])
        tris[#tris + 1] = { a1, b1, b2 }
        tris[#tris + 1] = { a1, b2, a2 }
        if capped ~= false then
            local top, bottom = V3.new(0, 0.5, 0), V3.new(0, -0.5, 0)
            tris[#tris + 1] = { top, a2, b2 }
            tris[#tris + 1] = { bottom, b1, a1 }
        end
    end
    return tris
end

function M.cone(segs)
    segs = segs or 20
    local tris = {}
    local apex = V3.new(0, 0.5, 0)
    local base = V3.new(0, -0.5, 0)
    local ring = {}
    for i = 0, segs do
        local a = 2 * math.pi * i / segs
        ring[i + 1] = V3.new(math.cos(a) * 0.5, -0.5, math.sin(a) * 0.5)
    end
    for i = 1, segs do
        local a, b = ring[i], ring[i + 1]
        tris[#tris + 1] = { apex, b, a }
        tris[#tris + 1] = { base, a, b }
    end
    return tris
end

function M.torus(majorSegs, minorSegs, minorRadius)
    majorSegs = majorSegs or 32
    minorSegs = minorSegs or 12
    minorRadius = minorRadius or 0.18
    local grid = {}
    for i = 0, majorSegs do
        local u = 2 * math.pi * i / majorSegs
        local row = {}
        for j = 0, minorSegs do
            local v = 2 * math.pi * j / minorSegs
            local r = 0.5 + minorRadius * math.cos(v)
            row[j + 1] = V3.new(
                r * math.cos(u),
                minorRadius * math.sin(v),
                r * math.sin(u)
            )
        end
        grid[i + 1] = row
    end
    local tris = {}
    for i = 1, majorSegs do
        for j = 1, minorSegs do
            local a, b = grid[i][j], grid[i][j + 1]
            local c, d = grid[i + 1][j + 1], grid[i + 1][j]
            tris[#tris + 1] = { a, b, c }
            tris[#tris + 1] = { a, c, d }
        end
    end
    return tris
end

function M.capsule(rings, segs)
    rings = rings or 8
    segs = segs or 16
    local pts = {}
    local idx = 0
    for i = 0, rings do
        local t = i / rings
        local y = -0.35 + 0.7 * t
        local r = (t < 0.25 or t > 0.75)
            and 0.5 * math.sqrt(math.max(0, 1 - ((math.abs(t - 0.5) - 0.25) / 0.25) ^ 2))
            or 0.5
        local row = {}
        for j = 0, segs do
            local a = 2 * math.pi * j / segs
            row[j + 1] = V3.new(math.cos(a) * r, math.max(-0.5, math.min(0.5, y)), math.sin(a) * r)
        end
        pts[i + 1] = row
    end
    local tris = {}
    for i = 1, rings do
        for j = 1, segs do
            local a, b = pts[i][j], pts[i][j + 1]
            local c, d = pts[i + 1][j + 1], pts[i + 1][j]
            tris[#tris + 1] = { a, b, c }
            tris[#tris + 1] = { a, c, d }
        end
    end
    return tris
end

function M.box()
    local v = {}
    for _, sx in ipairs({ -0.5, 0.5 }) do
        for _, sy in ipairs({ -0.5, 0.5 }) do
            for _, sz in ipairs({ -0.5, 0.5 }) do
                v[#v + 1] = V3.new(sx, sy, sz)
            end
        end
    end
    local faces = {
        { 1, 2, 4, 3 }, { 5, 7, 8, 6 }, { 1, 5, 6, 2 },
        { 3, 4, 8, 7 }, { 1, 3, 7, 5 }, { 2, 6, 8, 4 },
    }
    local tris = {}
    for _, f in ipairs(faces) do
        local a, b, c, d = v[f[1]], v[f[2]], v[f[3]], v[f[4]]
        tris[#tris + 1] = { a, b, c }
        tris[#tris + 1] = { a, c, d }
    end
    return tris
end

function M.plane(subdiv)
    subdiv = subdiv or 1
    local tris = {}
    for i = 0, subdiv - 1 do
        for j = 0, subdiv - 1 do
            local x0, x1 = i / subdiv - 0.5, (i + 1) / subdiv - 0.5
            local z0, z1 = j / subdiv - 0.5, (j + 1) / subdiv - 0.5
            local a = V3.new(x0, 0, z0)
            local b = V3.new(x1, 0, z0)
            local c = V3.new(x1, 0, z1)
            local d = V3.new(x0, 0, z1)
            tris[#tris + 1] = { a, b, c }
            tris[#tris + 1] = { a, c, d }
        end
    end
    return tris
end

------------------------------------------------------------------
-- a "premium" prop to prove the mesh pipeline: a stylised sword
------------------------------------------------------------------
function M.sword()
    local tris = {}
    local function push(src, cf, scale)
        for _, tri in ipairs(src) do
            local a = cf * (tri[1] * scale)
            local b = cf * (tri[2] * scale)
            local c = cf * (tri[3] * scale)
            tris[#tris + 1] = { a, b, c }
        end
    end
    -- blade: tapered box
    local bladeCf = CFrame.new(0, 1.1, 0)
    push(M.box(), bladeCf, V3.new(0.14, 1.9, 0.045))
    -- tip
    push(M.cone(10), CFrame.new(0, 2.2, 0), V3.new(0.14, 0.35, 0.045))
    -- guard
    push(M.box(), CFrame.new(0, 0.12, 0), V3.new(0.62, 0.10, 0.14))
    -- grip
    push(M.cylinder(10, true), CFrame.Angles(0, 0, 0), V3.new(0.10, 0.42, 0.10))
    -- pommel
    push(M.sphere(8, 12), CFrame.new(0, -0.34, 0), V3.new(0.17, 0.17, 0.17))
    return tris
end

------------------------------------------------------------------
-- Wavefront OBJ
------------------------------------------------------------------
-- Loads vertices/faces (v, f). Supports "v", "f a b c", "f a/b/c ...", negative
-- indices, and quads. Normals/UVs are ignored (flat-shaded renderer).
function M.loadObj(path, opts)
    opts = opts or {}
    local f = io.open(path, "r")
    if not f then return nil, "cannot open " .. tostring(path) end
    local verts = {}
    local tris = {}
    for line in f:lines() do
        local kind, rest = line:match("^%s*(%a+)%s*(.*)$")
        if kind == "v" then
            local x, y, z = rest:match("([%-%d%.eE]+)%s+([-%d%.eE]+)%s+([-%d%.eE]+)")
            if x then verts[#verts + 1] = V3.new(tonumber(x), tonumber(y), tonumber(z)) end
        elseif kind == "f" then
            local idx = {}
            for token in rest:gmatch("%S+") do
                local i = tonumber(token:match("^(%-?%d+)"))
                if i then
                    if i < 0 then i = #verts + i + 1 end
                    idx[#idx + 1] = i
                end
            end
            for k = 2, #idx - 1 do
                local a, b, c = verts[idx[1]], verts[idx[k]], verts[idx[k + 1]]
                if a and b and c then tris[#tris + 1] = { a, b, c } end
            end
        end
    end
    f:close()
    if #tris == 0 then return nil, "no faces in " .. tostring(path) end

    -- normalise to a unit cube so callers can size it freely
    local minV, maxV = verts[1], verts[1]
    for _, v in ipairs(verts) do
        minV = V3.new(math.min(minV.x, v.x), math.min(minV.y, v.y), math.min(minV.z, v.z))
        maxV = V3.new(math.max(maxV.x, v.x), math.max(maxV.y, v.y), math.max(maxV.z, v.z))
    end
    local center = (minV + maxV) / 2
    local extent = maxV - minV
    local scale = 1 / math.max(extent.x, math.max(extent.y, extent.z))
    for _, tri in ipairs(tris) do
        for i = 1, 3 do
            tri[i] = (tri[i] - center) * scale
        end
    end
    return tris, nil, #verts
end

return M
