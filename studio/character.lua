-- studio/character.lua — test character rigs for the BENCH studio.
-- Classic R6 blocky rig using Roblox canonical part sizes, plus cosmetic details
-- (hair, sleeves, shoes, face) so renders read like an actual avatar.
-- Pure Lua 5.1.

local M = {}

local math3d = require("math3d")
local runtime = require("runtime")
local V3 = math3d.V3
local CFrame = math3d.CFrame
local Color3 = math3d.Color3

local SKIN = Color3.fromRGB(244, 204, 66)
local SHIRT = Color3.fromRGB(44, 92, 186)
local PANTS = Color3.fromRGB(46, 122, 70)
local HAIR = Color3.fromRGB(58, 38, 26)
local SHOE = Color3.fromRGB(32, 34, 44)
local EYE = Color3.fromRGB(18, 18, 24)

function M.colors(skin, shirt, pants)
    return {
        skin = skin or SKIN,
        shirt = shirt or SHIRT,
        pants = pants or PANTS,
        hair = HAIR,
        shoe = SHOE,
    }
end

-- details live in a table so pose() can rebuild their CFrame from bones
local function buildDetails(rig, opts)
    local cols = opts.colors or M.colors()
    local s = opts.scale or 1
    local model = rig.model

    local function add(name, size, parentName, relOffset, color, material, relRot)
        local parentPart = rig.parts[parentName]
        local baseCf = rawget(parentPart, "_props").CFrame
        local cf = baseCf * CFrame.new(relOffset * s)
        if relRot then cf = cf * relRot end
        local p = runtime.new("Part", {
            Name = name,
            Size = size * s,
            CFrame = cf,
            Color = color,
            Material = material or runtime.Enum.Material.SmoothPlastic,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
        }, model)
        rig.details[#rig.details + 1] = {
            part = p,
            parent = parentName,
            offset = relOffset,
            rot = relRot,
        }
        return p
    end

    -- face (front of head is +Z since the rig faces +Z in studio renders)
    add("EyeL", V3.new(0.26, 0.32, 0.12), "Head", V3.new(-0.34, 0.07, -0.50), EYE)
    add("EyeR", V3.new(0.26, 0.32, 0.12), "Head", V3.new(0.34, 0.07, -0.50), EYE)
    add("Mouth", V3.new(0.62, 0.12, 0.10), "Head", V3.new(0, -0.26, -0.50),
        Color3.fromRGB(150, 74, 74))
    add("BrowL", V3.new(0.30, 0.07, 0.09), "Head", V3.new(-0.34, 0.30, -0.51), HAIR)
    add("BrowR", V3.new(0.30, 0.07, 0.09), "Head", V3.new(0.34, 0.30, -0.51), HAIR)

    -- hair cap sitting on top and around the back
    add("Hair", V3.new(2.08, 0.34, 1.10), "Head", V3.new(0, 0.56, 0.02), cols.hair)
    add("HairBack", V3.new(2.06, 0.92, 0.20), "Head", V3.new(0, 0.10, 0.53), cols.hair)
    add("HairFringe", V3.new(2.04, 0.22, 0.16), "Head", V3.new(0, 0.40, -0.50), cols.hair)

    -- shirt sleeves over the upper half of each arm
    add("SleeveL", V3.new(1.04, 0.86, 1.04), "Left Arm", V3.new(0, 0.56, 0), cols.shirt)
    add("SleeveR", V3.new(1.04, 0.86, 1.04), "Right Arm", V3.new(0, 0.56, 0), cols.shirt)

    -- collar + belt + shoes
    add("Collar", V3.new(1.30, 0.20, 1.06), "Torso", V3.new(0, 0.94, 0), cols.shirt)
    add("Belt", V3.new(2.04, 0.24, 1.04), "Torso", V3.new(0, -0.74, 0), SHOE)
    add("ShoeL", V3.new(1.04, 0.26, 1.24), "Left Leg", V3.new(0, -0.88, 0.06), SHOE)
    add("ShoeR", V3.new(1.04, 0.26, 1.24), "Right Leg", V3.new(0, -0.88, 0.06), SHOE)
end

