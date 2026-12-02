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

local caught = M.strictSummary()
for _, v in ipairs(caught) do
    local why
    if v.badType then
        why = v.badType .. " expected, got " .. tostring(v.gotType)
    elseif v.read then
        why = "no such member (read)"
    elseif v.readonly then
        why = "read-only"
    else
        why = "no such member"
    end
    print(("CAUGHT %s.%s  (%s)"):format(v.class, v.member, why))
end

-- 7 distinct violations: Stroke, Visible type, TextBounds, FontSize type,
-- Weld, Size type, NotAThing read.
assert(#caught == 7, "expected 7 violations, got " .. #caught)
print("NEGATIVE CONTROL OK")
