-- RoEmpire Upgrade Network Path V17
-- READ ONLY: inspect session purchase/sender functions and protocol encoder.
-- No callback invocation, remote calls, require(), signals, or state mutation.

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
    return "name=" .. tostring(i.name or "") .. " source=" .. tostring(i.source or i.short_src or "")
        .. " nups=" .. tostring(i.nups) .. " params=" .. tostring(i.numparams)
end

local function dump(f, label, source)
    add("")
    add("=== " .. label .. " ===")
    add(info(f))

    if getconstants then
        local cs = safe(function() return getconstants(f) end)
        if type(cs) == "table" then
            add("Constants=" .. #cs)
            for n, value in ipairs(cs) do
                add("C[" .. n .. "] " .. type(value) .. "=" .. tostring(value))
            end
        else
            add("CONSTANTS_UNAVAILABLE")
        end
    end

    if getupvalues then
        local ups = safe(function() return getupvalues(f) end)
        if type(ups) == "table" then
            add("Upvalues=" .. #ups)
            for n, value in ipairs(ups) do
                if type(value) == "table" then
                    local count = 0
                    for _ in pairs(value) do count = count + 1 end
                    add("U[" .. n .. "] table keys=" .. count)
                    local shown = 0
                    for key, item in pairs(value) do
                        if type(item) == "function" then
                            shown = shown + 1
                            if shown <= 90 then
                                add("  U[" .. n .. "][" .. tostring(key) .. "] " .. info(item))
                            end
                        elseif typeof and typeof(item) == "Instance" then
                            add("  U[" .. n .. "][" .. tostring(key) .. "] Instance=" .. item:GetFullName())
                        elseif type(item) ~= "table" then
                            local text = tostring(item)
                            if #text > 100 then text = string.sub(text, 1, 100) end
                            add("  U[" .. n .. "][" .. tostring(key) .. "] " .. type(item) .. "=" .. text)
                        end
                    end
                    if shown > 90 then add("  FUNCTION_MEMBER_LIMIT=" .. shown) end
                elseif typeof and typeof(value) == "Instance" then
                    add("U[" .. n .. "] Instance=" .. value:GetFullName())
                else
                    add("U[" .. n .. "] " .. type(value) .. "=" .. tostring(value))
                end
            end
        else
            add("UPVALUES_UNAVAILABLE")
        end
    end

    if source and decompile then
        local result = safe(function() return decompile(f) end)
        add("--- DECOMPILED SOURCE ---")
        add(type(result) == "string" and result or "DECOMPILE_FAILED")
    end
end

add("=== ROEMPIRE UPGRADE NETWORK PATH V17 ===")
add("UTC=" .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId=" .. tostring(game.PlaceId) .. " Version=" .. tostring(game.PlaceVersion))
add("READ ONLY: no callback invocation, remotes, require(), signals, or state mutation.")
add("APIS getgc=" .. tostring(getgc ~= nil) .. " getinfo=" .. tostring(getinfo ~= nil)
    .. " getconstants=" .. tostring(getconstants ~= nil) .. " getupvalues=" .. tostring(getupvalues ~= nil)
    .. " decompile=" .. tostring(decompile ~= nil))

local gc = getgc and safe(function() return getgc(true) end)
local targets = {
    buy_unlock = true,
    send_intent = true,
    _emit = true,
    send = true,
    encode_intent = true,
    decode_intent = true,
    _local_process = true,
    _apply = true
}
local found, seen = {}, {}
local function addTarget(f, reason)
    if type(f) == "function" and not seen[f] then
        seen[f] = true
        found[#found + 1] = {fn = f, reason = reason}
    end
end

if type(gc) == "table" and getinfo then
    for _, f in ipairs(gc) do
        if type(f) == "function" then
            local i = safe(function() return getinfo(f) end)
            if type(i) == "table" then
                local src = tostring(i.source or i.short_src or "")
                local name = tostring(i.name or "")
                if string.find(src, "EmpireClient.Session", 1, true) and targets[name] then
                    addTarget(f, "SESSION." .. name)
                elseif string.find(src, "Empire.Net.Protocol", 1, true)
                    and (name == "encode_intent" or name == "decode_intent" or name == "open"
                        or name == "compress" or name == "encode_tail" or name == "decode_delta") then
                    addTarget(f, "PROTOCOL." .. name)
                end
            end
        end
    end
end

add("")
add("TargetFunctionCount=" .. #found)
for n, entry in ipairs(found) do
    dump(entry.fn, "TARGET " .. n .. " " .. entry.reason, true)
    if n >= 24 then add("TARGET_LIMIT_REACHED"); break end
end

add("")
add("=== SESSION FUNCTIONS HOLDING ToServer REMOTE ===")
local remote = ReplicatedStorage:FindFirstChild("EmpireNet")
remote = remote and remote:FindFirstChild("ToServer")
add("ToServer=" .. (remote and remote:GetFullName() or "NOT_FOUND"))
local remoteCount = 0
if type(gc) == "table" and getinfo and getupvalues then
    for _, f in ipairs(gc) do
        if type(f) == "function" then
            local i = safe(function() return getinfo(f) end)
            local src = type(i) == "table" and tostring(i.source or i.short_src or "") or ""
            if string.find(src, "EmpireClient.Session", 1, true) then
                local ups = safe(function() return getupvalues(f) end)
                if type(ups) == "table" then
                    for _, value in ipairs(ups) do
                        if value == remote then
                            remoteCount = remoteCount + 1
                            dump(f, "REMOTE HOLDER " .. remoteCount, true)
                            break
                        end
                    end
                end
            end
        end
    end
end
add("RemoteHolderCount=" .. remoteCount)
add("=== END V17 ===")

local report = table.concat(lines, "\n")
_G.__ROEMPIRE_NETWORK_V17 = report
local copied = false
if type(setclipboard) == "function" then copied = pcall(setclipboard, report) end
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire V17",
        Text = copied and "Laporan disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_NETWORK_V17",
        Duration = 7
    })
end)
print(report)
