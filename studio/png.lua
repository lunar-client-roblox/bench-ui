-- studio/png.lua — minimal PNG writer (RGB, zlib "stored" deflate). Pure Lua 5.1.
local M = {}

local floor = math.floor

------------------------------------------------------------------
-- 32-bit helpers built from 16-bit halves (exact in doubles)
------------------------------------------------------------------
local function xor16(a, b)
    local r, bit = 0, 1
    for _ = 1, 16 do
        local ab, bb = a % 2, b % 2
        if ab ~= bb then r = r + bit end
        a = floor(a / 2)
        b = floor(b / 2)
        bit = bit * 2
    end
    return r
end

local function xor32(a, b)
    local aLo, aHi = a % 65536, floor(a / 65536) % 65536
    local bLo, bHi = b % 65536, floor(b / 65536) % 65536
    return xor16(aLo, bLo) + xor16(aHi, bHi) * 65536
end
M.xor32 = xor32

local crcTable
local function buildCrcTable()
    crcTable = {}
    for n = 0, 255 do
        local c = n
        for _ = 1, 8 do
            local low = c % 2
            c = floor(c / 2)
            if low == 1 then c = xor32(c, 0xEDB88320) end
        end
        crcTable[n] = c
    end
end

local function crc32(s)
    if not crcTable then buildCrcTable() end
    local c = 0xFFFFFFFF
    for i = 1, #s do
        c = xor32(crcTable[xor32(c, s:byte(i)) % 256], floor(c / 256))
    end
    return xor32(c, 0xFFFFFFFF)
end
M.crc32 = crc32

local function adler32(s)
    local a, b = 1, 0
    local n = #s
    local i = 1
    while i <= n do
        local stop = math.min(i + 4095, n)
        for j = i, stop do
            a = a + s:byte(j)
            b = b + a
        end
        a = a % 65521
        b = b % 65521
        i = stop + 1
    end
    return b * 65536 + a
end

local function u32(n)
    return string.char(
        floor(n / 16777216) % 256,
        floor(n / 65536) % 256,
        floor(n / 256) % 256,
        n % 256
    )
end

local function chunk(tag, data)
    return u32(#data) .. tag .. data .. u32(crc32(tag .. data))
end

local function zlibStore(raw)
    local out = { string.char(0x78, 0x01) }
    local pos = 1
    local n = #raw
    while pos <= n do
        local len = math.min(65535, n - pos + 1)
        local final = (pos + len - 1 >= n) and 1 or 0
        local nlen = 65535 - len
        out[#out + 1] = string.char(
            final,
            len % 256, floor(len / 256),
            nlen % 256, floor(nlen / 256)
        )
        out[#out + 1] = raw:sub(pos, pos + len - 1)
        pos = pos + len
    end
    out[#out + 1] = u32(adler32(raw))
    return table.concat(out)
end

-- pixels: array of 0xRRGGBB ints, index = y*w + x + 1  (x,y from 0)
function M.encode(w, h, pixels)
    local rows = {}
    for y = 0, h - 1 do
        local parts = { "\0" }
        local base = y * w
        for x = 1, w do
            local c = pixels[base + x] or 0
            parts[#parts + 1] = string.char(
                floor(c / 65536) % 256,
                floor(c / 256) % 256,
                c % 256
            )
        end
        rows[#rows + 1] = table.concat(parts)
    end
    local raw = table.concat(rows)
    return "\137PNG\r\n\26\n"
        .. chunk("IHDR", u32(w) .. u32(h) .. "\8\2\0\0\0")
        .. chunk("IDAT", zlibStore(raw))
        .. chunk("IEND", "")
end

function M.write(path, w, h, pixels)
    local f = assert(io.open(path, "wb"), "cannot write " .. tostring(path))
    f:write(M.encode(w, h, pixels))
    f:close()
    return path
end

return M
