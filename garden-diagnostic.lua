-- ONYX GARDEN DIAGNOSTIC v2 (TANPA HOOK)
-- v1 memakai hookmetamethod pada __namecall dan game ini mengeluarkan kick
-- "namecallInstance detector detected (267)". v2 sama sekali tidak memasang hook.
--
-- Tujuan: mengumpulkan bukti untuk auto beli bibit cabai + auto tanam secara PASIF:
--   struktur remote, gundukan, prompt, GUI toko, perubahan inventori, prompt yang kamu tekan.
-- Argumen remote TIDAK direkam (itu butuh hook). Jika dibutuhkan, argumen dibaca dari kode client
-- yang sudah ada di game lewat decompile (opsional, default MATI).
--
-- CARA PAKAI:
-- 1. Jalankan lewat loader.
-- 2. Saat muncul "MENGAMATI", lakukan MANUAL lewat UI: beli 1 bibit cabai, lalu tanam 1 di gundukanmu.
-- 3. Setelah waktu habis, laporan disalin ke clipboard. Tempel ke chat.

local OBSERVE_SECONDS = 90
local ENABLE_DECOMPILE = false -- ubah ke true hanya jika diminta; membaca kode client game, bisa lambat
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
local function section(title) add(""); add("== " .. title .. " ==") end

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

-- ---------- 1. PLAYER ----------
section("PLAYER")
add("UserId=" .. player.UserId .. "  Name=" .. player.Name)
add("Atribut: " .. attrs(player, 30))
local leaderstats = player:FindFirstChild("leaderstats")
if leaderstats then
    for _, c in ipairs(leaderstats:GetChildren()) do
        local ok, val = pcall(function() return c.Value end)
        add("  leaderstats." .. c.Name .. " = " .. tostring(ok and val or "?"))
    end
end

-- ---------- 2. INVENTORI SEBELUM ----------
local before = snapshotTools()
section("INVENTORI SEBELUM (Tool di Backpack/Character)")
for name, e in pairs(before) do
    add("  " .. name .. "  jumlah_tool=" .. e.n .. "  lokasi=" .. e.where .. "  atribut: " .. e.attrs)
end

-- ---------- 3. KNIT SERVICES ----------
section("KNIT SERVICES (NKSystem.Packages.Knit.Services)")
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

-- ---------- 4. REMOTE BERKATA KUNCI ----------
section("REMOTE BERKATA KUNCI (seluruh ReplicatedStorage)")
local remoteCount = 0
for _, d in ipairs(RS:GetDescendants()) do
    if (d:IsA("RemoteEvent") or d:IsA("RemoteFunction")) and remoteCount < 80 then
        local k = matches(path(d))
        if k then
            remoteCount = remoteCount + 1
            add("  " .. d.ClassName .. "  " .. path(d) .. "   [kata: " .. k .. "]")
        end
    end
end
add("  ditampilkan: " .. remoteCount)

-- ---------- 5. OBJEK KEBUN/GUNDUKAN ----------
section("OBJEK KEBUN/GUNDUKAN DI WORKSPACE")
local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
local objCount = 0
for _, d in ipairs(workspace:GetDescendants()) do
    if objCount >= 60 then break end
    if d:IsA("Model") or d:IsA("BasePart") or d:IsA("Folder") then
        local k = matches(d.Name)
        if k then
            objCount = objCount + 1
            local dist = "?"
            if root then
                local ok, pos = pcall(function()
                    if d:IsA("Model") then return d:GetPivot().Position end
                    if d:IsA("BasePart") then return d.Position end
                    return nil
                end)
                if ok and pos then dist = string.format("%.0f", (root.Position - pos).Magnitude) end
            end
            add("  " .. d.ClassName .. "  " .. path(d) .. "  jarak=" .. dist .. "  [kata: " .. k .. "]")
            local a = attrs(d, 8)
            if a ~= "" then add("      atribut: " .. a) end
        end
    end
end
add("  ditampilkan: " .. objCount)

