-- ONYX DEBUG COPY
-- Jalankan setelah loader error, dalam sesi Delta yang sama.
-- Menyalin daftar chunk dan baris di sekitar lokasi error ke clipboard.

local targets = {
    {chunk = 2, line = 1599}, -- gsub nil
    {chunk = 1, line = 631},  -- Santa: GUI utama tidak ditemukan
    {chunk = 1, line = 1047}, -- Auto Clean: GUI tidak ditemukan
}
local RADIUS = 15

local env = type(getgenv) == "function" and getgenv() or nil
local chunks = env and env.ONYX_DEBUG_CHUNKS
if type(chunks) ~= "table" or chunks[1] == nil then
    warn("[Onyx Debug] ONYX_DEBUG_CHUNKS kosong: jalankan loader main.lua versi debug dulu, di sesi executor yang sama.")
    return
end

local function splitLines(text)
    local lines = {}
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        lines[#lines + 1] = line
    end
    return lines
end

local out = {"== ONYX DEBUG INDEX =="}
for i = 1, #chunks do
    local src = chunks[i]
    local first = type(src) == "string" and (src:match("^[^\n]*") or "") or "<bukan string>"
    out[#out + 1] = string.format("onyx_chunk_%02d | %d baris | %s",
        i, type(src) == "string" and #splitLines(src) or 0, first:sub(1, 120))
end

for _, t in ipairs(targets) do
    out[#out + 1] = ""
    out[#out + 1] = string.format("== onyx_chunk_%02d sekitar baris %d ==", t.chunk, t.line)
    local src = chunks[t.chunk]
    if type(src) ~= "string" then
        out[#out + 1] = "<chunk tidak ada>"
    else
        local lines = splitLines(src)
        local from = math.max(1, t.line - RADIUS)
        local to = math.min(#lines, t.line + RADIUS)
        for n = from, to do
            out[#out + 1] = string.format("%s%5d| %s", n == t.line and ">>" or "  ", n, lines[n])
        end
    end
end

local report = table.concat(out, "\n")
if type(setclipboard) == "function" then
    setclipboard(report)
    print("[Onyx Debug] Laporan disalin ke clipboard (" .. #report .. " karakter).")
else
    print(report)
    warn("[Onyx Debug] setclipboard tidak ada; laporan dicetak ke console.")
end
