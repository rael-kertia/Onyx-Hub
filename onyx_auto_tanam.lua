-- ONYX AUTO TANAM v1 | auto beli bibit + auto tanam. Tanpa hook; hanya memanggil remote seperti klien game.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local genv = getgenv()
if type(genv.ONYX_AUTOTANAM_STOP) == "function" then pcall(genv.ONYX_AUTOTANAM_STOP) end

-- ---------- Config: semua nilai yang bergantung pada build game ada di sini ----------
local CFG = {
    crop = "Cabai",                  -- TanamConfig.Urutan dan Tanaman.Cabai (dump 2026-12-09)
    maxBeli = 500,                   -- TanamConfig.MAX_BELI
    maxPunya = 500,                  -- TanamConfig.MAX_PUNYA (maks bibit per jenis)
    tier = { 50, 60, 70, 80, 100 },  -- TanamConfig.TINGKAT_GUNDUKAN[i].maks; indeks = atribut Tanam_TingkatGundukan
    jangkauan = 40,                  -- TanamConfig.JANGKAUAN (jarak maks pemain ke titik tanam)
    cooldown = 0.15,                 -- TanamConfig.COOLDOWN
    -- Pilihan skrip ini, bukan dari game:
    reach = 30, stand = 3, margin = 0.6, cellTol = 0.6,
    plantDelay = 0.2, minBatch = 20, idle = 5, buyBackoff = 60,
    buyLimit = 500,                  -- maks bibit per sekali beli; turunkan kalau mau hemat uang
}
-- Remote: ReplicatedStorage.NKSystem.Packages.Knit.Services.TanamService.RF.{Tanam,BeliBibit}
local alive, enabled = true, true
local planted, bought, nextBuy = 0, 0, 0

local function log(text) print("[AUTO TANAM] " .. text) end

-- ---------- UI kecil ----------
local gui = Instance.new("ScreenGui")
gui.Name = "OnyxAutoTanam"
gui.ResetOnSpawn = false
local box = Instance.new("Frame")
box.Size = UDim2.fromOffset(240, 100)
box.Position = UDim2.fromOffset(10, 70)
box.BackgroundColor3 = Color3.fromRGB(8, 8, 20)
box.BorderSizePixel = 0
box.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = box
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(124, 72, 255)
stroke.Thickness = 1.5
stroke.Parent = box
local function label(text, y, size, color)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Position = UDim2.fromOffset(10, y)
    l.Size = UDim2.new(1, -20, 0, size + 4)
    l.Font = Enum.Font.GothamBold
    l.TextSize = size
    l.TextColor3 = color
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextWrapped = true
    l.Text = text
    l.Parent = box
    return l
end
label("ONYX AUTO TANAM", 6, 12, Color3.fromRGB(167, 139, 250))
local statusLabel = label("menyiapkan...", 24, 11, Color3.fromRGB(190, 196, 214))
statusLabel.Size = UDim2.new(1, -20, 0, 40)
statusLabel.TextYAlignment = Enum.TextYAlignment.Top
local toggle = Instance.new("TextButton")
toggle.Size = UDim2.fromOffset(150, 26)
toggle.Position = UDim2.fromOffset(10, 68)
toggle.BackgroundColor3 = Color3.fromRGB(70, 46, 196)
toggle.TextColor3 = Color3.fromRGB(240, 243, 252)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 12
toggle.Text = "AUTO TANAM: ON"
toggle.Parent = box
local tc = Instance.new("UICorner")
tc.CornerRadius = UDim.new(0, 8)
tc.Parent = toggle
local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(60, 26)
close.Position = UDim2.fromOffset(170, 68)
close.BackgroundColor3 = Color3.fromRGB(52, 16, 58)
close.TextColor3 = Color3.fromRGB(255, 216, 236)
close.Font = Enum.Font.GothamBold
close.TextSize = 12
close.Text = "TUTUP"
close.Parent = box
local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 8)
cc.Parent = close
gui.Parent = player:WaitForChild("PlayerGui")

local function setStatus(text)
    statusLabel.Text = text
    log(text)
end
toggle.Activated:Connect(function()
    enabled = not enabled
    toggle.Text = "AUTO TANAM: " .. (enabled and "ON" or "OFF")
    toggle.BackgroundColor3 = enabled and Color3.fromRGB(70, 46, 196) or Color3.fromRGB(17, 16, 38)
end)
local function stop()
    alive, enabled = false, false
    pcall(function() gui:Destroy() end)
end
close.Activated:Connect(stop)
genv.ONYX_AUTOTANAM_STOP = stop