-- ---------- 6. PROXIMITY PROMPT ----------
section("PROXIMITY PROMPT BERKATA KUNCI")
local promptCount = 0
for _, d in ipairs(workspace:GetDescendants()) do
    if promptCount >= 50 then break end
    if d:IsA("ProximityPrompt") then
        local k = matches(d.ActionText) or matches(d.ObjectText) or matches(d.Name) or matches(path(d))
        if k then
            promptCount = promptCount + 1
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
add("  ditampilkan: " .. promptCount)

-- ---------- 7. GUI TOKO / KEBUN ----------
section("TEKS/TOMBOL GUI BERKATA KUNCI (PlayerGui)")
local guiCount = 0
local playerGui = player:FindFirstChild("PlayerGui")
if playerGui then
    for _, d in ipairs(playerGui:GetDescendants()) do
        if guiCount >= 50 then break end
        if d:IsA("TextLabel") or d:IsA("TextButton") then
            local k = matches(d.Text) or matches(d.Name)
            if k then
                guiCount = guiCount + 1
                add("  " .. d.ClassName .. "  " .. path(d) .. "  teks=" .. ser(d.Text))
            end
        end
    end
end
add("  ditampilkan: " .. guiCount)

-- ---------- 8. DECOMPILE (opsional) ----------
if ENABLE_DECOMPILE then
    section("KODE CLIENT YANG MEMANGGIL REMOTE (decompile, baris FireServer/InvokeServer)")
    if type(decompile) ~= "function" then
        add("  decompile tidak tersedia di executor ini")
    else
        local scriptsShown = 0
        local containers = {RS, player:FindFirstChild("PlayerScripts"), playerGui}
        for _, container in ipairs(containers) do
            if container then
                for _, d in ipairs(container:GetDescendants()) do
                    if scriptsShown >= 12 then break end
                    if (d:IsA("LocalScript") or d:IsA("ModuleScript")) and matches(d.Name) then
                        local ok, src = pcall(decompile, d)
                        if ok and type(src) == "string" then
                            scriptsShown = scriptsShown + 1
                            add("  [" .. path(d) .. "]")
                            local shown = 0
                            for line in string.gmatch(src, "[^\n]+") do
                                if shown < 20 and (string.find(line, "FireServer", 1, true)
                                    or string.find(line, "InvokeServer", 1, true)) then
                                    shown = shown + 1
                                    add("      " .. string.sub(line, 1, 200))
                                end
                            end
                            if shown == 0 then add("      (tidak ada baris FireServer/InvokeServer)") end
                        end
                    end
                end
            end
        end
        add("  script ditampilkan: " .. scriptsShown)
    end
end

-- ---------- 9. AMATI AKSI MANUAL (pasif, tanpa hook) ----------
local promptLog = {}
local promptConn = PPS.PromptTriggered:Connect(function(prompt, who)
    if who == player then
        promptLog[#promptLog + 1] = path(prompt) .. "  ActionText=" .. ser(prompt.ActionText)
            .. "  ObjectText=" .. ser(prompt.ObjectText)
    end
end)

warn("[ONYX GARDEN DIAG] MENGAMATI " .. OBSERVE_SECONDS .. " detik. Beli 1 bibit cabai, lalu tanam 1 di gundukan milikmu.")
for elapsed = 1, OBSERVE_SECONDS do
    task.wait(1)
    if elapsed % 30 == 0 then
        warn("[ONYX GARDEN DIAG] sisa " .. (OBSERVE_SECONDS - elapsed) .. " detik")
    end
end
promptConn:Disconnect()

section("PROMPT YANG DITEKAN SAAT MENGAMATI")
if #promptLog == 0 then add("  (tidak ada)") end
for _, line in ipairs(promptLog) do add("  " .. line) end

section("PERUBAHAN INVENTORI (sebelum vs sesudah)")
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
if changed == 0 then add("  (tidak ada perubahan Tool; jumlah bibit mungkin bukan Tool, lihat atribut player)") end

section("ATRIBUT PLAYER SESUDAH")
add(attrs(player, 30))

local report = table.concat(out, "\n")
if type(setclipboard) == "function" then
    setclipboard(report)
    warn("[ONYX GARDEN DIAG] Selesai. Laporan disalin ke clipboard (" .. #report .. " karakter).")
else
    print(report)
    warn("[ONYX GARDEN DIAG] setclipboard tidak ada; laporan dicetak ke console.")
end
