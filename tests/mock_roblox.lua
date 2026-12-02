-- Minimal Roblox API mock for smoke-testing bench_ui.lua with luajit (Lua 5.1)
-- Usage: luajit mock_roblox.lua <script.lua>

local M = {}

-- The sandbox host may hand out a read-only `_G` (Luau's CLI does). The mock
-- always installs its globals into `G`, which is `_G` when it is writable and a
-- plain table otherwise; the Luau harness then setfenv()s the target chunk to
-- it. `M.globals` exposes it so every harness can agree on one environment.
local G
do
    local ok = pcall(function() _G.__benchProbe = true end)
    if ok then
        _G.__benchProbe = nil
        G = _G
    else
        G = {}
    end
end
M.globals = G

------------------------------------------------------------------
-- math helpers
------------------------------------------------------------------
-- Luau's CLI sandbox hands out a read-only `math`, so assign defensively:
-- writing directly would abort the whole module before any test runs.
local function addMath(name, fn)
    if not math[name] then
        local ok = pcall(function() math[name] = fn end)
        if not ok then
            -- readonly table: expose through a wrapper only when missing
            _G["__benchMath" .. name] = fn
        end
    end
end
addMath("clamp", function(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end)
addMath("round", function(v) return math.floor(v + 0.5) end)
addMath("sign", function(v) return v < 0 and -1 or (v > 0 and 1 or 0) end)

-- If math was readonly, we cannot patch it in place; provide the helpers on the
-- sandbox env instead (set by M.install via setfenv on the target chunk).
M.mathHelpers = {
    clamp = function(v, lo, hi)
        if v < lo then return lo end
        if v > hi then return hi end
        return v
    end,
    round = function(v) return math.floor(v + 0.5) end,
    sign = function(v) return v < 0 and -1 or (v > 0 and 1 or 0) end,
}

local function isV2(v) return getmetatable(v) == M.V2mt end
local function isV3(v) return getmetatable(v) == M.V3mt end
local function isCF(v) return getmetatable(v) == M.CFmt end

------------------------------------------------------------------
-- Vector2
------------------------------------------------------------------
local V2 = {}
V2.__index = V2
V2.__add = function(a, b) return V2.new(a.X + b.X, a.Y + b.Y) end
V2.__sub = function(a, b) return V2.new(a.X - b.X, a.Y - b.Y) end
V2.__mul = function(a, b)
    if type(b) == "number" then return V2.new(a.X * b, a.Y * b) end
    return V2.new(a.X * b.X, a.Y * b.Y)
end
V2.__div = function(a, b)
    if type(b) == "number" then return V2.new(a.X / b, a.Y / b) end
    return V2.new(a.X / b.X, a.Y / b.Y)
end
V2.__unm = function(a) return V2.new(-a.X, -a.Y) end
V2.__eq = function(a, b) return a.X == b.X and a.Y == b.Y end
V2.__tostring = function(a) return string.format("(%g, %g)", a.X, a.Y) end
V2.__index = function(t, k)
    if k == "Magnitude" then return math.sqrt(t.X * t.X + t.Y * t.Y) end
    if k == "Unit" then
        local m = math.sqrt(t.X * t.X + t.Y * t.Y)
        if m == 0 then return V2.new(0, 0) end
        return V2.new(t.X / m, t.Y / m)
    end
    if k == "Dot" then
        return function(a, b) return a.X * b.X + a.Y * b.Y end
    end
    if k == "Lerp" then
        return function(a, b, t)
            return V2.new(a.X + (b.X - a.X) * t, a.Y + (b.Y - a.Y) * t)
        end
    end
    return V2[k]
end
function V2.new(x, y)
    return setmetatable({ X = x or 0, Y = y or 0 }, M.V2mt)
end

------------------------------------------------------------------
-- Vector3
------------------------------------------------------------------
local V3 = {}
V3.__index = function(t, k)
    if k == "Magnitude" then
        return math.sqrt(t.X * t.X + t.Y * t.Y + t.Z * t.Z)
    end
    if k == "Unit" then
        local m = math.sqrt(t.X * t.X + t.Y * t.Y + t.Z * t.Z)
        if m == 0 then return V3.new(0, 0, 0) end
        return V3.new(t.X / m, t.Y / m, t.Z / m)
    end
    if k == "Dot" then
        return function(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end
    end
    if k == "Cross" then
        return function(a, b)
            return V3.new(
                a.Y * b.Z - a.Z * b.Y,
                a.Z * b.X - a.X * b.Z,
                a.X * b.Y - a.Y * b.X
            )
        end
    end
    if k == "Lerp" then
        return function(a, b, t)
            return V3.new(
                a.X + (b.X - a.X) * t,
                a.Y + (b.Y - a.Y) * t,
                a.Z + (b.Z - a.Z) * t
            )
        end
    end
    if k == "Abs" then
        return function(a) return V3.new(math.abs(a.X), math.abs(a.Y), math.abs(a.Z)) end
    end
    return V3[k]
end
V3.__add = function(a, b) return V3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return V3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__mul = function(a, b)
    if type(b) == "number" then return V3.new(a.X * b, a.Y * b, a.Z * b) end
    if type(a) == "number" then return V3.new(a * b.X, a * b.Y, a * b.Z) end
    return V3.new(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V3.__div = function(a, b)
    if type(b) == "number" then return V3.new(a.X / b, a.Y / b, a.Z / b) end
    return V3.new(a.X / b.X, a.Y / b.Y, a.Z / b.Z)
end
V3.__unm = function(a) return V3.new(-a.X, -a.Y, -a.Z) end
V3.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
V3.__tostring = function(a)
    return string.format("(%g, %g, %g)", a.X, a.Y, a.Z)
end
function V3.new(x, y, z)
    return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, M.V3mt)
end

------------------------------------------------------------------
-- CFrame (3x3 + position)
------------------------------------------------------------------
local CF = {}
local function cfNew(m, p)
    return setmetatable({ _m = m, _p = p }, M.CFmt)
end
local IDM = { 1, 0, 0, 0, 1, 0, 0, 0, 1 }

local function matMul(a, b)
    local r = {}
    for i = 0, 2 do
        for j = 1, 3 do
            r[i * 3 + j] = a[i * 3 + 1] * b[j]
                + a[i * 3 + 2] * b[3 + j]
                + a[i * 3 + 3] * b[6 + j]
        end
    end
    return r
end
local function matApply(m, v)
    return V3.new(
        m[1] * v.X + m[2] * v.Y + m[3] * v.Z,
        m[4] * v.X + m[5] * v.Y + m[6] * v.Z,
        m[7] * v.X + m[8] * v.Y + m[9] * v.Z
    )
end

CF.__index = function(t, k)
    if k == "Position" or k == "p" then return t._p end
    if k == "X" then return t._p.X end
    if k == "Y" then return t._p.Y end
    if k == "Z" then return t._p.Z end
    if k == "LookVector" then return matApply(t._m, V3.new(0, 0, -1)) end
    if k == "RightVector" then return matApply(t._m, V3.new(1, 0, 0)) end
    if k == "UpVector" then return matApply(t._m, V3.new(0, 1, 0)) end
    if k == "Rotation" then return cfNew(t._m, V3.new(0, 0, 0)) end
    return CF[k]
end
CF.__mul = function(a, b)
    if isCF(b) then
        return cfNew(matMul(a._m, b._m), a._p + matApply(a._m, b._p))
    end
    if isV3(b) then
        return a._p + matApply(a._m, b)
    end
    return a
end
CF.__add = function(a, b) return cfNew(a._m, a._p + b) end
CF.__sub = function(a, b) return cfNew(a._m, a._p - b) end
CF.__eq = function(a, b) return a._m == b._m and a._p == b._p end
CF.__tostring = function(a) return "CFrame" .. tostring(a._p) end

function CF.new(x, y, z)
    if isV3(x) then return cfNew(IDM, x) end
    if isCF(x) then return x end
    return cfNew(IDM, V3.new(x or 0, y or 0, z or 0))
end
function CF.Angles(rx, ry, rz)
    local cx, sx = math.cos(rx), math.sin(rx)
    local cy, sy = math.cos(ry), math.sin(ry)
    local cz, sz = math.cos(rz), math.sin(rz)
    -- R = Rx * Ry * Rz (Roblox order)
    local rx_ = { 1, 0, 0, 0, cx, -sx, 0, sx, cx }
    local ry_ = { cy, 0, sy, 0, 1, 0, -sy, 0, cy }
    local rz_ = { cz, -sz, 0, sz, cz, 0, 0, 0, 1 }
    return cfNew(matMul(matMul(rx_, ry_), rz_), V3.new(0, 0, 0))
end
CF.fromEulerAnglesXYZ = CF.Angles
CF.fromEulerAnglesYXZ = CF.Angles
function CF.fromAxisAngle(axis, angle)
    local a = axis.Unit
    local c, s = math.cos(angle), math.sin(angle)
    local t = 1 - c
    local m = {
        t * a.X * a.X + c, t * a.X * a.Y - s * a.Z, t * a.X * a.Z + s * a.Y,
        t * a.X * a.Y + s * a.Z, t * a.Y * a.Y + c, t * a.Y * a.Z - s * a.X,
        t * a.X * a.Z - s * a.Y, t * a.Y * a.Z + s * a.X, t * a.Z * a.Z + c,
    }
    return cfNew(m, V3.new(0, 0, 0))
end
function CF.lookAt(from, to, up)
    local dir = (to - from).Unit
    local right = dir:Cross(up or V3.new(0, 1, 0))
    if right.Magnitude < 1e-5 then right = V3.new(1, 0, 0) end
    right = right.Unit
    local upv = right:Cross(dir)
    local m = {
        right.X, upv.X, -dir.X,
        right.Y, upv.Y, -dir.Y,
        right.Z, upv.Z, -dir.Z,
    }
    return cfNew(m, from)
end
function CF.fromMatrix(pos, vx, vy, vz)
    local m = { vx.X, vy.X, vz.X, vx.Y, vy.Y, vz.Y, vx.Z, vy.Z, vz.Z }
    return cfNew(m, pos)
end
function CF.new2() return cfNew(IDM, V3.new(0, 0, 0)) end
CF.identity = cfNew(IDM, V3.new(0, 0, 0))
function CF:Inverse()
    local mt = {}
    for i = 0, 2 do
        for j = 0, 2 do
            mt[i * 3 + j + 1] = self._m[j * 3 + i + 1]
        end
    end
    local inv = -matApply(mt, self._p)
    return cfNew(mt, inv)
end
function CF:ToWorldSpace(other) return self * other end
function CF:ToObjectSpace(other) return self:Inverse() * other end
function CF:Lerp(other, t)
    return cfNew(self._m, self._p + (other._p - self._p) * t)
end
function CF:PointToObjectSpace(v) return self:Inverse() * v end
function CF:VectorToWorldSpace(v) return matApply(self._m, v) end
function CF:VectorToObjectSpace(v) return matApply(self:Inverse()._m, v) end

------------------------------------------------------------------
-- Color3 / sequences
------------------------------------------------------------------
local C3 = {}
C3.__index = C3
C3.__eq = function(a, b) return a.R == b.R and a.G == b.G and a.B == b.B end
C3.__tostring = function(a)
    return string.format("(%g,%g,%g)", a.R, a.G, a.B)
end
function C3.new(r, g, b) return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, M.C3mt) end
function C3.fromRGB(r, g, b)
    return C3.new((r or 0) / 255, (g or 0) / 255, (b or 0) / 255)
end
function C3.fromHSV(h, s, v)
    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
    i = i % 6
    if i == 0 then return C3.new(v, t, p) end
    if i == 1 then return C3.new(q, v, p) end
    if i == 2 then return C3.new(p, v, t) end
    if i == 3 then return C3.new(p, q, v) end
    if i == 4 then return C3.new(t, p, v) end
    return C3.new(v, p, q)
end
function C3:ToHSV()
    local mx = math.max(self.R, self.G, self.B)
    local mn = math.min(self.R, self.G, self.B)
    return 0, 0, mx
end
function C3:Lerp(o, t)
    return C3.new(
        self.R + (o.R - self.R) * t,
        self.G + (o.G - self.G) * t,
        self.B + (o.B - self.B) * t
    )
end
function C3:ToHex() return "FFFFFF" end

local Seq = {}
function Seq.new(...) return { _seq = { ... } } end

local NSK = {}
function NSK.new(time, value, envelope)
    return { Time = time, Value = value, Envelope = envelope or 0 }
end
local NR = {}
function NR.new(a, b) return { Min = a, Max = b or a } end

------------------------------------------------------------------
-- Instances
------------------------------------------------------------------
local EVENTS = {}
for _, n in ipairs({
    "Activated", "InputBegan", "InputChanged", "InputEnded", "MouseButton1Click",
    "MouseButton1Down", "MouseButton1Up", "Changed", "Ended", "Looped",
    "CharacterAdded", "CharacterRemoving", "ChildAdded", "ChildRemoved",
    "AncestryChanged", "PlayerAdded", "PlayerRemoving", "MouseMoved",
    "Focused", "FocusLost", "Died", "Touched", "TouchEnded", "Heartbeat",
    "RenderStepped", "Stepped", "PreSimulation", "PostSimulation",
    "PreRender", "PostRender", "Loaded", "StateChanged", "Running",
    "Jumping", "Landed", "Seated", "Climbing", "GetPropertyChangedSignal",
    "AttributeChanged", "DescendantAdded", "DescendantRemoving",
}) do
    EVENTS[n] = true
end

local ISA = {}
local function defisa(cls, ...)
    local list = { cls }
    for _, v in ipairs({ ... }) do list[#list + 1] = v end
    ISA[cls] = list
end
defisa("Instance")
for _, cls in ipairs({
    "Frame", "TextButton", "TextLabel", "ImageLabel", "ImageButton",
    "ScrollingFrame", "ViewportFrame", "TextBox", "CanvasGroup",
}) do
    defisa(cls, "GuiObject", "GuiBase2D", "Instance")
end
defisa("ScreenGui", "LayerCollector", "GuiBase2D", "Instance")
defisa("Part", "BasePart", "PVInstance", "Instance")
defisa("WedgePart", "BasePart", "PVInstance", "Instance")
defisa("MeshPart", "BasePart", "PVInstance", "Instance")
defisa("Model", "PVInstance", "Instance")
defisa("WorldModel", "Instance")
defisa("Folder", "Instance")
defisa("Camera", "Instance")
defisa("Sound", "Instance")
defisa("Attachment", "Instance")
defisa("Humanoid", "Instance")
defisa("Player", "Instance")
defisa("PointLight", "Light", "Instance")
defisa("Highlight", "Instance")
defisa("ParticleEmitter", "Instance")
defisa("Sparkles", "Instance")
defisa("Trail", "Instance")
defisa("Beam", "Instance")

local function signal()
    local s = { _fns = {} }
    function s:Connect(fn)
        table.insert(self._fns, fn)
        return {
            Disconnect = function() end,
            disconnect = function() end,
        }
    end
    s.connect = s.Connect
    function s:Once(fn) return self:Connect(fn) end
    function s:Wait() return nil end
    function s:Fire(...)
        for _, fn in ipairs(self._fns) do
            local ok, err = pcall(fn, ...)
            if not ok then
                M.errors[#M.errors + 1] = tostring(err)
            end
        end
    end
    return s
end

------------------------------------------------------------------
-- Strict API mode
--   Real Roblox raises a hard error on any assignment to a member that
--   does not exist ("X is not a valid member of Y") or that is
--   read-only. A permissive mock hides exactly the class of bug that
--   killed the main chunk right after the UI was built, so when a dump
--   table is available we reject those writes instead of accepting them.
------------------------------------------------------------------
local strictEnabled = false
local strictFails = {}
local apiDump = nil
local memberCache = {}

local function loadApiDump()
    if apiDump ~= nil then return apiDump end
    local ok, tbl = pcall(require, "api_dump_props")
    apiDump = ok and tbl or false
    return apiDump
end

-- Resolve (writable, readonly) name sets for a class by walking super.
local function classMembers(cls)
    local cached = memberCache[cls]
    if cached then return cached end
    local dump = loadApiDump()
    if not dump then
        cached = { writable = {}, readonly = {} }
        memberCache[cls] = cached
        return cached
    end
    local writable, readonly, any, types = {}, {}, {}, {}
    local decided, seen = {}, {}
    local name = cls
    while name and not seen[name] do
        seen[name] = true
        local r = dump.readonly[name]
        if r then
            for entry in string.gmatch(r, "([^,]+)") do
                any[entry] = true
                if not decided[entry] then
                    decided[entry] = true
                    readonly[entry] = true
                end
            end
        end
        local w = dump.writable[name]
        if w then
            for entry in string.gmatch(w, "([^,]+)") do
                any[entry] = true
                if not decided[entry] then
                    decided[entry] = true
                    writable[entry] = true
                end
            end
        end
        local ty = dump.types and dump.types[name]
        if ty then
            -- subclass declarations win; only fill in what is still unknown
            for prop, want in pairs(ty) do
                if types[prop] == nil then types[prop] = want end
            end
        end
        local ms = dump.methods[name]
        if ms then
            for entry in string.gmatch(ms, "([^,]+)") do any[entry] = true end
        end
        name = dump.super[name]
    end
    cached = {
        writable = writable, readonly = readonly, any = any, types = types,
        known = next(seen) ~= nil,
    }
    memberCache[cls] = cached
    return cached
end

-- Members the engine owns even though a class never declares them.
local ALWAYS_WRITABLE = { Name = true, Parent = true }
local ALWAYS_READABLE = {
    ClassName = true, Name = true, Parent = true,
    -- children/attribute helpers the mock and the real engine both expose
    GetChildren = true, GetDescendants = true, FindFirstChild = true,
    WaitForChild = true, Destroy = true, IsA = true, Clone = true,
    GetPropertyChangedSignal = true, SetAttribute = true, GetAttribute = true,
    Connect = true, Disconnect = true, Fire = true,
}

function M.enableStrict()
    strictEnabled = true
    strictFails = {}
    memberCache = {}
end
function M.strictFails() return strictFails end

-- Does `value` look like the type Roblox expects for this property?
-- Only rejects cases we can decide confidently; anything ambiguous passes, so
-- the mock never invents a failure the real engine would accept.
local function typeMatches(want, value)
    if want == nil then return true end
    local t = type(value)
    if want == "bool" then return t == "boolean" end
    -- Content / ContentId / BinaryString are all string-shaped in practice:
    -- Image = "rbxassetid://123", SoundId = "rbxassetid://456".
    if want == "string" or want == "Content" or want == "ContentId"
        or want == "BinaryString" then
        return t == "string"
    end
    if want == "number" then return t == "number" end
    if want == "Instance" then
        return t == "table" and rawget(value, "_class") ~= nil
    end
    if want == "Enum" then
        -- mock enum items carry Name/Value; real EnumItems are userdata
        return t == "userdata" or (t == "table" and rawget(value, "Name") ~= nil and rawget(value, "Value") ~= nil)
    end
    if t ~= "table" then return false end
    local mt = getmetatable(value)
    if want == "Vector2" then return mt == M.V2mt end
    if want == "Vector3" then return mt == M.V3mt end
    if want == "CFrame" then return mt == M.CFmt end
    if want == "Color3" then return mt == M.C3mt end
    if want == "UDim" then return rawget(value, "Scale") ~= nil and rawget(value, "Offset") ~= nil end
    if want == "UDim2" then
        return rawget(value, "X") ~= nil and rawget(value, "Y") ~= nil
            and type(rawget(value, "X")) == "table"
    end
    if want == "NumberRange" then return rawget(value, "Min") ~= nil end
    if want == "NumberSequence" or want == "ColorSequence" then
        return rawget(value, "_seq") ~= nil or rawget(value, "Keypoints") ~= nil
    end
    if want == "TweenInfo" then return rawget(value, "Time") ~= nil end
    if want == "Rect" then
        return rawget(value, "Min") ~= nil and rawget(value, "Max") ~= nil
    end
    if want == "BrickColor" then return value.Number ~= nil or value.Name ~= nil end
    if want == "Faces" or want == "Axes" or want == "Font" then return true end
    -- Unknown data type: do not guess.
    return true
end
function M.strictSummary()
    local out, seen = {}, {}
    for _, f in ipairs(strictFails) do
        local key = f.class .. "." .. f.member
            .. (f.badType or "") .. (f.badEnum or "") .. (f.badClass and "c" or "")
            .. (f.badService and "s" or "") .. (f.tween and "t" or "")
        if not seen[key] then seen[key] = true; out[#out + 1] = f end
    end
    return out
end

local Inst = {}
Inst.__index = function(t, k)
    local p = rawget(t, "_props")
    if p[k] ~= nil then return p[k] end
    if k == "ClassName" then return rawget(t, "_class") end
    if k == "Name" then return p.Name end
    if k == "Parent" then return rawget(t, "_parent") end
    local m = Inst.methods[k]
    if m then return m end
    if EVENTS[k] then
        local ev = signal()
        p[k] = ev
        return ev
    end
    -- Reading a member that does not exist is also a hard error in Roblox
    -- ("X is not a valid member of Y"), so surface it the same way.
    if strictEnabled then
        local cls = rawget(t, "_class")
        local sets = classMembers(cls)
        if sets.known and not sets.any[k] and not ALWAYS_READABLE[k] then
            local info = debug.getinfo(2, "Sl")
            local where = (info and info.short_src or "?") .. ":" .. tostring(info and info.currentline or 0)
            strictFails[#strictFails + 1] = {
                class = cls,
                member = k,
                where = where,
                readonly = true,
                read = true,
            }
        end
    end
    return nil
end
Inst.__newindex = function(t, k, v)
    if strictEnabled and not ALWAYS_WRITABLE[k] then
        local cls = rawget(t, "_class")
        local sets = classMembers(cls)
        if sets.known and not sets.writable[k] then
            local info = debug.getinfo(2, "Sl")
            local where = (info and info.short_src or "?") .. ":" .. tostring(info and info.currentline or 0)
            strictFails[#strictFails + 1] = {
                class = cls,
                member = k,
                where = where,
                readonly = not not sets.readonly[k],
            }
        elseif sets.known and sets.writable[k] then
            -- Type check: "Unable to assign property Size. UDim2 expected,
            -- got Vector3" is just as fatal as an unknown member.
            local want = sets.types[k]
            if want and not typeMatches(want, v) then
                local info = debug.getinfo(2, "Sl")
                local where = (info and info.short_src or "?") .. ":" .. tostring(info and info.currentline or 0)
                strictFails[#strictFails + 1] = {
                    class = cls,
                    member = k,
                    where = where,
                    badType = want,
                    gotType = type(v),
                }
            end
        end
    end
    if k == "Parent" then
        local old = rawget(t, "_parent")
        if old then
            local kids = rawget(old, "_children")
            for i = #kids, 1, -1 do
                if kids[i] == t then table.remove(kids, i) end
            end
        end
        rawset(t, "_parent", v)
        if v then
            table.insert(rawget(v, "_children"), t)
        end
        return
    end
    rawget(t, "_props")[k] = v
end

Inst.methods = {}
function Inst.methods:IsA(cls)
    local list = ISA[rawget(self, "_class")]
    if not list then return cls == rawget(self, "_class") or cls == "Instance" end
    for _, v in ipairs(list) do
        if v == cls then return true end
    end
    return false
end
function Inst.methods:GetChildren()
    local out = {}
    for i, c in ipairs(rawget(self, "_children")) do out[i] = c end
    return out
end
function Inst.methods:GetDescendants()
    local out = {}
    local function walk(node)
        for _, c in ipairs(rawget(node, "_children")) do
            out[#out + 1] = c
            walk(c)
        end
    end
    walk(self)
    return out
end
function Inst.methods:FindFirstChild(name, recursive)
    for _, c in ipairs(rawget(self, "_children")) do
        if rawget(c, "_props").Name == name then return c end
    end
    if recursive then
        for _, c in ipairs(self:GetDescendants()) do
            if rawget(c, "_props").Name == name then return c end
        end
    end
    return nil
end
function Inst.methods:FindFirstChildOfClass(cls)
    for _, c in ipairs(rawget(self, "_children")) do
        if rawget(c, "_class") == cls then return c end
    end
    return nil
end
function Inst.methods:FindFirstAncestorOfClass(cls)
    local p = rawget(self, "_parent")
    while p do
        if rawget(p, "_class") == cls then return p end
        p = rawget(p, "_parent")
    end
    return nil
end
function Inst.methods:WaitForChild(name)
    return self:FindFirstChild(name) or M.make("Folder", { Name = name }, self)
end
function Inst.methods:Destroy()
    for _, c in ipairs(self:GetChildren()) do c:Destroy() end
    self.Parent = nil
end
function Inst.methods:ClearAllChildren()
    for _, c in ipairs(self:GetChildren()) do c:Destroy() end
end
function Inst.methods:Clone()
    local copy = M.make(rawget(self, "_class"), {}, nil)
    for k, v in pairs(rawget(self, "_props")) do
        if k ~= "Parent" then rawget(copy, "_props")[k] = v end
    end
    for _, c in ipairs(rawget(self, "_children")) do
        local cc = c:Clone()
        cc.Parent = copy
    end
    return copy
end
function Inst.methods:SetAttribute(k, v) rawget(self, "_props")["_attr_" .. k] = v end
function Inst.methods:GetAttribute(k) return rawget(self, "_props")["_attr_" .. k] end
function Inst.methods:GetPropertyChangedSignal() return signal() end
function Inst.methods:GetAttributeChangedSignal() return signal() end
function Inst.methods:GetFullName() return rawget(self, "_props").Name or "" end
function Inst.methods:PivotTo(cf)
    -- faithful enough for tests: remember the pivot and offset all descendant parts
    local old = rawget(self, "_props")._pivot
    rawget(self, "_props")._pivot = cf
    local delta = old and (cf * old:Inverse()) or cf
    local function visit(node)
        if node:IsA("BasePart") then
            local c = rawget(node, "_props").CFrame
            if c then rawget(node, "_props").CFrame = delta * c end
        end
        for _, ch in ipairs(rawget(node, "_children")) do visit(ch) end
    end
    visit(self)
end
function Inst.methods:GetPivot()
    return rawget(self, "_props")._pivot or CF.new(0, 0, 0)
end
function Inst.methods:GetBoundingBox()
    return CF.new(0, 0, 0), V3.new(2, 5, 1)
end
function Inst.methods:GetMass() return 1 end
function Inst.methods:GetMouse()
    if not M._mouse then
        M._mouse = M.make("Mouse", {
            Hit = nil,
            Target = nil,
            UnitRay = { Origin = V3.new(0, 0, 0), Direction = V3.new(0, 0, -1) },
            X = 0,
            Y = 0,
        }, nil)
    end
    return M._mouse
end
function Inst.methods:MoveTo() end
function Inst.methods:GetState() return M.Enum.HumanoidStateType.Running end
function Inst.methods:ChangeState() end
function Inst.methods:TakeDamage() end
function Inst.methods:Play() end
function Inst.methods:Stop() end
function Inst.methods:Pause() end
function Inst.methods:Resume() end
function Inst.methods:DestroyTag() end
function Inst.methods:GetTags() return {} end
function Inst.methods:Emit() end
function Inst.methods:Clear() end
function Inst.methods:AddTag() end
function Inst.methods:SetPrimaryPartCFrame() end
function Inst.methods:GetScale() return 1 end

function M.make(class, props, parent)
    -- Instance.new("NoSuchClass") is a hard error too. Check it here so the
    -- failure is attributed to the creation site rather than to the first
    -- property write that happens to follow.
    if strictEnabled and class ~= nil then
        local dump = loadApiDump()
        if dump and dump.super[class] == nil and class ~= "Instance" then
            local info = debug.getinfo(2, "Sl")
            local where = (info and info.short_src or "?") .. ":" .. tostring(info and info.currentline or 0)
            strictFails[#strictFails + 1] = {
                class = "Instance", member = tostring(class), where = where,
                badClass = true,
            }
        end
    end
    local inst = setmetatable({
        _class = class,
        _props = {},
        _children = {},
        _parent = nil,
    }, M.Instmt)
    if props then
        -- Seed directly: these are the engine's own initial values (a real
        -- Mouse arrives fully populated), not script writes we should judge.
        for k, v in pairs(props) do
            rawget(inst, "_props")[k] = v
        end
    end
    -- A ScrollingFrame always reports its resolved canvas/window size; with
    -- AutomaticCanvasSize the computed extent lives here, not in CanvasSize.
    if class == "ScrollingFrame" then
        local p = rawget(inst, "_props")
        if p.AbsoluteCanvasSize == nil then p.AbsoluteCanvasSize = V2.new(0, 0) end
        if p.AbsoluteWindowSize == nil then p.AbsoluteWindowSize = V2.new(0, 0) end
    end
    -- A Sound always has a TimeLength (0 until the asset loads) and a
    -- TimePosition; code that compares them would otherwise index nil.
    if class == "Sound" then
        local p = rawget(inst, "_props")
        if p.TimeLength == nil then p.TimeLength = 0 end
        if p.TimePosition == nil then p.TimePosition = 0 end
        if p.IsPlaying == nil then p.IsPlaying = false end
        if p.PlaybackSpeed == nil then p.PlaybackSpeed = 1 end
        if p.Volume == nil then p.Volume = 0.5 end
    end
    -- GuiObjects always expose their resolved layout to scripts, even before
    -- a frame renders; a handler that reads AbsolutePosition on touch would
    -- otherwise index nil here but work fine in game.
    local isa = ISA[class]
    if isa then
        for _, parentCls in ipairs(isa) do
            if parentCls == "GuiObject" then
                local p = rawget(inst, "_props")
                if p.AbsolutePosition == nil then p.AbsolutePosition = V2.new(0, 0) end
                if p.AbsoluteSize == nil then p.AbsoluteSize = V2.new(160, 24) end
                if p.AbsoluteRotation == nil then p.AbsoluteRotation = 0 end
                if p.TextBounds == nil then p.TextBounds = V2.new(0, 0) end
                break
            end
        end
    end
    if parent then inst.Parent = parent end
    return inst
end

------------------------------------------------------------------
-- Enum
------------------------------------------------------------------
-- Enum items. With strict mode on, an unknown enum or item is a failure:
-- real Roblox raises "Y is not a valid member of Enum.X" at runtime, which
-- kills the chunk the same way a bad Instance member does.
local enumCache = {}
local enumDump
local function loadEnums()
    if enumDump ~= nil then return enumDump end
    local ok, tbl = pcall(require, "api_dump_enums")
    enumDump = ok and tbl or false
    return enumDump
end
local function enumItem(enumName, itemName)
    local v = setmetatable({ Name = itemName, Value = 0, EnumType = enumName }, {
        __tostring = function(s) return enumName .. "." .. s.Name end,
    })
    return v
end
M.Enum = setmetatable({}, {
    __index = function(_, name)
        if enumCache[name] then return enumCache[name] end
        local dump = loadEnums()
        local known = dump and dump[name]
        if strictEnabled and dump and not known then
            local info = debug.getinfo(2, "Sl")
            local where = (info and info.short_src or "?") .. ":" .. tostring(info and info.currentline or 0)
            strictFails[#strictFails + 1] = {
                class = "Enum", member = tostring(name), where = where,
                badEnum = name,
            }
        end
        local itemSet = nil
        if known then
            itemSet = {}
            for entry in string.gmatch(known, "([^,]+)") do itemSet[entry] = true end
        end
        local t
        t = setmetatable({}, {
            __index = function(_, item)
                if strictEnabled and itemSet and not itemSet[item] then
                    local info = debug.getinfo(2, "Sl")
                    local where = (info and info.short_src or "?") .. ":" .. tostring(info and info.currentline or 0)
                    strictFails[#strictFails + 1] = {
                        class = "Enum." .. tostring(name), member = tostring(item), where = where,
                        badEnumItem = true,
                    }
                end
                local v = enumItem(name, item)
                rawset(t, item, v)
                return v
            end,
        })
        enumCache[name] = t
        return t
    end,
})

------------------------------------------------------------------
-- Globals
------------------------------------------------------------------
function M.install()
    local V2new, V3new, C3new = V2.new, V3.new, C3.new
    M.V2mt = { __index = V2.__index, __add = V2.__add, __sub = V2.__sub,
        __mul = V2.__mul, __div = V2.__div, __unm = V2.__unm,
        __eq = V2.__eq, __tostring = V2.__tostring }
    M.V3mt = { __index = V3.__index, __add = V3.__add, __sub = V3.__sub,
        __mul = V3.__mul, __div = V3.__div, __unm = V3.__unm,
        __eq = V3.__eq, __tostring = V3.__tostring }
    M.CFmt = { __index = CF.__index, __mul = CF.__mul, __add = CF.__add,
        __sub = CF.__sub, __eq = CF.__eq, __tostring = CF.__tostring }
    M.C3mt = { __index = C3.__index, __eq = C3.__eq,
        __tostring = C3.__tostring }
    M.Instmt = { __index = Inst.__index, __newindex = Inst.__newindex }

    M.errors = {}

    G.Vector2 = { new = V2new, zero = V2new(0, 0), one = V2new(1, 1) }
    G.Vector3 = { new = V3new, zero = V3new(0, 0, 0), one = V3new(1, 1, 1) }
    G.Color3 = { new = C3new, fromRGB = C3.fromRGB, fromHSV = C3.fromHSV,
        toHSV = function(c) return C3.ToHSV(c) end }
    G.CFrame = CF
    G.UDim = { new = function(s, o) return { Scale = s or 0, Offset = o or 0 } end }
    G.UDim2 = {
        new = function(xs, xo, ys, yo)
            return {
                X = { Scale = xs or 0, Offset = xo or 0 },
                Y = { Scale = ys or 0, Offset = yo or 0 },
            }
        end,
        fromOffset = function(x, y)
            return { X = { Scale = 0, Offset = x or 0 }, Y = { Scale = 0, Offset = y or 0 } }
        end,
        fromScale = function(x, y)
            return { X = { Scale = x or 0, Offset = 0 }, Y = { Scale = y or 0, Offset = 0 } }
        end,
    }
    G.ColorSequence = { new = Seq.new }
    G.NumberSequence = { new = Seq.new }
    G.NumberSequenceKeypoint = NSK
    G.ColorSequenceKeypoint = NSK
    G.NumberRange = NR
    G.Rect = { new = function(a, b, c, d) return { a, b, c, d } end }
    G.TweenInfo = { new = function(...) return { ... } end }
    G.RaycastParams = { new = function()
        return { FilterType = 0, FilterDescendantsInstances = {}, IgnoreWater = false,
            CollisionGroup = "Default", RespectCanCollide = false }
    end }
    G.OverlapParams = { new = function()
        return { FilterType = 0, FilterDescendantsInstances = {}, MaxParts = 100 }
    end }
    G.Enum = M.Enum
    G.Instance = { new = function(cls) return M.make(cls, {}, nil) end }
    G.typeof = function(v)
        if type(v) == "table" and rawget(v, "_class") then return "Instance" end
        return type(v)
    end

    G.task = {
        wait = function() return 0 end,
        spawn = function(f, ...) f(...) end,
        defer = function(f, ...)
            local args = { n = select("#", ...), ... }
            table.insert(M.deferred, function() f(unpack(args, 1, args.n)) end)
        end,
        delay = function(_, f, ...)
            local args = { n = select("#", ...), ... }
            table.insert(M.deferred, function() f(unpack(args, 1, args.n)) end)
        end,
        cancel = function() end,
    }
    M.deferred = {}
    G.wait = function() return 0 end
    G.spawn = function(f, ...) f(...) end
    G.tick = function() return os.clock() end
    G.time = function() return os.clock() end
    G.warn = function(...) end
    G.gethui = nil
    G.getrawmetatable = getmetatable
    G.setreadonly = function() return true end
    G.isreadonly = function() return false end
    G.getnamecallmethod = function() return "FindPartOnRay" end
    G.hookfunction = function(a, b) return a end
    G.restorefunction = function() return true end
    G.newcclosure = function(f) return f end
    G.checkcaller = function() return true end
    local genv = {}
    G.getgenv = function() return genv end
    G.getgc = function() return {} end
    G.syn = nil

    local services = {}
    local function service(name)
        if services[name] then return services[name] end
        local s = M.make(name, { Name = name }, nil)
        services[name] = s
        return s
    end

    -- HttpService
    local http = service("HttpService")
    http.JSONEncode = function(_, v) return "{}" end
    http.JSONDecode = function(_, raw) return M.jsonData or {} end
    http.GenerateGUID = function() return "guid" end

    -- TweenService
    local tween = service("TweenService")
    tween.Create = function(_, inst, info, props)
        -- TweenService:Create hard-errors when a key is not a property of the
        -- instance, or when the value has the wrong type; the tween then never
        -- plays and the effect silently does nothing.
        if strictEnabled and inst and type(inst) == "table" then
            local cls = rawget(inst, "_class")
            local sets = classMembers(cls)
            if sets.known then
                for k, v in pairs(props or {}) do
                    local info2 = debug.getinfo(2, "Sl")
                    local where = (info2 and info2.short_src or "?") .. ":" .. tostring(info2 and info2.currentline or 0)
                    if not sets.any[k] then
                        strictFails[#strictFails + 1] = {
                            class = cls, member = tostring(k), where = where,
                            tween = true, readonly = true,
                        }
                    else
                        local want = sets.types[k]
                        if want and not typeMatches(want, v) then
                            strictFails[#strictFails + 1] = {
                                class = cls, member = tostring(k), where = where,
                                tween = true, badType = want, gotType = type(v),
                            }
                        end
                    end
                end
            end
        end
        return {
            Play = function() end,
            Cancel = function() end,
            Completed = signal(),
        }
    end

    -- RunService
    local run = service("RunService")
    run.IsStudio = function() return false end
    run.IsClient = function() return true end
    run.IsServer = function() return false end

    -- UserInputService
    local uis = service("UserInputService")
    uis.GetMouseLocation = function() return V2new(200, 200) end
    uis.TouchEnabled = true
    uis.MouseEnabled = true
    uis.KeyboardEnabled = true
    uis.GamepadEnabled = false

    -- workspace / camera
    local cam = M.make("Camera", { Name = "Camera" }, nil)
    cam.ViewportSize = V2new(390, 844)
    cam.CFrame = CF.new(0, 8, 14)
    cam.FieldOfView = 70
    cam.WorldToViewportPoint = function(_, v)
        return V3new(195, 400, 10)
    end
    cam.ViewportPointToRay = function(_, x, y)
        return { Origin = V3new(0, 0, 0), Direction = V3new(0, 0, -1) }
    end
    local ws = M.make("Workspace", { Name = "Workspace", CurrentCamera = cam }, nil)
    ws.Raycast = function() return nil end
    ws.GetRealPhysicsFPS = function() return 60 end

    -- Players
    local players = service("Players")
    local playerGui = M.make("PlayerGui", { Name = "PlayerGui" }, nil)

    local function part(name, size, cf)
        return M.make("Part", {
            Name = name,
            Size = size or V3new(1, 1, 1),
            CFrame = cf or CF.new(0, 0, 0),
            Transparency = 0,
            Color = C3new(0.5, 0.5, 0.5),
            AssemblyLinearVelocity = V3new(0, 0, 0),
            Velocity = V3new(0, 0, 0),
            AssemblyAngularVelocity = V3new(0, 0, 0),
            Position = cf and cf.Position or V3new(0, 0, 0),
        }, nil)
    end

    -- An R6 rig at z offset `z`, so tests can spawn a "new character" the way
    -- CharacterAdded would deliver one.
    local function buildCharacter(name, z)
        z = z or 0
        local c = M.make("Model", { Name = name or "Tester" }, nil)
        part("HumanoidRootPart", V3new(2, 2, 1), CF.new(0, 3, z)).Parent = c
        part("Head", V3new(1.2, 1.2, 1.2), CF.new(0, 5, z)).Parent = c
        part("UpperTorso", V3new(2, 2, 1), CF.new(0, 3.6, z)).Parent = c
        part("Torso", V3new(2, 2, 1), CF.new(0, 3.6, z)).Parent = c
        part("RightHand", V3new(1, 1, 1), CF.new(1.6, 2.4, z)).Parent = c
        part("LeftHand", V3new(1, 1, 1), CF.new(-1.6, 2.4, z)).Parent = c
        part("Right Arm", V3new(1, 2, 1), CF.new(1.5, 3.2, z)).Parent = c
        -- MoveDirection/RootPart are engine-owned (read-only in the API
        -- dump), so they arrive with the Humanoid rather than being assigned.
        local h = M.make("Humanoid", {
            Name = "Humanoid",
            Health = 100,
            MaxHealth = 100,
            WalkSpeed = 16,
            JumpPower = 50,
            MoveDirection = V3new(0, 0, 0),
            RootPart = c:FindFirstChild("HumanoidRootPart"),
        }, c)
        return c, h
    end
    M.buildCharacter = buildCharacter
    local char, hum = buildCharacter("Tester", 0)

    local player = M.make("Player", {
        Name = "Tester",
        UserId = 12345,
        Character = char,
        PlayerGui = playerGui,
        Team = nil,
    }, nil)
    char.Parent = ws

    playerGui.Parent = player
    -- enemy player for aim / esp tests
    local echar, ehum = buildCharacter("Enemy", -18)
    echar.Parent = ws
    local enemy = M.make("Player", {
        Name = "Enemy", UserId = 999, Character = echar, Team = nil,
    }, nil)

    players.LocalPlayer = player
    players.GetPlayers = function() return { player, enemy } end
    players.GetPlayerFromCharacter = function() return player end
    players.FindFirstChild = function(self, n)
        if n == "LocalPlayer" then return player end
        return nil
    end

    local lighting = service("Lighting")
    lighting.ClockTime = 14
    lighting.Ambient = C3new(0.3, 0.3, 0.3)
    lighting.FogEnd = 100000
    lighting.Brightness = 2

    local sound = service("SoundService")

    local game_ = M.make("DataModel", { Name = "Game" }, nil)
    game_.IsLoaded = function() return true end
    game_.GetService = function(_, name)
        -- GetService on an unknown name is a hard error in Roblox.
        if strictEnabled then
            local dump = loadApiDump()
            if dump and dump.super[name] == nil then
                local info = debug.getinfo(2, "Sl")
                local where = (info and info.short_src or "?") .. ":" .. tostring(info and info.currentline or 0)
                strictFails[#strictFails + 1] = {
                    class = "DataModel", member = tostring(name), where = where,
                    badService = true,
                }
                return nil
            end
        end
        if name == "Workspace" then return ws end
        if name == "Players" then return players end
        if name == "RunService" then return run end
        if name == "UserInputService" then return uis end
        if name == "TweenService" then return tween end
        if name == "Lighting" then return lighting end
        if name == "SoundService" then return sound end
        if name == "HttpService" then return http end
        return service(name)
    end
    game_.FindFirstChild = function(_, n)
        if n == "Workspace" then return ws end
        return nil
    end

    G.game = game_
    G.workspace = ws
    G.Workspace = ws
    G.players = players

    M.ctx = {
        game = game_,
        ws = ws,
        cam = cam,
        player = player,
        players = players,
        enemy = enemy,
        char = char,
        humanoid = hum,
        buildCharacter = buildCharacter,
        run = run,
        uis = uis,
        playerGui = playerGui,
    }
    return M.ctx
end

return M
