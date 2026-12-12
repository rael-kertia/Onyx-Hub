-- RoEmpire Buy Resolver V8
-- READ ONLY: inspects function metadata, protos, and shared-state entries only.
-- Never invokes game functions, fires signals, calls remotes, requires modules, or mutates state.

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer
local lines, used = {}, 0
local LIMIT = 22000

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

local function constants(fn)
    return api("getconstants", fn) or api("getconstants", fn)
end

local function upvalues(fn)
    return api("getupvalues", fn) or api("getupvalues", fn)
end

local function source(fn)
    return safe(function()
        if debug and type(debug.info) == "function" then return debug.info(fn, "s") end
        local i = debug.getinfo(fn)
        return i and (i.source or i.short_src)
    end)
end

local function name(fn)
    return safe(function()
        if debug and type(debug.info) == "function" then return debug.info(fn, "n") end
        local i = debug.getinfo(fn)
        return i and i.name
    end)
end

local function describe(v)
    if type(v) == "function" then
        return "function@" .. tostring(source(v)) .. "/" .. tostring(name(v))
    elseif type(v) == "table" then
        local n = 0
        for _ in pairs(v) do n = n + 1 end
        return "table(" .. n .. " keys)"
    end
    return type(v) .. "=" .. tostring(v)
end

add("=== ROEMPIRE BUY RESOLVER V8 ===")
add("UTC=" .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId=" .. tostring(game.PlaceId) .. " Version=" .. tostring(game.PlaceVersion))
add("MODE=READ ONLY; metadata/proto/state inspection only.")

local gui = safe(function() return player:FindFirstChildOfClass("PlayerGui") end)
local screen = gui and gui:FindFirstChild("RoEmpireUpgrades")
local upgradeScreen = screen and screen:FindFirstChild("UpgradeScreen")
local detail = upgradeScreen and upgradeScreen:FindFirstChild("Detail", true)
local buyButton = detail and detail:FindFirstChild("Buy", true)
local sharedState, callback

if buyButton and type(getconnections) == "function" then
    local cons = safe(function() return getconnections(buyButton.Activated) end)
    if type(cons) == "table" then
        for _, c in ipairs(cons) do
            local f = safe(function() return c.Function end)
            if type(f) == "function" then
                callback = f
                local u = upvalues(f)
                if type(u) == "table" and type(u[1]) == "table" then
                    sharedState = u[1]
                end
                break
            end
        end
    end
end

add("")
add("=== BUTTON CALLBACK ===")
add("Found=" .. tostring(callback ~= nil))
if callback then
    add("Source=" .. tostring(source(callback)) .. " Name=" .. tostring(name(callback)))
    local c = constants(callback)
    if type(c) == "table" then
        for i, v in ipairs(c) do
            if i > 30 then break end
            add("C[" .. i .. "] " .. describe(v))
        end
    end
    local u = upvalues(callback)
    if type(u) == "table" then
        for i, v in pairs(u) do add("U[" .. tostring(i) .. "] " .. describe(v)) end
    end
end

add("")
add("=== SHARED STATE BUY-RELATED KEYS ===")
if type(sharedState) == "table" then
    local keys = {}
    for k in pairs(sharedState) do keys[#keys + 1] = k end
    table.sort(keys, function(a,b) return tostring(a) < tostring(b) end)
    for _, k in ipairs(keys) do
        local keyText = tostring(k)
        local v = sharedState[k]
        if string.find(string.lower(keyText), "buy", 1, true)
            or type(v) == "function"
            or string.find(string.lower(keyText), "upgrade", 1, true)
            or string.find(string.lower(keyText), "remote", 1, true) then
            add("STATE[" .. keyText .. "] " .. describe(v))
            if type(v) == "function" then
                local cs = constants(v)
                if type(cs) == "table" then
                    for i, cv in ipairs(cs) do
                        if i > 35 then break end
                        add("  C[" .. i .. "] " .. describe(cv))
                    end
                end
                local us = upvalues(v)
                if type(us) == "table" then
                    for i, uv in pairs(us) do add("  U[" .. tostring(i) .. "] " .. describe(uv)) end
                end
            end
        end
    end
else
    add("SharedState=unavailable")
end

add("")
add("=== BUY TOKEN FUNCTION + PROTOS ===")
local gc = type(getgc) == "function" and safe(function() return getgc(true) end) or nil
local seen, count = {}, 0
if type(gc) == "table" then
    for _, f in ipairs(gc) do
        if type(f) == "function" and not seen[f] then
            seen[f] = true
            local src = tostring(source(f) or "")
            if string.find(src, "UpgradeTree", 1, true) then
                local cs = constants(f)
                local has = false
                if type(cs) == "table" then
                    for _, cv in ipairs(cs) do
                        if cv == "_buy" then has = true break end
                    end
                end
                if has then
                    count = count + 1
                    add("")
                    add("CANDIDATE[" .. count .. "] " .. tostring(source(f)) .. " / " .. tostring(name(f)))
                    if type(cs) == "table" then
                        for i, cv in ipairs(cs) do
                            if i > 45 then break end
                            add("  C[" .. i .. "] " .. describe(cv))
                        end
                    end
                    local us = upvalues(f)
                    if type(us) == "table" then
                        for i, uv in pairs(us) do add("  U[" .. tostring(i) .. "] " .. describe(uv)) end
                    end
                    local ps = api("getprotos", f) or api("getprotos", f)
                    if type(ps) == "table" then
                        add("  PROTO_COUNT=" .. tostring(#ps))
                        for pi, pf in ipairs(ps) do
                            if pi > 20 then break end
                            add("  PROTO[" .. pi .. "] " .. describe(pf))
                            local pcs = constants(pf)
                            if type(pcs) == "table" then
                                for ci, cv in ipairs(pcs) do
                                    if ci > 35 then break end
                                    add("    C[" .. ci .. "] " .. describe(cv))
                                end
                            end
                            local pus = upvalues(pf)
                            if type(pus) == "table" then
                                for ui, uv in pairs(pus) do add("    U[" .. tostring(ui) .. "] " .. describe(uv)) end
                            end
                        end
                    else
                        add("  PROTOS=unavailable")
                    end
                end
            end
        end
    end
    add("")
    add("BuyTokenCandidates=" .. count)
else
    add("getgc unavailable")
end

add("")
add("=== END V8 ===")
local report = table.concat(lines, "\n")
_G.__ROEMPIRE_BUY_RESOLVER_V8 = report
local copied = false
if type(setclipboard) == "function" then copied = pcall(setclipboard, report) end
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire V8",
        Text = copied and "Laporan disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_BUY_RESOLVER_V8",
        Duration = 7
    })
end)
print(report)
