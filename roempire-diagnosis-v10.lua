-- RoEmpire Buy Resolver V10
-- READ ONLY: inventories remote instances and shared UI state.
-- No function invocation, signal firing, remote calls, require(), or state mutation.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer
local lines, used = {}, 0
local LIMIT = 24000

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

local function getUps(fn)
    local f = (debug and type(debug.getupvalues) == "function" and debug.getupvalues)
        or (type(getupvalues) == "function" and getupvalues)
    if type(f) ~= "function" then return nil end
    return safe(function() return f(fn) end)
end

local function getInfo(fn)
    local f = (debug and type(debug.getinfo) == "function" and debug.getinfo)
        or (type(getinfo) == "function" and getinfo)
    if type(f) ~= "function" then return "info unavailable" end
    local i = safe(function() return f(fn) end)
    if type(i) ~= "table" then return "info unavailable" end
    return "source=" .. tostring(i.source or i.short_src) .. " name=" .. tostring(i.name)
        .. " nups=" .. tostring(i.nups) .. " params=" .. tostring(i.numparams)
end

local function describe(v)
    if typeof then
        local t = typeof(v)
        if t == "Instance" then return "Instance<" .. v.ClassName .. "> " .. v:GetFullName() end
        if t ~= "table" and t ~= "function" then return t .. "=" .. tostring(v) end
    end
    if type(v) == "function" then return "function(" .. getInfo(v) .. ")" end
    if type(v) == "table" then
        local n = 0
        for _ in pairs(v) do n = n + 1 end
        return "table(" .. n .. " keys)"
    end
    return type(v) .. "=" .. tostring(v)
end

add("=== ROEMPIRE BUY RESOLVER V10 ===")
add("UTC=" .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId=" .. tostring(game.PlaceId) .. " Version=" .. tostring(game.PlaceVersion))
add("MODE=READ ONLY; no function invocation, signals, remotes, require(), or state mutation.")

local state, buyFn
local gui = safe(function() return player:FindFirstChildOfClass("PlayerGui") end)
local root = gui and gui:FindFirstChild("RoEmpireUpgrades")
local upgradeScreen = root and root:FindFirstChild("UpgradeScreen")
local detail = upgradeScreen and upgradeScreen:FindFirstChild("Detail", true)
local buyButton = detail and detail:FindFirstChild("Buy", true)

if buyButton and type(getconnections) == "function" then
    local cons = safe(function() return getconnections(buyButton.Activated) end)
    if type(cons) == "table" then
        for _, c in ipairs(cons) do
            local f = safe(function() return c.Function end)
            if type(f) == "function" then
                local ups = getUps(f)
                if type(ups) == "table" and type(ups[1]) == "table" then
                    state = ups[1]
                    break
                end
            end
        end
    end
end

if type(getgc) == "function" then
    local gc = safe(function() return getgc(true) end)
    if type(gc) == "table" then
        for _, f in ipairs(gc) do
            if type(f) == "function" then
                local inf = safe(function()
                    if debug and debug.getinfo then return debug.getinfo(f) end
                    return getinfo(f)
                end)
                local src = type(inf) == "table" and tostring(inf.source or inf.short_src or "") or ""
                if string.find(src, "UpgradeTree", 1, true) then
                    local csf = (debug and debug.getconstants) or getconstants
                    local cs = type(csf) == "function" and safe(function() return csf(f) end) or nil
                    if type(cs) == "table" and #cs == 1 and cs[1] == "_buy" then
                        buyFn = f
                        break
                    end
                end
            end
        end
    end
end

add("")
add("=== BUY FUNCTION ===")
add("Found=" .. tostring(buyFn ~= nil))
if buyFn then add(getInfo(buyFn)) end

add("")
add("=== COMPLETE SHARED STATE KEYS ===")
if type(state) == "table" then
    local keys = {}
    for k in pairs(state) do keys[#keys + 1] = k end
    table.sort(keys, function(a,b) return tostring(a) < tostring(b) end)
    add("KeyCount=" .. tostring(#keys))
    for _, k in ipairs(keys) do
        local v = state[k]
        add("STATE[" .. tostring(k) .. "] " .. describe(v))
        if type(v) == "table" then
            local nested, count = {}, 0
            for nk in pairs(v) do
                count = count + 1
                if count <= 20 then nested[#nested + 1] = tostring(nk) end
            end
            table.sort(nested)
            add("  nestedCount=" .. tostring(count) .. " keys=" .. table.concat(nested, ","))
        end
    end
else
    add("SharedState=unavailable")
end

add("")
add("=== REPLICATEDSTORAGE REMOTE INVENTORY ===")
local remotes = {}
for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
    if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj:IsA("UnreliableRemoteEvent") then
        remotes[#remotes + 1] = obj
    end
end
table.sort(remotes, function(a,b) return a:GetFullName() < b:GetFullName() end)
add("RemoteCount=" .. tostring(#remotes))
for i, obj in ipairs(remotes) do
    if i > 180 then add("REMOTE LIST TRUNCATED"); break end
    add("REMOTE[" .. i .. "] " .. obj.ClassName .. " " .. obj:GetFullName())
end

add("")
add("=== UPGRADE-NAMED INSTANCE INVENTORY ===")
local matches = {}
for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
    local n = string.lower(obj.Name)
    if string.find(n, "upgrade", 1, true) or string.find(n, "empire", 1, true)
        or string.find(n, "purchase", 1, true) or string.find(n, "buy", 1, true) then
        matches[#matches + 1] = obj
    end
end
add("MatchCount=" .. tostring(#matches))
for i, obj in ipairs(matches) do
    if i > 120 then add("INSTANCE LIST TRUNCATED"); break end
    add("INSTANCE[" .. i .. "] " .. obj.ClassName .. " " .. obj:GetFullName())
end

add("")
add("=== END V10 ===")
local report = table.concat(lines, "\n")
_G.__ROEMPIRE_BUY_RESOLVER_V10 = report
local copied = false
if type(setclipboard) == "function" then copied = pcall(setclipboard, report) end
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire V10",
        Text = copied and "Laporan disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_BUY_RESOLVER_V10",
        Duration = 7
    })
end)
print(report)
