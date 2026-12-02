-- Load the obf wrapper with a stub `game`, capture the decoded source, compare bytes.
local srcPath = arg[1]
local obfPath = arg[2]
game = {}
_G.luadec = nil
-- prevent execution: stub load to capture
local realLoad = load
local captured
load = function(s) captured = s; return function() end end
local chunk = assert(realLoad(assert(io.open(obfPath, "rb")):read("*a"), obfPath))
local ok, err = pcall(chunk)
load = realLoad
assert(ok, "obf chunk failed: " .. tostring(err))
local want = assert(io.open(srcPath, "rb")):read("*a")
assert(captured, "no source captured")
print("decoded bytes:", #captured, "source bytes:", #want)
print("identical: ", captured == want)
if captured ~= want then
  for i = 1, math.min(#captured, #want) do
    if captured:byte(i) ~= want:byte(i) then print("first diff at", i); break end
  end
  os.exit(1)
end
