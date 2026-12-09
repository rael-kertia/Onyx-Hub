-- ONYX GARDEN DIAG v3 (BERTAHAP, TANPA HOOK)
-- Penyebab kick "namecallInstance detector (267)" belum diketahui. Script ini dijalankan satu TAHAP
-- per eksekusi supaya kalau kick terjadi, tahap penyebabnya ketahuan.
--
-- Clipboard diisi "TAHAP n DIMULAI" sebelum tahap berjalan. Kalau kamu ter-kick, rejoin lalu
-- tempel clipboard: isinya menunjukkan tahap terakhir yang sempat berjalan.
--
-- CARA PAKAI (satu tahap per eksekusi, urut 1 sampai 6):
--   getgenv().ONYX_DIAG_STAGE = 1
--   loadstring(game:HttpGet("https://raw.githubusercontent.com/rael-kertia/Onyx-Hub/main/garden-diag-v3.lua"))()
--
-- Tahap: 1 player+inventori | 2 Knit+remote | 3 objek workspace | 4 prompt workspace
--        5 teks GUI | 6 amati aksi manual 90 detik (beli 1 bibit, tanam 1)

local STAGE = tonumber(getgenv().ONYX_DIAG_STAGE) or 1
local OBSERVE_SECONDS = 90
local KEYWORDS = {
    "bibit", "seed", "cabai", "chili", "chilli", "kebun", "garden", "gundukan", "mound",
    "plot", "tanam", "plant", "panen", "harvest", "toko", "shop", "store", "beli", "buy",
    "purchase", "farm"
}

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local PPS = game:GetService("ProximityPromptService")
local player = Players.LocalPlayer

