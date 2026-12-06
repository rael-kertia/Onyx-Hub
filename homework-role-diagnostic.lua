-- ONYX HOMEWORK ROLE DIAGNOSTIC V1
-- Read-only. Tidak mengaktifkan Homework, tidak bergerak, tidak memicu prompt.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer
local lines = {}
local function add(s) lines[#lines + 1] = tostring(s) end
local function safe(v)
    if typeof(v) == "Instance" then return v:GetFullName() end
    if type(v) == "table") then return "<table>" end
    return tostring(v)
end
local function attrs(obj)
    local out = {}
    local ok, data = pcall(function() return obj:GetAttributes() end)
    if ok then
        for k, v in pairs(data) do
            local key = tostring(k):lower()
            if key:find("role") or key:find("owner") or key:find("bos")
            or key:find("majikan") or key:find("kerja") or key:find("employ")
            or key:find("job") or key:find("worker") or key:find("house")
            or key:find("kosan") or key:find("zone") or key:find("rumah") then
                out[#out + 1] = tostring(k) .. "=" .. safe(v)
            end
        end
    end
    table.sort(out)
    return #out > 0 and table.concat(out, ", ") or "-"
end
local function relevantName(s)
    s = tostring(s):lower()
    return s:find("role") or s:find("owner") or s:find("bos")
        or s:find("majikan") or s:find("kerja") or s:find("employ")
        or s:find("job") or s:find("worker") or s:find("homework")
        or s:find("kosan") or s:find("rumah") or s:find("zona")
end
local function collectValues(root, label, limit)
    local n = 0
    if not root then return end
    for _, obj in ipairs(root:GetDescendants()) do
        if n >= limit then break end
        if obj:IsA("StringValue") or obj:IsA("IntValue")
        or obj:IsA("NumberValue") or obj:IsA("BoolValue") then
            if relevantName(obj.Name) or relevantName(obj.Parent and obj.Parent.Name) then
                add(label .. " VALUE " .. obj:GetFullName() .. "=" .. safe(obj.Value))
                n += 1
            end
        elseif obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            local t = tostring(obj.Text or "")
            if t ~= "" and (relevantName(obj.Name) or relevantName(t)) then
                add(label .. " TEXT " .. obj:GetFullName() .. "=[" .. t:gsub("\\n", " ") .. "]")
                n += 1
            end
        end
    end
    if n == 0 then add(label .. " VALUE/TEXT: tidak ada yang cocok") end
end

add("=== ONYX HOMEWORK ROLE DIAGNOSTIC V1 ===")
add("Waktu: " .. os.date("%Y-%m-%d %H:%M:%S"))
add("Player: " .. LP.Name .. " | UserId=" .. LP.UserId)
add("LocalPlayer Attributes: " .. attrs(LP))
local char = LP.Character
if char then add("Character Attributes: " .. attrs(char)) end
local backpack = LP:FindFirstChildOfClass("Backpack")
if backpack then add("Backpack Attributes: " .. attrs(backpack)) end
collectValues(LP, "PLAYER", 80)
local pg = LP:FindFirstChildOfClass("PlayerGui")
collectValues(pg, "PLAYERGUI", 120)

add("--- PLAYER LIST / ATTRIBUTES ---")
for _, p in ipairs(Players:GetPlayers()) do
    add("PLAYER " .. p.Name .. " | UserId=" .. p.UserId .. " | Attr: " .. attrs(p))
end

add("--- KOSANSPAWNED / OWNER INDEX ---")
local folder = Workspace:FindFirstChild("KosanSpawned")
if not folder then
    add("Workspace.KosanSpawned: TIDAK DITEMUKAN")
else
    local counts, samples, total = {}, {}, 0
    for _, house in ipairs(folder:GetChildren()) do
        if house:IsA("Model") then
            total += 1
            local owner = house:GetAttribute("OwnerUserId")
            local key = owner == nil and "NIL" or tostring(owner)
            counts[key] = (counts[key] or 0) + 1
            if #samples < 45 then
                local prompts = 0
                for _, d in ipairs(house:GetDescendants()) do
                    if d:IsA("ProximityPrompt") and d.Name == "BersihkanPrompt" then
                        prompts += 1
                    end
                end
                samples[#samples + 1] = house.Name .. " | OwnerUserId=" .. key
                    .. " | HouseAttr={" .. attrs(house) .. "} | BersihkanPrompt=" .. prompts
            end
        end
    end
    add("Jumlah Model rumah/zona: " .. total)
    for owner, count in pairs(counts) do add("OWNER COUNT " .. owner .. " = " .. count) end
    for _, s in ipairs(samples) do add("HOUSE " .. s) end
end

add("--- INSTANCE ATTRIBUTES TERKAIT ROLE/MAJIKAN ---")
local roots = {Workspace, game:GetService("ReplicatedStorage")}
local found, scanned = 0, 0
for _, root in ipairs(roots) do
    for _, obj in ipairs(root:GetDescendants()) do
        scanned += 1
        if found >= 100 then break end
        local a = attrs(obj)
        if a ~= "-" then
            add("INSTANCE " .. obj:GetFullName() .. " [" .. a .. "]")
            found += 1
        end
    end
end
add("Instance scan: " .. scanned .. " | attribute matches: " .. found)
add("=== END DIAGNOSTIC ===")
local report = table.concat(lines, "\n")
pcall(function() if setclipboard then setclipboard(report) end end)
pcall(function() warn(report) end)
print("ONYX HOMEWORK DIAGNOSTIC selesai. Laporan disalin ke clipboard jika didukung executor.")