-- ---------- Remote ----------
local function findRemote(name)
    local o = RS
    for _, n in ipairs({ "NKSystem", "Packages", "Knit", "Services", "TanamService", "RF", name }) do
        o = o and o:FindFirstChild(n)
    end
    return o
end
local rfTanam, rfBeli = findRemote("Tanam"), findRemote("BeliBibit")
if not (rfTanam and rfBeli) then
    setStatus("remote TanamService.RF.Tanam / BeliBibit tidak ditemukan")
    alive = false
    return
end

-- ---------- Data game ----------
local function seeds()
    return tonumber(player:GetAttribute("Bibit_" .. CFG.crop)) or 0
end
local function capacity()
    local t = math.floor(tonumber(player:GetAttribute("Tanam_TingkatGundukan")) or 1)
    return CFG.tier[math.clamp(t, 1, #CFG.tier)]
end
local function getState()
    local name = player:GetAttribute("Tanam_Lahan")
    if type(name) ~= "string" or name == "" then return nil, "kamu belum punya lahan di server ini" end
    local folder = RS:FindFirstChild("TanamState")
    local st = folder and folder:FindFirstChild(name)
    if not st then return nil, "data lahan belum muncul" end
    if st:GetAttribute("OwnerId") ~= player.UserId then return nil, "lahan ini bukan milikmu" end
    return st
end
local function getBeds(name)
    local root = workspace:FindFirstChild("Lahan_Tanaman", true)
    local model = root and root:FindFirstChild(name)
    if not model then return nil end
    local beds = {}
    for _, p in ipairs(model:GetChildren()) do
        local n = p:IsA("BasePart") and p:GetAttribute("TanamBed")
        if n then beds[n] = p end
    end
    if next(beds) then return beds end
    return nil
end
local function groupPlants(st)
    local ok, data = pcall(function() return HttpService:JSONDecode(st:GetAttribute("Kebun") or "[]") end)
    local by = {}
    if not ok or type(data) ~= "table" then return by end
    for _, p in ipairs(data) do
        if type(p) == "table" and p.b then
            local g = by[p.b] or { count = 0, pts = {} }
            g.count += 1
            g.pts[#g.pts + 1] = { tonumber(p.x) or 0, tonumber(p.z) or 0 }
            by[p.b] = g
        end
    end
    return by
end

-- Titik tanam: grid di permukaan atas gundukan, dalam koordinat objek (sama dengan rec.x / rec.z game).
local function freeCells(part, g, cap)
    local need = cap - (g and g.count or 0)
    if need <= 0 then return {} end
    local total = math.ceil(cap * 1.25) + 4
    local w = math.max(part.Size.X - 2 * CFG.margin, 0.5)
    local d = math.max(part.Size.Z - 2 * CFG.margin, 0.5)
    local cols = math.max(1, math.ceil(math.sqrt(total * w / d)))
    local rows = math.max(1, math.ceil(total / cols))
    local out = {}
    for r = 0, rows - 1 do
        for c = 0, cols - 1 do
            local lx, lz = -w / 2 + (c + 0.5) * w / cols, -d / 2 + (r + 0.5) * d / rows
            local taken = false
            if g then
                for _, p in ipairs(g.pts) do
                    if math.abs(p[1] - lx) < CFG.cellTol and math.abs(p[2] - lz) < CFG.cellTol then taken = true break end
                end
            end
            if not taken then
                out[#out + 1] = { lx, lz }
                if #out >= need then return out end
            end
        end
    end
    return out
end

-- ---------- Karakter, bibit, remote ----------
local function body()
    local c = player.Character
    return c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
end
local function ensureNear(pos)
    local root = body()
    for _ = 1, 10 do
        if root then break end
        task.wait(0.5)
        root = body()
    end
    if not root then return false end
    if (root.Position - pos).Magnitude > CFG.reach then
        root.CFrame = CFrame.new(pos + Vector3.new(0, CFG.stand, 0))
        task.wait(0.35)
    end
    return true
end
local function seedTool()
    local want = CFG.crop:lower()
    for _, holder in ipairs({ player.Character, player:FindFirstChildOfClass("Backpack") }) do
        if holder then
            for _, t in ipairs(holder:GetChildren()) do
                local a = t:IsA("Tool") and t:GetAttribute("TanamBibit")
                if a ~= nil and (tostring(a):lower() == want or t.Name:lower():find(want, 1, true)) then return t end
            end
        end
    end
    return nil
end
local function equip(tool)
    if tool.Parent ~= player.Character then
        local _, hum = body()
        if hum then
            hum:EquipTool(tool)
            task.wait(0.2)
        end
    end
end

local function ensureSeeds(want)
    local have = seeds()
    local qty = math.min(want - have, CFG.maxBeli, CFG.maxPunya - have, CFG.buyLimit)
    if qty < 1 then return true end
    if os.clock() < nextBuy then return false end
    for _ = 1, 6 do
        if qty < 1 then break end
        local ok, res = pcall(function() return rfBeli:InvokeServer(CFG.crop, qty) end)
        if ok and type(res) == "table" and res.ok then
            bought += tonumber(res.qty) or qty
            task.wait(0.8)
            return true
        end
        log("beli " .. qty .. " bibit gagal: " .. tostring(ok and type(res) == "table" and res.msg or res))
        qty = math.floor(qty / 2)
        task.wait(1)
    end
    nextBuy = os.clock() + CFG.buyBackoff
    return false
end

-- Hasil: "ok" | "skipcell" | "skipbed" | "stop"
local function tryPlant(part, cell)
    local pos = part.CFrame:PointToWorldSpace(Vector3.new(cell[1], part.Size.Y / 2, cell[2]))
    local retries = 0
    while alive and enabled do
        local tool = seedTool()
        if not tool then return "stop" end
        if not ensureNear(pos) then return "stop" end
        equip(tool)
        local ok, success, reason = pcall(function() return rfTanam:InvokeServer(tool:GetAttribute("TanamBibit"), pos) end)
        if not ok then
            log("remote error: " .. tostring(success))
            return "stop"
        end
        if success then return "ok" end
        reason = tostring(reason)
        if reason == "cooldown" and retries < 4 then
            retries += 1
            task.wait(0.3)
        elseif reason == "jauh" and retries < 2 then
            retries += 1
            local root = body()
            if root then root.CFrame = CFrame.new(pos + Vector3.new(0, CFG.stand, 0)) end
            task.wait(0.4)
        elseif reason == "gundukan_penuh" then
            return "skipbed"
        elseif reason == "terlalu_dekat" or reason == "bukan_gundukan" then
            return "skipcell"
        elseif reason == "bibit_habis" or reason == "penuh" or reason == "tanpa_lahan" or reason == "belum_siap" then
            log("berhenti: " .. reason)
            return "stop"
        else
            log("ditolak server: " .. reason)
            return "skipcell"
        end
    end
    return "stop"
end

local function doPass()
    local st, why = getState()
    if not st then return setStatus(why) end
    local beds = getBeds(st.Name)
    if not beds then return setStatus("gundukan lahan belum termuat") end
    if player:GetAttribute("Tanam_Auto") ~= true then log("catatan: auto panen bawaan game belum ON") end
    local cap, by, nums, empty = capacity(), groupPlants(st), {}, 0
    for n in pairs(beds) do nums[#nums + 1] = n end
    table.sort(nums)
    for _, n in ipairs(nums) do empty += math.max(0, cap - (by[n] and by[n].count or 0)) end
    if empty < CFG.minBatch then
        return setStatus(string.format("menunggu panen | slot kosong %d | bibit %d | tertanam %d", empty, seeds(), planted))
    end
    if not ensureSeeds(math.min(empty, CFG.maxPunya)) and seeds() < 1 then
        return setStatus("bibit habis dan gagal beli (cek uang / level / Kos Lv). Coba lagi nanti.")
    end
    local fails = 0
    for _, n in ipairs(nums) do
        if not (alive and enabled) then break end
        local part = beds[n]
        local cells = freeCells(part, by[n], cap)
        for _, cell in ipairs(cells) do
            if not (alive and enabled) then break end
            if seeds() < 1 then ensureSeeds(math.min(empty, CFG.maxPunya)) end
            if seeds() < 1 then break end
            local r = tryPlant(part, cell)
            if r == "ok" then
                planted += 1
                fails = 0
                task.wait(CFG.plantDelay)
            elseif r == "skipbed" or r == "stop" then
                if r == "stop" then fails += 1 end
                break
            else
                fails += 1
            end
            if fails >= 8 then break end
        end
        setStatus(string.format("menanam | gundukan %d | bibit %d | tertanam %d | dibeli %d", n, seeds(), planted, bought))
        if fails >= 8 then break end
    end
end

task.spawn(function()
    while alive do
        if enabled then
            local ok, err = pcall(doPass)
            if not ok then
                log("error: " .. tostring(err))
                task.wait(3)
            end
        end
        task.wait(CFG.idle)
    end
end)
setStatus("aktif | " .. CFG.crop)
