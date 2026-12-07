-- ONYX HUB | MAIN LOADER
-- Auto ACC diambil persis dari test.lua commit 441cb62.
-- Fitur lain di main.lua dipertahankan.

local bootstrapEnv = getgenv()

-- ==========================================
-- ONYX HUB TELEMETRY (NON-BLOCKING)
-- Identitas dilaporkan client; bukan bukti anti-spoof.
-- ==========================================
task.spawn(function()
    pcall(function()
        local telemetryPlayer = game:GetService("Players").LocalPlayer
        if not telemetryPlayer then return end

        local HttpService = game:GetService("HttpService")
        local payload = HttpService:JSONEncode({
            userId = tostring(telemetryPlayer.UserId),
            username = tostring(telemetryPlayer.Name),
            script = "Onyx Hub"
        })

        local requestFunction = bootstrapEnv.request or bootstrapEnv.http_request
        if type(requestFunction) ~= "function" and type(bootstrapEnv.syn) == "table" then
            requestFunction = bootstrapEnv.syn.request
        end
        if type(requestFunction) ~= "function" and type(bootstrapEnv.http) == "table" then
            requestFunction = bootstrapEnv.http.request
        end
        if type(requestFunction) ~= "function" then return end

        requestFunction({
            Url = "https://rael-tricks-telemetry.mrifkyaliefpratama-15a.workers.dev",
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json"
            },
            Body = payload
        })
    end)
end)
-- ONYX_HUB_TELEMETRY_V1
if type(bootstrapEnv.ONYX_SANTA_STOP) == "function" then
    pcall(bootstrapEnv.ONYX_SANTA_STOP)
