-- RoEmpire Targeted Session Sender Scan V16
-- READ ONLY: isolate Session functions and the single FireServer-constant function.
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
local lines, used, LIMIT = {}, 0, 48000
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
local function dump(f, label, cs)
    add("")
    add("=== " .. label .. " ===")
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

add("=== ROEMPIRE TARGETED SESSION SENDER SCAN V16 ===")
add("UTC=" .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId=" .. tostring(game.PlaceId) .. " Version=" .. tostring(game.PlaceVersion))
add("READ ONLY: no callbacks, remotes, module execution, or state changes.")
add("APIS getgc=" .. tostring(getgc ~= nil) .. " getinfo=" .. tostring(getinfo ~= nil)
    .. " getconstants=" .. tostring(getconstants ~= nil) .. " getupvalues=" .. tostring(getupvalues ~= nil)
    .. " decompile=" .. tostring(decompile ~= nil))

local gc = getgc and safe(function() return getgc(true) end)
local seen, session, fire, upgrade = {}, {}, {}, {}
if type(gc) == "table" and getinfo then
    for _, f in ipairs(gc) do
        if type(f) == "function" and not seen[f] then
            seen[f] = true
            local i = safe(function() return getinfo(f) end)
            local src = type(i) == "table" and tostring(i.source or i.short_src or "") or ""
            local lowSrc = string.lower(src)
            local cs = getconstants and safe(function() return getconstants(f) end)
            local hasFire, hasUpgrade = false, false
            if type(cs) == "table" then
                for _, c in ipairs(cs) do
                    if type(c) == "string" then
                        if c == "FireServer" or c == "InvokeServer" then hasFire = true end
                        local low = string.lower(c)
                        if string.find(low, "upgrade", 1, true) or string.find(low, "key_buy", 1, true) then hasUpgrade = true end
                    end
                end
            end
            if string.find(lowSrc, "session", 1, true) then session[#session + 1] = {f=f,cs=cs} end
            if hasFire then fire[#fire + 1] = {f=f,cs=cs} end
            if string.find(lowSrc, "upgradetree", 1, true) and hasUpgrade then upgrade[#upgrade + 1] = {f=f,cs=cs} end
        end
    end
end
add("SessionFunctionCount=" .. #session)
add("FireServerOrInvokeServerConstantCount=" .. #fire)
add("UpgradeTreeRelevantFunctionCount=" .. #upgrade)
for n, item in ipairs(fire) do dump(item.f, "FIRE SERVER FUNCTION " .. n, item.cs) end
for n, item in ipairs(session) do dump(item.f, "SESSION FUNCTION " .. n, item.cs) end
for n, item in ipairs(upgrade) do dump(item.f, "UPGRADE TREE FUNCTION " .. n, item.cs) end
add("=== END V16 ===")

local report = table.concat(lines, "\n")
_G.__ROEMPIRE_SESSION_SCAN_V16 = report
local copied = false
if type(setclipboard) == "function" then copied = pcall(setclipboard, report) end
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire V16",
        Text = copied and "Laporan disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_SESSION_SCAN_V16",
        Duration = 7
    })
end)
print(report)
