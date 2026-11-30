-- studio/math3d.lua — Vector3 / CFrame / Color3 for the BENCH mini 3D studio
-- Pure Lua 5.1, no dependencies.

local M = {}

------------------------------------------------------------------
-- Vector3
------------------------------------------------------------------
local V3 = {}
local V3mt = {}

V3mt.__index = function(t, k)
    if k == "X" then return t.x end
    if k == "Y" then return t.y end
    if k == "Z" then return t.z end
    if k == "Magnitude" then
        return math.sqrt(t.x * t.x + t.y * t.y + t.z * t.z)
    end
    if k == "Unit" then
        local m = math.sqrt(t.x * t.x + t.y * t.y + t.z * t.z)
        if m < 1e-12 then return M.V3.new(0, 0, 0) end
        return M.V3.new(t.x / m, t.y / m, t.z / m)
    end
    return V3[k]
end
V3mt.__add = function(a, b) return M.V3.new(a.x + b.x, a.y + b.y, a.z + b.z) end
V3mt.__sub = function(a, b) return M.V3.new(a.x - b.x, a.y - b.y, a.z - b.z) end
V3mt.__mul = function(a, b)
    if type(b) == "number" then return M.V3.new(a.x * b, a.y * b, a.z * b) end
    if type(a) == "number" then return M.V3.new(a * b.x, a * b.y, a * b.z) end
    return M.V3.new(a.x * b.x, a.y * b.y, a.z * b.z)
end
V3mt.__div = function(a, b)
    if type(b) == "number" then return M.V3.new(a.x / b, a.y / b, a.z / b) end
    return M.V3.new(a.x / b.x, a.y / b.y, a.z / b.z)
end
V3mt.__unm = function(a) return M.V3.new(-a.x, -a.y, -a.z) end
V3mt.__eq = function(a, b) return a.x == b.x and a.y == b.y and a.z == b.z end
V3mt.__tostring = function(a)
    return string.format("(%.3f, %.3f, %.3f)", a.x, a.y, a.z)
end

function V3:Dot(o) return self.x * o.x + self.y * o.y + self.z * o.z end
function V3:Cross(o)
    return M.V3.new(
        self.y * o.z - self.z * o.y,
        self.z * o.x - self.x * o.z,
        self.x * o.y - self.y * o.x
    )
end
function V3:Lerp(o, t)
    return M.V3.new(
        self.x + (o.x - self.x) * t,
        self.y + (o.y - self.y) * t,
        self.z + (o.z - self.z) * t
    )
end
function V3:Abs() return M.V3.new(math.abs(self.x), math.abs(self.y), math.abs(self.z)) end
function V3:FuzzyEq(o, eps)
    eps = eps or 1e-5
    return math.abs(self.x - o.x) <= eps
        and math.abs(self.y - o.y) <= eps
        and math.abs(self.z - o.z) <= eps
end

M.V3 = {}
function M.V3.new(x, y, z)
    return setmetatable({ x = x or 0, y = y or 0, z = z or 0 }, V3mt)
end
M.V3.zero = M.V3.new(0, 0, 0)
M.V3.one = M.V3.new(1, 1, 1)

------------------------------------------------------------------
-- Vector2
------------------------------------------------------------------
local V2mt = {}
V2mt.__index = function(t, k)
    if k == "X" then return t.x end
    if k == "Y" then return t.y end
    if k == "Magnitude" then return math.sqrt(t.x * t.x + t.y * t.y) end
    if k == "Unit" then
        local m = math.sqrt(t.x * t.x + t.y * t.y)
        if m < 1e-12 then return M.Vector2.new(0, 0) end
        return M.Vector2.new(t.x / m, t.y / m)
    end
    return nil
end
V2mt.__add = function(a, b) return M.Vector2.new(a.x + b.x, a.y + b.y) end
V2mt.__sub = function(a, b) return M.Vector2.new(a.x - b.x, a.y - b.y) end
V2mt.__mul = function(a, b)
    if type(b) == "number" then return M.Vector2.new(a.x * b, a.y * b) end
    return M.Vector2.new(a.x * b.x, a.y * b.y)
end
V2mt.__div = function(a, b)
    if type(b) == "number" then return M.Vector2.new(a.x / b, a.y / b) end
    return M.Vector2.new(a.x / b.x, a.y / b.y)
