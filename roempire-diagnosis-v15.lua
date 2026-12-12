-- RoEmpire Network Function Scan V15
-- READ ONLY: broad scan of Empire client functions and FireServer references.
-- No function invocation, signals, remotes, require(), or state mutation.

local StarterGui = game:GetService("StarterGui")
local function safe(fn)
    local ok, value = pcall(fn)
    if ok then return value end
    return nil
end
local function api(name)
    if type(debug) == "table" and type(debug[name]) == "function" then return debug[name] end
    if type(_G) == "table" and type(_G[name]) == "function" then return _G[name] end
    local f = type(getfenv) == "function" and safe(function() return getfenv(0)[name] end)
    if type(f) == "function" then return f end
end
local getgc, getinfo = api("getgc"), api("getinfo")
local getconstants, getupvalues, decompile = api("getconstants"), api("getupvalues"), api("decompile")
local lines, used, LIMIT = {}, 0, 50000
local function add(v)
    local s = tostring(v)
    if used + #s + 1 <= LIMIT then lines[#lines + 1] = s; used = used + #s + 1 end
end
local function info(f)
    local i = getinfo and safe(function() return getinfo(f) end)
    if type(i) ~= "table" then return "info unavailable" end
    return "name=" .. tostring(i.name) .. " source=" .. tostring(i.source or i.short_src)
        .. " nups=" .. tostring(i.nups) .. " params=" .. tostring(i.numparams)
end
local function dump(f, idx, cs)
    add("")
    add("=== FUNCTION " .. idx .. " ===")
    add(info(f))
    if type(cs) == "table" then
        add("Constants=" .. #cs)
        for n, v in ipairs(cs) do add("C[" .. n .. "] " .. type(v) .. "=" .. tostring(v)) end
    end
    if getupvalues then
        local ups = safe(function() return getupvalues(f) end)
        if type(ups) == "table" then
            add("Upvalues=" .. #ups)
            for n, v in ipairs(ups) do
                if type(v) == "table" then
                    local count = 0
                    for _ in pairs(v) do count = count + 1 end
                    add("U[" .. n .. "] table keys=" .. count)
                    for k, x in pairs(v) do
                        if type(x) == "function" then add("  U[" .. n .. "][" .. tostring(k) .. "] " .. info(x)) end
                        if typeof(x) == "Instance" then add("  U[" .. n .. "][" .. tostring(k) .. "] Instance=" .. x:GetFullName()) end
                    end
                elseif typeof(v) == "Instance" then
                    add("U[" .. n .. "] Instance=" .. v:GetFullName())
                else
                    add("U[" .. n .. "] " .. typeof(v) .. "=" .. tostring(v))
                end
            end
        end
    end
    if decompile then
        local src = safe(function() return decompile(f) end)
        add("--- DECOMPILED SOURCE ---")
        add(type(src) == "string" and src or "DECOMPILE_FAILED")
    end
end

add("=== ROEMPIRE NETWORK FUNCTION SCAN V15 ===")
add("UTC=" .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId=" .. tostring(game.PlaceId) .. " Version=" .. tostring(game.PlaceVersion))
add("READ ONLY: no callbacks, remotes, module execution, or state changes.")
add("APIS getgc=" .. tostring(getgc ~= nil) .. " getinfo=" .. tostring(getinfo ~= nil)
    .. " getconstants=" .. tostring(getconstants ~= nil) .. " getupvalues=" .. tostring(getupvalues ~= nil)
    .. " decompile=" .. tostring(decompile ~= nil))

local gc = getgc and safe(function() return getgc(true) end)
local seen, total, hits, sessionHits, fireHits = {}, 0, 0, 0, 0
if type(gc) == "table" and getinfo then
    add("GCEntries=" .. #gc)
    for _, f in ipairs(gc) do
        if type(f) == "function" and not seen[f] then
            seen[f] = true
            total = total + 1
            local i = safe(function() return getinfo(f) end)
            local src = type(i) == "table" and tostring(i.source or i.short_src or "") or ""
            local cs = getconstants and safe(function() return getconstants(f) end)
            local sourceHit = string.find(string.lower(src), "empireclient", 1, true) ~= nil
            local sessionHit = string.find(string.lower(src), "session", 1, true) ~= nil
            local fireHit = false
            if type(cs) == "table" then
                for _, c in ipairs(cs) do
                    if type(c) == "string" and string.find(string.lower(c), "fireserver", 1, true) then fireHit = true end
                end
            end
            if sessionHit then sessionHits = sessionHits + 1 end
            if fireHit then fireHits = fireHits + 1 end
            if sourceHit or fireHit then
                hits = hits + 1
                if hits <= 16 then dump(f, hits, cs) end
            end
        end
    end
end
add("")
add("GCFunctionCount=" .. total)
add("EmpireClientOrFireServerHits=" .. hits)
add("SessionSourceHits=" .. sessionHits)
add("FireServerConstantHits=" .. fireHits)
add("=== END V15 ===")

local report = table.concat(lines, "\n")
_G.__ROEMPIRE_NETWORK_SCAN_V15 = report
local copied = false
if type(setclipboard) == "function" then copied = pcall(setclipboard, report) end
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire V15",
        Text = copied and "Laporan disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_NETWORK_SCAN_V15",
        Duration = 7
    })
end)
print(report)
