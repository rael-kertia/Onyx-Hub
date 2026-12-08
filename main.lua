-- ONYX HUB | GitHub distribution loader
-- Cloudflare is used only by the private loader for telemetry.
local payloadUrl = "https://raw.githubusercontent.com/rael-kertia/Onyx-Hub/main/onyx_hub.payload?v=github-distribution-r3-20261208"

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

local chunk, compileError = loadstring(source)
if type(chunk) ~= "function" then
    warn("[Onyx Hub] Loader gagal dikompilasi: " .. tostring(compileError))
    return
end

local ran, runtimeError = pcall(chunk)
if not ran then
    warn("[Onyx Hub] Loader gagal dijalankan: " .. tostring(runtimeError))
end