end
V2mt.__eq = function(a, b) return a.x == b.x and a.y == b.y end
V2mt.__tostring = function(a) return string.format("(%.1f, %.1f)", a.x, a.y) end

M.Vector2 = {}
function M.Vector2.new(x, y)
    return setmetatable({ x = x or 0, y = y or 0 }, V2mt)
end

------------------------------------------------------------------
-- CFrame: rotation (row-major 3x3 table) + position
------------------------------------------------------------------
local CF = {}
local CFmt = {}

local function matMul(a, b)
    local r = {}
    local i = 0
    while i < 9 do
        r[i + 1] = a[i + 1] * b[1] + a[i + 2] * b[4] + a[i + 3] * b[7]
        r[i + 2] = a[i + 1] * b[2] + a[i + 2] * b[5] + a[i + 3] * b[8]
        r[i + 3] = a[i + 1] * b[3] + a[i + 2] * b[6] + a[i + 3] * b[9]
        i = i + 3
    end
    return r
end

local function matVec(m, v)
    return M.V3.new(
        m[1] * v.x + m[2] * v.y + m[3] * v.z,
        m[4] * v.x + m[5] * v.y + m[6] * v.z,
        m[7] * v.x + m[8] * v.y + m[9] * v.z
    )
end

CFmt.__index = function(t, k)
    if k == "Position" or k == "p" then return t._p end
    if k == "X" then return t._p.x end
    if k == "Y" then return t._p.y end
    if k == "Z" then return t._p.z end
    if k == "LookVector" then return matVec(t._m, M.V3.new(0, 0, -1)) end
    if k == "RightVector" then return matVec(t._m, M.V3.new(1, 0, 0)) end
    if k == "UpVector" then return matVec(t._m, M.V3.new(0, 1, 0)) end
    if k == "Rotation" then return M.CFrame.fromMatrix(t._p, t._m) end
    return CF[k]
end
CFmt.__mul = function(a, b)
    if getmetatable(b) == CFmt then
        return M.CFrame.raw(matMul(a._m, b._m), a._p + matVec(a._m, b._p))
    end
    return a._p + matVec(a._m, b)
end
CFmt.__add = function(a, b) return M.CFrame.raw(a._m, a._p + b) end
CFmt.__sub = function(a, b) return M.CFrame.raw(a._m, a._p - b) end
CFmt.__tostring = function(a) return "CFrame" .. tostring(a._p) end

M.CFrame = {}
function M.CFrame.raw(m, p) return setmetatable({ _m = m, _p = p }, CFmt) end
function M.CFrame.fromMatrix(p, m, unused)
    if type(m) == "table" and #m == 9 then return M.CFrame.raw(m, p) end
    -- fromMatrix(pos, vx, vy, vz) form
    return M.CFrame.raw({ p.x, p.y, p.z, m.x, m.y, m.z, unused.x, unused.y, unused.z }, p)
end
function M.CFrame.new(x, y, z)
    if getmetatable(x) == V3mt then return M.CFrame.raw(M.CFrame.IDM, x) end
    if getmetatable(x) == CFmt then return x end
    return M.CFrame.raw(M.CFrame.IDM, M.V3.new(x or 0, y or 0, z or 0))
end
function M.CFrame.lookAt(from, to, up)
    local dir = (to - from).Unit
    up = up or M.V3.new(0, 1, 0)
    local right = dir:Cross(up)
    if right.Magnitude < 1e-5 then right = M.V3.new(1, 0, 0) end
    right = right.Unit
    local u = right:Cross(dir)
    return M.CFrame.raw({
        right.x, u.x, -dir.x,
        right.y, u.y, -dir.y,
        right.z, u.z, -dir.z,
    }, from)
end
function M.CFrame.Angles(rx, ry, rz)
    local cx, sx = math.cos(rx), math.sin(rx)
    local cy, sy = math.cos(ry), math.sin(ry)
    local cz, sz = math.cos(rz), math.sin(rz)
    local mx = { 1, 0, 0, 0, cx, -sx, 0, sx, cx }
    local my = { cy, 0, sy, 0, 1, 0, -sy, 0, cy }
    local mz = { cz, -sz, 0, sz, cz, 0, 0, 0, 1 }
    return M.CFrame.raw(matMul(matMul(mx, my), mz), M.V3.new(0, 0, 0))
