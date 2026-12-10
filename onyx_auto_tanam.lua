-- ONYX AUTO TANAM v2 | modul Onyx Hub: auto beli bibit + auto tanam. Tanpa hook.
-- Tombol muncul di halaman FARM. Prioritas gerak: Santa > Homework > Pickup/Feed/Convert > Tanam.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local genv = getgenv()
if type(genv.ONYX_TANAM_STOP) == "function" then pcall(genv.ONYX_TANAM_STOP) end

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
    plantDelay = 0.17,               -- jeda antar tanam (sedikit di atas cooldown game); naikkan kalau server menolak "cooldown"
    minBatch = 20, idle = 5, buyBackoff = 60,
    buyLimit = 500,                  -- maks bibit per sekali beli; turunkan kalau mau hemat uang
    hwWindow = 10, farmWindow = 8,   -- detik: dianggap masih bekerja setelah aktivitas Homework / Pickup terakhir
}
-- Remote: ReplicatedStorage.NKSystem.Packages.Knit.Services.TanamService.RF.{Tanam,BeliBibit}
-- Tahap Homework yang memindahkan karakter (ONYX_HOMEWORK_STAGE di core hub):
local HW_WORK = { HW_MOVE = true, HW_USE = true, HW_EQUIP_BROOM = true, HW_PROMPT_ACTIVATION = true,
    HW_OWNS_HOUSE = true, HW_DISPOSE = true, HW_GET = true }
-- Potongan pesan status Pickup/Feed/Convert yang berarti karakter sedang bergerak/berinteraksi:
local FARM_WORK = { "TELEPORT", "MENUJU", "MENGAMBIL", "MENGISI", "MENEKAN", "MEMBUKA", "MESIN", "MEMBERSIHKAN", "PATHFIND" }

local alive, enabled = true, false
local planted, bought, nextBuy = 0, 0, 0
local mine, lastHw, lastStage, lastFarm = false, 0, nil, 0
local lastLine, lastRaw = "mati", nil
local btn, hubGui

local function log(text) print("[AUTO TANAM] " .. text) end
local function hubAlive()
    return alive and genv.ONYX_HUB_SHUTDOWN ~= true and (hubGui == nil or hubGui.Parent ~= nil)
end

-- ---------- Tombol di GUI hub ----------
local function paint()
    if not (btn and btn.Parent) then return end
    btn.Text = "AUTO TANAM  " .. (enabled and "[ON]" or "[OFF]") .. "\n" .. lastLine
    btn.BackgroundColor3 = enabled and Color3.fromRGB(18, 103, 86) or Color3.fromRGB(25, 43, 60)
end
local function setStatus(text)
    if text == lastRaw then return end
    lastRaw = text
    lastLine = text:sub(1, 46)
    log(text)
    paint()
end

hubGui = player:WaitForChild("PlayerGui"):WaitForChild("RaelsTricksV18", 60)
local scroll = hubGui and hubGui:FindFirstChild("FeatureScroll", true)
for _ = 1, 30 do
    if scroll then break end
    task.wait(1)
    scroll = hubGui and hubGui:FindFirstChild("FeatureScroll", true)
end
if not scroll then
    warn("[AUTO TANAM] GUI Onyx Hub (FeatureScroll) tidak ditemukan, modul tidak dipasang")
    return
end
btn = Instance.new("TextButton")
btn.Name = "OnyxFarmTanamToggle"  -- nama berisi "farm" supaya hub menaruhnya di halaman FARM
btn.Size = UDim2.new(1, -24, 0, 40)
btn.BorderSizePixel = 0
btn.TextColor3 = Color3.fromRGB(220, 240, 250)
btn.TextSize = 10
btn.Font = Enum.Font.GothamBold
btn.ZIndex = 7
btn.Parent = scroll
local bc = Instance.new("UICorner")
bc.CornerRadius = UDim.new(0, 8)
bc.Parent = btn
local bs = Instance.new("UIStroke")
bs.Color = Color3.fromRGB(64, 105, 132)
bs.Transparency = 0.35
bs.Parent = btn
paint()
btn.Activated:Connect(function()
    enabled = not enabled
    lastRaw = nil
    setStatus(enabled and "aktif" or "dimatikan")
end)

-- ---------- Deteksi aktivitas fitur lain (gantian gerak) ----------
local origFarmStatus, farmWrapper
local function wrapFarmStatus()
    local cur = genv.ONYX_FARM_STATUS
    if type(cur) ~= "function" or cur == farmWrapper then return end
    origFarmStatus = cur
    farmWrapper = function(message, ...)
        local m = tostring(message or ""):upper()
        for _, key in ipairs(FARM_WORK) do
            if m:find(key, 1, true) then lastFarm = os.clock() break end
        end
        return origFarmStatus(message, ...)
    end
    genv.ONYX_FARM_STATUS = farmWrapper
