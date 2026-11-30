-- studio/raster.lua — near-plane clipping + perspective-correct triangle rasterizer.
-- Pure Lua 5.1. Works entirely in camera space so clipping is trivial.

local M = {}

local floor, min, max, sqrt = math.floor, math.min, math.max, math.sqrt
local NEAR = 0.08

-- cam: { pos, look, right, up, focal, w, h }
function M.toCam(cam, p)
    local d = p - cam.pos
    return d:Dot(cam.right), d:Dot(cam.up), d:Dot(cam.look)
end

-- table form of toCam, used by the clipping/clip routines
function M.toCamV(cam, p)
    local x, y, z = M.toCam(cam, p)
    return { x, y, z }
end

-- direction form of toCam: no translation, for axes/basis vectors
function M.toCamDir(cam, d)
    return d:Dot(cam.right), d:Dot(cam.up), d:Dot(cam.look)
end

local function blendAdd(px, idx, r, g, b, a)
    if a <= 0.003 then return end
    local dst = px[idx]
    local dr, dg, db = floor(dst / 65536) % 256, floor(dst / 256) % 256, dst % 256
    local cr = min(255, floor(dr + r * 255 * a + 0.5))
    local cg = min(255, floor(dg + g * 255 * a + 0.5))
    local cb = min(255, floor(db + b * 255 * a + 0.5))
    px[idx] = cr * 65536 + cg * 256 + cb
end
M.blendAdd = blendAdd

local function blend(px, idx, r, g, b, a)
    if a >= 0.999 then
        px[idx] = floor(r * 255 + 0.5) * 65536 + floor(g * 255 + 0.5) * 256 + floor(b * 255 + 0.5)
        return
    end
    if a <= 0.003 then return end
    local dst = px[idx]
    local dr, dg, db = floor(dst / 65536) % 256, floor(dst / 256) % 256, dst % 256
    px[idx] = floor(dr + (floor(r * 255 + 0.5) - dr) * a + 0.5) * 65536
        + floor(dg + (floor(g * 255 + 0.5) - dg) * a + 0.5) * 256
        + floor(db + (floor(b * 255 + 0.5) - db) * a + 0.5)
end
M.blend = blend