-- Builds an R6 rig standing on the ground plane at `origin`.
function M.buildR6(world, opts)
    opts = opts or {}
    local origin = opts.origin or V3.new(0, 3, 0)
    local scale = opts.scale or 1
    local cols = opts.colors or M.colors()
    local parent = opts.parent or world.workspace
    local name = opts.name or "TestCharacter"

    local model = runtime.new("Model", { Name = name }, parent)
    rawget(model, "_props").CFrame = CFrame.new(origin)

    local parts = {}
    local function mk(partName, size, localOffset, color)
        local cf = CFrame.new(origin) * CFrame.new(localOffset * scale)
        local p = runtime.new("Part", {
            Name = partName,
            Size = size * scale,
            CFrame = cf,
            Color = color,
            Material = runtime.Enum.Material.SmoothPlastic,
            Shape = runtime.Enum.PartType.Block,
            Anchored = true,
            CanCollide = false,
            CanQuery = false,
            CanTouch = false,
        }, model)
        parts[partName] = p
        return p
    end

    mk("Torso", V3.new(2, 2, 1), V3.new(0, 0, 0), cols.shirt)
    mk("Head", V3.new(2, 1, 1), V3.new(0, 1.5, 0), cols.skin)
    mk("Left Arm", V3.new(1, 2, 1), V3.new(-1.5, 0, 0), cols.skin)
    mk("Right Arm", V3.new(1, 2, 1), V3.new(1.5, 0, 0), cols.skin)
    mk("Left Leg", V3.new(1, 2, 1), V3.new(-0.5, -2, 0), cols.pants)
    mk("Right Leg", V3.new(1, 2, 1), V3.new(0.5, -2, 0), cols.pants)

    local rig = {
        model = model,
        parts = parts,
        details = {},
        origin = origin,
        scale = scale,
        height = 5 * scale,
        root = model,
        colors = cols,
    }
    buildDetails(rig, { colors = cols, scale = scale })

    runtime.new("Humanoid", { Name = "Humanoid" }, model)
    runtime.new("Part", {
        Name = "HumanoidRootPart",
        Size = V3.new(2, 2, 1) * scale,
        CFrame = CFrame.new(origin),
        Transparency = 1,
        Anchored = true,
        CanCollide = false,
        Color = Color3.new(1, 1, 1),
    }, model)

    -- a named attachment point other scripts/FX may look for
    local torso = parts["Torso"]
    runtime.new("Attachment", {
        Name = "RootAttachment",
        CFrame = CFrame.new(),
    }, torso)

    return rig
end

-- Animates the rig: breathing sway, optional walk cycle, lean and head turn.
-- pose = { phase = seconds, walk = 0..1, lean = radians, turn = radians,
--          headTurn = radians, sway = multiplier }
function M.poseR6(rig, pose)
    pose = pose or {}
    local t = pose.phase or 0
    local walk = pose.walk or 0
    local scale = rig.scale
    local parts = rig.parts

    local bob = math.sin(t * 2.1) * 0.06 * scale
    local swayAmt = math.sin(t * 1.3) * math.rad(2.2) * (1 - walk * 0.5)

    -- Roblox rigs face -Z, so add 180deg for "turn = 0 means facing +Z"
    local root = CFrame.new(rig.origin)
        * CFrame.new(0, bob, 0)
        * CFrame.Angles(0, math.pi + (pose.turn or 0), 0)
    local lean = pose.lean or 0
    root = root * CFrame.Angles(lean * 0.3, 0, swayAmt * 0.4)

    local legSwing = math.sin(t * 6.2) * math.rad(24) * walk
    local armSwing = math.sin(t * 6.2) * math.rad(28) * walk

    local function bone(name, localOffset, rot)
        local p = parts[name]
        local cf = root * CFrame.new(localOffset * scale)
        if rot then cf = cf * rot end
        rawget(p, "_props").CFrame = cf
        rawget(p, "_props")._tess = nil
        return cf
    end

    bone("Torso", V3.new(0, 0, 0))
    bone("Head", V3.new(0, 1.5, 0), CFrame.Angles(0, pose.headTurn or 0, 0))
    bone("Left Arm", V3.new(-1.5, 0, 0), CFrame.Angles(armSwing, 0, 0))
    bone("Right Arm", V3.new(1.5, 0, 0), CFrame.Angles(-armSwing, 0, 0))
    bone("Left Leg", V3.new(-0.5, -2, 0), CFrame.Angles(-legSwing, 0, 0))
    bone("Right Leg", V3.new(0.5, -2, 0), CFrame.Angles(legSwing, 0, 0))

    -- details follow their parent bone exactly
    for _, d in ipairs(rig.details) do
        local parentPart = parts[d.parent]
        local baseCf = rawget(parentPart, "_props").CFrame
        local cf = baseCf * CFrame.new(d.offset * scale)
        if d.rot then cf = cf * d.rot end
        local pr = rawget(d.part, "_props")
        pr.CFrame = cf
        pr._tess = nil
    end

    local hrp = rig.model:FindFirstChild("HumanoidRootPart")
    if hrp then rawget(hrp, "_props").CFrame = root end

    rig.rootCFrame = root
    return root
end

-- Convenience: attach a weapon/tool block to the right hand for scale checking.
function M.holdTool(rig, size, color)
    local handPos = rig.parts["Right Arm"]
    local baseCf = rawget(handPos, "_props").CFrame
    return runtime.new("Part", {
        Name = "TestTool",
        Size = size or V3.new(0.4, 3.2, 0.4),
        CFrame = baseCf * CFrame.new(0, -1.2, 0.7),
        Color = color or Color3.fromRGB(180, 190, 210),
        Material = runtime.Enum.Material.Metal,
        Anchored = true,
        CanCollide = false,
    }, rig.model)
end

return M
