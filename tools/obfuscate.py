#!/usr/bin/env python3
"""Build bench_ui_obf.lua from bench_ui.lua.

Scheme: source -> XOR with key -> base64 -> 76-char chunks -> splice into the
loader between `local _B = {` and the `_dec` helper.

Usage: python3 tools/obfuscate.py bench_ui.lua bench_ui_obf.lua
"""
import base64
import os
import sys

KEY = "BenchUI_2026_X0r!K3y#9q"
CHUNK = 76

HEADER = """-- obfuscated by bench ui obfuscator
if type(game) ~= "userdata" and type(game) ~= "table" then return end
local _K = {key}
local _B = {{
"""

TAIL = """}
local function _dec(b64str)
  local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
  local t = {}
  for i = 1, #b64str do
    local c = b64str:sub(i, i)
    if c ~= "=" then
      t[#t+1] = chars:find(c, 1, true) - 1
    end
  end
  local out = {}
  local i = 1
  while i <= #t do
    local a = t[i] or 0
    local b = t[i+1] or 0
    local c = t[i+2] or 0
    local d = t[i+3] or 0
    local n = a * 262144 + b * 4096 + c * 64 + d
    out[#out+1] = string.char(math.floor(n / 65536) % 256)
    if i + 2 <= #t then out[#out+1] = string.char(math.floor(n / 256) % 256) end
    if i + 3 <= #t then out[#out+1] = string.char(n % 256) end
    i = i + 4
  end
  return table.concat(out)
end
local function _xor(s, key)
  local out = {}
  local klen = #key
  for i = 1, #s do
    local a = s:byte(i)
    local b = key:byte(((i-1) % klen) + 1)
    local bit = 1
    local res = 0
    for _ = 1, 8 do
      local ab = a % 2
      local bb = b % 2
      if ab ~= bb then res = res + bit end
      a = (a - ab) / 2
      b = (b - bb) / 2
      bit = bit * 2
    end
    out[i] = string.char(res)
  end
  return table.concat(out)
end
local _src = _xor(_dec(table.concat(_B)), _K)
if _G["luadec"] or _G["decompile"] or _G["disassemble"] then return end
local _fn, _err = load(_src)
if not _fn then error(_err) end
return _fn()
"""


def xor(data: bytes, key: str) -> bytes:
    kb = key.encode()
    return bytes(b ^ kb[i % len(kb)] for i, b in enumerate(data))


def build(src_path: str, out_path: str) -> None:
    src = open(src_path, "rb").read()
    payload = base64.b64encode(xor(src, KEY)).decode()
    chunks = [payload[i:i + CHUNK] for i in range(0, len(payload), CHUNK)]

    body = "".join('  "%s",\n' % c for c in chunks)
    text = HEADER.format(key=repr(KEY).replace("'", '"')) + body + TAIL
    open(out_path, "w").write(text)
    print("wrote %s (%d bytes source, %d chunks, %d bytes output)"
          % (out_path, len(src), len(chunks), len(text)))


if __name__ == "__main__":
    build(sys.argv[1] if len(sys.argv) > 1 else "bench_ui.lua",
          sys.argv[2] if len(sys.argv) > 2 else "bench_ui_obf.lua")