-- Sutherland-Hodgman against z >= NEAR in camera space.
-- Returns a polygon (array of {x,y,z}) with 3..5 vertices, or nil.
local function clipNear(poly)
    local out = {}
    local n = #poly
    for i = 1, n do
        local a = poly[i]
        local b = poly[i % n + 1]
        local ain, bin = a[3] >= NEAR, b[3] >= NEAR
        if ain then out[#out + 1] = a end
        if ain ~= bin then
            local t = (NEAR - a[3]) / (b[3] - a[3])
            out[#out + 1] = {
                a[1] + (b[1] - a[1]) * t,
                a[2] + (b[2] - a[2]) * t,
                NEAR,
            }
        end
    end
    if #out < 3 then return nil end
    return out
end

-- Draw a world-space triangle with a flat colour.
function M.triangle(buf, cam, a, b, c, r, g, bl, alpha, opts)
    opts = opts or {}
    local poly = {
        M.toCamV(cam, a),
        M.toCamV(cam, b),
        M.toCamV(cam, c),
    }
    local clipped = clipNear(poly)
    if not clipped then return false end

    local filled = false
    local softEdge = opts.softEdge == true
    local additive = opts.additive == true
    local px, zb, w, h = buf.px, buf.zb, buf.w, buf.h
    local focal, cx, cy = cam.focal, w / 2, h / 2
    -- optional per-vertex alpha (soft plates, radial fades). When absent every
    -- pixel uses the flat `alpha`, which is the cheap path for normal parts.
    local va = opts.va
    local va1, va2, va3 = alpha, alpha, alpha
    if va then va1, va2, va3 = va[1], va[2], va[3] end

    -- project clipped polygon
    local screen = {}
    for i = 1, #clipped do
        local v = clipped[i]
        screen[i] = { cx + v[1] * focal / v[3], cy - v[2] * focal / v[3], v[3] }
    end

    -- fan-triangulate the clipped polygon
    for k = 2, #screen - 1 do
        local p1, p2, p3 = screen[1], screen[k], screen[k + 1]
        local minX = max(0, floor(min(p1[1], min(p2[1], p3[1]))))
        local maxX = min(w - 1, floor(max(p1[1], max(p2[1], p3[1]))))
        local minY = max(0, floor(min(p1[2], min(p2[2], p3[2]))))
        local maxY = min(h - 1, floor(max(p1[2], max(p2[2], p3[2]))))
        local area = (p2[1] - p1[1]) * (p3[2] - p1[2]) - (p3[1] - p1[1]) * (p2[2] - p1[2])
        if minX <= maxX and minY <= maxY and (area > 1e-9 or area < -1e-9) then
            local inv = 1 / area
            local iz1, iz2, iz3 = 1 / p1[3], 1 / p2[3], 1 / p3[3]
            for y = minY, maxY do
                local row = y * w
                local py = y + 0.5
                for x = minX, maxX do
                    local pxc = x + 0.5
                    local w1 = ((p2[1] - pxc) * (p3[2] - py) - (p3[1] - pxc) * (p2[2] - py)) * inv
                    local w2 = ((p3[1] - pxc) * (p1[2] - py) - (p1[1] - pxc) * (p3[2] - py)) * inv
                    local w3 = 1 - w1 - w2
                    if w1 >= -0.001 and w2 >= -0.001 and w3 >= -0.001 then
                        local iz = w1 * iz1 + w2 * iz2 + w3 * iz3
                        if iz > 1e-9 then
                            local z = 1 / iz
                            local idx = row + x
                            -- soft edge for big translucent light sheets (aurora,
                            -- fog walls): fade alpha near the border so they read
                            -- as volumetric glow instead of hard quads
                            local a = alpha
                            if softEdge then
                                local lim = opts.softEdgeWidth or 0.14
                                local e = min(w1, min(w2, w3))
                                if e < lim then
                                    local f = e / lim
                                    a = alpha * f * f * (3 - 2 * f)
                                end
                            end
                            if va then
                                -- vertex alphas already include the flat alpha;
                                -- taking the min dissolves a plate at its rim
                                local vv = w1 * va1 + w2 * va2 + w3 * va3
                                if vv < a then a = vv end
                            end
                            -- transparent surfaces still write depth; otherwise later
                            -- opaque geometry behind them bleeds through (plane fighting)
                            -- relative tolerance so coplanar faces of touching parts
                            -- do not z-fight or punch holes
                            if z <= zb[idx] * 1.0005 + 1e-3 then
                                -- only opaque geometry writes depth; transparent
                                -- surfaces blend over what is behind them
                                if a >= 0.999 then zb[idx] = z end
                                if additive and a < 0.999 then
                                    blendAdd(px, idx, r, g, bl, a)
                                else
                                    blend(px, idx, r, g, bl, a)
                                end
                                filled = true
                            end
                        end
                    end
                end
            end
        end
    end
    if filled then return true end

    -- Only stamp when the triangle really is sub-pixel on screen; stamping big
    -- triangles is what turns dense meshes into wireframes.
    local screenArea = math.abs((screen[2][1] - screen[1][1]) * (screen[#screen][2] - screen[1][2])
        - (screen[#screen][1] - screen[1][1]) * (screen[2][2] - screen[1][2]))
    if opts.stamp == false or screenArea > 3.5 then return false end

    if true then
        local edges = {
            { a, b }, { b, c }, { c, a },
        }
        for _, e in ipairs(edges) do
            local p, q = M.toCamV(cam, e[1]), M.toCamV(cam, e[2])
            if p[3] >= NEAR and q[3] >= NEAR then
                local x1, y1 = cx + p[1] * focal / p[3], cy - p[2] * focal / p[3]
                local x2, y2 = cx + q[1] * focal / q[3], cy - q[2] * focal / q[3]
                local steps = max(2, floor(math.abs(x2 - x1) + math.abs(y2 - y1)) + 1)
                for i = 0, steps do
                    local t = i / steps
                    local sx = x1 + (x2 - x1) * t
                    local sy = y1 + (y2 - y1) * t
                    local xi, yi = floor(sx), floor(sy)
                    if xi >= 0 and xi < w and yi >= 0 and yi < h then
                        local idx = yi * w + xi
                        blend(px, idx, r, g, bl, alpha)
                    end
                end
            end
        end
    end
    return false
end

-- additive soft disc, used for particle emitters / sparks / glow sprites.
-- radius is in world studs, so it shrinks with distance like a real billboard.
function M.sprite(buf, cam, pos, radius, r, g, b, alpha, soft)
    local x, y, z = M.toCam(cam, pos)
    if z < NEAR then return false end
    local focal, w, h = cam.focal, buf.w, buf.h
    local cx, cy = w / 2, h / 2
    local sx = cx + x * focal / z
    local sy = cy - y * focal / z
    local sr = radius * focal / z
    if sr < 0.35 then sr = 0.35 end
    if sr > 400 then sr = 400 end
    local x0, x1 = floor(sx - sr), floor(sx + sr)
    local y0, y1 = floor(sy - sr), floor(sy + sr)
    if x1 < 0 or y1 < 0 or x0 >= w or y0 >= h then return false end
    x0, x1 = max(0, x0), min(w - 1, x1)
    y0, y1 = max(0, y0), min(h - 1, y1)
    local px, zb = buf.px, buf.zb
    local inv = 1 / (sr * sr)
    local fall = soft or 1
    local drawn = false
    for yy = y0, y1 do
        local dy = yy + 0.5 - sy
        local row = yy * w
        for xx = x0, x1 do
            local dx = xx + 0.5 - sx
            local d2 = (dx * dx + dy * dy) * inv
            if d2 <= 1 then
                local idx = row + xx
                if z <= zb[idx] * 1.0005 + 1e-3 then
                    local k = alpha * (1 - d2) ^ fall
                    if k > 0.002 then
                        local dst = px[idx]
                        local dr, dg, db = floor(dst / 65536) % 256, floor(dst / 256) % 256, dst % 256
                        local cr = min(255, floor(dr + r * 255 * k + 0.5))
                        local cg = min(255, floor(dg + g * 255 * k + 0.5))
                        local cb = min(255, floor(db + b * 255 * k + 0.5))
                        px[idx] = cr * 65536 + cg * 256 + cb
                        drawn = true
                    end
                end
            end
        end
    end
    return drawn
end

-- A real studio floor instead of a flat fill: per-pixel radial falloff around a
-- light pool, then a distance fade that dissolves the far floor into whatever
-- is already behind it (the sky gradient). Fading toward a fixed colour leaves
-- a visible bar at the horizon; fading into the backdrop does not.
function M.groundPlane(buf, cam, y, nearC, farC, r0, r1)
    local w, h, px, zb = buf.w, buf.h, buf.px, buf.zb
    local focal, cx, cy = cam.focal, w / 2, h / 2
    local pos, right, up, look = cam.pos, cam.right, cam.up, cam.look
    local nr, ng, nb = floor(nearC / 65536) % 256, floor(nearC / 256) % 256, nearC % 256
    local fr, fg, fb = floor(farC / 65536) % 256, floor(farC / 256) % 256, farC % 256
    r0, r1 = r0 or 12, r1 or 90
    for sy = 0, h - 1 do
        local dyw = -(sy + 0.5 - cy) / focal
        local row = sy * w
        for sx = 0, w - 1 do
            local dxw = (sx + 0.5 - cx) / focal
            local dxx = right.x * dxw + up.x * dyw + look.x
            local dyy = right.y * dxw + up.y * dyw + look.y
            local dzz = right.z * dxw + up.z * dyw + look.z
            if dyy < -1e-4 then
                local t = (y - pos.y) / dyy
                if t > 0 then
                    local wx = pos.x + dxx * t
                    local wz = pos.z + dzz * t
                    local d = sqrt(wx * wx + wz * wz)
                    local f = (d - r0) / (r1 - r0)
                    if f < 0 then f = 0 elseif f > 1 then f = 1 end
                    local e = f * f * (3 - 2 * f)
                    local idx = row + sx
                    if t <= zb[idx] + 0.5 then
                        local r = nr + (fr - nr) * e
                        local g = ng + (fg - ng) * e
                        local b = nb + (fb - nb) * e
                        local hz = f * f * f
                        if hz > 0 then
                            local dst = px[idx]
                            local dr, dg, db = floor(dst / 65536) % 256, floor(dst / 256) % 256, dst % 256
                            r = r + (dr - r) * hz
                            g = g + (dg - g) * hz
                            b = b + (db - b) * hz
                        end
                        px[idx] = floor(r + 0.5) * 65536 + floor(g + 0.5) * 256 + floor(b + 0.5)
                        zb[idx] = t
                    end
                end
            end
        end
    end
end

-- filled, depth-tested world-space ellipse (ground ring / halo / puddle falloff)
-- Every pixel is raycast against the ellipse's own plane, so the disc keeps
-- correct perspective and per-pixel depth. Comparing all pixels against one
-- centre depth instead clipped the near half of the disc wherever the ground in
-- front of the centre was closer, which showed up as a hard horizontal edge.
function M.ellipse(buf, cam, center, ax, az, radius, r, g, b, alpha, soft)
    local w, h, px, zb = buf.w, buf.h, buf.px, buf.zb
    local focal, cx, cy = cam.focal, w / 2, h / 2
    local c0 = M.toCamV(cam, center)
    if c0[3] < NEAR then return false end
    -- ellipse axes are directions, not points: never subtract the eye here
    local ux, uy, uz = M.toCamDir(cam, ax)
    local vx, vy, vz = M.toCamDir(cam, az)
    if radius ~= 1 then
        ux, uy, uz = ux * radius, uy * radius, uz * radius
        vx, vy, vz = vx * radius, vy * radius, vz * radius
    end
    local nx = uy * vz - uz * vy
    local ny = uz * vx - ux * vz
    local nz = ux * vy - uy * vx
    local nl = sqrt(nx * nx + ny * ny + nz * nz)
    if nl < 1e-9 then return false end
    nx, ny, nz = nx / nl, ny / nl, nz / nl
    -- distance from the eye to the disc plane, along the plane normal: every
    -- ray r has r*t on the plane where t = dn / (r . n)
    local dn = nx * c0[1] + ny * c0[2] + nz * c0[3]
    if dn < 0 then -- normal may point either way; make it face the eye
        nx, ny, nz = -nx, -ny, -nz
        dn = -dn
    end
    if dn <= 1e-6 then return false end
    local uu = ux * ux + uy * uy + uz * uz
    local vv = vx * vx + vy * vy + vz * vz
    if uu < 1e-9 or vv < 1e-9 then return false end

    -- screen bounds from the projected outline
    local seg = 32
    local sx0, sy0 = cx + c0[1] * focal / c0[3], cy - c0[2] * focal / c0[3]
    local minX, maxX, minY, maxY = sx0, sx0, sy0, sy0
    local ca, sa
    for i = 1, seg do
        local a = 2 * math.pi * (i - 1) / seg
        ca, sa = math.cos(a), math.sin(a)
        local qx = c0[1] + ux * ca + vx * sa
        local qy = c0[2] + uy * ca + vy * sa
        local qz = c0[3] + uz * ca + vz * sa
        if qz >= NEAR then
            local sxp, syp = cx + qx * focal / qz, cy - qy * focal / qz
            if sxp < minX then minX = sxp end
            if sxp > maxX then maxX = sxp end
            if syp < minY then minY = syp end
            if syp > maxY then maxY = syp end
        end
    end
    local x0, x1 = floor(minX), floor(maxX)
    local y0, y1 = floor(minY), floor(maxY)
    x0, x1 = max(0, x0), min(w - 1, x1)
    y0, y1 = max(0, y0), min(h - 1, y1)
    if x0 > x1 or y0 > y1 then return false end

    local fall = soft or 1.6
    local invf = 1 / focal
    local drawn = false
    for yy = y0, y1 do
        local dirY = (cy - (yy + 0.5)) * invf
        local row = yy * w
        for xx = x0, x1 do
            local dirX = ((xx + 0.5) - cx) * invf
            local denom = nx * dirX + ny * dirY + nz
            if denom > 1e-6 then
                local t = dn / denom
                if t >= NEAR then
                    local idx = row + xx
                    if t <= zb[idx] then
                        -- hit point relative to the disc centre, in its own basis
                        local ox = dirX * t - c0[1]
                        local oy = dirY * t - c0[2]
                        local oz = t - c0[3]
                        local u = (ox * ux + oy * uy + oz * uz) / uu
                        local v = (ox * vx + oy * vy + oz * vz) / vv
                        local d2 = u * u + v * v
                        if d2 <= 1 then
                            local k = alpha * (1 - d2) ^ fall
                            if k > 0.003 then
                                blend(px, idx, r, g, b, k)
                                drawn = true
                            end
                        end
                    end
                end
            end
        end
    end
    return drawn
end

-- depth-tested line segment (used for grid / debug overlays)
function M.line(buf, cam, a, b, r, g, bl, alpha)
    local ca, cb = M.toCamV(cam, a), M.toCamV(cam, b)
    if ca[3] < NEAR and cb[3] < NEAR then return end
    if ca[3] < NEAR then
        local t = (NEAR - ca[3]) / (cb[3] - ca[3])
        ca = { ca[1] + (cb[1] - ca[1]) * t, ca[2] + (cb[2] - ca[2]) * t, NEAR }
    elseif cb[3] < NEAR then
        local t = (NEAR - cb[3]) / (ca[3] - cb[3])
        cb = { cb[1] + (ca[1] - cb[1]) * t, cb[2] + (ca[2] - cb[2]) * t, NEAR }
    end
    local w, h, px, zb = buf.w, buf.h, buf.px, buf.zb
    local focal, cx, cy = cam.focal, w / 2, h / 2
    local x1, y1 = cx + ca[1] * focal / ca[3], cy - ca[2] * focal / ca[3]
    local x2, y2 = cx + cb[1] * focal / cb[3], cy - cb[2] * focal / cb[3]
    local steps = max(2, floor(math.abs(x2 - x1) + math.abs(y2 - y1)) + 1)
    for i = 0, steps do
        local t = i / steps
        local sx = x1 + (x2 - x1) * t
        local sy = y1 + (y2 - y1) * t
        local z = ca[3] + (cb[3] - ca[3]) * t
        local xi, yi = floor(sx), floor(sy)
        if xi >= 0 and xi < w and yi >= 0 and yi < h then
            local idx = yi * w + xi
            if z <= zb[idx] + 0.5 then
                blend(px, idx, r, g, bl, alpha)
            end
        end
    end
end

return M