end
-- Stop any Farm engine left running by an older Onyx version.
bootstrapEnv.RFC_Running = false
for _, key in ipairs({"RFC_Connections"}) do
    local connections = bootstrapEnv[key]
    if connections then
        for _, connection in ipairs(connections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(connections)
    end
end
for _, key in ipairs({"RFC_Objects"}) do
    local objects = bootstrapEnv[key]
    if objects then
        for _, object in ipairs(objects) do
            pcall(function() object:Destroy() end)
        end
        table.clear(objects)
    end
end
local legacyPlayerGui = game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
local legacyFarmGui = legacyPlayerGui and legacyPlayerGui:FindFirstChild("RaelFarmFeedConvert")
if legacyFarmGui then legacyFarmGui:Destroy() end

local url = "https://raw.githubusercontent.com/rael-kertia/Onyx-Hub/main/onyx_hub.lua?v=homework-role-final-20261207-r10"
local response = game:HttpGet(url)
response = response:gsub("homework%-trash%-lock%-20261202%-r1", "homework-role-final-20261207-r9")
assert(type(response) == "string" and #response > 10000, "ONYX HUB: core gagal diunduh")

local wrapperPatchMarker = "wrapper = wrapper:sub(1, at - 1) .. patch .. \"\\n\" .. wrapper:sub(at)"
local wrapperPatchAt = response:find(wrapperPatchMarker, 1, true)
assert(wrapperPatchAt, "ONYX AUTO ACC: titik integrasi core tidak ditemukan")

local wrapperPatch = [==[
patch = patch .. [====[

-- AUTO ACC: sisipkan ke source GUI pada anchor yang benar.
-- Core asli tidak memiliki blok Auto ACC lama untuk diganti.
local autoAccInsertMarker = "local function updateButtons()"
local autoAccInsertAt = source:find(autoAccInsertMarker, 1, true)
assert(autoAccInsertAt, "AUTO ACC: anchor GUI updateButtons tidak ditemukan")
-- HAPUS JALUR AUTO ACC LEGACY.
-- Versi lama selalu menekan AccBtn dengan VirtualInputManager tanpa filter nominal.
-- Blok legacy berada sebelum blok Auto Gacha di source hasil decode.
local legacyAutoAccStart = source:find("-- AUTO ACC - TERINTEGRASI KE RAEL'S TRICKS", 1, true)
if legacyAutoAccStart then
    local nextSourceBlock = source:find("-- AUTO GACHA - TERINTEGRASI KE GUI UTAMA", legacyAutoAccStart, true)
    assert(nextSourceBlock, "AUTO ACC: batas akhir blok legacy tidak ditemukan")
    source = source:sub(1, legacyAutoAccStart - 1) .. source:sub(nextSourceBlock)
end

local autoAccAlreadyInjected = source:find("AutoAccButton", 1, true) ~= nil
assert(not autoAccAlreadyInjected, "AUTO ACC: instance legacy masih tertinggal setelah pembersihan")

local autoAccInsert = [=[
-- AUTO ACC - FILTER NOMINAL SEWA
frame.Size = UDim2.fromOffset(205, 190)
status.Position = UDim2.fromOffset(5, 163)

local autoAccEnabled = false
local autoAccBusy = false
local autoAccDone = setmetatable({}, {__mode = "k"})
local autoAccAttempt = setmetatable({}, {__mode = "k"})

local autoAccButton = Instance.new("TextButton")
autoAccButton.Name = "AutoAccButton"
autoAccButton.Size = UDim2.fromOffset(195, 27)
autoAccButton.Position = UDim2.fromOffset(5, 190)
autoAccButton.BackgroundColor3 = Color3.fromRGB(127, 29, 29)
autoAccButton.BorderSizePixel = 0
autoAccButton.Text = "AUTO ACC: OFF"
autoAccButton.TextColor3 = Color3.fromRGB(248, 250, 252)
autoAccButton.TextSize = 10
autoAccButton.Font = Enum.Font.GothamBold
autoAccButton.Parent = frame
Instance.new("UICorner", autoAccButton).CornerRadius = UDim.new(0, 6)

local function setAutoAcc(enabled)
    autoAccEnabled = enabled
    autoAccButton.Text = enabled and "AUTO ACC: ON" or "AUTO ACC: OFF"
    autoAccButton.BackgroundColor3 = enabled
        and Color3.fromRGB(5, 150, 105)
        or Color3.fromRGB(127, 29, 29)
    setStatus(enabled and "AUTO ACC AKTIF | BATAS RP50 JUTA"
        or "AUTO ACC NONAKTIF")
end

connect(autoAccButton.Activated, function()
    if alive() then setAutoAcc(not autoAccEnabled) end
end)

local function autoAccParseAmount(value)
    local raw = tostring(value or "")
    local amount = raw:match("[Rr][Pp]%s*%.?%s*([%d][%d%.,]*)")
    if not amount then return nil end
    local digits = amount:gsub("[^%d]", "")
    if digits == "" then return nil end
    return tonumber(digits)
end

local function autoAccGetCards()
    local result = {}
    local requestUI = playerGui:FindFirstChild("PermintaanSewaUI")
    if not requestUI then return result end
    if requestUI:IsA("ScreenGui") and not requestUI.Enabled then
        return result
    end

    local stack = requestUI:FindFirstChild("Tumpukan", true)
    if not stack then return result end

    for _, card in ipairs(stack:GetChildren()) do
        if card.Name:match("^Kartu_%d+$") and card.Visible then
            local body = card:FindFirstChild("Isi")
            local tag = body and body:FindFirstChild("Tag")
            local tagLabel = tag and tag:FindFirstChild("Label")
            local info = body and body:FindFirstChild("Info")
            local accept = body and body:FindFirstChild("AccBtn")
            local reject = body and body:FindFirstChild("TolakBtn")

            if tagLabel and info
            and tostring(tagLabel.Text):upper():find("PERMINTAAN SEWA", 1, true) then
                local amount = autoAccParseAmount(info.Text)
                -- Semua nominal valid harus masuk antrean:
                -- > Rp50 juta = ACC, <= Rp50 juta = TOLAK.
                if amount then
                    local decision = amount > 50000000 and "TERIMA" or "TOLAK"
                    local target = decision == "TERIMA" and accept or reject
                    if target and target:IsA("GuiButton")
                    and target.Visible and target.Active then
                        local pos = target.AbsolutePosition
                        local size = target.AbsoluteSize
                        result[#result + 1] = {
                            card = card,
                            button = target,
                            amount = amount,
                            info = tostring(info.Text),
                            decision = decision,
                            x = pos.X + size.X / 2,
                            y = pos.Y + size.Y / 2
                        }
                    end
                end
            end
        end
    end

    table.sort(result, function(a, b) return a.y < b.y end)
    return result
end

local function autoAccClick(item)
    -- Jangan pernah memakai referensi tombol atau nominal dari hasil scan lama.
    -- Baca ulang isi kartu dan cari tombol langsung dari kartu yang masih aktif.
    local card = item and item.card
    if not card or not card.Parent or not card.Visible then
        return false
    end

    local body = card:FindFirstChild("Isi")
    local tag = body and body:FindFirstChild("Tag")
    local tagLabel = tag and tag:FindFirstChild("Label")
    local info = body and body:FindFirstChild("Info")
    if not body or not tagLabel or not info
    or not tostring(tagLabel.Text):upper():find("PERMINTAAN SEWA", 1, true) then
        return false
    end

    -- Parse teks live, bukan cache. Tidak ada nominal = tidak ada aksi.
    local liveText = tostring(info.Text or "")
    local liveAmount = autoAccParseAmount(liveText)
    if not liveAmount or liveAmount ~= item.amount
    or liveText ~= item.info then
        return false
    end

    local shouldAccept = liveAmount > 50000000
    local expectedName = shouldAccept and "AccBtn" or "TolakBtn"
    local forbiddenName = shouldAccept and "TolakBtn" or "AccBtn"

    local accept = body:FindFirstChild("AccBtn")
    local reject = body:FindFirstChild("TolakBtn")
    local button = shouldAccept and accept or reject

    -- Fail closed: tombol target wajib tepat, tombol lawan wajib berbeda.
    if not button or button == (shouldAccept and reject or accept)
    or button.Name ~= expectedName
    or not button:IsA("GuiButton")
    or not button.Parent or button.Parent ~= body
    or not button.Visible or not button.Active
    or (button.Name == forbiddenName) then
        return false
    end

    -- Pemeriksaan terakhir tepat sebelum Activate untuk mencegah kartu berubah.
    local finalText = tostring(info.Text or "")
    local finalAmount = autoAccParseAmount(finalText)
    if finalText ~= liveText or finalAmount ~= liveAmount
    or ((finalAmount > 50000000) ~= (button.Name == "AccBtn")) then
        return false
    end

    -- Kirim input sentuh ke TOMBOL YANG SUDAH DIPILIH.
    -- Hindari metode Activate yang bukan bagian dari API GuiButton terdokumentasi.
    local input = game:GetService("VirtualInputManager")
    -- Posisi ACC mengikuti titik tengah AccBtn seperti jalur klik lama.
    -- TOLAK memakai titik tengah tombolnya sendiri, digeser sedikit ke kiri.
    local acceptButton = body:FindFirstChild("AccBtn")
    if not acceptButton or not acceptButton:IsA("GuiButton")
    or not acceptButton.Visible then
        return false
    end

    local clickButton = shouldAccept and acceptButton or button
    local pos = clickButton.AbsolutePosition
    local size = clickButton.AbsoluteSize
    local x = pos.X + size.X / 2
    local y = pos.Y + size.Y / 2
    if not shouldAccept then
        x = x - 8
    end
    -- Utamakan event tombol langsung: tidak bergantung pada posisi kursor.
    -- Jika executor tidak menyediakan firesignal, gunakan GuiButton:Activate().
    local fired = false

    if typeof(firesignal) == "function" then
        local ok = pcall(function()
            firesignal(button.Activated)
        end)
        fired = ok
    end

    if not fired then
        local ok = pcall(function()
            button:Activate()
        end)
        fired = ok
    end

    if fired then
        task.wait(0.45)
        if not card.Parent or not card.Visible then
            return true
        end
    end

    -- Fallback event MouseButton1Click untuk GUI yang memakai event lama.
    if card.Parent and card.Visible and button.Parent and button.Visible then
        if typeof(firesignal) == "function" then
            pcall(function()
                firesignal(button.MouseButton1Click)
            end)
            task.wait(0.65)
        end
    end

    return not card.Parent or not card.Visible
end

task.spawn(function()
    while alive() and gui.Parent do
        if autoAccEnabled and not autoAccBusy then
            local cards = autoAccGetCards()
            local processed = false

            -- Tidak mensyaratkan jumlah kartu minimum. Satu kartu maupun
            -- dua kartu diproses dengan scan ulang setelah setiap aksi.
            for _, item in ipairs(cards) do
                local fingerprint = item.info .. "|" .. tostring(item.amount)
                    .. "|" .. item.decision
                local now = os.clock()

                if autoAccDone[item.card] ~= fingerprint
                and (not autoAccAttempt[item.card]
                    or now - autoAccAttempt[item.card] >= 3) then
                    autoAccBusy = true
                    autoAccAttempt[item.card] = now

                    local valid
                    for _, current in ipairs(autoAccGetCards()) do
                        if current.card == item.card
                        and current.amount == item.amount
                        and current.decision == item.decision
                        and current.info == item.info then
                            valid = current
                            break
                        end
                    end

                    if valid then
                        local clicked = autoAccClick(valid)
                        if clicked then
                            autoAccDone[item.card] = fingerprint
                            setStatus("AUTO ACC " .. valid.decision
                                .. " | RP " .. tostring(valid.amount))
                        else
                            setStatus("AUTO ACC: KLIK BELUM TERKONFIRMASI")
                        end
                    end

                    autoAccBusy = false
                    processed = true
                    break
                end
            end

            if processed then
                -- Beri UI waktu menyusun ulang kartu, lalu scan ulang dari awal.
                task.wait(0.35)
            end
        end
        task.wait(0.15)
    end
end)
]=]

if not autoAccAlreadyInjected then
    source = source:sub(1, autoAccInsertAt - 1)
        .. autoAccInsert .. "\n"
        .. source:sub(autoAccInsertAt)
end
]====]

-- HOMEWORK BRIDGE: expose Homework state and serialize prompt actions.
patch = patch .. [====[
local function onyxPatchOnce(text, oldText, newText, label)
    local first, last = text:find(oldText, 1, true)
    assert(first, "HOMEWORK BRIDGE: anchor tidak ditemukan: " .. label)
    assert(not text:find(oldText, last + 1, true),
        "HOMEWORK BRIDGE: anchor duplikat: " .. label)
    return text:sub(1, first - 1) .. newText .. text:sub(last + 1)
end

source = onyxPatchOnce(
    source,
    "local function hwUse(prompt)",
    "local function hwUseImpl(prompt)",
    "HOMEWORK USE IMPLEMENTATION"
)

local hwUseBridge = [=[
local function hwIsHouseCleanPrompt(prompt)
    if not prompt or not prompt:IsA("ProximityPrompt") then return false end
    local action = tostring(prompt.ActionText or ""):lower()
    local name = tostring(prompt.Name or ""):lower()
    local object = tostring(prompt.ObjectText or ""):lower()
    return action:find("bersihkan", 1, true) ~= nil
        or name:find("bersihkan", 1, true) ~= nil
        or object:find("bersihkan", 1, true) ~= nil
end

local function hwEquipSapuBiasa(prompt)
    if not hwIsHouseCleanPrompt(prompt) then return end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not humanoid then return end
    local backpack = player:FindFirstChildOfClass("Backpack")
        or player:FindFirstChild("Backpack")
    local function findBroom(container)
        if not container then return nil end
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") then
                local normalized = item.Name:lower():gsub("[%s_%-]", "")
                if normalized == "sapubiasa" then return item end
            end
        end
        return nil
    end
    local tool = findBroom(character) or findBroom(backpack)
    if not tool or tool.Parent == character then return end
    pcall(function() humanoid:EquipTool(tool) end)
    task.wait(0.25)
end

local function hwUse(prompt)
    -- Shared prompt mutex: Homework waits while Auto Clean is interacting.
    while alive() and homeworkEnabled
    and env.ONYX_HOMEWORK_ACTION_BUSY == true do
        task.wait(0.05)
    end
    if not alive() or not homeworkEnabled or not hwPromptAllowed(prompt) then return false end

    -- Auto Clean may have completed this exact prompt while Homework waited.
    -- Treat an already-gone/disabled prompt as completed, not as a Homework failure.
    if not prompt or not prompt.Parent or not prompt.Enabled then
        return alive() and homeworkEnabled
    end

    env.ONYX_HOMEWORK_ACTION_BUSY = true
    local ok, result = xpcall(function()
        hwEquipSapuBiasa(prompt)
        return hwUseImpl(prompt)
    end, function(err)
        return err
    end)
    env.ONYX_HOMEWORK_ACTION_BUSY = false
    if not ok then error(result) end
    return result
end

]=]

source = onyxPatchOnce(
    source,
    "local function hwWaitCarry(value)",
    hwUseBridge .. "local function hwWaitCarry(value)",
    "HOMEWORK ACTION BRIDGE INSERT"
)


-- HOMEWORK ROLE LOCK TEST
-- Helpers are declared before hwMove/hwUse so all local references are in scope.
local roleLockPatch = [=[
local hwEmployerCache = {
    checkedAt = 0,
    userId = nil,
    valid = false
}

local function hwExtractEmployerId(value, depth, seen)
    if depth > 3 or value == nil then return nil end

    local valueType = typeof(value)
    if valueType == "Instance" then
        if value:IsA("Player") then return tonumber(value.UserId) end
        return nil
    end

    if valueType == "number" then
        if value > 0 and value % 1 == 0 then return value end
        return nil
    end

    if valueType == "string" then
        local id = tonumber(value)
        if id and id > 0 and id % 1 == 0 then return id end
        return nil
    end

    if type(value) ~= "table" then return nil end
    seen = seen or {}
    if seen[value] then return nil end
    seen[value] = true

    -- Hanya field identitas bos yang eksplisit; tidak membaca daftar GetBosses.
    for _, key in ipairs({"uid", "userId", "UserId", "ownerUserId", "OwnerUserId"}) do
        local candidate = value[key]
        if candidate ~= nil then
            local id = hwExtractEmployerId(candidate, depth + 1, seen)
            if id then return id end
        end
    end

    for _, key in ipairs({"boss", "owner", "data", "result"}) do
        local nested = value[key]
        if type(nested) == "table" then
            local id = hwExtractEmployerId(nested, depth + 1, seen)
            if id then return id end
        end
    end
    return nil
end

local function hwTargetOwnerId()
    local role = tostring(player:GetAttribute("KokosanRole") or ""):lower()
    if role == "owner" then
        return player.UserId
    end
    if role ~= "karyawan" then
        return nil
    end

    -- Cache singkat agar RemoteFunction tidak dipanggil pada setiap prompt.
    if os.clock() - hwEmployerCache.checkedAt < 2 then
        return hwEmployerCache.valid and hwEmployerCache.userId or nil
    end
    hwEmployerCache.checkedAt = os.clock()
    hwEmployerCache.valid = false
    hwEmployerCache.userId = nil

    local replicated = game:GetService("ReplicatedStorage")
    local nk = replicated:FindFirstChild("NKSystem")
    local packages = nk and nk:FindFirstChild("Packages")
    local knit = packages and packages:FindFirstChild("Knit")
    local services = knit and knit:FindFirstChild("Services")
    local service = services and services:FindFirstChild("KaryawanService")
    local rf = service and service:FindFirstChild("RF")
    local getMyBoss = rf and rf:FindFirstChild("GetMyBoss")

    if not getMyBoss or not getMyBoss:IsA("RemoteFunction") then
        return nil
    end

    local ok, result = pcall(function()
        return getMyBoss:InvokeServer()
    end)
    if not ok or result == nil then
        return nil
    end

    local employerId = hwExtractEmployerId(result, 0)
    if not employerId or employerId == player.UserId then
        return nil
    end

    hwEmployerCache.userId = employerId
    hwEmployerCache.valid = true
    return employerId
end

local function hwOwnsHouse(house)
    if not house then return false end
    local targetOwnerId = hwTargetOwnerId()
    if not targetOwnerId then return false end
    return tonumber(house:GetAttribute("OwnerUserId")) == targetOwnerId
end

local function hwPromptAllowed(prompt)
    if not prompt or not prompt.Parent then return false end
    local folder = W:FindFirstChild("KosanSpawned")
    local node = prompt

    while node and node.Parent do
        if folder and node.Parent == folder then
            return hwOwnsHouse(node)
        end
        if node.Parent == W then
            return prompt.Name == "BuangPrompt"
                and node.Name:match("^ZonaSpawanGedung") ~= nil
        end
        node = node.Parent
    end
    return false
end
]=]

source = onyxPatchOnce(
    source,
    "local function hwMove(prompt)",
    roleLockPatch .. "local function hwMove(prompt)",
    "HOMEWORK ROLE HELPERS BEFORE MOVEMENT"
)

-- Core dapat tiba pada salah satu dari dua bentuk, bergantung pada
-- apakah patch legacy HOMEWORK SCAN ALL HOUSES sudah diterapkan.
local hwOwnerAnchorOriginal = [=[local function hwOwnsHouse(house)
    if not house then return false end
    return tonumber(house:GetAttribute("OwnerUserId")) == player.UserId
end]=]
local hwOwnerAnchorLegacy = [=[local function hwOwnsHouse(house)
    if not house then return false end
    local ownerId = tonumber(house:GetAttribute("OwnerUserId"))
    if ownerId == player.UserId or ownerId == 11257181835 then
        return true
    end
    return house.Name:match("^Kos_" .. tostring(player.UserId) .. "_") ~= nil
end]=]

local originalAt = source:find(hwOwnerAnchorOriginal, 1, true)
local legacyAt = source:find(hwOwnerAnchorLegacy, 1, true)
assert(not (originalAt and legacyAt),
    "HOMEWORK BRIDGE: dua versi hwOwnsHouse ditemukan sekaligus")
if originalAt then
    source = source:sub(1, originalAt - 1)
        .. "-- hwOwnsHouse is defined by the role-lock block above."
        .. source:sub(originalAt + #hwOwnerAnchorOriginal)
elseif legacyAt then
    source = source:sub(1, legacyAt - 1)
        .. "-- hwOwnsHouse is defined by the role-lock block above."
        .. source:sub(legacyAt + #hwOwnerAnchorLegacy)
else
    error("HOMEWORK BRIDGE: hwOwnsHouse tidak cocok dengan versi asli maupun legacy")
end

source = onyxPatchOnce(
    source,
    [=[local function homeworkRun()
    if homeworkBusy then return end]=],
    [=[local function homeworkRun()
    if homeworkBusy then return end
    if not hwTargetOwnerId() then
        homeworkEnabled = false
        setStatus("ROLE / MAJIKAN TIDAK VALID - HOMEWORK DIHENTIKAN")
        pcall(updateButtons)
        return
    end]=],
    "HOMEWORK FAIL-CLOSED ROLE CHECK AT START"
)

source = onyxPatchOnce(
    source,
    [=[local function hwMove(prompt)
    if not alive() or not homeworkEnabled then return false end]=],
    [=[local function hwMove(prompt)
    if not alive() or not homeworkEnabled or not hwPromptAllowed(prompt) then return false end]=],
    "HOMEWORK PRE-MOVE OWNER VALIDATION"
)

]====]
]==]

response = response:sub(1, wrapperPatchAt - 1)
    .. wrapperPatch .. "\n"
    .. response:sub(wrapperPatchAt)

local chunk, compileError = loadstring(response)
assert(type(chunk) == "function", "ONYX HUB: kompilasi gagal: " .. tostring(compileError))
chunk()

-- =========================================================
-- ONYX SANTA AUTO COLLECT - PRIORITAS DI ATAS HOMEWORK
-- Hadiah pertama: teleport | hadiah berikutnya: PathfindingService
-- =========================================================
local function onyxSantaReport(message)
    local report = "ONYX SANTA: " .. tostring(message)
    pcall(function()
        if typeof(setclipboard) == "function" then setclipboard(report) end
    end)
    pcall(function() warn(report) end)
end

local santaInitOK, santaInitError = pcall(function()
    local Players = game:GetService("Players")
    local Workspace = game:GetService("Workspace")
    local PathfindingService = game:GetService("PathfindingService")
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    local mainGui = playerGui:WaitForChild("RaelsTricksV18", 20)
    assert(mainGui, "GUI UTAMA ONYX TIDAK DITEMUKAN")

    local scroll = mainGui:FindFirstChild("FeatureScroll", true)
    assert(scroll and scroll:IsA("ScrollingFrame"), "FEATURESCROLL ONYX TIDAK DITEMUKAN")

    local env = getgenv()
    if type(env.ONYX_SANTA_STOP) == "function" then
        pcall(env.ONYX_SANTA_STOP)
    end

    local session = {}
    env.ONYX_SANTA_SESSION = session
    env.ONYX_SANTA_PRIORITY = false
    env.ONYX_SANTA_MOVING = false
    if env.ONYX_HOMEWORK_TP_BUSY == nil then
        env.ONYX_HOMEWORK_TP_BUSY = false
    end

    local running, stopped, busy = false, false, false
    local connections = {}
    local visited = setmetatable({}, {__mode = "k"})
    local folderMissingSince = nil

    local function santaAlive()
        return not stopped
            and env.ONYX_SANTA_SESSION == session
            and env.RaelV18Running == true
            and mainGui.Parent ~= nil
    end

    local function connect(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(connections, connection)
        return connection
    end

    local function getRoot()
        local character = player.Character
        return character and character:FindFirstChild("HumanoidRootPart")
    end

    local function getSentuh(model)
        if not model or not model.Parent then return nil end
        local part = model:FindFirstChild("Sentuh", true)
        return part and part:IsA("BasePart") and part or nil
    end

    local function findNextGift(folder)
        if not folder then return nil end
        for _, model in ipairs(folder:GetChildren()) do
            if model:IsA("Model") and not visited[model] then
                local touch = getSentuh(model)
                if touch then return model, touch end
            end
        end
        return nil
    end

    local function hasPendingGiftModel(folder)
        if not folder then return false end
        for _, model in ipairs(folder:GetChildren()) do
            if model:IsA("Model") and not visited[model] then
                return true
            end
        end
        return false
    end

    local section, toggle, statusLabel

    local function setStatus(message)
        if statusLabel and statusLabel.Parent then
            statusLabel.Text = "STATUS: " .. tostring(message)
        end
    end

    local function paintToggle()
        if not toggle or not toggle.Parent then return end
        toggle.Text = running and "AUTO COLLECT KADO  [ON]" or "AUTO COLLECT KADO  [OFF]"
        toggle.BackgroundColor3 = running
            and Color3.fromRGB(5, 145, 105)
            or Color3.fromRGB(145, 48, 55)
    end

    local function setPriority(value)
        if env.ONYX_SANTA_SESSION == session then
            env.ONYX_SANTA_PRIORITY = value == true
        end
    end

    local function forceStop()
        if stopped then return end
        stopped = true
        running = false
        env.ONYX_SANTA_MOVING = false
        setPriority(false)

        for _, connection in ipairs(connections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(connections)

        for _, object in ipairs({section, toggle, statusLabel}) do
            if object and object.Parent then
                pcall(function() object:Destroy() end)
            end
        end

        if env.ONYX_SANTA_SESSION == session then
            env.ONYX_SANTA_SESSION = nil
        end
        if env.ONYX_SANTA_STOP == forceStop then
            env.ONYX_SANTA_STOP = nil
        end
    end
    env.ONYX_SANTA_STOP = forceStop

    local bottom = 0
    for _, item in ipairs(scroll:GetDescendants()) do
        if item:IsA("GuiObject") and item.Visible then
            local relativeY = item.Position.Y.Offset
            local parent = item.Parent
            while parent and parent ~= scroll do
                if parent:IsA("GuiObject") then
                    relativeY += parent.Position.Y.Offset
                end
                parent = parent.Parent
            end
            bottom = math.max(bottom, relativeY + item.Size.Y.Offset)
        end
    end
    local sectionY = math.max(260, bottom + 14)

    section = Instance.new("TextLabel")
    section.Name = "OnyxSantaSection"
    section.Size = UDim2.new(1, -24, 0, 20)
    section.Position = UDim2.fromOffset(12, sectionY)
    section.BackgroundTransparency = 1
    section.Text = "CHRISTMAS EVENT"
    section.TextColor3 = Color3.fromRGB(104, 220, 195)
    section.Font = Enum.Font.GothamBlack
    section.TextSize = 10
    section.TextXAlignment = Enum.TextXAlignment.Left
    section.ZIndex = 30
    section.Parent = scroll

    toggle = Instance.new("TextButton")
    toggle.Name = "OnyxSantaAutoCollect"
    toggle.Size = UDim2.new(1, -24, 0, 36)
    toggle.Position = UDim2.fromOffset(12, sectionY + 24)
    toggle.BackgroundColor3 = Color3.fromRGB(145, 48, 55)
    toggle.BorderSizePixel = 0
    toggle.Text = "AUTO COLLECT KADO  [OFF]"
    toggle.TextColor3 = Color3.new(1, 1, 1)
    toggle.TextSize = 11
    toggle.Font = Enum.Font.GothamBold
    toggle.ZIndex = 30
    toggle.Visible = true
    toggle.Active = true
    toggle.AutoButtonColor = true
    toggle.Parent = scroll
    Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 8)
    local toggleStroke = Instance.new("UIStroke")
    toggleStroke.Color = Color3.fromRGB(47, 88, 105)
    toggleStroke.Thickness = 1
    toggleStroke.Parent = toggle

    statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "OnyxSantaStatus"
    statusLabel.Size = UDim2.new(1, -24, 0, 28)
    statusLabel.Position = UDim2.fromOffset(12, sectionY + 64)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "STATUS: MENUNGGU AKTIVASI"
    statusLabel.TextColor3 = Color3.fromRGB(160, 180, 195)
    statusLabel.TextSize = 9
    statusLabel.Font = Enum.Font.GothamMedium
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.TextWrapped = true
    statusLabel.ZIndex = 30
    statusLabel.Parent = scroll

    scroll.ScrollingDirection = Enum.ScrollingDirection.Y
    scroll.ScrollingEnabled = true
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)

    local function setRunning(value)
        if stopped or not santaAlive() then return end
        running = value == true
        if running then
            visited = setmetatable({}, {__mode = "k"})
            folderMissingSince = nil
            setPriority(true)
            setStatus("MENGAMBIL PRIORITAS | MENUNGGU TELEPORT HOMEWORK SELESAI")
        else
            if busy then
                setStatus("MENGHENTIKAN GERAKAN | HOMEWORK MASIH MENUNGGU")
            else
                setPriority(false)
                setStatus("AUTO COLLECT DIMATIKAN | HOMEWORK BOLEH LANJUT")
            end
        end
        paintToggle()
    end

    local function walkToGift(model, touch)
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = getRoot()
        if not humanoid or not root or humanoid.Health <= 0 then
            return false
        end

        local path = PathfindingService:CreatePath({
            AgentRadius = 2,
            AgentHeight = 5,
            AgentCanJump = true,
            AgentCanClimb = true,
            WaypointSpacing = 4
        })

        local computed = pcall(function()
            path:ComputeAsync(root.Position, touch.Position)
        end)
        if not computed or path.Status ~= Enum.PathStatus.Success then
            setStatus("JALUR TIDAK DITEMUKAN | MENCOBA LAGI")
            return false
        end

        local waypoints = path:GetWaypoints()
        for _, waypoint in ipairs(waypoints) do
            if not santaAlive() or not running or not model.Parent or not touch.Parent then
                return false
            end

            character = player.Character
            humanoid = character and character:FindFirstChildOfClass("Humanoid")
            root = getRoot()
            if not humanoid or not root or humanoid.Health <= 0 then
                return false
            end

            if waypoint.Action == Enum.PathWaypointAction.Jump then
                humanoid.Jump = true
            end

            humanoid:MoveTo(waypoint.Position)
            local deadline = os.clock() + 5
            repeat
                task.wait(0.1)
                root = getRoot()
                if not root or not model.Parent then break end
            until (root.Position - waypoint.Position).Magnitude <= 3
                or os.clock() >= deadline
                or not santaAlive() or not running

            if not root or (root.Position - waypoint.Position).Magnitude > 5 then
                return false
            end
        end

        if not santaAlive() or not running or not model.Parent or not touch.Parent then
            return false
        end

        humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return false end
        humanoid:MoveTo(touch.Position)
        local deadline = os.clock() + 3
        while santaAlive() and running and model.Parent and os.clock() < deadline do
            root = getRoot()
            if not root then break end
            if (root.Position - touch.Position).Magnitude <= 4 then
                task.wait(1)
                break
            end
            task.wait(0.1)
        end

        return not model.Parent
    end

    local function workerStep()
        local folder = Workspace:FindFirstChild("KadoSanta")
        if not folder then
            folderMissingSince = folderMissingSince or os.clock()
            setStatus("MENUNGGU FOLDER KADOSANTA | AUTO COLLECT TETAP ON")
            return
        end
        folderMissingSince = nil

        local model, touch = findNextGift(folder)
        if not model or not touch then
            if hasPendingGiftModel(folder) then
                setStatus("MENUNGGU BAGIAN SENTUH HADIAH...")
            else
                setStatus("MENUNGGU HADIAH SANTA | AUTO COLLECT TETAP ON")
            end
            return
        end
        busy = true

        while santaAlive() and running
            and (env.ONYX_HOMEWORK_TP_BUSY == true
                or env.ONYX_HOMEWORK_ACTION_BUSY == true
                or env.ONYX_SANTA_MOVING == true) do
            setStatus("MENUNGGU GILIRAN GERAK HOMEWORK...")
            task.wait(0.05)
        end

        if not santaAlive() or not running then
            busy = false
            setPriority(false)
            return
        end

        local collected = false
        env.ONYX_SANTA_MOVING = true
        local moveOK, moveResult = pcall(function()
            local root = getRoot()
            if not root or not model.Parent or not touch.Parent then return false end

            setStatus("TELEPORT 7 STUDS DARI KADO...")
            local offset = root.Position - touch.Position
            local horizontal = Vector3.new(offset.X, 0, offset.Z)
            if horizontal.Magnitude < 0.01 then
                horizontal = Vector3.new(1, 0, 0)
            else
                horizontal = horizontal.Unit
            end

            local stagingPosition = touch.Position
                + horizontal * 7
                + Vector3.new(0, 2.5, 0)
            root.CFrame = CFrame.lookAt(stagingPosition, touch.Position)
            task.wait(0.2)

            if not santaAlive() or not running or not model.Parent or not touch.Parent then
                return false
            end

            setStatus("PATHFINDING MENUJU KADO...")
            return walkToGift(model, touch)
        end)
        env.ONYX_SANTA_MOVING = false
        if moveOK then
            collected = moveResult == true
        else
            error(moveResult)
        end

        if collected or not model.Parent then
            visited[model] = true
            setStatus("KADO DIAMBIL | MENCARI BERIKUTNYA...")
            task.wait(0.25)
        elseif running then
            setStatus("KADO BELUM TERAMBIL | COBA ULANG...")
            task.wait(0.8)
        end
        busy = false
        if not running then
            setPriority(false)
            paintToggle()
        end
    end

    connect(toggle.Activated, function()
        if not santaAlive() then return end
        setRunning(not running)
    end)

    connect(mainGui.Destroying, forceStop)

    task.spawn(function()
        while santaAlive() do
            if running and not busy then
                local ok, workerError = pcall(workerStep)
                if not ok then
                    busy = false
                    env.ONYX_SANTA_MOVING = false
                    setStatus("ERROR SEMENTARA | MENCOBA ULANG: " .. tostring(workerError):sub(1, 80))
                    onyxSantaReport("WORKER RETRY: " .. tostring(workerError):sub(1, 180))
                end
            end
            task.wait(0.1)
        end
        env.ONYX_SANTA_MOVING = false
        setPriority(false)
    end)

    setStatus("SIAP | AUTO COLLECT OFF")
end)

if not santaInitOK then
    onyxSantaReport("GAGAL: " .. tostring(santaInitError):sub(1, 220))
end

-- =========================================================
-- ONYX TEST: AUTO CLEANER PORT DARI RAEL'S TRICKS V18.2
-- Hanya Bersihkan + Ambil kotoran dari kandang sendiri.
-- Tidak membawa Farm, Feed, Homework, TrashBag, Buang, teleport, atau pathfinding.
-- Worker ini tidak membaca flag Homework maupun prioritas Santa.

local function onyxCleanReport(message)
    local report = "ONYX AUTO CLEAN: " .. tostring(message)
    pcall(function()
        if typeof(setclipboard) == "function" then setclipboard(report) end
    end)
    pcall(function() warn(report) end)
end

local cleanInitOK, cleanInitError = pcall(function()
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    local mainGui = playerGui:WaitForChild("RaelsTricksV18", 30)
    assert(mainGui, "GUI ONYX TIDAK DITEMUKAN SETELAH 30 DETIK")

    local scroll = mainGui:FindFirstChild("FeatureScroll", true)
    assert(scroll and scroll:IsA("ScrollingFrame"), "FEATURESCROLL ONYX TIDAK DITEMUKAN")

    local env = getgenv()
    env.ONYX_TEST_CLEAN_RUNNING = false
    if type(env.ONYX_TEST_CLEAN_CONNECTIONS) == "table" then
        for _, connection in ipairs(env.ONYX_TEST_CLEAN_CONNECTIONS) do
            pcall(function() connection:Disconnect() end)
        end
    end
    env.ONYX_TEST_CLEAN_CONNECTIONS = {}
    env.ONYX_TEST_CLEAN_RUNNING = true
    env.ONYX_TEST_CLEAN_ENABLED = false

    local cleanSession = tick()
    env.ONYX_TEST_CLEAN_SESSION = cleanSession

    local function cleanAlive()
        return env.ONYX_TEST_CLEAN_RUNNING
            and env.ONYX_TEST_CLEAN_SESSION == cleanSession
            and mainGui.Parent ~= nil
    end

    local function cleanConnect(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(env.ONYX_TEST_CLEAN_CONNECTIONS, connection)
        return connection
    end

    -- Hitung posisi konten yang sudah ada agar tombol cleaner masuk ke scroll Onyx.
    local bottom = 0
    for _, item in ipairs(scroll:GetDescendants()) do
        if item:IsA("GuiObject") and item.Visible then
            local relativeY = item.Position.Y.Offset
            local parent = item.Parent
            while parent and parent ~= scroll do
                if parent:IsA("GuiObject") then
                    relativeY += parent.Position.Y.Offset
                end
                parent = parent.Parent
            end
            bottom = math.max(bottom, relativeY + item.Size.Y.Offset)
        end
    end
    local sectionY = math.max(300, bottom + 14)

    local cleanSection = Instance.new("TextLabel")
    cleanSection.Name = "OnyxTestCleanSection"
    cleanSection.Size = UDim2.new(1, -24, 0, 20)
    cleanSection.Position = UDim2.fromOffset(12, sectionY)
    cleanSection.BackgroundTransparency = 1
    cleanSection.Text = "AUTO CLEANER"
    cleanSection.TextColor3 = Color3.fromRGB(104, 220, 195)
    cleanSection.Font = Enum.Font.GothamBlack
    cleanSection.TextSize = 10
    cleanSection.TextXAlignment = Enum.TextXAlignment.Left
    cleanSection.ZIndex = 30
    cleanSection.Parent = scroll

    local cleanButton = Instance.new("TextButton")
    cleanButton.Name = "OnyxTestAutoClean"
    cleanButton.Size = UDim2.new(1, -24, 0, 36)
    cleanButton.Position = UDim2.fromOffset(12, sectionY + 24)
    cleanButton.BackgroundColor3 = Color3.fromRGB(145, 48, 55)
    cleanButton.BorderSizePixel = 0
    cleanButton.Text = "AUTO CLEAN  [OFF]"
    cleanButton.TextColor3 = Color3.new(1, 1, 1)
    cleanButton.TextSize = 11
    cleanButton.Font = Enum.Font.GothamBold
    cleanButton.ZIndex = 30
    cleanButton.Visible = true
    cleanButton.Active = true
    cleanButton.AutoButtonColor = true
    cleanButton.Parent = scroll
    Instance.new("UICorner", cleanButton).CornerRadius = UDim.new(0, 8)
    local cleanStroke = Instance.new("UIStroke")
    cleanStroke.Color = Color3.fromRGB(47, 88, 105)
    cleanStroke.Thickness = 1
    cleanStroke.Parent = cleanButton

    -- Nilai jarak dan cooldown mengikuti kebutuhan Onyx.
    local RANGE_CLEAN = 50
    local RANGE_DROPPING = 50
    local SCAN_DELAY = 0.2
    local CLEAN_RETRY = 1
    local DROPPING_RETRY = 2
    local prompts = setmetatable({}, {__mode = "k"})
    local lastAttempt = setmetatable({}, {__mode = "k"})

    -- Filter Bersihkan mengikuti pola filter prompt V18.2.
    local function isHouseCleanPrompt(prompt)
        if not prompt or not prompt:IsA("ProximityPrompt") or not prompt.Parent then
            return false
        end
        local action = (prompt.ActionText or ""):lower()
        local object = (prompt.ObjectText or ""):lower()
        local name = (prompt.Name or ""):lower()
        local path = prompt:GetFullName():lower()

        if action:find("keranjang", 1, true)
            or object:find("keranjang", 1, true)
            or name:find("keranjang", 1, true)
            or path:find("keranjang", 1, true)
            or object:find("trash", 1, true)
            or name:find("trash", 1, true)
            or path:find("trashbag", 1, true) then
            return false
        end

        return action:find("bersihkan", 1, true) ~= nil
    end

    local function isDroppingPrompt(prompt)
        if not prompt or not prompt:IsA("ProximityPrompt") then return false end
        local action = (prompt.ActionText or ""):lower()
        local object = (prompt.ObjectText or ""):lower()
        local name = (prompt.Name or ""):lower()
        return action:find("ambil", 1, true) ~= nil
            and (object:find("kotoran", 1, true) ~= nil
                or name:find("ambilkotoran", 1, true) ~= nil)
    end

    local function registerPrompt(object)
        if isHouseCleanPrompt(object) then
            prompts[object] = true
        end
    end

    local function getPosition(prompt)
        if not prompt or not prompt.Parent then return nil end
        local parent = prompt.Parent

        if parent:IsA("Attachment") then
            return parent.WorldPosition
        end
        if parent:IsA("BasePart") then
            return parent.Position
        end

        local model = parent:IsA("Model") and parent
            or parent:FindFirstAncestorWhichIsA("Model")
        if model then
            local part = model.PrimaryPart
                or model:FindFirstChildWhichIsA("BasePart", true)
            if part then return part.Position end
        end

        local part = parent:FindFirstChildWhichIsA("BasePart", true)
        return part and part.Position or nil
    end

    -- Folder ini diambil ulang setiap scan agar perubahan kandang ikut terbaca.
    local function getDroppingFolder()
        local kandang = player:GetAttribute("Ternak_Kandang")
        if typeof(kandang) ~= "string"
            or not kandang:match("^Kandang_%d+$") then
            return nil
        end

        local farm = workspace:FindFirstChild("TernakLokal")
        local owner = farm and farm:FindFirstChild("KotoranSaya_" .. kandang)
        return owner and owner:FindFirstChild("Kotoran")
    end

    local function findNearest(root)
        local now = os.clock()
        local nearest, shortest = nil, math.huge

        -- Prompt Bersihkan dari seluruh workspace.
        for prompt in pairs(prompts) do
            if prompt.Parent and prompt.Enabled and isHouseCleanPrompt(prompt) then
                local last = lastAttempt[prompt]
                if not last or now - last >= CLEAN_RETRY then
                    local position = getPosition(prompt)
                    if position then
                        local distance = (root.Position - position).Magnitude
                        if distance <= RANGE_CLEAN and distance < shortest then
                            nearest, shortest = prompt, distance
                        end
                    end
                end
            end
        end

        -- Prompt Ambil hanya dari folder kotoran kandang milik pemain.
        local folder = getDroppingFolder()
        if folder then
            for _, prompt in ipairs(folder:GetDescendants()) do
                if prompt:IsA("ProximityPrompt")
                    and prompt.Parent and prompt.Enabled
                    and isDroppingPrompt(prompt) then
                    local last = lastAttempt[prompt]
                    if not last or now - last >= DROPPING_RETRY then
                        local position = getPosition(prompt)
                        if position then
                            local distance = (root.Position - position).Magnitude
                            if distance <= RANGE_DROPPING and distance < shortest then
                                nearest, shortest = prompt, distance
                            end
                        end
                    end
                end
            end
        end

        return nearest, shortest
    end

    -- Aktivasi mengikuti fungsi activatePrompt dari V18.2.
    local function activatePrompt(prompt)
        if not cleanAlive() or not prompt
            or not prompt.Parent or not prompt.Enabled then
            return false, "PROMPT TIDAK AKTIF"
        end

        if typeof(fireproximityprompt) == "function" then
            local ok = pcall(function()
                fireproximityprompt(prompt)
            end)
            if ok then
                return true, "FIREPROXIMITYPROMPT"
            end
        end

        local ok = pcall(function()
            prompt:InputHoldBegin()
            task.wait(math.max(prompt.HoldDuration, 0.2) + 0.15)
            prompt:InputHoldEnd()
        end)

        if ok then
            return true, "INPUT HOLD"
        end
        return false, "INTERAKSI GAGAL"
    end

    for _, object in ipairs(workspace:GetDescendants()) do
        registerPrompt(object)
    end
    cleanConnect(workspace.DescendantAdded, function(object)
        if cleanAlive() then registerPrompt(object) end
    end)

    cleanConnect(cleanButton.Activated, function()
        if not cleanAlive() then return end
        env.ONYX_TEST_CLEAN_ENABLED = not env.ONYX_TEST_CLEAN_ENABLED
        local active = env.ONYX_TEST_CLEAN_ENABLED
        cleanButton.Text = active and "AUTO CLEAN  [ON]" or "AUTO CLEAN  [OFF]"
        cleanButton.BackgroundColor3 = active
            and Color3.fromRGB(35, 145, 70)
            or Color3.fromRGB(145, 48, 55)
        onyxCleanReport(active and "AKTIF" or "NONAKTIF")
    end)

    cleanConnect(mainGui.Destroying, function()
        env.ONYX_TEST_CLEAN_RUNNING = false
        env.ONYX_TEST_CLEAN_ENABLED = false
        for _, connection in ipairs(env.ONYX_TEST_CLEAN_CONNECTIONS) do
            pcall(function() connection:Disconnect() end)
        end
        env.ONYX_TEST_CLEAN_CONNECTIONS = {}
    end)

    -- Worker berjalan independen dari Homework dan Santa.
    task.spawn(function()
        while cleanAlive() do
            task.wait(SCAN_DELAY)

            if not env.ONYX_TEST_CLEAN_ENABLED then
                continue
            end

            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if not root then continue end

            local prompt = findNearest(root)
            if prompt and env.ONYX_TEST_CLEAN_ENABLED then
                lastAttempt[prompt] = os.clock()

                local callOK, activated, method = pcall(activatePrompt, prompt)
                if not callOK then
                    onyxCleanReport("ERROR WORKER: " .. tostring(activated):sub(1, 140))
                elseif not activated then
                    onyxCleanReport("INTERAKSI GAGAL: " .. tostring(method))
                end

                task.wait(0.1)
            end
        end
    end)
end)

if not cleanInitOK then
    onyxCleanReport("GAGAL: " .. tostring(cleanInitError):sub(1, 220))
end