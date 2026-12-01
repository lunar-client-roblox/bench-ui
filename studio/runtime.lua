-- studio/runtime.lua — lightweight Roblox-like runtime for the BENCH 3D studio.
-- Pure Lua 5.1. Implements the subset of the Roblox API that scene/FX scripts use:
-- Instance tree, Vector3/CFrame/Color3, Part shapes, Lighting, RunService ticks.
--
-- Design notes: this is intentionally NOT a Roblox emulator for gameplay. It is a
-- renderer-friendly scene graph: every BasePart stores Size + CFrame + Color and
-- the rasterizer tessellates it. Anything unrelated to rendering is a cheap stub so
-- existing scripts still load instead of erroring out.

local M = {}

local math3d = require("math3d")
local V3 = math3d.V3
local CFrame = math3d.CFrame
local Color3 = math3d.Color3

------------------------------------------------------------------
-- Enum
------------------------------------------------------------------
local function enumOf(name, values)
    local e = { EnumType = name }
    for _, v in ipairs(values) do
        local item = { Name = v, Value = _, EnumType = name }
        e[v] = item
    end
    return e
end

local Enum = setmetatable({
    Material = enumOf("Material", {
        "Plastic", "SmoothPlastic", "Neon", "Wood", "WoodPlanks", "Metal", "DiamondPlate",
        "Concrete", "Brick", "Granite", "Marble", "Slate", "Sand", "Fabric", "Grass",
        "Ice", "Glass", "ForceField", "CorrodedMetal", "Cobblestone", "Pebble",
    }),
    PartType = enumOf("PartType", { "Ball", "Block", "Cylinder", "Wedge", "CornerWedge" }),
    MeshType = enumOf("MeshType", { "Head", "Torso", "Wedge", "Sphere", "Cylinder", "Brick", "FileMesh" }),
    EasingStyle = enumOf("EasingStyle", { "Linear", "Sine", "Quad", "Cubic", "Elastic", "Bounce" }),
    EasingDirection = enumOf("EasingDirection", { "In", "Out", "InOut" }),
}, {
    __index = function(t, key)
        local e = setmetatable({ EnumType = key }, {
            __index = function(tt, item)
                if item == "GetEnumItems" then return function() return {} end end
                local v = setmetatable({ Name = item, Value = 0, EnumType = key },
                    { __tostring = function(vv) return key .. "." .. vv.Name end })
                rawset(tt, item, v)
                return v
            end,
        })
        rawset(t, key, e)
        return e
    end,
})