local out = {}
local function add(line) out[#out + 1] = tostring(line) end
local function copy()
    if type(setclipboard) == "function" then pcall(setclipboard, table.concat(out, "\n")) end
end

local function matches(text)
    text = string.lower(tostring(text or ""))
    for _, k in ipairs(KEYWORDS) do
        if string.find(text, k, 1, true) then return k end
    end
    return nil
end

local function path(inst)
    local ok, name = pcall(function() return inst:GetFullName() end)
    if ok then return name end
    return tostring(inst)
end

local function ser(v)
    local t = typeof(v)
    if t == "string" then return string.format("%q", v) end
    if t == "number" or t == "boolean" or t == "nil" then return tostring(v) end
    if t == "Instance" then return "<" .. path(v) .. ">" end
    return t .. ":" .. tostring(v)
end

local function attrs(inst, limit)
    local list, n = {}, 0
    local ok, all = pcall(function() return inst:GetAttributes() end)
    if not ok then return "" end
    for k, v in pairs(all) do
        n = n + 1
        if n > (limit or 10) then list[#list + 1] = "..."; break end
        list[#list + 1] = k .. "=" .. ser(v)
    end
    return table.concat(list, ", ")
end

local function find(root, ...)
    local cur = root
    for _, name in ipairs({...}) do
        if not cur then return nil end
        cur = cur:FindFirstChild(name)
    end
    return cur
end

local function snapshotTools()
    local snap = {}
    local function scan(container, label)
        if not container then return end
        for _, c in ipairs(container:GetChildren()) do
            if c:IsA("Tool") then
                local e = snap[c.Name]
                if not e then e = {n = 0, where = label, attrs = attrs(c, 10)}; snap[c.Name] = e end
                e.n = e.n + 1
            end
        end
    end
    scan(player:FindFirstChild("Backpack"), "Backpack")
    scan(player.Character, "Character")
    return snap
end

add("ONYX GARDEN DIAG v3 | TAHAP " .. STAGE .. " DIMULAI")
copy()
warn("[ONYX GARDEN DIAG v3] tahap " .. STAGE .. " dimulai")

if STAGE == 1 then
    add("UserId=" .. player.UserId .. "  Name=" .. player.Name)
    add("Atribut player: " .. attrs(player, 30))
    local leaderstats = player:FindFirstChild("leaderstats")
    if leaderstats then
        for _, c in ipairs(leaderstats:GetChildren()) do
            local ok, val = pcall(function() return c.Value end)
            add("  leaderstats." .. c.Name .. " = " .. tostring(ok and val or "?"))
        end
    end
    add("-- INVENTORI (Tool) --")
    for name, e in pairs(snapshotTools()) do
        add("  " .. name .. "  jumlah_tool=" .. e.n .. "  lokasi=" .. e.where .. "  atribut: " .. e.attrs)
    end

elseif STAGE == 2 then
    add("-- KNIT SERVICES --")
    local services = find(RS, "NKSystem", "Packages", "Knit", "Services")
    if services then
        for _, s in ipairs(services:GetChildren()) do
            local names = {}
            for _, folderName in ipairs({"RF", "RE"}) do
                local folder = s:FindFirstChild(folderName)
                if folder then
                    for _, r in ipairs(folder:GetChildren()) do
                        if #names < 40 then names[#names + 1] = folderName .. "/" .. r.Name end
                    end
                end
            end
            add("  " .. s.Name .. ": " .. table.concat(names, ", "))
        end
    else
        add("  jalur NKSystem.Packages.Knit.Services tidak ditemukan")
    end
    add("-- REMOTE BERKATA KUNCI --")
    local count, i = 0, 0
    for _, d in ipairs(RS:GetDescendants()) do
        i = i + 1
        if i % 150 == 0 then task.wait() end
        if (d.ClassName == "RemoteEvent" or d.ClassName == "RemoteFunction") and count < 80 then
            local k = matches(path(d))
            if k then
                count = count + 1
                add("  " .. d.ClassName .. "  " .. path(d) .. "   [kata: " .. k .. "]")
            end
        end
    end
    add("  ditampilkan: " .. count)

elseif STAGE == 3 then
    add("-- OBJEK KEBUN/GUNDUKAN (Workspace) --")
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local count, i = 0, 0
    for _, d in ipairs(workspace:GetDescendants()) do
        i = i + 1
        if i % 150 == 0 then task.wait() end
        if count >= 60 then break end
        local cls = d.ClassName
        if cls == "Model" or cls == "Folder" or cls == "Part" or cls == "MeshPart" or cls == "UnionOperation" then
            local k = matches(d.Name)
            if k then
                count = count + 1
                local dist = "?"
                if root then
                    local ok, pos = pcall(function()
                        if cls == "Model" then return d:GetPivot().Position end
                        if cls ~= "Folder" then return d.Position end
                        return nil
                    end)
                    if ok and pos then dist = string.format("%.0f", (root.Position - pos).Magnitude) end
                end
                add("  " .. cls .. "  " .. path(d) .. "  jarak=" .. dist .. "  [kata: " .. k .. "]")
                local a = attrs(d, 8)
                if a ~= "" then add("      atribut: " .. a) end
            end
        end
    end
    add("  ditampilkan: " .. count)

elseif STAGE == 4 then
    add("-- PROXIMITY PROMPT BERKATA KUNCI --")
    local count, i = 0, 0
    for _, d in ipairs(workspace:GetDescendants()) do
        i = i + 1
        if i % 150 == 0 then task.wait() end
        if count >= 50 then break end
        if d.ClassName == "ProximityPrompt" then
            local k = matches(d.ActionText) or matches(d.ObjectText) or matches(d.Name) or matches(path(d))
            if k then
                count = count + 1
                add("  " .. path(d))
                add("      ActionText=" .. ser(d.ActionText) .. "  ObjectText=" .. ser(d.ObjectText)
                    .. "  Hold=" .. tostring(d.HoldDuration) .. "  Jarak=" .. tostring(d.MaxActivationDistance)
                    .. "  Enabled=" .. tostring(d.Enabled))
                local cur, depth = d.Parent, 0
                while cur and cur ~= workspace and depth < 6 do
                    local a = attrs(cur, 6)
                    if a ~= "" then add("      atribut " .. cur.Name .. ": " .. a) end
                    cur = cur.Parent
                    depth = depth + 1
                end
            end
        end
    end
    add("  ditampilkan: " .. count)

elseif STAGE == 5 then
    add("-- TEKS/TOMBOL GUI BERKATA KUNCI (PlayerGui) --")
    local count, i = 0, 0
    local playerGui = player:FindFirstChild("PlayerGui")
    if playerGui then
        for _, d in ipairs(playerGui:GetDescendants()) do
            i = i + 1
            if i % 150 == 0 then task.wait() end
            if count >= 50 then break end
            if d.ClassName == "TextLabel" or d.ClassName == "TextButton" then
                local k = matches(d.Text) or matches(d.Name)
                if k then
                    count = count + 1
                    add("  " .. d.ClassName .. "  " .. path(d) .. "  teks=" .. ser(d.Text))
                end
            end
        end
    end
    add("  ditampilkan: " .. count)

elseif STAGE == 6 then
    local before = snapshotTools()
    local promptLog = {}
    local conn = PPS.PromptTriggered:Connect(function(prompt, who)
        if who == player then
            promptLog[#promptLog + 1] = path(prompt) .. "  ActionText=" .. ser(prompt.ActionText)
                .. "  ObjectText=" .. ser(prompt.ObjectText)
        end
    end)
    warn("[ONYX GARDEN DIAG v3] MENGAMATI " .. OBSERVE_SECONDS .. " detik. Beli 1 bibit cabai, lalu tanam 1 di gundukanmu.")
    for elapsed = 1, OBSERVE_SECONDS do
        task.wait(1)
        if elapsed % 30 == 0 then
            copy()
            warn("[ONYX GARDEN DIAG v3] sisa " .. (OBSERVE_SECONDS - elapsed) .. " detik")
        end
    end
    conn:Disconnect()
    add("-- PROMPT YANG DITEKAN --")
    if #promptLog == 0 then add("  (tidak ada)") end
    for _, line in ipairs(promptLog) do add("  " .. line) end
    add("-- PERUBAHAN INVENTORI --")
    local after = snapshotTools()
    local changed = 0
    for name, e in pairs(after) do
        local b = before[name]
        if not b then
            changed = changed + 1
            add("  BARU   " .. name .. "  jumlah_tool=" .. e.n .. "  atribut: " .. e.attrs)
        elseif b.n ~= e.n or b.attrs ~= e.attrs then
            changed = changed + 1
            add("  UBAH   " .. name .. "  jumlah_tool " .. b.n .. " -> " .. e.n
                .. "  atribut: [" .. b.attrs .. "] -> [" .. e.attrs .. "]")
        end
    end
    for name, b in pairs(before) do
        if not after[name] then
            changed = changed + 1
            add("  HILANG " .. name .. "  (sebelumnya jumlah_tool=" .. b.n .. ")")
        end
    end
    if changed == 0 then add("  (tidak ada perubahan Tool; lihat atribut player)") end
    add("Atribut player sesudah: " .. attrs(player, 30))
else
    add("ONYX_DIAG_STAGE harus 1 sampai 6")
end

add("TAHAP " .. STAGE .. " SELESAI")
copy()
warn("[ONYX GARDEN DIAG v3] tahap " .. STAGE .. " selesai, laporan ada di clipboard")
