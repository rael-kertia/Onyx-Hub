-- ONYX HUB | protected distribution loader
local endpoint = "https://rael-tricks-telemetry.mrifkyaliefpratama-15a.workers.dev/script/onyx-hub"

local ok, payload = pcall(function()
    return game:HttpGet(endpoint)
end)

if not ok or type(payload) ~= "string" or #payload < 100 then
    warn("[Onyx Hub] Gagal mengambil payload dari server.")
    return
end

local chunk, compileError = loadstring(payload)
if type(chunk) ~= "function" then
    warn("[Onyx Hub] Payload gagal dimuat: " .. tostring(compileError))
    return
end

local ran, runtimeError = pcall(chunk)
if not ran then
    warn("[Onyx Hub] Eksekusi gagal: " .. tostring(runtimeError))
end
