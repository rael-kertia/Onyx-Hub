-- ONYX DEBUG COPY (Homework: lokasi mesin Homework)
-- Jalankan di sesi Delta yang sama dengan loader. Hasil disalin ke clipboard.
-- Mencari semua kemunculan nama fungsi Homework di chunk 02, 03, 04 beserta nomor baris.

local CHUNKS = {2, 3, 4}
local NEEDLES = {
    "homeworkRun",
    "hwUse",
    "hwMove",
    "hwDispose",
    "hwWaitCarry",
    "ONYX_HOMEWORK_STAGE",
    "HOMEWORK STABLE PATCH R30",
}
local MAX_HITS = 25

local env = type(getgenv) == "function" and getgenv() or nil
local chunks = env and env.ONYX_DEBUG_CHUNKS
if type(chunks) ~= "table" or chunks[1] == nil then
    warn("[Onyx Debug] ONYX_DEBUG_CHUNKS kosong: jalankan loader main.lua dulu, di sesi executor yang sama.")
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
    out[#out + 1] = string.format("onyx_chunk_%02d | %d baris", i,
        type(src) == "string" and #splitLines(src) or 0)
end

for _, chunkIndex in ipairs(CHUNKS) do
    local src = chunks[chunkIndex]
    out[#out + 1] = ""
    out[#out + 1] = string.format("######## onyx_chunk_%02d ########", chunkIndex)
    if type(src) ~= "string" then
        out[#out + 1] = "<chunk tidak ada>"
    else
        local lines = splitLines(src)
        for _, needle in ipairs(NEEDLES) do
            local hits, shown = 0, 0
            local buffer = {}
            for n, line in ipairs(lines) do
                if line:find(needle, 1, true) then
                    hits += 1
                    if shown < MAX_HITS then
                        shown += 1
                        buffer[#buffer + 1] = string.format("%5d| %s", n, line:sub(1, 140))
                    end
                end
            end
            out[#out + 1] = string.format("-- %s: %d baris", needle, hits)
            for _, text in ipairs(buffer) do out[#out + 1] = text end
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