end
local function blockedBy()
    if genv.ONYX_SANTA_PRIORITY == true or (genv.ONYX_SANTA_MOVING == true and not mine) then return "santa" end
    if genv.ONYX_HOMEWORK_TP_BUSY == true or genv.ONYX_HOMEWORK_ACTION_BUSY == true then return "homework" end
    local now = os.clock()
    local stage = genv.ONYX_HOMEWORK_STAGE
    if stage ~= lastStage then
        lastStage = stage
        if HW_WORK[stage] then lastHw = now end
    end
    if now - lastHw < CFG.hwWindow then return "homework" end
    if now - lastFarm < CFG.farmWindow then return "pickup" end
    return nil
end
local function waitTurn()
    while hubAlive() and enabled do
        local why = blockedBy()
        if not why then return true end
        setStatus("gantian: menunggu " .. why)
        task.wait(0.25)
    end
    return false
end
local function claim()
    mine = true
    genv.ONYX_SANTA_MOVING = true  -- Homework menunggu selagi flag ini true (dipakai juga oleh modul Santa)
end
local function release()
    if mine and genv.ONYX_SANTA_MOVING == true then genv.ONYX_SANTA_MOVING = false end
    mine = false
end

local function stop()
    alive, enabled = false, false
    release()
    if farmWrapper and genv.ONYX_FARM_STATUS == farmWrapper then genv.ONYX_FARM_STATUS = origFarmStatus end
    pcall(function() if btn then btn:Destroy() end end)
    genv.ONYX_TANAM_API = nil
    if genv.ONYX_TANAM_STOP == stop then genv.ONYX_TANAM_STOP = nil end
end
genv.ONYX_TANAM_STOP = stop
genv.ONYX_TANAM_API = {
    Set = function(v) enabled = v == true lastRaw = nil setStatus(enabled and "aktif" or "dimatikan") end,
    GetState = function() return { enabled = enabled, planted = planted, bought = bought } end,
}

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
    setStatus("remote TanamService tidak ditemukan")
    enabled = false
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
    if type(name) ~= "string" or name == "" then return nil, "belum punya lahan di server ini" end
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
        task.wait(0.3)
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

-- Satu langkah tanam. Hasil: "ok" | alasan penolakan server | "stop"
local function attempt(pos)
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
    return tostring(reason)
end

-- Hasil: "ok" | "skipcell" | "skipbed" | "stop"
local function tryPlant(part, cell)
    local pos = part.CFrame:PointToWorldSpace(Vector3.new(cell[1], part.Size.Y / 2, cell[2]))
    local retries = 0
    while hubAlive() and enabled do
        if not waitTurn() then return "stop" end
        claim()
        local res = attempt(pos)
        release()
        if res == "ok" then return "ok" end
        if res == "stop" then return "stop" end
        if res == "cooldown" and retries < 4 then
            retries += 1
            task.wait(0.25)
        elseif res == "jauh" and retries < 2 then
            retries += 1
            local root = body()
            if root then root.CFrame = CFrame.new(pos + Vector3.new(0, CFG.stand, 0)) end
            task.wait(0.4)
        elseif res == "gundukan_penuh" then
            return "skipbed"
        elseif res == "terlalu_dekat" or res == "bukan_gundukan" then
            return "skipcell"
        elseif res == "bibit_habis" or res == "penuh" or res == "tanpa_lahan" or res == "belum_siap" then
            log("berhenti: " .. res)
            return "stop"
        else
            log("ditolak server: " .. res)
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
    local cap, by, nums, empty = capacity(), groupPlants(st), {}, 0
    for n in pairs(beds) do nums[#nums + 1] = n end
    table.sort(nums)
    for _, n in ipairs(nums) do empty += math.max(0, cap - (by[n] and by[n].count or 0)) end
    if empty < CFG.minBatch then
        return setStatus(string.format("menunggu panen | kosong %d | bibit %d", empty, seeds()))
    end
    if not ensureSeeds(math.min(empty, CFG.maxPunya)) and seeds() < 1 then
        return setStatus("bibit habis, gagal beli (uang/level/Kos)")
    end
    local fails = 0
    for _, n in ipairs(nums) do
        if not (hubAlive() and enabled) then break end
        local part = beds[n]
        for _, cell in ipairs(freeCells(part, by[n], cap)) do
            if not (hubAlive() and enabled) then break end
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
        setStatus(string.format("menanam g%d | bibit %d | total %d", n, seeds(), planted))
        if fails >= 8 then break end
    end
end

task.spawn(function()
    task.wait(2)
    pcall(wrapFarmStatus)
    while hubAlive() do
        if enabled then
            local ok, err = pcall(doPass)
            release()
            if not ok then
                log("error: " .. tostring(err))
                task.wait(3)
            end
        end
        task.wait(CFG.idle)
        if farmWrapper == nil or genv.ONYX_FARM_STATUS ~= farmWrapper then pcall(wrapFarmStatus) end
    end
    stop()
end)
setStatus("siap, tekan untuk mulai")
