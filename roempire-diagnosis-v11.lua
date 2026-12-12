-- RoEmpire Buy Resolver V11
-- READ ONLY: inspects buy closure constants/upvalues and client-side remote references.
-- No function invocation, signal firing, remote calls, require(), or state mutation.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer
local lines, used = {}, 0
local LIMIT = 28000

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
    local d = debug
    if type(d) == "table" and type(d[name]) == "function" then return d[name] end
    local g = _G
    if type(g) == "table" and type(g[name]) == "function" then return g[name] end
    local value = getfenv and safe(function() return getfenv(0)[name] end)
    if type(value) == "function" then return value end
    return nil
end

local getUps = api("getupvalues") or api("getupvalue")
local getConstants = api("getconstants")
local getInfo = api("getinfo")
local getGC = api("getgc")
local getScriptBytecode = api("getscriptbytecode")
local decompile = api("decompile")

local function info(fn)
    local i = getInfo and safe(function() return getInfo(fn) end)
    if type(i) ~= "table" then return "info unavailable" end
    return "source=" .. tostring(i.source or i.short_src) .. " name=" .. tostring(i.name)
        .. " nups=" .. tostring(i.nups) .. " params=" .. tostring(i.numparams)
end

local function dumpTable(t, prefix, depth)
    if type(t) ~= "table" or depth > 2 then return end
    local keys = {}
    for k in pairs(t) do keys[#keys + 1] = k end
    table.sort(keys, function(a,b) return tostring(a) < tostring(b) end)
    add(prefix .. "KeyCount=" .. #keys)
    for _, k in ipairs(keys) do
        local v = t[k]
        if type(v) == "function" then
            add(prefix .. "[" .. tostring(k) .. "] " .. info(v))
        elseif type(v) == "table" then
            add(prefix .. "[" .. tostring(k) .. "] table")
            if depth < 2 then dumpTable(v, prefix .. "  ", depth + 1) end
        elseif typeof and typeof(v) == "Instance" then
            add(prefix .. "[" .. tostring(k) .. "] Instance " .. v.ClassName .. " " .. v:GetFullName())
        else
            add(prefix .. "[" .. tostring(k) .. "] " .. type(v) .. "=" .. tostring(v))
        end
    end
end

add("=== ROEMPIRE BUY RESOLVER V11 ===")
add("UTC=" .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId=" .. tostring(game.PlaceId) .. " Version=" .. tostring(game.PlaceVersion))
add("MODE=READ ONLY; no function invocation, signals, remotes, require(), or state mutation.")
add("APIS getgc=" .. tostring(getGC ~= nil) .. " getconstants=" .. tostring(getConstants ~= nil)
    .. " getupvalues=" .. tostring(getUps ~= nil) .. " getscriptbytecode=" .. tostring(getScriptBytecode ~= nil)
    .. " decompile=" .. tostring(decompile ~= nil))

local buyFn, state
local gui = safe(function() return player:FindFirstChildOfClass("PlayerGui") end)
local root = gui and gui:FindFirstChild("RoEmpireUpgrades")
local buyButton = root and root:FindFirstChild("Buy", true)

if buyButton and type(getconnections) == "function" and getUps then
    local cons = safe(function() return getconnections(buyButton.Activated) end)
    if type(cons) == "table" then
        for _, c in ipairs(cons) do
            local f = safe(function() return c.Function end)
            if type(f) == "function" then
                local ups = safe(function() return getUps(f) end)
                if type(ups) == "table" and type(ups[1]) == "table" then state = ups[1]; break end
            end
        end
    end
end

if getGC and getInfo and getConstants then
    local gc = safe(function() return getGC(true) end)
    if type(gc) == "table" then
        for _, f in ipairs(gc) do
            if type(f) == "function" then
                local i = safe(function() return getInfo(f) end)
                local src = type(i) == "table" and tostring(i.source or i.short_src or "") or ""
                if string.find(src, "UpgradeTree", 1, true) then
                    local cs = safe(function() return getConstants(f) end)
                    if type(cs) == "table" and #cs == 1 and cs[1] == "_buy" then
                        buyFn = f
                        if getUps then
                            local ups = safe(function() return getUps(f) end)
                            if type(ups) == "table" and type(ups[1]) == "table" then state = ups[1] end
                        end
                        break
                    end
                end
            end
        end
    end
end

add("")
add("=== BUY CLOSURE ===")
add("Found=" .. tostring(buyFn ~= nil))
if buyFn then
    add(info(buyFn))
    if getConstants then
        local cs = safe(function() return getConstants(buyFn) end)
        if type(cs) == "table" then
            add("ConstantCount=" .. #cs)
            for i, v in ipairs(cs) do add("CONST[" .. i .. "] " .. type(v) .. "=" .. tostring(v)) end
        end
    end
    if getUps then
        local ups = safe(function() return getUps(buyFn) end)
        if type(ups) == "table" then
            add("UpvalueCount=" .. #ups)
            for i, v in ipairs(ups) do
                add("UPVALUE[" .. i .. "] " .. type(v))
                if type(v) == "table" then dumpTable(v, "  ", 1) end
            end
        end
    end
    if decompile then
        local source = safe(function() return decompile(buyFn) end)
        add("DECOMPILE=" .. (type(source) == "string" and source or "unavailable"))
    end
end

add("")
add("=== SHARED STATE FUNCTION VALUES ===")
if type(state) == "table" then
    for k, v in pairs(state) do
        if type(v) == "function" then add("STATEFUNC[" .. tostring(k) .. "] " .. info(v)) end
    end
else
    add("SharedState=unavailable")
end

add("")
add("=== UPGRADE MODULE BYTECODE / DECOMPILE CAPABILITY ===")
local modules = {
    ReplicatedStorage:FindFirstChild("Empire", true),
    ReplicatedStorage:FindFirstChild("Upgrades", true),
    ReplicatedStorage:FindFirstChild("SimUpgrades", true)
}
local seen = {}
for _, obj in ipairs(modules) do
    if obj and obj:IsA("ModuleScript") and not seen[obj] then
        seen[obj] = true
        add("MODULE " .. obj:GetFullName())
        if getScriptBytecode then
            local b = safe(function() return getScriptBytecode(obj) end)
            add("  bytecodeType=" .. type(b) .. " length=" .. tostring(type(b) == "string" and #b or 0))
        end
        if decompile then
            local s = safe(function() return decompile(obj) end)
            add("  decompileType=" .. type(s) .. " length=" .. tostring(type(s) == "string" and #s or 0))
            if type(s) == "string" then
                for line in string.gmatch(s, "[^\n]+") do
                    local low = string.lower(line)
                    if string.find(low, "remote", 1, true) or string.find(low, "fire", 1, true)
                        or string.find(low, "invoke", 1, true) or string.find(low, "upgrade", 1, true)
                        or string.find(low, "buy", 1, true) then add("  SRC " .. line) end
                end
            end
        end
    end
end

add("")
add("=== UPGRADETREE REMOTE-RELATED FUNCTION CONSTANTS ===")
local count = 0
if getGC and getInfo and getConstants then
    local gc = safe(function() return getGC(true) end)
    if type(gc) == "table" then
        for _, f in ipairs(gc) do
            if type(f) == "function" then
                local i = safe(function() return getInfo(f) end)
                local src = type(i) == "table" and tostring(i.source or i.short_src or "") or ""
                if string.find(src, "UpgradeTree", 1, true) then
                    local cs = safe(function() return getConstants(f) end)
                    if type(cs) == "table" then
                        local hits = {}
                        for n, c in ipairs(cs) do
                            if type(c) == "string" then
                                local low = string.lower(c)
                                if string.find(low, "remote", 1, true) or string.find(low, "server", 1, true)
                                    or string.find(low, "fire", 1, true) or string.find(low, "invoke", 1, true)
                                    or string.find(low, "upgrade", 1, true) or string.find(low, "buy", 1, true)
                                    or string.find(low, "gold", 1, true) then
                                    hits[#hits + 1] = tostring(n) .. "=" .. c
                                end
                            end
                        end
                        if #hits > 0 then
                            count = count + 1
                            add("FUNC[" .. count .. "] " .. info(f))
                            add("  " .. table.concat(hits, " | "))
                            if count >= 60 then add("FUNCTION LIST TRUNCATED"); break end
                        end
                    end
                end
            end
        end
    end
end
add("MatchingFunctionCount=" .. count)
add("")
add("=== END V11 ===")

local report = table.concat(lines, "\n")
_G.__ROEMPIRE_BUY_RESOLVER_V11 = report
local copied = false
if type(setclipboard) == "function" then copied = pcall(setclipboard, report) end
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire V11",
        Text = copied and "Laporan disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_BUY_RESOLVER_V11",
        Duration = 7
    })
end)
print(report)
