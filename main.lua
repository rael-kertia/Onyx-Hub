-- ONYX HUB | GitHub distribution loader
-- Cloudflare is used only by the private loader for telemetry.
local payloadUrl = "https://raw.githubusercontent.com/rael-kertia/Onyx-Hub/main/onyx_hub.payload?v=github-distribution-r5-20261208"

-- DEBUG TRACE
-- Sumber setiap chunk disimpan di memori agar bisa diambil tanpa writefile.
-- Jalankan onyx_debug_copy.lua di sesi Delta yang sama setelah error muncul.
-- Set ke false setelah bug ditemukan.
local ONYX_DEBUG_TRACE = true

local rawLoadstring = loadstring
local chunkCounter = 0
local traceEnv = nil
local debugStore = nil

if ONYX_DEBUG_TRACE and type(getgenv) == "function" then
    debugStore = {}
    getgenv().ONYX_DEBUG_CHUNKS = debugStore
end

local function saveDebug(fileName, text)
    if not ONYX_DEBUG_TRACE or type(writefile) ~= "function" then return end
    pcall(writefile, fileName, text)
end

local function appendIndex(line)
    if not ONYX_DEBUG_TRACE or type(appendfile) ~= "function" then return end
    pcall(appendfile, "onyx_debug_index.txt", line .. "\n")
end

local function tracedLoadstring(src, chunkName)
    if type(src) ~= "string" then
        return rawLoadstring(src, chunkName)
    end
    chunkCounter += 1
    local label = string.format("onyx_chunk_%02d", chunkCounter)
    if debugStore then debugStore[chunkCounter] = src end
    saveDebug(label .. ".lua", src)
    appendIndex(label .. " | " .. string.sub(src:match("^[^\n]*") or "", 1, 120))
    local fn, err = rawLoadstring(src, "=" .. label)
    if type(fn) == "function" and traceEnv ~= nil then
        pcall(setfenv, fn, traceEnv)
    end
    return fn, err
end

if ONYX_DEBUG_TRACE and type(getfenv) == "function" and type(setfenv) == "function" then
    local baseEnv = getfenv()
    traceEnv = setmetatable({loadstring = tracedLoadstring}, {
        __index = baseEnv,
        __newindex = baseEnv,
    })
    saveDebug("onyx_debug_index.txt", "ONYX DEBUG TRACE " .. os.date("!%Y-%m-%d %H:%M:%S") .. " UTC\n")
end

local ok, encoded = pcall(function()
    return game:HttpGet(payloadUrl)
end)

if not ok or type(encoded) ~= "string" or #encoded < 1000 or #encoded % 2 ~= 0
or not encoded:match("^[0-9a-fA-F]+$") then
    warn("[Onyx Hub] Gagal mengambil payload GitHub yang valid.")
    return
end

local decoded = table.create(#encoded / 2)
for i = 1, #encoded, 2 do
    local byte = tonumber(encoded:sub(i, i + 1), 16)
    if not byte then
        warn("[Onyx Hub] Payload GitHub rusak pada offset " .. tostring(i))
        return
    end

    local index = (i + 1) / 2
    local key = (index * 73 + 41) % 256
    decoded[#decoded + 1] = string.char(bit32.bxor(byte, key))
end

local source = table.concat(decoded)
if not source:find("-- ONYX HUB | MAIN LOADER", 1, true) then
    warn("[Onyx Hub] Identitas payload tidak cocok.")
    return
end

-- HOTFIX r34
-- Payload memuat blok "legacyCleanPaint" di luar string patch, sehingga berjalan
-- di scope core loader (chunk 02) tempat `source` bernilai nil dan error
-- "attempt to index nil with 'find'" membatalkan seluruh GUI Onyx.
-- Blok itu opsional, jadi dipotong dari teks payload sebelum dikompilasi.
do
    local startMarker = "local legacyCleanPaint = [=["
    local callMarker = 'source = source:gsub(legacyCleanPaint, "", 1)'
    local blockStart = source:find(startMarker, 1, true)
    if blockStart then
        local _, callEnd = source:find(callMarker, blockStart, true)
        local blockEnd = callEnd and source:find("\nend", callEnd + 1, true)
        if blockEnd then
            source = source:sub(1, blockStart - 1) .. source:sub(blockEnd + 4)
        else
            warn("[Onyx Hub] Hotfix r34: akhir blok legacyCleanPaint tidak ditemukan.")
        end
    end
end

local chunk, compileError = tracedLoadstring(source)
if type(chunk) ~= "function" then
    warn("[Onyx Hub] Loader gagal dikompilasi: " .. tostring(compileError))
    return
end

local ran, runtimeError = pcall(chunk)
if not ran then
    warn("[Onyx Hub] Loader gagal dijalankan: " .. tostring(runtimeError))
end
