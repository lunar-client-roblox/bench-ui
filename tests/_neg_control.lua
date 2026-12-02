-- Negative control: the strict checker must actually catch bad writes.
-- If this ever passes with 0 violations, the guard has silently stopped
-- working and "STRICT FAIL COUNT: 0" in run_strict.lua means nothing.
package.path = "./tests/?.lua;" .. package.path
local M = require("mock_roblox")
M.install()
M.enableStrict()

local f = M.make("Frame")
f.Stroke = "x"                      -- no such member on Frame
f.Size = UDim2.new(0, 10, 0, 10)    -- valid
f.Name = "ok"                       -- valid (engine-owned)
f.Visible = true                    -- valid, inherited from GuiObject
f.Visible = "yes"                   -- wrong type

local s = M.make("TextLabel")
s.TextBounds = 5                    -- read-only
s.Text = "hi"                       -- valid
s.FontSize = Enum.FontSize.Size14   -- valid enum
s.FontSize = 14                     -- although int-like, not an EnumItem

local p = M.make("Part")
p.Anchored = true                   -- valid, inherited from BasePart
p.Weld = 1                          -- no such member
p.Size = Vector3.new(1, 2, 3)       -- valid
p.Size = UDim2.new(0, 1, 0, 1)      -- wrong type

local read = M.make("Part")
local _ = read.NotAThing            -- no such member (read)

local _ = M.make("Part")            -- valid
local _ = M.make("Frame")           -- valid
local _ = M.make("Partt")           -- no such class

-- Enum refs are also fatal when wrong: "Y is not a valid member of Enum.X"
local _ = Enum.Material.Plastic     -- valid
local _ = Enum.NormalId.Top         -- valid
local _ = Enum.PartType.Banana      -- no such item on Enum.PartType
local _ = Enum.NoSuchEnum.Thing     -- no such enum (2 violations: enum + item)

-- GetService and TweenService:Create fail hard the same way
local okSvc = pcall(function() return game:GetService("RunService") end)   -- valid
local okSvc2 = pcall(function() return game:GetService("NoSuchService") end) -- bad service
local tw = game:GetService("TweenService")
local f2 = M.make("Frame")
tw:Create(f2, TweenInfo.new(1), { Size = UDim2.new(0, 1, 0, 1) })          -- valid
tw:Create(f2, TweenInfo.new(1), { NotAProp = 1 })                          -- bad key
tw:Create(f2, TweenInfo.new(1), { Size = Vector3.new(1, 1, 1) })           -- wrong type

local caught = M.strictSummary()
for _, v in ipairs(caught) do
    local why
    if v.tween and v.badType then
        why = "tween: " .. v.badType .. " expected, got " .. tostring(v.gotType)
    elseif v.tween then
        why = "tween: no such member"
    elseif v.badType then
        why = v.badType .. " expected, got " .. tostring(v.gotType)
    elseif v.badClass then
        why = "no such class"
    elseif v.badService then
        why = "no such service"
    elseif v.badEnum then
        why = "no such enum"
    elseif v.badEnumItem then
        why = "no such enum item"
    elseif v.read then
        why = "no such member (read)"
    elseif v.readonly then
        why = "read-only"
    else
        why = "no such member"
    end
    print(("CAUGHT %s.%s  (%s)"):format(v.class, v.member, why))
end

-- 13 distinct violations: Stroke, Visible type, TextBounds, FontSize type,
-- Weld, Size type, NotAThing read, bad class, bad service, tween key,
-- tween type, bad enum item, bad enum.
assert(#caught == 13, "expected 13 violations, got " .. #caught)
print("NEGATIVE CONTROL OK")
