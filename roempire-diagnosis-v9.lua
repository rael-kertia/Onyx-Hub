-- RoEmpire Buy Resolver V9
-- READ ONLY: function metadata/decompilation and state inspection.
-- Does not invoke game functions, fire signals, call remotes, require modules, or mutate game state.

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer
local lines, used = {}, 0
local LIMIT = 26000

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

local function api(name, ...)
    local fn = safe(function()
        if debug and type(debug[name]) == "function" then return debug[name] end
        return _G[name]
    end)
    if type(fn) ~= "function" then return nil end
    local args = {...}
    return safe(function() return fn(unpack(args)) end)
end

local function getConstants(fn)
    return api("getconstants", fn) or api("getconstants", fn)
end

local function getUps(fn)
    return api("getupvalues", fn) or api("getupvalues", fn)
end

local function fnInfo(fn)
    local info = api("getinfo", fn)
    if type(info) ~= "table" then return "unavailable" end
    local out = {}
    for _, k in ipairs({"source","short_src","name","what","linedefined","lastlinedefined","nups","numparams","isvararg"}) do
        if info[k] ~= nil then out[#out + 1] = k .. "=" .. tostring(info[k]) end
    end
    return table.concat(out, " ")
end

local function describe(v)
    if type(v) == "function" then return "function(" .. fnInfo(v) .. ")" end
    if type(v) == "table" then
        local n = 0
        for _ in pairs(v) do n = n + 1 end
        return "table(" .. n .. " keys)"
    end
    return typeof and typeof(v) or type(v) .. "=" .. tostring(v)
end

local function dumpFunction(label, fn)
    add("")
    add("=== FUNCTION " .. label .. " ===")
    add("INFO " .. fnInfo(fn))
    local cs = getConstants(fn)
    if type(cs) == "table" then
        for i, v in ipairs(cs) do
            if i > 100 then break end
            add("C[" .. i .. "] " .. tostring(type(v)) .. "=" .. tostring(v))
        end
    else
        add("CONSTANTS unavailable")
    end
    local us = getUps(fn)
    if type(us) == "table" then
        for i, v in pairs(us) do
            add("U[" .. tostring(i) .. "] " .. describe(v))
            if type(v) == "table" then
                local keys = {}
                for k in pairs(v) do keys[#keys + 1] = k end
                table.sort(keys, function(a,b) return tostring(a) < tostring(b) end)
                local shown = 0
                for _, k in ipairs(keys) do
                    local s = tostring(k):lower()
                    if string.find(s, "buy", 1, true) or string.find(s, "upgrade", 1, true)
                        or string.find(s, "remote", 1, true) or string.find(s, "event", 1, true)
                        or string.find(s, "node", 1, true) or string.find(s, "gold", 1, true)
                        or string.find(s, "picked", 1, true) or string.find(s, "sel", 1, true) then
                        add("  U[" .. tostring(i) .. "][" .. tostring(k) .. "] " .. describe(v[k]))
                        shown = shown + 1
                        if shown >= 60 then break end
                    end
                end
            end
        end
    else
        add("UPVALUES unavailable")
    end
    local dec = safe(function()
        if type(decompile) == "function" then return decompile(fn) end
        if type(_G.decompile) == "function" then return _G.decompile(fn) end
        return nil
    end)
    if type(dec) == "string" and #dec > 0 then
        add("=== DECOMPILE BEGIN ===")
        for line in string.gmatch(dec, "[^\n]+") do add(line) end
        add("=== DECOMPILE END ===")
    else
        add("DECOMPILE unavailable/failed")
    end
end

add("=== ROEMPIRE BUY RESOLVER V9 ===")
add("UTC=" .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId=" .. tostring(game.PlaceId) .. " Version=" .. tostring(game.PlaceVersion))
add("MODE=READ ONLY; no function invocation, signals, remotes, require(), or state mutation.")
for _, n in ipairs({"getgc","getconstants","getconstant","getupvalues","getupvalue","getinfo","getprotos","getproto","decompile"}) do
    add("API " .. n .. "=" .. tostring(type(_G[n]) == "function" or (debug and type(debug[n]) == "function")))
end

local gc = type(getgc) == "function" and safe(function() return getgc(true) end) or nil
local buyFn, tapFn, inputFn
local seen = {}
if type(gc) == "table" then
    for _, f in ipairs(gc) do
        if type(f) == "function" and not seen[f] then
            seen[f] = true
            local info = api("getinfo", f)
            local src = type(info) == "table" and tostring(info.source or info.short_src or "") or ""
            if string.find(src, "UpgradeTree", 1, true) then
                local cs = getConstants(f)
                if type(cs) == "table" then
                    local hasBuy, hasTap, hasNextCost, exactBuy = false, false, false, #cs == 1 and cs[1] == "_buy"
                    for _, c in ipairs(cs) do
                        if c == "_buy" then hasBuy = true end
                        if c == "_tap" then hasTap = true end
                        if c == "next_cost" then hasNextCost = true end
                    end
                    if exactBuy then buyFn = f end
                    if hasTap and hasNextCost then tapFn = f end
                    if hasBuy and not hasTap then inputFn = f end
                end
            end
        end
    end
end

add("")
add("=== RESOLVED FUNCTION COUNTS ===")
add("BuyFunction=" .. tostring(buyFn ~= nil))
add("TapFunction=" .. tostring(tapFn ~= nil))
add("InputHandler=" .. tostring(inputFn ~= nil))
if buyFn then dumpFunction("_buy candidate", buyFn) end
if tapFn then dumpFunction("_tap candidate", tapFn) end
if inputFn then dumpFunction("input handler", inputFn) end

add("")
add("=== END V9 ===")
local report = table.concat(lines, "\n")
_G.__ROEMPIRE_BUY_RESOLVER_V9 = report
local copied = false
if type(setclipboard) == "function" then copied = pcall(setclipboard, report) end
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire V9",
        Text = copied and "Laporan disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_BUY_RESOLVER_V9",
        Duration = 7
    })
end)
print(report)
