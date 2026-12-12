-- RoEmpire Client Buy Flow V13
-- READ ONLY: decompile the inner client _buy closure and inspect related sender functions.
-- No function invocation, signals, remotes, require(), or state mutation.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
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
local getgc = api("getgc")
local getinfo = api("getinfo")
local getconstants = api("getconstants")
local getupvalues = api("getupvalues")
local decompile = api("decompile")
local lines, used, LIMIT = {}, 0, 42000
local function add(v)
    local s = tostring(v)
    if used + #s + 1 <= LIMIT then
        lines[#lines + 1] = s
        used = used + #s + 1
    end
end
local function info(f)
    local i = getinfo and safe(function() return getinfo(f) end)
    if type(i) ~= "table" then return "info unavailable" end
    return "name=" .. tostring(i.name) .. " source=" .. tostring(i.source or i.short_src)
        .. " nups=" .. tostring(i.nups) .. " params=" .. tostring(i.numparams)
end
local function dump(f, label, includeSource)
    add("")
    add("=== " .. label .. " ===")
    add(info(f))
    if getconstants then
        local cs = safe(function() return getconstants(f) end)
        if type(cs) == "table" then
            add("Constants=" .. #cs)
            for i, v in ipairs(cs) do add("C[" .. i .. "] " .. type(v) .. "=" .. tostring(v)) end
        end
    end
    if getupvalues then
        local ups = safe(function() return getupvalues(f) end)
        if type(ups) == "table" then
            add("Upvalues=" .. #ups)
            for i, v in ipairs(ups) do
                if type(v) == "table" then
                    local n = 0
                    for _ in pairs(v) do n = n + 1 end
                    add("U[" .. i .. "] table keys=" .. n)
                    for k, x in pairs(v) do
                        if type(x) == "function" then add("  U[" .. i .. "][" .. tostring(k) .. "] " .. info(x)) end
                    end
                else
                    add("U[" .. i .. "] " .. type(v) .. "=" .. tostring(v))
                end
            end
        end
    end
    if includeSource and decompile then
        local src = safe(function() return decompile(f) end)
        add("--- DECOMPILED SOURCE ---")
        add(type(src) == "string" and src or "DECOMPILE_FAILED")
    end
end

add("=== ROEMPIRE CLIENT BUY FLOW V13 ===")
add("UTC=" .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId=" .. tostring(game.PlaceId) .. " Version=" .. tostring(game.PlaceVersion))
add("READ ONLY: no callbacks, remotes, module execution, or state changes.")
add("APIS getgc=" .. tostring(getgc ~= nil) .. " getinfo=" .. tostring(getinfo ~= nil)
    .. " getconstants=" .. tostring(getconstants ~= nil) .. " getupvalues=" .. tostring(getupvalues ~= nil)
    .. " decompile=" .. tostring(decompile ~= nil))

local gc = getgc and safe(function() return getgc(true) end)
local innerBuy, buyCandidates, senderCandidates = nil, 0, 0
if type(gc) == "table" and getinfo then
    for _, f in ipairs(gc) do
        if type(f) == "function" then
            local i = safe(function() return getinfo(f) end)
            local src = type(i) == "table" and tostring(i.source or i.short_src or "") or ""
            local name = type(i) == "table" and tostring(i.name or "") or ""
            if string.find(src, "UpgradeTree", 1, true) and name == "_buy" then
                buyCandidates = buyCandidates + 1
                if not innerBuy or (tonumber(i.nups) == 2 and tonumber(i.numparams) == 1) then innerBuy = f end
            end
        end
    end
end
add("InnerBuyCandidates=" .. buyCandidates)
if innerBuy then dump(innerBuy, "INNER CLIENT _buy", true) else add("INNER_BUY_NOT_FOUND") end

add("")
add("=== FUNCTIONS WITH NETWORK-SENDER CONSTANTS ===")
if type(gc) == "table" and getinfo and getconstants then
    for _, f in ipairs(gc) do
        if type(f) == "function" then
            local i = safe(function() return getinfo(f) end)
            local src = type(i) == "table" and tostring(i.source or i.short_src or "") or ""
            if string.find(src, "Empire", 1, true) then
                local cs = safe(function() return getconstants(f) end)
                if type(cs) == "table" then
                    local hits = {}
                    for n, c in ipairs(cs) do
                        if type(c) == "string" then
                            local low = string.lower(c)
                            if string.find(low, "toserver", 1, true) or string.find(low, "fireserver", 1, true)
                                or string.find(low, "invoke server", 1, true) or string.find(low, "upgrade", 1, true)
                                or string.find(low, "buy", 1, true) then
                                hits[#hits + 1] = tostring(n) .. "=" .. c
                            end
                        end
                    end
                    if #hits > 0 then
                        senderCandidates = senderCandidates + 1
                        add("SENDER_CANDIDATE[" .. senderCandidates .. "] " .. info(f))
                        add("  " .. table.concat(hits, " | "))
                        if senderCandidates >= 50 then add("SENDER_SCAN_LIMIT"); break end
                    end
                end
            end
        end
    end
end
add("SenderCandidateCount=" .. senderCandidates)

add("")
add("=== NETWORK OBJECT PATHS (NAMES ONLY) ===")
local net = ReplicatedStorage:FindFirstChild("EmpireNet")
if net then
    add("EmpireNet=" .. net:GetFullName())
    for _, obj in ipairs(net:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj:IsA("ModuleScript") then
            add(obj.ClassName .. " " .. obj:GetFullName())
        end
    end
else
    add("EmpireNet_NOT_FOUND")
end
add("=== END V13 ===")

local report = table.concat(lines, "\n")
_G.__ROEMPIRE_CLIENT_BUY_FLOW_V13 = report
local copied = false
if type(setclipboard) == "function" then copied = pcall(setclipboard, report) end
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire V13",
        Text = copied and "Laporan disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_CLIENT_BUY_FLOW_V13",
        Duration = 7
    })
end)
print(report)
