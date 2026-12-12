-- RoEmpire Buy Resolver V12
-- READ ONLY: full decompile of upgrade modules and inspection of actual _buy/_tap closures.
-- No function invocation, signals, remotes, require(), or state mutation.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer
local lines, used = {}, 0
local LIMIT = 52000

local function add(v)
    local s = tostring(v)
    if used + #s + 1 <= LIMIT then
        lines[#lines + 1] = s
        used = used + #s + 1
    end
end
local function safe(fn)
    local ok, value = pcall(fn)
    if ok then return value end
    return nil
end
local function api(name)
    if type(debug) == "table" and type(debug[name]) == "function" then return debug[name] end
    if type(_G) == "table" and type(_G[name]) == "function" then return _G[name] end
    local fenv = type(getfenv) == "function" and safe(function() return getfenv(0)[name] end)
    if type(fenv) == "function" then return fenv end
end
local getGC, getInfo = api("getgc"), api("getinfo")
local getConstants, getUps = api("getconstants"), api("getupvalues")
local decompile = api("decompile")

local function fnInfo(f)
    local i = getInfo and safe(function() return getInfo(f) end)
    if type(i) ~= "table" then return "info unavailable" end
    return "name=" .. tostring(i.name) .. " source=" .. tostring(i.source or i.short_src)
        .. " nups=" .. tostring(i.nups) .. " params=" .. tostring(i.numparams)
end
local function valueInfo(v)
    if type(v) == "function" then return "function(" .. fnInfo(v) .. ")" end
    if type(v) == "table" then
        local n = 0
        for _ in pairs(v) do n = n + 1 end
        return "table(" .. n .. " keys)"
    end
    if typeof and typeof(v) == "Instance" then return "Instance " .. v.ClassName .. " " .. v:GetFullName() end
    return type(v) .. "=" .. tostring(v)
end
local function dumpFunction(f, label)
    add("")
    add("=== FUNCTION " .. label .. " ===")
    add(fnInfo(f))
    if getConstants then
        local cs = safe(function() return getConstants(f) end)
        if type(cs) == "table" then
            add("Constants=" .. #cs)
            for i, c in ipairs(cs) do add("CONST[" .. i .. "] " .. type(c) .. "=" .. tostring(c)) end
        end
    end
    if getUps then
        local ups = safe(function() return getUps(f) end)
        if type(ups) == "table" then
            add("Upvalues=" .. #ups)
            for i, v in ipairs(ups) do
                add("UPVALUE[" .. i .. "] " .. valueInfo(v))
                if type(v) == "table" then
                    local keys = {}
                    for k in pairs(v) do keys[#keys + 1] = k end
                    table.sort(keys, function(a,b) return tostring(a) < tostring(b) end)
                    for _, k in ipairs(keys) do
                        add("  [" .. tostring(k) .. "] " .. valueInfo(v[k]))
                    end
                end
            end
        end
    end
end

add("=== ROEMPIRE BUY RESOLVER V12 ===")
add("UTC=" .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId=" .. tostring(game.PlaceId) .. " Version=" .. tostring(game.PlaceVersion))
add("MODE=READ ONLY; no function invocation, signals, remotes, require(), or state mutation.")

local candidates = {}
if getGC and getInfo then
    local gc = safe(function() return getGC(true) end)
    if type(gc) == "table" then
        for _, f in ipairs(gc) do
            if type(f) == "function" then
                local i = safe(function() return getInfo(f) end)
                local src = type(i) == "table" and tostring(i.source or i.short_src or "") or ""
                local name = type(i) == "table" and tostring(i.name or "") or ""
                if string.find(src, "UpgradeTree", 1, true) and (name == "_buy" or name == "_tap") then
                    candidates[#candidates + 1] = f
                end
            end
        end
    end
end
add("UpgradeTreeNamedCandidates=" .. #candidates)
for i, f in ipairs(candidates) do dumpFunction(f, tostring(i)) end

add("")
add("=== FULL MODULE DECOMPILE ===")
local paths = {
    "Empire",
    "Empire.Core.Upgrades",
    "Empire.Core.SimUpgrades"
}
for _, path in ipairs(paths) do
    local obj = ReplicatedStorage
    for part in string.gmatch(path, "[^%.]+") do obj = obj and obj:FindFirstChild(part) end
    if obj and obj:IsA("ModuleScript") then
        add("")
        add("--- MODULE " .. obj:GetFullName() .. " ---")
        if decompile then
            local src = safe(function() return decompile(obj) end)
            if type(src) == "string" then
                add(src)
            else
                add("DECOMPILE_FAILED")
            end
        else
            add("DECOMPILE_API_UNAVAILABLE")
        end
    else
        add("MODULE_NOT_FOUND " .. path)
    end
end

add("")
add("=== END V12 ===")
local report = table.concat(lines, "\n")
_G.__ROEMPIRE_BUY_RESOLVER_V12 = report
local copied = false
if type(setclipboard) == "function" then copied = pcall(setclipboard, report) end
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire V12",
        Text = copied and "Laporan disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_BUY_RESOLVER_V12",
        Duration = 7
    })
end)
print(report)
