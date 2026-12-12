-- RoEmpire Upgrade Buy Resolver V7
-- READ ONLY: inspects function metadata/constants/upvalues only.
-- Never invokes game functions, fires signals, calls remotes, requires modules, or mutates state.

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer
local lines, used = {}, 0
local LIMIT = 18000

local function add(value)
    local s = tostring(value)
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

local function getConstants(fn)
    return safe(function()
        if debug and type(debug.getconstants) == "function" then
            return debug.getconstants(fn)
        elseif type(getconstants) == "function" then
            return getconstants(fn)
        end
    end)
end

local function getUpvalues(fn)
    return safe(function()
        if debug and type(debug.getupvalues) == "function" then
            return debug.getupvalues(fn)
        elseif type(getupvalues) == "function" then
            return getupvalues(fn)
        end
    end)
end

local function getSource(fn)
    return safe(function()
        if debug and type(debug.info) == "function" then
            return debug.info(fn, "s")
        end
        if type(debug and debug.getinfo) == "function" then
            local info = debug.getinfo(fn)
            return info and (info.source or info.short_src)
        end
    end)
end

local function getName(fn)
    return safe(function()
        if debug and type(debug.info) == "function" then
            return debug.info(fn, "n")
        end
        if type(debug and debug.getinfo) == "function" then
            local info = debug.getinfo(fn)
            return info and info.name
        end
    end)
end

add("=== ROEMPIRE BUY RESOLVER V7 ===")
add("UTC=" .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId=" .. tostring(game.PlaceId) .. " Version=" .. tostring(game.PlaceVersion))
add("MODE=READ ONLY; no function invocation, signals, remotes, require(), or state mutation.")

local gui = safe(function() return player:FindFirstChildOfClass("PlayerGui") end)
local screen = gui and gui:FindFirstChild("RoEmpireUpgrades")
local upgradeScreen = screen and screen:FindFirstChild("UpgradeScreen")
local detail = upgradeScreen and upgradeScreen:FindFirstChild("Detail", true)
local buy = detail and detail:FindFirstChild("Buy", true)
local sharedState, buyCallback

if buy and type(getconnections) == "function" then
    local connections = safe(function() return getconnections(buy.Activated) end)
    if type(connections) == "table" then
        for _, connection in ipairs(connections) do
            local fn = safe(function() return connection.Function end)
            if type(fn) == "function" then
                buyCallback = fn
                local ups = getUpvalues(fn)
                if type(ups) == "table" and type(ups[1]) == "table" then
                    sharedState = ups[1]
                end
                break
            end
        end
    end
end

add("")
add("=== BUY CALLBACK ===")
add("ButtonFound=" .. tostring(buy ~= nil))
add("CallbackType=" .. type(buyCallback))
if buyCallback then
    add("CallbackSource=" .. tostring(getSource(buyCallback)))
    add("CallbackName=" .. tostring(getName(buyCallback)))
    local constants = getConstants(buyCallback)
    if type(constants) == "table" then
        for i, value in ipairs(constants) do
            if i > 50 then break end
            add("CallbackConstant[" .. i .. "] type=" .. type(value) .. " value=" .. tostring(value))
        end
    else
        add("CallbackConstants=unavailable")
    end
    local ups = getUpvalues(buyCallback)
    if type(ups) == "table" then
        for i, value in pairs(ups) do
            local summary = tostring(value)
            if type(value) == "table" then
                local keys, count = {}, 0
                for k in pairs(value) do
                    count = count + 1
                    if #keys < 20 then keys[#keys + 1] = tostring(k) end
                end
                table.sort(keys)
                summary = "table(keys=" .. table.concat(keys, ",") .. "; total=" .. count .. ")"
            end
            add("CallbackUpvalue[" .. tostring(i) .. "] type=" .. type(value) .. " value=" .. summary)
        end
    end
end

add("")
add("=== RESOLVER API SUPPORT ===")
local apiNames = {
    "getgc", "getconstants", "getconstant", "getupvalues", "getupvalue",
    "getprotos", "getproto", "getinfo", "getfenv", "getconnections"
}
for _, name in ipairs(apiNames) do
    local fn = safe(function()
        if debug and type(debug[name]) == "function" then return debug[name] end
        return _G[name]
    end)
    add(name .. "=" .. tostring(type(fn) == "function"))
end

add("")
add("=== UPGRADETREE GC FUNCTION MATCHES ===")
local gc = type(getgc) == "function" and safe(function() return getgc(true) end) or nil
local matched, emitted, seen = 0, 0, {}
if type(gc) == "table" then
    for _, object in ipairs(gc) do
        if type(object) == "function" and not seen[object] then
            seen[object] = true
            local source = tostring(getSource(object) or "")
            if string.find(source, "UpgradeTree", 1, true) then
                local constants = getConstants(object)
                local hasBuyToken, functionConstants = false, {}
                if type(constants) == "table" then
                    for index, value in ipairs(constants) do
                        if value == "_buy" then hasBuyToken = true end
                        if type(value) == "function" then
                            functionConstants[#functionConstants + 1] = index
                        end
                    end
                end

                local ups = getUpvalues(object)
                local sharesState = false
                if type(ups) == "table" and type(sharedState) == "table" then
                    for _, value in pairs(ups) do
                        if rawequal(value, sharedState) then
                            sharesState = true
                            break
                        end
                    end
                end

                if hasBuyToken or sharesState or #functionConstants > 0 then
                    matched = matched + 1
                    if emitted < 55 then
                        emitted = emitted + 1
                        add("")
                        add("MATCH[" .. matched .. "] source=" .. source .. " name=" .. tostring(getName(object)))
                        add("  HasBuyToken=" .. tostring(hasBuyToken)
                            .. " SharesBuyState=" .. tostring(sharesState)
                            .. " FunctionConstantIndices=" .. table.concat(functionConstants, ","))
                        if type(constants) == "table" then
                            local count = 0
                            for index, value in ipairs(constants) do
                                if type(value) == "string" or type(value) == "number" or type(value) == "boolean" or type(value) == "function" then
                                    count = count + 1
                                    local rendered = type(value) == "function"
                                        and ("function@" .. tostring(getSource(value)) .. "/" .. tostring(getName(value)))
                                        or tostring(value)
                                    add("  C[" .. index .. "] " .. type(value) .. "=" .. rendered)
                                    if count >= 45 then break end
                                end
                            end
                        end
                        if type(ups) == "table" then
                            for index, value in pairs(ups) do
                                local rendered = tostring(value)
                                if type(value) == "function" then
                                    rendered = "function@" .. tostring(getSource(value)) .. "/" .. tostring(getName(value))
                                elseif type(value) == "table" then
                                    local count = 0
                                    for _ in pairs(value) do count = count + 1 end
                                    rendered = "table(totalKeys=" .. count .. ")"
                                end
                                add("  U[" .. tostring(index) .. "] " .. type(value) .. "=" .. rendered)
                            end
                        end
                    end
                end
            end
        end
    end
    add("")
    add("UpgradeTreeGCMatches=" .. matched .. " Printed=" .. emitted)
else
    add("getgc(true) unavailable or failed")
end

add("")
add("=== END V7 ===")
local report = table.concat(lines, "\n")
_G.__ROEMPIRE_BUY_RESOLVER_V7 = report
local copied = false
if type(setclipboard) == "function" then
    copied = pcall(setclipboard, report)
end
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire V7",
        Text = copied and "Laporan V7 disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_BUY_RESOLVER_V7",
        Duration = 7
    })
end)
print(report)