------------------------------------------------------------------
-- sequences / ranges (renderer only needs colour endpoints)
------------------------------------------------------------------
M.ColorSequence = {}
M.NumberSequence = {}
M.NumberRange = {}
M.NumberSequenceKeypoint = {}
M.ColorSequenceKeypoint = {}
function M.ColorSequence.new(a, b)
    -- Roblox accepts either (c0, c1) or a table of {Time=c, Value=c} keypoints
    if type(a) == "table" and a[1] then
        local kps = {}
        for i = 1, #a do kps[i] = { Time = a[i].Time or 0, Value = a[i].Value } end
        return { _kind = "ColorSequence", keypoints = kps, from = kps[1].Value,
            to = kps[#kps].Value }
    end
    return { _kind = "ColorSequence", from = a or Color3.new(1, 1, 1), to = b or a or Color3.new(1, 1, 1) }
end
function M.NumberSequence.new(a, b)
    if type(a) == "table" and a[1] then
        local kps = {}
        for i = 1, #a do kps[i] = { Time = a[i].Time or 0, Value = a[i].Value or 0 } end
        return { _kind = "NumberSequence", keypoints = kps, from = kps[1].Value,
            to = kps[#kps].Value }
    end
    return { _kind = "NumberSequence", from = a or 0, to = b or a or 0 }
end
function M.NumberRange.new(a, b)
    return { _kind = "NumberRange", Min = a or 0, Max = b or a or 0 }
end
function M.NumberSequenceKeypoint.new(t, v) return { Time = t, Value = v } end
function M.ColorSequenceKeypoint.new(t, v) return { Time = t, Value = v } end

------------------------------------------------------------------
-- Signals
------------------------------------------------------------------
local Signal = {}
Signal.__index = Signal
function Signal.new(name)
    return setmetatable({ name = name, _fns = {} }, Signal)
end
function Signal:Connect(fn)
    self._fns[#self._fns + 1] = fn
    local conn = { Connected = true }
    function conn:Disconnect() self.Connected = false end
    conn.disconnect = conn.Disconnect
    return conn
end
Signal.connect = Signal.Connect
function Signal:Once(fn) return self:Connect(fn) end
function Signal:Wait() return nil end
function Signal:Fire(...)
    for _, fn in ipairs(self._fns) do
        local ok, err = pcall(fn, ...)
        if not ok and M.onError then M.onError(err) end
    end
end

------------------------------------------------------------------
-- Instance
------------------------------------------------------------------
local BasePart, Model -- forward
local Inst = {}
Inst.__index = function(t, k)
    if k == "Parent" then return rawget(t, "_parent") end
    if k == "ClassName" then return rawget(t, "_class") end
    local p = rawget(t, "_props")
    local v = p[k]
    if v ~= nil then return v end
    -- BasePart.Position / Rotation / Orientation are views onto CFrame in Roblox
    local cls0 = rawget(t, "_class")
    if M._isaIs3d[cls0] then
        if k == "Position" then
            local cf = p.CFrame
            return cf and cf.Position or V3.new(0, 0, 0)
        end
        if k == "Rotation" then
            local cf = p.CFrame
            return cf and cf.Rotation or CFrame.new()
        end
        if k == "Orientation" then
            local cf = p.CFrame
            if not cf then return V3.new(0, 0, 0) end
            local look = cf.LookVector
            local yaw = math.atan2(-look.x, -look.z)
            local pitch = math.asin(math.max(-1, math.min(1, look.y)))
            return V3.new(math.deg(pitch), math.deg(yaw), 0)
        end
        if k == "Velocity" then return V3.new(0, 0, 0) end
        if k == "AssemblyLinearVelocity" then return V3.new(0, 0, 0) end
        if k == "Massless" then return false end
    end
    local m = Inst.methods[k]
    if m then return m end
    local sig = rawget(t, "_signals")
    local s = sig[k]
    if s then return s end
    -- Roblox instances expose dozens of signals; create them on demand
    if type(k) == "string" and M._signalNames[k] then
        local ns = Signal.new(k)
        sig[k] = ns
        return ns
    end
    local d = M._defaultProps[rawget(t, "_class")]
    return d and d[k] or nil
end

Inst.__newindex = function(t, k, v)
    local p = rawget(t, "_props")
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
            local added = rawget(v, "_signals").ChildAdded
            if added then added:Fire(t) end
        end
        return
    end
    local cls = rawget(t, "_class")
    -- only 3D instances treat Position/Size as world vectors; GUI keeps UDim2 as-is
    local is3d = (M._isa[cls] and M._isaIs3d[cls]) or false
    if is3d and k == "Position" then
        local cf = p.CFrame or CFrame.new()
        p.CFrame = CFrame.new(v) * cf.Rotation
        return
    end
    if k == "CFrame" and (is3d or cls == "Camera") then
        p.CFrame = v
        return
    end
    if k == "Size" and is3d then
        p.Size = v
        p._tess = nil
        return
    end
    p[k] = v
    if (k == "Shape" or k == "Color" or k == "Material") then p._tess = nil end
end

Inst.methods = {}
function Inst.methods:IsA(cls)
    local chain = M._isa[rawget(self, "_class")]
    if not chain then return cls == rawget(self, "_class") or cls == "Instance" end
    for _, v in ipairs(chain) do
        if v == cls then return true end
    end
    return false
end
function Inst.methods:GetChildren()
    local out = {}
    local kids = rawget(self, "_children")
    for i = 1, #kids do out[i] = kids[i] end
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
function Inst.methods:IsDescendantOf(other)
    local p = rawget(self, "_parent")
    while p do
        if p == other then return true end
        p = rawget(p, "_parent")
    end
    return false
end
function Inst.methods:WaitForChild(name)
    return self:FindFirstChild(name) or M.new("Folder", { Name = name }, self)
end
function Inst.methods:Destroy()
    for _, c in ipairs(self:GetChildren()) do c:Destroy() end
    self.Parent = nil
    rawset(self, "_destroyed", true)
end
function Inst.methods:ClearAllChildren()
    for _, c in ipairs(self:GetChildren()) do c:Destroy() end
end
function Inst.methods:SetAttribute(k, v)
    rawget(self, "_props")["_attr_" .. k] = v
end
function Inst.methods:GetAttribute(k) return rawget(self, "_props")["_attr_" .. k] end
function Inst.methods:GetPropertyChangedSignal(k)
    local sig = rawget(self, "_signals")
    if not sig["pc_" .. k] then sig["pc_" .. k] = Signal.new(k) end
    return sig["pc_" .. k]
end
function Inst.methods:GetPivot()
    local p = rawget(self, "_props")
    return p.CFrame or CFrame.new()
end
function Inst.methods:PivotTo(cf)
    local p = rawget(self, "_props")
    local old = p.CFrame
    if not old then
        -- a Model with no explicit CFrame still has a pivot: Roblox uses the
        -- primary part, else the bounding-box centre. Derive it from children
        -- so PivotTo actually MOVES the parts instead of only storing a number.
        local kids = self:GetDescendants()
        local sum, n = V3.new(0, 0, 0), 0
        local primary = p.PrimaryPart
        for _, c in ipairs(kids) do
            if c:IsA("BasePart") then
                local cp = rawget(c, "_props")
                if primary and c == primary then
                    sum, n = cp.CFrame.Position, 1
                    break
                end
                sum = sum + cp.CFrame.Position
                n = n + 1
            end
        end
        old = CFrame.new(n > 0 and (sum / n) or V3.new(0, 0, 0))
    end
    local delta = cf * old:Inverse()
    for _, c in ipairs(self:GetDescendants()) do
        if c:IsA("BasePart") then
            rawget(c, "_props").CFrame = delta * rawget(c, "_props").CFrame
        end
    end
    p.CFrame = cf
end
function Inst.methods:GetBoundingBox()
    local minV, maxV
    for _, c in ipairs(self:GetDescendants()) do
        if c:IsA("BasePart") then
            local p = rawget(c, "_props")
            local pos, half = (p.CFrame or CFrame.new()).Position, (p.Size or V3.one) / 2
            local a, b = pos - half, pos + half
            if not minV then
                minV, maxV = a, b
            else
                minV = V3.new(math.min(minV.x, a.x), math.min(minV.y, a.y), math.min(minV.z, a.z))
                maxV = V3.new(math.max(maxV.x, b.x), math.max(maxV.y, b.y), math.max(maxV.z, b.z))
            end
        end
    end
    if not minV then return CFrame.new(), V3.one end
    return CFrame.new((minV + maxV) / 2), maxV - minV
end
function Inst.methods:GetFullName()
    local parts, node = {}, self
    while node and node ~= M.game do
        table.insert(parts, 1, rawget(node, "_props").Name or "?")
        node = rawget(node, "_parent")
    end
    return table.concat(parts, ".")
end
function Inst.methods:GetMass() return 1 end
function Inst.methods:GetMouse()
    if not M._mouse then
        local mouse = M.new("Folder", { Name = "Mouse" })
        mouse.Target = nil
        mouse.TargetFilter = nil
        mouse.Hit = CFrame.new()
        mouse.UnitRay = { Origin = V3.new(0, 6, 12), Direction = V3.new(0, 0, -1), Unit = V3.new(0, 0, -1) }
        mouse.X = 640
        mouse.Y = 360
        mouse.Icon = ""
        mouse.Move = Signal.new("Move")
        mouse.Button1Down = Signal.new("Button1Down")
        mouse.Button1Up = Signal.new("Button1Up")
        mouse.KeyDown = Signal.new("KeyDown")
        mouse.KeyUp = Signal.new("KeyUp")
        mouse.Idle = Signal.new("Idle")
        mouse.WheelForward = Signal.new("WheelForward")
        mouse.WheelBackward = Signal.new("WheelBackward")
        M._mouse = mouse
    end
    return M._mouse
end
function Inst.methods:MoveTo() end
function Inst.methods:SetPrimaryPartCFrame(cf) self:PivotTo(cf) end
function Inst.methods:Clone()
    local props = {}
    for k, v in pairs(rawget(self, "_props")) do props[k] = v end
    local copy = M.new(rawget(self, "_class"), props, nil)
    for _, c in ipairs(self:GetChildren()) do
        local cc = c:Clone()
        cc.Parent = copy
    end
    return copy
end

M._defaultProps = {}
M._isa = {}
M._isaIs3d = {}

-- every signal name Roblox exposes that scripts commonly connect to
M._signalNames = {}
for _, n in ipairs({
    "Activated", "MouseButton1Click", "MouseButton1Down", "MouseButton1Up",
    "MouseEnter", "MouseLeave", "MouseMoved", "InputBegan", "InputChanged", "InputEnded",
    "TouchTap", "TouchLongPress", "TouchPan", "TouchPinch", "TouchRotate", "TouchSwipe",
    "Changed", "ChildAdded", "ChildRemoved", "DescendantAdded", "DescendantRemoving",
    "AncestryChanged", "Destroying", "SelectionChanged",
    "CharacterAdded", "CharacterRemoving", "CharacterAppearanceLoaded",
    "PlayerAdded", "PlayerRemoving", "PlayersLoaded",
    "Died", "HealthChanged", "StateChanged", "Running", "Jumping", "Landed",
    "Seated", "Climbing", "Swimming", "FreeFalling", "GettingUp", "FallingDown",
    "Touched", "TouchEnded", "TouchStarted", "Contact", "Collision",
    "Equipped", "Unequipped", "ToolActivated", "Deactivated",
    "Loaded", "Unloaded", "Completed", "Played", "Ended", "Paused", "Resumed", "Looped",
    "Heartbeat", "Stepped", "RenderStepped", "PreRender", "PreSimulation", "PostSimulation",
    "Focused", "FocusLost", "TextChanged", "ReturnPressedFromOnScreenKeyboard",
    "GetPropertyChangedSignal", "AttributeChanged", "MouseWheelBackward", "MouseWheelForward",
    "JumpRequest", "CameraChanged", "ViewportSizeChanged", "WindowFocusReleased",
    "WindowFocused", "Stopped", "RunningChanged", "ActiveChanged",
}) do
    M._signalNames[n] = true
end

local function defisa(cls, ...)
    local list = { cls }
    for _, v in ipairs({ ... }) do list[#list + 1] = v end
    M._isa[cls] = list
end
defisa("Instance")
for _, cls in ipairs({ "Part", "WedgePart", "MeshPart", "TrussPart", "SpawnLocation" }) do
    defisa(cls, "BasePart", "PVInstance", "Instance")
    M._isaIs3d[cls] = true
end
defisa("Model", "PVInstance", "Instance")
defisa("Folder", "Instance")
defisa("Camera", "Instance")
defisa("PointLight", "Light", "Instance")
defisa("SpotLight", "Light", "Instance")
defisa("SurfaceLight", "Light", "Instance")
defisa("ParticleEmitter", "Instance")
defisa("Beam", "Instance")
defisa("Trail", "Instance")
defisa("Sparkles", "Instance")
defisa("Highlight", "Instance")
defisa("Attachment", "Instance")
defisa("SpecialMesh", "DataModelMesh", "Instance")
defisa("Humanoid", "Instance")
defisa("Sky", "Instance")
defisa("Atmosphere", "Instance")
defisa("ColorCorrectionEffect", "PostEffect", "Instance")
defisa("BloomEffect", "PostEffect", "Instance")
defisa("ScreenGui", "LayerCollector", "Instance")
defisa("Sound", "Instance")
defisa("WorldModel", "Instance")

local defaults = {
    Part = { Size = V3.new(4, 1, 2), CFrame = CFrame.new(), Color = Color3.fromRGB(163, 162, 165),
        Transparency = 0, Material = Enum.Material.Plastic, Shape = Enum.PartType.Block,
        Anchored = false, CanCollide = true, Visible = true, Name = "Part" },
    WedgePart = { Size = V3.new(2, 1, 2), CFrame = CFrame.new(), Color = Color3.fromRGB(163, 162, 165),
        Transparency = 0, Material = Enum.Material.Plastic, Anchored = false, Name = "Wedge" },
    MeshPart = { Size = V3.one, CFrame = CFrame.new(), Color = Color3.fromRGB(163, 162, 165),
        Transparency = 0, Name = "MeshPart" },
    Model = { Name = "Model" },
    Folder = { Name = "Folder" },
    Camera = { CFrame = CFrame.lookAt(V3.new(0, 6, 18), V3.new(0, 2, 0)),
        FieldOfView = 60, Name = "Camera",
        ViewportSize = math3d.Vector2.new(1280, 720) },
    PointLight = { Color = Color3.new(1, 1, 1), Brightness = 1, Range = 8, Name = "PointLight" },
    ParticleEmitter = { Rate = 20, Name = "ParticleEmitter", Enabled = true },
    Beam = { Name = "Beam" },
    Trail = { Name = "Trail" },
    Sparkles = { Name = "Sparkles" },
    Highlight = { Name = "Highlight" },
    Attachment = { Name = "Attachment", CFrame = CFrame.new() },
    SpecialMesh = { Name = "Mesh", MeshType = Enum.MeshType.Brick, Scale = V3.one, Offset = V3.zero },
    Humanoid = { Name = "Humanoid", Health = 100, MaxHealth = 100, WalkSpeed = 16 },
    Sky = { Name = "Sky" },
    Atmosphere = { Name = "Atmosphere" },
    Sound = { Name = "Sound", Volume = 0.5 },
    ScreenGui = { Name = "ScreenGui", Enabled = true },
    WorldModel = { Name = "WorldModel" },
}
for cls, props in pairs(defaults) do M._defaultProps[cls] = props end

function M.new(class, props, parent)
    local chain = M._isa[class]
    if not chain then defisa(class, "Instance") end
    local is3d = M._isaIs3d[class] or class == "Camera"
    local t = setmetatable({
        _class = class,
        _props = {},
        _children = {},
        _signals = {},
        _parent = nil,
    }, Inst)
    local d = M._defaultProps[class]
    if d then
        for k, v in pairs(d) do rawget(t, "_props")[k] = v end
    end
    if props then
        for k, v in pairs(props) do
            if k ~= "Parent" then t[k] = v end
        end
    end
    if is3d and not rawget(t, "_props").CFrame then
        rawget(t, "_props").CFrame = CFrame.new()
    end
    if parent then t.Parent = parent end
    return t
end

------------------------------------------------------------------
-- world / services
------------------------------------------------------------------
function M.createWorld()
    local world = {}

    local workspace = M.new("Model", { Name = "Workspace" })
    world.workspace = workspace
    world.parts = {}

    local camera = M.new("Camera", { Name = "Camera" })
    workspace.CurrentCamera = camera
    world.camera = camera

    local lighting = M.new("Folder", { Name = "Lighting" })
    lighting.Ambient = Color3.fromRGB(96, 96, 110)
    lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 140)
    lighting.Brightness = 2
    lighting.FogColor = Color3.fromRGB(120, 130, 160)
    lighting.FogStart = 0
    lighting.FogEnd = 100000
    lighting.ClockTime = 14
    lighting.GlobalShadows = true
    world.lighting = lighting

    local runService = M.new("Folder", { Name = "RunService" })
    runService.RenderStepped = Signal.new("RenderStepped")
    runService.Heartbeat = Signal.new("Heartbeat")
    runService.Stepped = Signal.new("Stepped")
    world.runService = runService

    local players = M.new("Folder", { Name = "Players" })
    local localPlayer = M.new("Folder", { Name = "LocalPlayer" })
    localPlayer.UserId = 1
    localPlayer.DisplayName = "StudioTester"
    localPlayer.Name = "StudioTester"
    localPlayer.Team = nil
    localPlayer.CharacterAdded = Signal.new("CharacterAdded")
    localPlayer.CharacterRemoving = Signal.new("CharacterRemoving")
    localPlayer.Character = nil
    localPlayer.PlayerGui = M.new("Folder", { Name = "PlayerGui" })
    localPlayer.PlayerGui.Parent = localPlayer
    localPlayer.PlayerScripts = M.new("Folder", { Name = "PlayerScripts" })
    localPlayer.PlayerScripts.Parent = localPlayer
    players.LocalPlayer = localPlayer
    players.GetPlayers = function() return { localPlayer } end
    players.GetPlayerFromCharacter = function(_, c)
        if localPlayer.Character == c then return localPlayer end
        return nil
    end
    players.PlayerAdded = Signal.new("PlayerAdded")
    players.PlayerRemoving = Signal.new("PlayerRemoving")
    world.players = players
    world.localPlayer = localPlayer

    local services = {
        Workspace = workspace,
        Lighting = lighting,
        RunService = runService,
        Players = players,
        SoundService = M.new("Folder", { Name = "SoundService" }),
        UserInputService = (function()
            local uis = M.new("Folder", { Name = "UserInputService" })
            uis.InputBegan = Signal.new("InputBegan")
            uis.InputChanged = Signal.new("InputChanged")
            uis.InputEnded = Signal.new("InputEnded")
            uis.TouchStarted = Signal.new("TouchStarted")
            uis.GetMouseLocation = function() return { X = 480, Y = 270 } end
            uis.GetFocusedTextBox = function() return nil end
            uis.MouseBehavior = 0
            uis.MouseIconEnabled = true
            uis.TouchEnabled = false
            uis.KeyboardEnabled = true
            uis.GamepadEnabled = false
            uis.IsKeyDown = function() return false end
            uis.GetKeysPressed = function() return {} end
            return uis
        end)(),
        ContextActionService = M.new("Folder", { Name = "ContextActionService" }),
        StarterGui = M.new("Folder", { Name = "StarterGui" }),
        CoreGui = M.new("Folder", { Name = "CoreGui" }),
        GuiService = M.new("Folder", { Name = "GuiService" }),
        ReplicatedStorage = M.new("Folder", { Name = "ReplicatedStorage" }),
        Workspace = workspace,
        TweenService = { Create = function() return { Play = function() end } end },
        Debris = { AddItem = function(_, inst, t) inst._debrisAt = t end },
        HttpService = { JSONEncode = function() return "{}" end, GenerateGUID = function() return "guid" end },
    }

    local game = M.new("Folder", { Name = "Game" })
    game.GetService = function(_, name) return services[name] or M.new("Folder", { Name = name }) end
    game.IsLoaded = function() return true end
    game.Loaded = Signal.new("Loaded")
    game.Closed = Signal.new("Closed")
    game.BindToClose = function() end
    game.Workspace = workspace
    game.Lighting = lighting
    world.game = game
    world.services = services
    world.time = 0
    world.tick = 0

    -- collect renderable parts lazily each frame
    function world:collectParts()
        local out = {}
        for _, inst in ipairs(workspace:GetDescendants()) do
            if inst:IsA("BasePart") then
                local p = rawget(inst, "_props")
                if p.Visible ~= false and (p.Transparency or 0) < 1 and p.Size and p.CFrame then
                    out[#out + 1] = inst
                end
            end
        end
        return out
    end

    function world:attachCharacter(rig)
        world.character = rig
        world.localPlayer.Character = rig.model
        world.localPlayer.CharacterAdded:Fire(rig.model)
    end

    function world:step(dt)
        world.time = world.time + dt
        world.tick = world.tick + 1
        runService.RenderStepped:Fire(dt)
        runService.Stepped:Fire(world.time, dt)
        runService.Heartbeat:Fire(dt)
    end

    return world
end

------------------------------------------------------------------
-- the global env handed to user scripts
------------------------------------------------------------------
function M.env(world)
    local env = {}
    local function copyTable(src)
        local t = {}
        for k, v in pairs(src) do t[k] = v end
        return t
    end

    env.print = print
    env.warn = function(...) io.stderr:write("warn: ", ...) io.stderr:write("\n") end
    env.error = error
    env.assert = assert
    env.pcall = pcall
    env.xpcall = xpcall
    env.select = select
    env.type = type
    env.tonumber = tonumber
    env.tostring = tostring
    env.pairs = pairs
    env.ipairs = ipairs
    env.next = next
    env.unpack = unpack
    env.rawget = rawget
    env.rawset = rawset
    env.setmetatable = setmetatable
    env.getmetatable = getmetatable
    env.math = copyTable(math)
    -- Roblox/Luau math extensions that Roblox scripts rely on
    env.math.clamp = function(v, lo, hi)
        if v < lo then return lo end
        if v > hi then return hi end
        return v
    end
    env.math.round = function(v) return math.floor(v + 0.5) end
    env.math.sign = function(v)
        if v > 0 then return 1 end
        if v < 0 then return -1 end
        return 0
    end
    env.math.lerp = function(a, b, t) return a + (b - a) * t end
    env.math.map = function(v, a1, b1, a2, b2)
        if a1 == b1 then return a2 end
        local t = (v - a1) / (b1 - a1)
        return a2 + (b2 - a2) * t
    end
    env.math.noise = function(x, y, z)
        local s = math.sin(x * 12.9898 + y * 78.233 + (z or 0) * 37.719) * 43758.5453
        return s - math.floor(s)
    end
    env.math.randomseed = math.randomseed
    env.bit32 = env.bit32 or {
        band = function(a, b) return a % 2 == 1 and b % 2 == 1 and 1 or 0 end,
        bor = function(a, b) return (a % 2 == 1 or b % 2 == 1) and 1 or 0 end,
    }
    env.string = string
    env.table = table
    env.os = { clock = os.clock, time = os.time, date = os.date }
    env.coroutine = coroutine

    env.Vector3 = V3
    env.Vector2 = math3d.Vector2
    env.CFrame = CFrame
    env.Color3 = Color3
    env.Enum = Enum
    env.Instance = { new = M.new }
    env.ColorSequence = M.ColorSequence
    env.NumberSequence = M.NumberSequence
    env.NumberRange = M.NumberRange
    env.NumberSequenceKeypoint = M.NumberSequenceKeypoint
    env.ColorSequenceKeypoint = M.ColorSequenceKeypoint
    env.Rect = { new = function(x, y, w, h) return { X = x, Y = y, Width = w, Height = h } end }
    env.UDim2 = { new = function() return {} end, fromScale = function() return {} end,
        fromOffset = function() return {} end }
    env.UDim = { new = function() return {} end }
    env.TweenInfo = { new = function() return {} end }

    env.RunService = world.runService
    env.Lighting = world.services.Lighting
    env.Players = world.services.Players
    env.players = world.services.Players
    env.Lighting = world.services.Lighting
    env.workspace = world.workspace
    env.Workspace = world.workspace
    env.game = world.game
    env.Game = world.game
    env.script = M.new("Folder", { Name = "Script" })
    env.tick = function() return world.time end
    env.time = function() return world.time end
    env.wait = function() return 0 end
    env.task = {
        wait = function() return 0 end,
        spawn = function(fn, ...) return fn(...) end,
        defer = function(fn, ...) return fn(...) end,
        delay = function() end,
    }
    env.delay = function() end
    env.spawn = function(fn) fn() end
    env.Random = { new = function(seed) return math3d.RNG.new(seed or 1) end }
    -- In Roblox _G is a SHARED table, separate from this chunk's environment:
    -- `function foo()` does NOT put foo in _G. Aliasing _G to env here hid a
    -- regression where expansions were looked up as _G[name] and every one
    -- reported MISSING (empty AURA tab, no aura / sky / rain at all).
    local sharedG = {}
    env._G = sharedG
    env.shared = sharedG
    env.getgenv = function() return sharedG end
    -- studio-only authoring API (not part of Roblox)
    env.Studio = {}
    env.getgenv = function() return env end
    env.require = function() error("require is disabled in the studio sandbox", 2) end

    return env
end

M.Signal = Signal
M.Enum = Enum

return M
