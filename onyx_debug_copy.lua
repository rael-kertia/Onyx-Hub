-- ONYX DEBUG COPY (Homework traceback)
-- Jalankan setelah error Homework, dalam sesi Delta yang sama dengan loader.
-- Menyalin ke clipboard: daftar chunk, baris sekitar lokasi traceback,
-- semua pemanggilan activatePrompt, dan semua definisi fungsi hw*/homework*.

local TARGET_CHUNK = 4
local MARKED_LINES = {[604] = true, [615] = true}
local FROM_LINE, TO_LINE = 580, 640
local SCAN_PLAIN = {"activatePrompt"}
local SCAN_DEFS = {"local function hw", "local function homework"}
local MAX_SCAN_HITS = 60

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
    local first = type(src) == "string" and (src:match("^[^\n]*") or "") or "<bukan string>"
    out[#out + 1] = string.format("onyx_chunk_%02d | %d baris | %s",
        i, type(src) == "string" and #splitLines(src) or 0, first:sub(1, 120))
end

local src = chunks[TARGET_CHUNK]
if type(src) ~= "string" then
    out[#out + 1] = ""
    out[#out + 1] = "<chunk " .. TARGET_CHUNK .. " tidak ada>"
else
    local lines = splitLines(src)

    out[#out + 1] = ""
    out[#out + 1] = string.format("== onyx_chunk_%02d baris %d-%d ==", TARGET_CHUNK, FROM_LINE, TO_LINE)
    for n = math.max(1, FROM_LINE), math.min(#lines, TO_LINE) do
        out[#out + 1] = string.format("%s%5d| %s", MARKED_LINES[n] and ">>" or "  ", n, lines[n])
    end

    out[#out + 1] = ""
    out[#out + 1] = "== DEFINISI hw* / homework* =="
    for n, line in ipairs(lines) do
        for _, needle in ipairs(SCAN_DEFS) do
            if line:find(needle, 1, true) then
                out[#out + 1] = string.format("%5d| %s", n, line)
                break
            end
        end
    end

    for _, needle in ipairs(SCAN_PLAIN) do
        out[#out + 1] = ""
        out[#out + 1] = "== SEMUA BARIS BERISI: " .. needle .. " =="
        local hits = 0
        for n, line in ipairs(lines) do
            if line:find(needle, 1, true) then
                hits += 1
                if hits <= MAX_SCAN_HITS then
                    out[#out + 1] = string.format("%5d| %s", n, line)
                end
            end
        end
        out[#out + 1] = "(total " .. hits .. " baris)"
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
