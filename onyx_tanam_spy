local Players = game:GetService("Players")
local player = Players.LocalPlayer
local genv = getgenv()
if type(genv.ONYX_TANAM_SPY_STOP) == "function" then pcall(genv.ONYX_TANAM_SPY_STOP) end
local MAX_CALLS = 40
local log, seen, running, t0 = {}, 0, true, os.clock()
genv.ONYX_TANAM_SPY_STOP = function() running = false end
local function emit(line)
    table.insert(log, line)
    print(line)
end
local function flush()
    if setclipboard then pcall(setclipboard, table.concat(log, "\n")) end
end
local function find(path)
    local o = game
    for _, name in ipairs(path) do
        o = o and o:FindFirstChild(name)
    end
    return o
end
local function ser(v, depth)
    depth = depth or 0
    local t = typeof(v)
    if t == "string" then return string.format("%q", v) end
    if t == "number" or t == "boolean" or t == "nil" then return tostring(v) end
    if t == "Instance" then
        local ok, name = pcall(function() return v:GetFullName() end)
        return "<" .. v.ClassName .. " " .. (ok and name or "?") .. ">"
    end
    if t == "table" then
        if depth >= 3 then return "{...}" end
        local parts, n = {}, 0
        for k, x in pairs(v) do
            n += 1
            if n > 12 then parts[#parts + 1] = "..." break end
            parts[#parts + 1] = "[" .. ser(k, depth + 1) .. "]=" .. ser(x, depth + 1)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    return "<" .. t .. " " .. tostring(v) .. ">"
end
local watched = {}
local tanam = find({ "ReplicatedStorage", "NKSystem", "Packages", "Knit", "Services", "TanamService" })
if not tanam then
    warn("[SPY] TanamService tidak ditemukan di ReplicatedStorage.NKSystem.Packages.Knit.Services")
    return
end
for _, o in ipairs(tanam:GetDescendants()) do
    if o:IsA("RemoteFunction") or o:IsA("RemoteEvent") then watched[o] = o.Name end
end
local function attrSnap()
    local s = {}
    for k, v in pairs(player:GetAttributes()) do s[k] = v end
    return s
end
local function toolSnap()
    local s = {}
    local bp = player:FindFirstChildOfClass("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do s[t.Name] = true end
    end
    return s
end
local lahanRoot = find({ "Workspace", "Kawasan_Kos", "Lahan_Tanaman" })
local PREFIX = "Workspace.Kawasan_Kos.Lahan_Tanaman."
local function worldSnap()
    local s = {}
    if not lahanRoot then return s end
    local used = {}
    for _, o in ipairs(lahanRoot:GetDescendants()) do
        local at = o:GetAttributes()
        local parts = {}
        for k, v in pairs(at) do parts[#parts + 1] = k .. "=" .. tostring(v) end
        table.sort(parts)
        local key = o:GetFullName()
        if key:sub(1, #PREFIX) == PREFIX then key = key:sub(#PREFIX + 1) end
        if at.TanamBed then
            key = key .. "[bed=" .. tostring(at.TanamBed) .. "]"
        else
            used[key] = (used[key] or 0) + 1
            if used[key] > 1 then key = key .. "#" .. used[key] end
        end
        s[key] = o.ClassName .. " " .. table.concat(parts, ",")
    end
    return s
end
local function diff(a, b, limit)
    local out = {}
    for k, v in pairs(b) do
        if a[k] ~= v then out[#out + 1] = tostring(k) .. ": " .. tostring(a[k]) .. " -> " .. tostring(v) end
    end
    for k, v in pairs(a) do
        if b[k] == nil then out[#out + 1] = tostring(k) .. ": " .. tostring(v) .. " -> (hilang)" end
    end
    table.sort(out)
    if #out > limit then
        local extra = #out - limit
        for i = #out, limit + 1, -1 do out[i] = nil end
        out[#out + 1] = "... +" .. extra .. " baris lagi"
    end
    return out
end
local pre = { attrs = attrSnap(), tools = toolSnap(), world = worldSnap() }
task.spawn(function()
    local tick = 0
    while running do
        pre = { attrs = attrSnap(), tools = toolSnap(), world = (tick % 8 == 0) and worldSnap() or pre.world }
        tick += 1
        task.wait(0.25)
    end
end)
local function report(name, method, args, res, before)
    seen += 1
    local a = {}
    for i = 1, args.n do a[i] = ser(args[i]) end
    emit(string.format("[%d] TanamService.%s :%s  t=%.1fs", seen, name, method, os.clock() - t0))
    emit("  ARGS (" .. args.n .. "): " .. (#a > 0 and table.concat(a, " | ") or "(kosong)"))
    if method == "InvokeServer" then
        local r = {}
        for i = 1, res.n do r[i] = ser(res[i]) end
        emit("  HASIL (" .. res.n .. "): " .. (#r > 0 and table.concat(r, " | ") or "(kosong)"))
    end
    task.wait(1)
    for _, line in ipairs(diff(before.attrs, attrSnap(), 12)) do emit("  ATRIBUT PLAYER  " .. line) end
    for _, line in ipairs(diff(before.tools, toolSnap(), 8)) do emit("  TOOL  " .. line) end
    for _, line in ipairs(diff(before.world, worldSnap(), 25)) do emit("  LAHAN  " .. line) end
    flush()
end
local function handle(oldFn, self, method, ...)
    local args = table.pack(...)
    local before = pre
    local res = table.pack(oldFn(self, ...))
    if seen < MAX_CALLS then task.spawn(report, watched[self], method, args, res, before) end
    return table.unpack(res, 1, res.n)
end
local hooked = false
if hookmetamethod and getnamecallmethod and newcclosure then
    local old
    old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if running and watched[self] and (method == "InvokeServer" or method == "FireServer")
            and not (checkcaller and checkcaller()) then
            return handle(old, self, method, ...)
        end
        return old(self, ...)
    end))
    hooked = true
elseif hookfunction and newcclosure then
    local rf, re = Instance.new("RemoteFunction"), Instance.new("RemoteEvent")
    local oldInvoke, oldFire
    oldInvoke = hookfunction(rf.InvokeServer, newcclosure(function(self, ...)
        if running and watched[self] and not (checkcaller and checkcaller()) then
            return handle(oldInvoke, self, "InvokeServer", ...)
        end
        return oldInvoke(self, ...)
    end))
    oldFire = hookfunction(re.FireServer, newcclosure(function(self, ...)
        if running and watched[self] and not (checkcaller and checkcaller()) then
            return handle(oldFire, self, "FireServer", ...)
        end
        return oldFire(self, ...)
    end))
    hooked = true
end
if not hooked then
    warn("[SPY] executor ini tidak punya hookmetamethod/hookfunction, spy tidak bisa dipasang")
    return
end
emit("ONYX TANAM SPY v1 AKTIF | remote diawasi:")
for inst, name in pairs(watched) do emit("  " .. name .. " (" .. inst.ClassName .. ")") end
emit("ATRIBUT AWAL (Bibit/Tanam/Gold):")
for k, v in pairs(pre.attrs) do
    if k:match("^Bibit") or k:match("^Tanam") or k:match("^Gold") or k:match("^Money") then
        emit("  " .. k .. " = " .. tostring(v))
    end
end
emit("SEKARANG: beli 1 bibit lalu tanam 1x secara manual.")
flush()
