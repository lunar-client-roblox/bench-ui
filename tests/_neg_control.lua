-- Negative control: the strict checker must actually catch bad writes.
package.path = "./tests/?.lua;" .. package.path
local M = require("mock_roblox")
M.install()
M.enableStrict()
local f = M.make("Frame")
f.Stroke = "x"                      -- no such member on Frame
f.Size = UDim2.new(0, 10, 0, 10)    -- valid
f.Name = "ok"                       -- valid (engine-owned)
local s = M.make("TextLabel")
s.TextBounds = 5                    -- read-only
s.Text = "hi"                       -- valid
local p = M.make("Part")
p.Anchored = true                   -- valid, inherited from BasePart
p.Weld = 1                          -- no such member
local caught = M.strictSummary()
for _, v in ipairs(caught) do
    print(("CAUGHT %s.%s %s"):format(v.class, v.member,
        v.readonly and "read-only" or "no-such-member"))
end
assert(#caught == 3, "expected 3 violations, got " .. #caught)
print("NEGATIVE CONTROL OK")