end
M.CFrame.fromEulerAnglesXYZ = M.CFrame.Angles
function M.CFrame.fromAxisAngle(axis, angle)
    local a = axis.Unit
    local c, s = math.cos(angle), math.sin(angle)
    local t = 1 - c
    return M.CFrame.raw({
        t * a.x * a.x + c, t * a.x * a.y - s * a.z, t * a.x * a.z + s * a.y,
        t * a.x * a.y + s * a.z, t * a.y * a.y + c, t * a.y * a.z - s * a.x,
        t * a.x * a.z - s * a.y, t * a.y * a.z + s * a.x, t * a.z * a.z + c,
    }, M.V3.new(0, 0, 0))
end
function CF:Inverse()
    local m = self._m
    local mt = {
        m[1], m[4], m[7],
        m[2], m[5], m[8],
        m[3], m[6], m[9],
    }
    return M.CFrame.raw(mt, -matVec(mt, self._p))
end
function CF:ToWorldSpace(o) return self * o end
function CF:ToObjectSpace(o) return self:Inverse() * o end
function CF:PointToWorldSpace(v) return self * v end
function CF:PointToObjectSpace(v) return self:Inverse() * v end
function CF:VectorToWorldSpace(v) return matVec(self._m, v) end
function CF:VectorToObjectSpace(v) return matVec(self:Inverse()._m, v) end
function CF:Lerp(o, t)
    local a, b = self._m, o._m
    local m = {}
    for i = 1, 9 do m[i] = a[i] + (b[i] - a[i]) * t end
    local len = math.sqrt(m[1] ^ 2 + m[2] ^ 2 + m[3] ^ 2)
    if len > 1e-9 then
        m[1], m[2], m[3] = m[1] / len, m[2] / len, m[3] / len
    end
    return M.CFrame.raw(m, self._p:Lerp(o._p, t))
end

M.CFrame.IDM = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }
M.CFrame.identity = M.CFrame.raw(M.CFrame.IDM, M.V3.new(0, 0, 0))

-- helpers used by geometry code
function M.matVec(m, v) return matVec(m, v) end
function M.matMul(a, b) return matMul(a, b) end

------------------------------------------------------------------
-- Color3
------------------------------------------------------------------
local C3 = {}
local C3mt = {}
C3mt.__index = C3
C3mt.__eq = function(a, b) return a.R == b.R and a.G == b.G and a.B == b.B end
C3mt.__tostring = function(a) return string.format("(%.2f, %.2f, %.2f)", a.R, a.G, a.B) end

function C3:Lerp(o, t)
    return M.Color3.new(
        self.R + (o.R - self.R) * t,
        self.G + (o.G - self.G) * t,
        self.B + (o.B - self.B) * t
    )
end
function C3:ToHex()
    local function h(v)
        local s = string.format("%02X", math.floor(math.max(0, math.min(1, v)) * 255 + 0.5))
        return s
    end
    return h(self.R) .. h(self.G) .. h(self.B)
end
M.Color3 = {}
function M.Color3.new(r, g, b)
    return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, C3mt)
end
function M.Color3.fromRGB(r, g, b)
    return M.Color3.new((r or 0) / 255, (g or 0) / 255, (b or 0) / 255)
end
function M.Color3.fromHSV(h, s, v)
    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
    i = i % 6
    if i == 0 then return M.Color3.new(v, t, p) end
    if i == 1 then return M.Color3.new(q, v, p) end
    if i == 2 then return M.Color3.new(p, v, t) end
    if i == 3 then return M.Color3.new(p, q, v) end
    if i == 4 then return M.Color3.new(t, p, v) end
    return M.Color3.new(v, p, q)
end

------------------------------------------------------------------
-- deterministic RNG (xorshift-ish, LCG 32 bit with arithmetic split)
------------------------------------------------------------------
local RNG = {}
RNG.__index = RNG
function RNG:next()
    -- Park-Miller; keeps 53-bit precision safe in double
    self.s = (self.s * 16807) % 2147483647
    return (self.s - 1) / 2147483646
end
function RNG:range(a, b) return a + (b - a) * self:next() end
function RNG:pick(list) return list[math.floor(self:next() * #list) + 1] end
M.RNG = {}
function M.RNG.new(seed)
    local s = math.floor((seed or 1) % 2147483647)
    if s <= 0 then s = s + 2147483646 end
    return setmetatable({ s = s }, RNG)
end

return M
