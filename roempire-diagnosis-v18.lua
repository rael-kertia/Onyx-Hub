-- RoEmpire Upgrade Intent Context V18
-- READ ONLY: inspect session/network context and upgrade intent references.
-- No function invocation, remote calls, require(), signals, or state mutation.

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
local getconstants, getupvalues = api("getconstants"), api("getupvalues")
local lines, used, LIMIT = {}, 0, 44000
local function add(v)
    local s = tostring(v)
    if used + #s + 1 <= LIMIT then lines[#lines + 1] = s; used = used + #s + 1 end
end
local function info(f)
    local i = getinfo and safe(function() return getinfo(f) end)
    if type(i) ~= "table" then return "info unavailable" end
    return "name=" .. tostring(i.name or "") .. " source=" .. tostring(i.source or i.short_src or "")
        .. " nups=" .. tostring(i.nups) .. " params=" .. tostring(i.numparams)
end
local function dump(f, label)
    add("")
    add("=== " .. label .. " ===")
    add(info(f))
    local cs = getconstants and safe(function() return getconstants(f) end)
    if type(cs) == "table" then
        add("Constants=" .. #cs)
        for n, v in ipairs(cs) do add("C[" .. n .. "] " .. type(v) .. "=" .. tostring(v)) end
    end
    local ups = getupvalues and safe(function() return getupvalues(f) end)
    if type(ups) == "table" then
        add("Upvalues=" .. #ups)
        for n, v in ipairs(ups) do
            if type(v) == "table" then
                local count = 0
                for _ in pairs(v) do count = count + 1 end
                add("U[" .. n .. "] table keys=" .. count)
                local shown = 0
                for k, x in pairs(v) do
                    shown = shown + 1
                    if shown <= 100 then
                        if type(x) == "function" then
                            add("  U[" .. n .. "][" .. tostring(k) .. "] FUNCTION " .. info(x))
                        elseif typeof and typeof(x) == "Instance" then
                            add("  U[" .. n .. "][" .. tostring(k) .. "] INSTANCE " .. x:GetFullName())
                        elseif type(x) ~= "table" then
                            add("  U[" .. n .. "][" .. tostring(k) .. "] " .. type(x) .. "=" .. tostring(x))
                        else
                            local sub = 0
                            for _ in pairs(x) do sub = sub + 1 end
                            add("  U[" .. n .. "][" .. tostring(k) .. "] TABLE keys=" .. sub)
                        end
                    end
                end
                if count > 100 then add("  TABLE_MEMBER_LIMIT total=" .. count) end
            elseif typeof and typeof(v) == "Instance" then
                add("U[" .. n .. "] INSTANCE " .. v:GetFullName())
            else
                add("U[" .. n .. "] " .. type(v) .. "=" .. tostring(v))
            end
        end
    end
end

add("=== ROEMPIRE UPGRADE INTENT CONTEXT V18 ===")
add("UTC=" .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId=" .. tostring(game.PlaceId) .. " Version=" .. tostring(game.PlaceVersion))
add("READ ONLY: no function invocation, remotes, require(), signals, or state mutation.")
local gc = getgc and safe(function() return getgc(true) end)
local wanted = {
    send_intent=true, buy_unlock=true, new=true, _emit=true, _on_net=true,
    _local_process=true, _apply_remote=true, encode_intent=true
}
local found, seen = {}, {}
if type(gc) == "table" and getinfo then
    for _, f in ipairs(gc) do
        if type(f) == "function" then
            local i = safe(function() return getinfo(f) end)
            if type(i) == "table" then
                local src, name = tostring(i.source or i.short_src or ""), tostring(i.name or "")
                if (string.find(src, "EmpireClient.Session", 1, true) and wanted[name])
                    or (string.find(src, "Empire.Net.Protocol", 1, true) and name == "encode_intent") then
                    if not seen[f] then
                        seen[f] = true
                        found[#found + 1] = {fn=f, label=src:find("Protocol",1,true) and "PROTOCOL." .. name or "SESSION." .. name}
                    end
                end
            end
        end
    end
end
add("TargetCount=" .. #found)
for n, entry in ipairs(found) do dump(entry.fn, "TARGET " .. n .. " " .. entry.label) end

add("")
add("=== GC TABLES REFERENCING SESSION NETWORK METHODS ===")
local hits, hitSeen = 0, {}
if type(gc) == "table" then
    for _, value in ipairs(gc) do
        if type(value) == "table" and not hitSeen[value] then
            local keys, matches = {}, {}
            for k, v in pairs(value) do
                if type(v) == "function" then
                    local i = getinfo and safe(function() return getinfo(v) end)
                    local name = type(i) == "table" and tostring(i.name or "") or ""
                    if name == "send_intent" or name == "buy_unlock" or name == "_emit" or name == "_on_net" then
                        matches[#matches + 1] = tostring(k) .. "=>" .. name .. " {" .. info(v) .. "}"
                    end
                elseif type(k) == "string" and (k == "env" or k == "net" or k == "send" or k == "state" or k == "_sim") then
                    local kind = type(v)
                    if typeof and typeof(v) == "Instance" then kind = "Instance " .. v:GetFullName() end
                    keys[#keys + 1] = k .. ":" .. kind
                end
            end
            if #matches > 0 or (#keys >= 3 and #keys <= 20) then
                hits = hits + 1
                hitSeen[value] = true
                add("TABLE_HIT " .. hits .. " keys=" .. #keys .. " methodRefs=" .. #matches)
                for _, s in ipairs(matches) do add("  METHOD " .. s) end
                for _, s in ipairs(keys) do add("  FIELD " .. s) end
                if hits >= 35 then add("TABLE_HIT_LIMIT"); break end
            end
        end
    end
end
add("TableHitCount=" .. hits)
add("=== END V18 ===")
local report = table.concat(lines, "\n")
_G.__ROEMPIRE_INTENT_V18 = report
local copied = false
if type(setclipboard) == "function" then copied = pcall(setclipboard, report) end
pcall(function()
    StarterGui:SetCore("SendNotification", {Title="RoEmpire V18", Text=copied and "Laporan disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_INTENT_V18", Duration=7})
end)
print(report)
