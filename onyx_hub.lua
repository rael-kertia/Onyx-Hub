-- ONYX HUB - CORE LOADER
-- Loader diagnostics are intentionally silent; no status UI is shown.
local function diagnosticStatus(message, failed)
    if failed then
        local report = "ONYX FIX15: " .. tostring(message)
        pcall(function() if setclipboard then setclipboard(report) end end)
        pcall(function() warn(report) end)
    end
end
local diagnosticGui = nil

local function bootOnyxHub()
diagnosticStatus("MENGAMBIL CORE...", false)

local url = "https://raw.githubusercontent.com/onyxhub-official/Onyx-Hub/main/main_obfuscated.lua?v=homework-trash-lock-20261202-r1"
local response = game:HttpGet(url)
assert(type(response) == "string" and #response > 1000, "Gagal mengambil core ONYX HUB")

local encoded = response:match("local encoded = %[%[(.-)%]%]")
assert(encoded, "Data core tidak ditemukan")
encoded = encoded:gsub("%s", "")

local decoded = {}
for i = 1, #encoded, 2 do
    local byte = tonumber(encoded:sub(i, i + 1), 16)
    assert(byte, "Data core rusak")
    decoded[#decoded + 1] = string.char((byte - 97) % 256)
end
local wrapper = table.concat(decoded)

diagnosticStatus("CORE TERUNDUH - MENYIAPKAN PATCH...", false)

-- Patch dilakukan setelah seluruh patch asli CORE RESTORE,
-- tepat sebelum core asli di-compile dan dijalankan.
local marker = "local compiled, compileError = loadstring(source)"
local at = wrapper:find(marker, 1, true)
assert(at, "Titik patch core ONYX tidak ditemukan")

local patch = [==[


-- LAYOUT PATCH - MATCH DENGAN CORE RESTORE
-- Semua marker di bawah dicocokkan dengan guiCode yang dibentuk main_obfuscated.lua.

local function onyxReplaceLineStrict(text, prefix, newLine, label)
    local a = text:find(prefix, 1, true)
    assert(a, "LAYOUT PATCH GAGAL: baris tidak ditemukan: " .. label)
    local e = text:find("\n", a, true) or (#text + 1)
    assert(not text:find(prefix, e + 1, true),
        "LAYOUT PATCH GAGAL: baris duplikat: " .. label)
    return text:sub(1, a - 1) .. newLine .. text:sub(e)
end

source = onyxReplaceLineStrict(
    source,
    'title.Text = "RAEL\'S TRICKS"',
    'title.Text = "ONYX HUB"',
    "TITLE TEXT"
)
source = onyxReplaceLineStrict(
    source,
    'local oldGui = playerGui:FindFirstChild("RaelsTricksV1")',
    'local oldGui = playerGui:FindFirstChild("RaelsTricksV18")',
    "GUI CLEANUP NAME"
)
source = onyxReplaceLineStrict(
    source,
    'gui.Name = "RaelsTricksV1"',
    'gui.Name = "RaelsTricksV18"',
    "GUI ROOT NAME"
)
source = onyxReplaceLineStrict(
    source,
    'title.Size = UDim2.new(1, -48, 0, 21)',
    'title.Size = UDim2.new(1, -105, 0, 21)',
    "TITLE WIDTH"
)
source = onyxReplaceLineStrict(
    source,
    "minimizeButton.Text =",
    'minimizeButton.Text = "-"',
    "MINIMIZE GLYPH"
)
source = onyxReplaceLineStrict(
    source,
    'miniButton.Text = "RT"',
    'miniButton.Text = "ONYX"',
    "MINI BRAND"
)
source = onyxReplaceLineStrict(
    source,
    'miniButton.Parent = gui',
    'miniButton.Parent = gui',
    "KEEP LEGACY MINI IN MAIN GUI"
)
source = onyxReplaceLineStrict(
    source,
    'miniButton.Text = "ONYX"',
    'miniButton.Text = "ONYX"',
    "KEEP ONYX MINI LABEL"
)
source = onyxReplaceLineStrict(
    source,
    'connect(minimizeButton.Activated, function() frame.Visible = false miniButton.Visible = true end)',
    [[miniButton.Size = UDim2.fromOffset(58, 58)
miniButton.Text = "ONYX"
miniButton.TextSize = 10
miniButton.Font = Enum.Font.GothamBlack
miniButton.BackgroundColor3 = Color3.fromRGB(13, 148, 136)
miniButton.Visible = false
connect(minimizeButton.Activated, function()
    frame.Visible = false
    miniButton.Visible = true
end)
connect(miniButton.Activated, function()
    miniButton.Visible = false
    frame.Visible = true
end)]],
    "MINIMIZE TO ONYX BUBBLE"
)

-- Core GUI memakai frame langsung; tidak ada objek Header terpisah.
assert(source:find("connect(miniButton.Activated, function()", 1, true),
    "REOPEN EVENT TIDAK DITEMUKAN")

-- ONYX PORT: RAEL PAID GACHA
-- Metode service, Promise await, validasi hasil, klaim X10, dan timing
-- disalin dari implementasi Rael's Tricks yang sudah dipulihkan.
local function onyxReplaceBetween(text, firstMarker, nextMarker, replacement)
    local a = text:find(firstMarker, 1, true)
    assert(a, "ONYX GACHA PATCH: marker awal tidak ditemukan: " .. firstMarker)
    local b = text:find(nextMarker, a + #firstMarker, true)
    assert(b, "ONYX GACHA PATCH: marker akhir tidak ditemukan: " .. nextMarker)
    return text:sub(1, a - 1) .. replacement .. "\n\n" .. text:sub(b)
end

local onyxGachaNative = [=[
local gachaService
local function getGachaService()
    if gachaService then return gachaService end
    local rs = game:GetService("ReplicatedStorage")
    local nk = rs:WaitForChild("NKSystem", 15)
    if not nk then error("NKSystem tidak ditemukan") end
    local packages = nk:WaitForChild("Packages", 15)
    if not packages then error("Packages tidak ditemukan") end
    local knitModule = packages:WaitForChild("Knit", 15)
    if not knitModule then error("Knit tidak ditemukan") end
    local Knit = require(knitModule)
    gachaService = Knit.GetService("GachaService")
    if not gachaService then error("GachaService tidak ditemukan") end
    return gachaService
end

-- Semua pemanggilan menunggu Promise selesai. Tidak ada retry otomatis.
local function gachaCall(methodName, ...)
    local args = table.pack(...)
    local ok, requestOK, result = pcall(function()
        local svc = getGachaService()
        local method = svc[methodName]
        if type(method) ~= "function" then
            error("METHOD TIDAK DITEMUKAN: " .. methodName)
        end
        local promise = method(svc, table.unpack(args, 1, args.n))
        if not promise or type(promise.await) ~= "function" then
            error("RESPONS PROMISE TIDAK VALID: " .. methodName)
        end
        return promise:await()
    end)

    if not ok then return false, tostring(requestOK) end
    if requestOK ~= true then
        return false, result or ("SERVER MENOLAK: " .. methodName)
    end
    return true, result
end

-- X10 = satu spin server, lalu klaim tiap indeks secara berurutan.
-- Jika satu klaim gagal, hentikan; jangan ulangi indeks yang sama.
local function gachaClaimMulti(results)
    if type(results) ~= "table" then
        setStatus("GACHA: HASIL X10 TIDAK VALID")
        return false
    end

    local count = #results
    if count ~= 10 then
        setStatus("GACHA: JUMLAH HASIL TIDAK 10 (" .. count .. ")")
        return false
    end

    for i = 1, count do
        if results[i] == nil then
            setStatus("GACHA: HASIL KE-" .. i .. " KOSONG")
            return false
        end

        setStatus("GACHA: KLAIM HADIAH " .. i .. "/10")
        local claimOK, claimResult = gachaCall("ClaimOneMultiReward", i)
        if not claimOK then
            setStatus("GACHA: KLAIM GAGAL " .. i .. "/10 - " .. tostring(claimResult))
            return false
        end

        -- Jeda presentasi tanpa animasi: mengikuti fase buka X10 di BlindBoxTampil.
        -- Durasi reveal terukur: 0.75 + 0.55 + 0.50 + 0.45 + 1.60 + 0.30 = 4.15 detik.
        -- Ini hanya pacing lokal; bukan perlindungan atau jaminan anti-detection.
        if i < count then
            task.wait(3.89)
        end
    end

    setStatus("GACHA: 10 KLAIM SELESAI")
    return true
end

local function gachaCycle()
    setStatus("GACHA: MEMBACA STATE")
    local stateOK, state = gachaCall("GetState")
    if not stateOK or type(state) ~= "table" then
        setStatus("GACHA: GAGAL MEMBACA STATE")
        return false
    end

    local free = tonumber(state.free) or 0
    if free >= 10 then
        setStatus("GACHA: FREE X10")
        local spinOK, result = gachaCall("SpinX10WithFree")
        if not spinOK or type(result) ~= "table" or result.ok ~= true then
            setStatus("GACHA: FREE X10 GAGAL")
            return false
        end
        return gachaClaimMulti(result.results)

    elseif free > 0 then
        setStatus("GACHA: FREE SPIN 1X")
        local spinOK, result = gachaCall("Spin")
        if not spinOK or type(result) ~= "table" or result.ok ~= true then
            setStatus("GACHA: FREE SPIN GAGAL")
            return false
        end

        local claimOK, claimResult = gachaCall("ClaimReward")
        if not claimOK then
            setStatus("GACHA: KLAIM FREE SPIN GAGAL - " .. tostring(claimResult))
            return false
        end
        setStatus("GACHA: FREE SPIN SELESAI")
        return true

    elseif gachaPaidEnabled then
        setStatus("GACHA: PAID X10")
        local spinOK, result = gachaCall("SpinX10WithMoney")
        if not spinOK or type(result) ~= "table" or result.ok ~= true then
            setStatus("GACHA: PAID X10 GAGAL")
            return false
        end
        return gachaClaimMulti(result.results)

    else
        setStatus("GACHA: MENUNGGU FREE SPIN (PAID OFF)")
        return nil
    end
end]=]

source = onyxReplaceBetween(
    source,
    "local function getGachaService()",
    "local function gachaWorker()",
    onyxGachaNative
)

-- AUTO JAM AJAIB: ditambahkan ke source core, bukan loader terpisah.
source = source .. [====[

-- ==========================================
-- AUTO JAM AJAIB - RAEL'S TRICKS
-- Loop scan | sekali per rumah per sesi
-- >20 menit | <=220 stud | posisi pemain tetap
-- ==========================================

local jamAutoEnabled = false
local jamBusy = false
local jamProcessed = setmetatable({}, {__mode = "k"})
local jamService

local jamButton = Instance.new("TextButton")
jamButton.Name = "AutoJamAjaibButton"
jamButton.Size = UDim2.fromOffset(180, 29)
jamButton.Position = UDim2.fromOffset(12, 300)
jamButton.ZIndex = 10
jamButton.Active = true
jamButton.BackgroundColor3 = Color3.fromRGB(127, 29, 29)
jamButton.BorderSizePixel = 0
jamButton.Text = "AUTO JAM AJAIB  [OFF]"
jamButton.TextColor3 = Color3.new(1, 1, 1)
jamButton.TextSize = 10
jamButton.Font = Enum.Font.GothamBold
jamButton.Parent = frame
Instance.new("UICorner", jamButton).CornerRadius = UDim.new(0, 6)

local function paintJamButton()
    jamButton.Text = jamAutoEnabled and "AUTO JAM AJAIB  [ON]" or "AUTO JAM AJAIB  [OFF]"
    jamButton.BackgroundColor3 = jamAutoEnabled
        and Color3.fromRGB(5, 150, 105)
        or Color3.fromRGB(127, 29, 29)
end

local function getJamTool()
    local char = player.Character
    local bag = player:FindFirstChildOfClass("Backpack")
    for _, container in ipairs({char, bag}) do
        if container then
            for _, obj in ipairs(container:GetChildren()) do
                if obj:IsA("Tool") and obj:GetAttribute("JamAjaib") then
                    return obj
                end
            end
        end
    end
end

local function jamRentedCount(house)
    local count = 0
    if house:GetAttribute("KosanState") == "Disewa" then
        count += 1
    end
    for _, child in ipairs(house:GetChildren()) do
        if child:IsA("Model")
        and child:GetAttribute("KosanState") == "Disewa" then
            count += 1
        end
    end
    return count
end

local function jamRemaining(house)
    local endsAt = house:GetAttribute("RentEndsAt")
    if typeof(endsAt) ~= "number" then return -1 end
    return endsAt - time()
end

local function jamDistance(house)
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return math.huge end
    local ok, cf = pcall(function()
        return house:GetBoundingBox()
    end)
    if not ok then return math.huge end
    return (root.Position - cf.Position).Magnitude
end

local function getJamService()
    if jamService then return jamService end
    local rs = game:GetService("ReplicatedStorage")
    local nk = rs:WaitForChild("NKSystem", 15)
    if not nk then error("NKSystem tidak ditemukan") end
    local packages = nk:WaitForChild("Packages", 15)
    if not packages then error("Packages tidak ditemukan") end
    local knitFolder = packages:WaitForChild("Knit", 15)
    if not knitFolder then error("Knit tidak ditemukan") end
    local knitModule = knitFolder:WaitForChild("KnitClient", 15)
    if not knitModule then error("KnitClient tidak ditemukan") end
    local Knit = require(knitModule)
    jamService = Knit.GetService("JamAjaibService")
    if not jamService then error("JamAjaibService tidak ditemukan") end
    return jamService
end

local function jamFire(house)
    local completed, response, failure = false, nil, nil
    local ok, promise = pcall(function()
        return getJamService():Tembak(house)
    end)
    if not ok or not promise then
        return false, "PEMANGGILAN SERVICE GAGAL: " .. tostring(promise)
    end

    local chainOK, chainError = pcall(function()
        promise:andThen(function(result)
            response = result
            completed = true
        end):catch(function(reason)
            failure = reason
            completed = true
        end)
    end)
    if not chainOK then
        return false, "PEMANTAUAN PROMISE GAGAL: " .. tostring(chainError)
    end

    local deadline = os.clock() + 12
    repeat
        task.wait(0.1)
    until completed or os.clock() >= deadline

    if not completed then return false, "RESPONS SERVER TIMEOUT" end
    if failure then return false, tostring(failure) end
    if not response or response.ok ~= true then
        return false, "DITOLAK SERVER"
    end
    return true, response
end

local function jamWorker()
    if jamBusy then return end
    jamBusy = true

    while alive() and jamAutoEnabled do
        local folder = W:FindFirstChild("KosanSpawned")
        local tool = getJamTool()

        if not folder then
            setStatus("JAM AJAIB: KOSANSPAWNED TIDAK DITEMUKAN")
            task.wait(4)
            continue
        end

        if not tool then
            setStatus("JAM AJAIB: TOOL TIDAK DITEMUKAN")
            task.wait(4)
            continue
        end

        if tool.Parent ~= player.Character then
            setStatus("JAM AJAIB: EQUIP TOOL TERLEBIH DAHULU")
            task.wait(3)
            continue
        end

        local stock = tool:GetAttribute("Count")
        if typeof(stock) ~= "number" or stock <= 0 then
            setStatus("JAM AJAIB: STOK HABIS / TIDAK TERBACA")
            jamAutoEnabled = false
            paintJamButton()
            break
        end

        local targets = {}
        for _, house in ipairs(folder:GetChildren()) do
            if house:IsA("Model")
            and not jamProcessed[house]
            and house:GetAttribute("OwnerUserId") == player.UserId
            and jamRentedCount(house) > 0
            and jamRemaining(house) > 1200 then
                targets[#targets + 1] = house
            end
        end

        table.sort(targets, function(a, b)
            return jamRemaining(a) > jamRemaining(b)
        end)

        local firedThisPass = 0

        for _, house in ipairs(targets) do
            if not alive() or not jamAutoEnabled then break end

            tool = getJamTool()
            if not tool or tool.Parent ~= player.Character then
                setStatus("JAM AJAIB: TOOL TIDAK DIPEGANG")
                break
            end

            stock = tool:GetAttribute("Count")
            if typeof(stock) ~= "number" or stock <= 0 then
                setStatus("JAM AJAIB: STOK HABIS")
                jamAutoEnabled = false
                paintJamButton()
                break
            end

            -- Validasi ulang tepat sebelum setiap tembakan.
            if house.Parent ~= folder
            or house:GetAttribute("OwnerUserId") ~= player.UserId
            or jamRentedCount(house) <= 0 then
                setStatus("JAM AJAIB: TARGET BERUBAH - DILEWATI")
                continue
            end

            local seconds = jamRemaining(house)
            if seconds <= 1200 then
                setStatus("JAM AJAIB: SISA WAKTU <= 20 MENIT")
                continue
            end

            local distance = jamDistance(house)
            if distance > 220 then
                setStatus("JAM AJAIB: " .. house.Name .. " TERLALU JAUH")
                continue
            end

            setStatus(string.format(
                "JAM AJAIB: TEMBAK %s | %.1f MENIT",
                house.Name, seconds / 60
            ))

            local shotOK, result = jamFire(house)
            if not shotOK then
                setStatus("JAM AJAIB BERHENTI: " .. tostring(result))
                jamAutoEnabled = false
                paintJamButton()
                break
            end

            jamProcessed[house] = true
            firedThisPass += 1
            task.wait(0.15)

            local afterTool = getJamTool()
            local afterStock = afterTool and afterTool:GetAttribute("Count")
            setStatus(string.format(
                "JAM AJAIB: BERHASIL %s | STOK %s -> %s",
                house.Name, tostring(stock), tostring(afterStock)
            ))

            task.wait(2.7)
        end

        if jamAutoEnabled and alive() then
            if firedThisPass == 0 then
                setStatus("JAM AJAIB: SCAN ULANG | TUNGGU TARGET")
            else
                setStatus("JAM AJAIB: PASS SELESAI | " .. firedThisPass .. " RUMAH")
            end
            task.wait(5)
        end
    end

    jamBusy = false
    if alive() and not jamAutoEnabled then
        setStatus("AUTO JAM AJAIB NONAKTIF")
    end
end

connect(jamButton.Activated, function()
    if not alive() then return end
    jamAutoEnabled = not jamAutoEnabled
    paintJamButton()

    if jamAutoEnabled then
        setStatus("AUTO JAM AJAIB DIMULAI")
        task.spawn(jamWorker)
    else
        setStatus("AUTO JAM AJAIB DIMATIKAN")
    end
end)

paintJamButton()



]====]




-- No second exit button: keep the single core header close control.


source = source .. [====[
-- Status remains internal only; remove the visible status panel.
if statusPanel and statusPanel.Parent then statusPanel:Destroy() end
local function setStatus(msg) end
local exitButton
do
    -- Core saat ini memakai frame langsung, bukan objek Header terpisah.
    local header = frame:FindFirstChild("Header") or frame
    minimizeButton.Position = UDim2.new(1, -94, 0, 2)
    exitButton = Instance.new("TextButton")
    exitButton.Name = "OnyxExitButton"
    -- X memakai ukuran dan posisi tombol minimize asli.
    exitButton.Size = minimizeButton.Size
    exitButton.Position = UDim2.new(1, -29, 0, 1)
    exitButton.BackgroundColor3 = Color3.fromRGB(145, 45, 55)
    exitButton.BorderSizePixel = 0
    exitButton.Text = "X"
    exitButton.TextColor3 = Color3.new(1, 1, 1)
    exitButton.TextSize = 13
    exitButton.Font = Enum.Font.GothamBlack
    exitButton.Parent = header
    Instance.new("UICorner", exitButton).CornerRadius = UDim.new(0, 7)
    connect(exitButton.Activated, function()
            -- Hentikan extension Onyx sebelum GUI utama ditutup.
        local env = getgenv()
        -- Kill switch checked by the shared alive() gate in every core worker.
        env.ONYX_HUB_SHUTDOWN = true
        if type(env.ONYX_SANTA_STOP) == "function" then
            pcall(env.ONYX_SANTA_STOP)
        end
        env.ONYX_TEST_CLEAN_RUNNING = false
        env.ONYX_TEST_CLEAN_ENABLED = false
        env.RFC_Running = false
        -- Stop the separate Farm session; it does not share the core alive() gate.
        local farmSession = env.RaelFarmCleanSession
        if farmSession then farmSession.running = false end
        local farmApi = env.ONYX_FARM_API
        if type(farmApi) == "table" then
            for _, method in ipairs({"SetPickup", "SetFeed", "SetConvert"}) do
                if type(farmApi[method]) == "function" then
                    pcall(farmApi[method], false)
                end
            end
        end
        env.RaelV18Running = false

        for _, key in ipairs({"RaelV18Connections", "ONYX_TEST_CLEAN_CONNECTIONS", "RFC_Connections"}) do
            local connections = env[key]
            if connections then
                for _, connection in ipairs(connections) do
                    pcall(function() connection:Disconnect() end)
                end
                table.clear(connections)
            end
        end

        for _, key in ipairs({"RaelV18Objects", "RFC_Objects"}) do
            local objects = env[key]
            if objects then
                for _, object in ipairs(objects) do
                    pcall(function() object:Destroy() end)
                end
                table.clear(objects)
            end
        end

        -- Hapus TP LOCATION secara eksplisit dari Backpack maupun Character.
        local Players = game:GetService("Players")
        local localPlayer = Players.LocalPlayer
        local backpack = localPlayer:FindFirstChildOfClass("Backpack")
        local character = localPlayer.Character
        for _, container in ipairs({backpack, character}) do
            if container then
                for _, object in ipairs(container:GetDescendants()) do
                    if object:IsA("Tool") and object.Name == "TP LOCATION" then
                        pcall(function() object:Destroy() end)
                    end
                end
                local directTool = container:FindFirstChild("TP LOCATION")
                if directTool then pcall(function() directTool:Destroy() end) end
            end
        end

        local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
        if playerGui then
            for _, guiName in ipairs({"RaelsTricksV18", "RaelFarmFeedConvert"}) do
                local oldGui = playerGui:FindFirstChild(guiName)
                if oldGui then pcall(function() oldGui:Destroy() end) end
            end
        end
        if gui and gui.Parent then gui:Destroy() end
    end)

    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(390, 800)
    local panelWidth = math.max(300, math.min(520, viewport.X - 24))
    local panelHeight = math.min(430, math.max(280, viewport.Y - 32))

    -- Responsive dashboard: wider on landscape, still bounded on portrait phones.
    frame.Size = UDim2.fromOffset(panelWidth, panelHeight)
    frame.Position = UDim2.fromOffset(
        math.max(12, (viewport.X - panelWidth) / 2),
        math.max(12, (viewport.Y - panelHeight) / 2)
    )

    local contentScroll = Instance.new("ScrollingFrame")
    contentScroll.Name = "FeatureScroll"
    contentScroll.Position = UDim2.fromOffset(90, 48)
    contentScroll.Size = UDim2.new(1, -98, 1, -55)
    contentScroll.BackgroundTransparency = 1
    contentScroll.BorderSizePixel = 0
    contentScroll.ScrollBarThickness = 3
    contentScroll.ScrollBarImageColor3 = Color3.fromRGB(76, 190, 170)
    contentScroll.CanvasPosition = Vector2.new(0, 0)
    contentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    contentScroll.ScrollingDirection = Enum.ScrollingDirection.Y
    contentScroll.ZIndex = 2
    contentScroll.Parent = frame

    local contentPadding = Instance.new("UIPadding")
    contentPadding.PaddingBottom = UDim.new(0, 12)
    contentPadding.Parent = contentScroll

    -- Preserve every legacy control's exact authored position and size.
    local maxBottom = 0
    for _, child in ipairs(frame:GetChildren()) do
        if child:IsA("GuiObject")
        and child ~= header
        and child ~= contentScroll
        and child.Name ~= "ExitButton" then
            local y = child.Position.Y.Offset
            if y >= 45 then
                local h = child.Size.Y.Offset
                maxBottom = math.max(maxBottom, y - 45 + h + 12)
                child.Position = UDim2.new(
                    child.Position.X.Scale,
                    child.Position.X.Offset,
                    child.Position.Y.Scale,
                    y - 45
                )
                child.Parent = contentScroll
            end
        end
    end
    contentScroll.CanvasSize = UDim2.new(0, 0, 0, maxBottom)


    -- ONYX DASHBOARD REDESIGN: new visual hierarchy, hero card, feature cards.
    frame.BackgroundColor3 = Color3.fromRGB(9, 14, 25)
    frame.BorderSizePixel = 0
    local oldStroke = frame:FindFirstChildOfClass("UIStroke")
    if oldStroke then
        oldStroke.Color = Color3.fromRGB(42, 65, 88)
        oldStroke.Thickness = 1.4
    end
    local frameGradient = frame:FindFirstChildOfClass("UIGradient")
    if not frameGradient then
        frameGradient = Instance.new("UIGradient")
        frameGradient.Rotation = 90
        frameGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(17, 29, 47)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 13, 23))
        })
        frameGradient.Parent = frame
    end
    header.BackgroundColor3 = Color3.fromRGB(13, 23, 37)
    header.BackgroundTransparency = 0
    title.Text = "ONYX HUB"
    title.TextColor3 = Color3.fromRGB(238, 244, 255)
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 15
    title.Position = UDim2.fromOffset(14, 4)
    title.Size = UDim2.new(1, -130, 0, 20)

    local hero = Instance.new("Frame")
    hero.Name = "OnyxDashboardHero"
    hero.Size = UDim2.new(1, -24, 0, 72)
    hero.Position = UDim2.fromOffset(12, 8)
    hero.BackgroundColor3 = Color3.fromRGB(17, 43, 54)
    hero.BorderSizePixel = 0
    hero.ZIndex = 4
    hero.Parent = contentScroll
    Instance.new("UICorner", hero).CornerRadius = UDim.new(0, 10)
    local heroGradient = Instance.new("UIGradient")
    heroGradient.Rotation = 0
    heroGradient.Color = ColorSequence.new(Color3.fromRGB(20, 57, 78), Color3.fromRGB(44, 34, 79))
    heroGradient.Parent = hero

    local heroAccent = Instance.new("Frame")
    heroAccent.Size = UDim2.fromOffset(3, 44)
    heroAccent.Position = UDim2.fromOffset(12, 14)
    heroAccent.BackgroundColor3 = Color3.fromRGB(73, 230, 192)
    heroAccent.BorderSizePixel = 0
    heroAccent.ZIndex = 5
    heroAccent.Parent = hero
    Instance.new("UICorner", heroAccent).CornerRadius = UDim.new(1, 0)

    local heroTitle = Instance.new("TextLabel")
    heroTitle.Size = UDim2.new(1, -36, 0, 25)
    heroTitle.Position = UDim2.fromOffset(23, 12)
    heroTitle.BackgroundTransparency = 1
    heroTitle.Text = "WELCOME TO ONYX HUB"
    heroTitle.TextColor3 = Color3.fromRGB(240, 250, 255)
    heroTitle.TextSize = 14
    heroTitle.Font = Enum.Font.GothamBlack
    heroTitle.TextXAlignment = Enum.TextXAlignment.Left
    heroTitle.ZIndex = 5
    heroTitle.Parent = hero

    local heroSub = Instance.new("TextLabel")
    heroSub.Size = UDim2.new(1, -36, 0, 20)
    heroSub.Position = UDim2.fromOffset(23, 38)
    heroSub.BackgroundTransparency = 1
    heroSub.Text = "SMART TOOLS  •  GAME CONTROL  •  UTILITIES"
    heroSub.TextColor3 = Color3.fromRGB(142, 190, 199)
    heroSub.TextSize = 9
    heroSub.Font = Enum.Font.GothamBold
    heroSub.TextXAlignment = Enum.TextXAlignment.Left
    heroSub.ZIndex = 5
    heroSub.Parent = hero


    -- Compact dashboard metrics row, independent of feature state.
    local function makeMetricCard(name, label, value, accent, xScale)
        local card = Instance.new("Frame")
        card.Name = name
        card.Size = UDim2.new(1 / 3, -9, 0, 46)
        card.Position = UDim2.new(xScale, 0, 0, 88)
        card.BackgroundColor3 = Color3.fromRGB(17, 27, 44)
        card.BorderSizePixel = 0
        card.ZIndex = 4
        card.Parent = contentScroll
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(48, 60, 88)
        stroke.Thickness = 1
        stroke.Transparency = 0.2
        stroke.Parent = card

        local marker = Instance.new("Frame")
        marker.Size = UDim2.fromOffset(3, 24)
        marker.Position = UDim2.fromOffset(8, 11)
        marker.BackgroundColor3 = accent
        marker.BorderSizePixel = 0
        marker.ZIndex = 5
        marker.Parent = card
        Instance.new("UICorner", marker).CornerRadius = UDim.new(1, 0)

        local labelText = Instance.new("TextLabel")
        labelText.Size = UDim2.new(1, -22, 0, 13)
        labelText.Position = UDim2.fromOffset(17, 7)
        labelText.BackgroundTransparency = 1
        labelText.Text = label
        labelText.TextColor3 = Color3.fromRGB(143, 161, 190)
        labelText.TextSize = 8
        labelText.Font = Enum.Font.GothamBold
        labelText.TextXAlignment = Enum.TextXAlignment.Left
        labelText.ZIndex = 5
        labelText.Parent = card

        local valueText = Instance.new("TextLabel")
        valueText.Size = UDim2.new(1, -22, 0, 18)
        valueText.Position = UDim2.fromOffset(17, 21)
        valueText.BackgroundTransparency = 1
        valueText.Text = value
        valueText.TextColor3 = Color3.fromRGB(231, 239, 255)
        valueText.TextSize = 10
        valueText.Font = Enum.Font.GothamBlack
        valueText.TextXAlignment = Enum.TextXAlignment.Left
        valueText.ZIndex = 5
        valueText.Parent = card
    end

    makeMetricCard("MetricModules", "MODULES", "READY", Color3.fromRGB(74, 224, 205), 0)
    makeMetricCard("MetricInterface", "INTERFACE", "ONYX UI", Color3.fromRGB(150, 120, 255), 1 / 3)
    makeMetricCard("MetricSession", "SESSION", "ACTIVE", Color3.fromRGB(83, 170, 255), 2 / 3)

    local section = Instance.new("TextLabel")
    section.Name = "FeatureSectionLabel"
    section.Size = UDim2.new(1, -24, 0, 20)
    section.Position = UDim2.fromOffset(12, 144)
    section.BackgroundTransparency = 1
    section.Text = "FEATURE CONTROL"
    section.TextColor3 = Color3.fromRGB(107, 220, 196)
    section.TextSize = 9
    section.Font = Enum.Font.GothamBlack
    section.TextXAlignment = Enum.TextXAlignment.Left
    section.ZIndex = 4
    section.Parent = contentScroll

    local redesignedBottom = 164
    for _, control in ipairs(contentScroll:GetChildren()) do
        if control:IsA("GuiObject")
        and control ~= hero and control ~= section
        and not control.Name:match("^Metric") then
            control.Position = UDim2.new(
                control.Position.X.Scale, control.Position.X.Offset,
                control.Position.Y.Scale, control.Position.Y.Offset + 164
            )
            if control:IsA("TextButton") then
                control.Size = UDim2.new(1, -24, 0, math.max(32, control.Size.Y.Offset))
                control.Position = UDim2.new(0, 12, 0, control.Position.Y.Offset)
                control.BackgroundColor3 = Color3.fromRGB(22, 36, 54)
                control.TextColor3 = Color3.fromRGB(225, 239, 250)
                control.Font = Enum.Font.GothamBold
                control.TextSize = 11
                control.ZIndex = 5
                local corner = control:FindFirstChildOfClass("UICorner")
                if not corner then
                    corner = Instance.new("UICorner")
                    corner.Parent = control
                end
                corner.CornerRadius = UDim.new(0, 8)
                local stroke = control:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
                stroke.Color = Color3.fromRGB(44, 70, 91)
                stroke.Thickness = 1
                stroke.Parent = control
            end
            redesignedBottom = math.max(redesignedBottom, control.Position.Y.Offset + control.Size.Y.Offset + 10)
        end
    end
    contentScroll.CanvasSize = UDim2.new(0, 0, 0, redesignedBottom + 12)

    -- Icon rail stays available while the expandable control panel is hidden.
    local rail = Instance.new("Frame")
    rail.Name = "OnyxIconRail"
    rail.Size = UDim2.new(0, 80, 1, -55)
    rail.Position = UDim2.fromOffset(6, 47)
    rail.BackgroundColor3 = Color3.fromRGB(10, 15, 26)
    rail.BorderSizePixel = 0
    rail.ZIndex = 40
    rail.Parent = frame
    Instance.new("UICorner", rail).CornerRadius = UDim.new(0, 12)

    local railStroke = Instance.new("UIStroke")
    railStroke.Color = Color3.fromRGB(43, 57, 78)
    railStroke.Thickness = 1
    railStroke.Parent = rail

    local brand = Instance.new("TextLabel")
    brand.Name = "BrandMark"
    brand.Size = UDim2.new(1, 0, 0, 36)
    brand.Position = UDim2.fromOffset(0, 8)
    brand.BackgroundTransparency = 1
    brand.Text = "O"
    brand.TextColor3 = Color3.fromRGB(75, 220, 190)
    brand.TextSize = 22
    brand.Font = Enum.Font.GothamBlack
    brand.ZIndex = 41
    brand.Parent = rail

    local railLine = Instance.new("Frame")
    railLine.Size = UDim2.new(1, -18, 0, 1)
    railLine.Position = UDim2.fromOffset(9, 46)
    railLine.BackgroundColor3 = Color3.fromRGB(43, 57, 78)
    railLine.BorderSizePixel = 0
    railLine.ZIndex = 41
    railLine.Parent = rail

    local menuButton = Instance.new("TextButton")
    menuButton.Name = "ExpandMenu"
    menuButton.Size = UDim2.fromOffset(34, 38)
    menuButton.Position = UDim2.fromOffset(6, 65)
    menuButton.BackgroundColor3 = Color3.fromRGB(22, 42, 55)
    menuButton.BorderSizePixel = 0
    menuButton.Text = "≡"
    menuButton.TextColor3 = Color3.fromRGB(105, 235, 205)
    menuButton.TextSize = 22
    menuButton.Font = Enum.Font.GothamBold
    menuButton.ZIndex = 41
    menuButton.Parent = rail
    Instance.new("UICorner", menuButton).CornerRadius = UDim.new(0, 8)

    local railCaption = Instance.new("TextLabel")
    railCaption.Size = UDim2.new(1, -4, 0, 24)
    railCaption.Position = UDim2.new(0, 2, 1, -31)
    railCaption.BackgroundTransparency = 1
    railCaption.Text = "MENU"
    railCaption.TextColor3 = Color3.fromRGB(145, 160, 180)
    railCaption.TextSize = 8
    railCaption.Font = Enum.Font.GothamBold
    railCaption.ZIndex = 41
    railCaption.Parent = rail

    -- ONYX AMBIENT FX: lightweight snow + animated rail orbs.
    -- The FX switch lets mobile users disable all ambient motion.
    brand.Text = "◆"
    brand.TextSize = 23
    brand.TextColor3 = Color3.fromRGB(117, 224, 255)

    local TweenService = game:GetService("TweenService")
    local fxEnabled = true
    local fxTweens = {}
    local particleLayer = Instance.new("Frame")
    particleLayer.Name = "OnyxAmbientParticles"
    particleLayer.Size = UDim2.fromScale(1, 1)
    particleLayer.Position = UDim2.fromScale(0, 0)
    particleLayer.BackgroundTransparency = 1
    particleLayer.BorderSizePixel = 0
    particleLayer.ClipsDescendants = true
    particleLayer.ZIndex = 1
    particleLayer.Parent = frame

    local fxButton = Instance.new("TextButton")
    fxButton.Name = "AmbientFxToggle"
    fxButton.Size = UDim2.fromOffset(34, 34)
    fxButton.Position = UDim2.new(0, 6, 0, 112)
    fxButton.BackgroundColor3 = Color3.fromRGB(22, 42, 55)
    fxButton.BorderSizePixel = 0
    fxButton.Text = "FX"
    fxButton.TextColor3 = Color3.fromRGB(120, 232, 255)
    fxButton.TextSize = 11
    fxButton.Font = Enum.Font.GothamBlack
    fxButton.ZIndex = 41
    fxButton.Parent = rail
    Instance.new("UICorner", fxButton).CornerRadius = UDim.new(0, 8)

    local fxStroke = Instance.new("UIStroke")
    fxStroke.Color = Color3.fromRGB(73, 178, 220)
    fxStroke.Thickness = 1
    fxStroke.Transparency = 0.25
    fxStroke.Parent = fxButton

    local ambientStroke = frame:FindFirstChildOfClass("UIStroke")
    if ambientStroke then
        local pulse = TweenService:Create(
            ambientStroke,
            TweenInfo.new(2.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
            {Transparency = 0.68}
        )
        fxTweens[#fxTweens + 1] = pulse
        pulse:Play()
    end

    local function setAmbientFx(enabled)
        fxEnabled = enabled == true
        getgenv().ONYX_FX_ENABLED = fxEnabled
        local sharedTweens = getgenv().ONYX_FX_TWEENS or {}
        for _, list in ipairs({fxTweens, sharedTweens}) do
            for _, tween in ipairs(list) do
                if fxEnabled then tween:Play() else tween:Pause() end
            end
        end
        particleLayer.Visible = fxEnabled
        for _, orb in ipairs(railOrbs) do orb.Visible = fxEnabled end
        fxButton.Text = fxEnabled and "FX" or "OFF"
        fxButton.TextColor3 = fxEnabled
            and Color3.fromRGB(120, 232, 255)
            or Color3.fromRGB(145, 155, 175)
        fxButton.BackgroundColor3 = fxEnabled
            and Color3.fromRGB(22, 42, 55)
            or Color3.fromRGB(28, 31, 40)
    end

    connect(fxButton.Activated, function()
        if alive() then setAmbientFx(not fxEnabled) end
    end)

    task.spawn(function()
        while alive() and frame.Parent and particleLayer.Parent do
            if fxEnabled and frame.Visible then
                local flake = Instance.new("TextLabel")
                flake.Name = "OnyxSnowflake"
                flake.BackgroundTransparency = 1
                flake.BorderSizePixel = 0
                flake.Size = UDim2.fromOffset(12, 12)
                flake.Position = UDim2.new(0, math.random(4, math.max(5, math.floor(frame.AbsoluteSize.X - 16))), 0, -16)
                flake.Text = math.random(1, 4) == 1 and "✧" or "❄"
                flake.TextColor3 = math.random(1, 3) == 1
                    and Color3.fromRGB(164, 150, 255)
                    or Color3.fromRGB(191, 235, 255)
                flake.TextTransparency = math.random(15, 55) / 100
                flake.TextSize = math.random(7, 12)
                flake.Font = Enum.Font.Gotham
                flake.ZIndex = 1
                flake.Parent = particleLayer

                local duration = math.random(55, 95) / 10
                local endX = math.clamp(
                    flake.Position.X.Offset + math.random(-42, 42),
                    2,
                    math.max(3, frame.AbsoluteSize.X - 14)
                )
                local fall = TweenService:Create(
                    flake,
                    TweenInfo.new(duration, Enum.EasingStyle.Linear),
                    {
                        Position = UDim2.new(0, endX, 0, frame.AbsoluteSize.Y + 18),
                        Rotation = math.random(-120, 120),
                        TextTransparency = 0.85
                    }
                )
                local fallConnection
                fallConnection = fall.Completed:Connect(function()
                    if fallConnection then fallConnection:Disconnect() end
                    if flake and flake.Parent then flake:Destroy() end
                end)
                fall:Play()
            end
            task.wait(math.random(22, 42) / 100)
        end
    end)


    -- ONYX FARM: decode protected payload, remove its GUI/Clean, bridge 3 controls.
    local farmEnv=getgenv()
    local farmLoaded, farmLoadError = pcall(function()
    local farmResponse=game:HttpGet("https://raw.githubusercontent.com/onyxhub-official/Onyx-Hub/main/onyx_farm.payload?v=onyxhub")
    local farmEncoded=assert(farmResponse:match('local e="(.-)"'),"ONYX FARM: payload invalid")
    local farmBytes={}
    local farmByteIndex=0
    for octet in farmEncoded:gmatch("%d%d%d") do
        farmByteIndex+=1
        farmBytes[farmByteIndex]=string.char(bit32.bxor(tonumber(octet),((farmByteIndex*73+41)%256)))
    end
    assert(farmByteIndex>1000,"ONYX FARM: encoded data too short")
    local farmSource=table.concat(farmBytes)
    -- GLOBAL SHUTDOWN: terminate the isolated Farm engine as soon as X is pressed.
    local farmAliveMarker = "return SESSION.running and env.RaelFarmCleanSession == SESSION"
    assert(farmSource:find(farmAliveMarker, 1, true), "ONYX FARM: alive() marker missing")
    farmSource = farmSource:gsub(
        farmAliveMarker,
        farmAliveMarker .. " and env.ONYX_HUB_SHUTDOWN ~= true",
        1
    )
    assert(farmSource:find("local function feedOne()",1,true),"ONYX FARM: Feed missing")
    assert(farmSource:find("local function runAutoConvert()",1,true),"ONYX FARM: Convert missing")

    local a=assert(farmSource:find("-- RAEL TRICKS TELEMETRY (NON-BLOCKING)",1,true))
    local b=assert(farmSource:find("-- RAEL_TRICKS_TELEMETRY_V1",a,true))
    local e=farmSource:find("\n",b,true) or (#farmSource+1)
    farmSource=farmSource:sub(1,a-1)..farmSource:sub(e+1)

    a=assert(farmSource:find("-- AUTO CLEAN: HANYA PROMPT BERSIHKAN",1,true))
    b=assert(farmSource:find("-- AUTO FARM: KOTORAN TERNAK",a,true))
    farmSource=farmSource:sub(1,a-1)..farmSource:sub(b)

    farmSource= farmSource:gsub("local feedEnabled = true","local feedEnabled = false",1)
    farmSource= farmSource:gsub("local convertEnabled = true","local convertEnabled = false",1)
    local fs=assert(farmSource:find("local function feedOne()",1,true))
    local pe=assert(farmSource:find("task.spawn(function()\n    local emptyScans = 0",fs,true))
    local feedBlock=farmSource:sub(fs,pe-1):gsub("farmEnabled","feedEnabled")
    farmSource=farmSource:sub(1,fs-1)..feedBlock..farmSource:sub(pe)

    local feedWorker=[=[
task.spawn(function()
    while alive() do
        task.wait(0.6)
        if feedEnabled and not farmBusy and not actionBusy then
            actionBusy=true
            feedOne()
            actionBusy=false
        end
    end
end)

]=]
    pe=assert(farmSource:find("task.spawn(function()\n    local emptyScans = 0",1,true))
    farmSource=farmSource:sub(1,pe-1)..feedWorker..farmSource:sub(pe)

    local oldStatus='local function setStatus(message)\n    if statusLabel and statusLabel.Parent then\n        statusLabel.Text = "STATUS: " .. tostring(message)\n    end\nend'
    local newStatus='local function setStatus(message)\n    if type(env.ONYX_FARM_STATUS) == "function" then pcall(env.ONYX_FARM_STATUS,tostring(message)) end\n    if statusLabel and statusLabel.Parent then statusLabel.Text = "STATUS: " .. tostring(message) end\nend'
    assert(farmSource:find(oldStatus,1,true),"ONYX FARM: status marker missing")
    farmSource=farmSource:gsub(oldStatus,newStatus,1)

    a=assert(farmSource:find('local oldGui = playerGui:FindFirstChild("RaelFarmClean")',1,true))
    farmSource=farmSource:sub(1,a-1)..[=[
env.ONYX_FARM_API={
 SetPickup=function(v) farmEnabled=v==true; setStatus(farmEnabled and "PICKUP AKTIF" or "PICKUP NONAKTIF") end,
 SetFeed=function(v) feedEnabled=v==true; setStatus(feedEnabled and "FEED AKTIF" or "FEED NONAKTIF") end,
 SetConvert=function(v) convertEnabled=v==true; setStatus(convertEnabled and "CONVERT AKTIF" or "CONVERT NONAKTIF") end,
 GetState=function() return {pickup=farmEnabled,feed=feedEnabled,convert=convertEnabled} end
}
]=]
    local farmChunk,farmErr=loadstring(farmSource)
    assert(farmChunk,"ONYX FARM compile failed: "..tostring(farmErr))
    farmChunk()
    end)

    local function farmButton(name,label,key,method)
        local btn=Instance.new("TextButton")
        btn.Name=name
        btn.Size=UDim2.new(1,-24,0,40)
        btn.BackgroundColor3=Color3.fromRGB(25,43,60)
        btn.BorderSizePixel=0
        btn.TextColor3=Color3.fromRGB(220,240,250)
        btn.TextSize=10
        btn.Font=Enum.Font.GothamBold
        btn.ZIndex=7
        btn.Parent=contentScroll
        Instance.new("UICorner",btn).CornerRadius=UDim.new(0,8)
        local stroke=Instance.new("UIStroke")
        stroke.Color=Color3.fromRGB(64,105,132)
        stroke.Transparency=0.35
        stroke.Parent=btn
        local function paint()
            local state=farmEnv.ONYX_FARM_API.GetState()
            local on=state[key]==true
            btn.Text=label..(on and "  [ON]" or "  [OFF]")
            btn.BackgroundColor3=on and Color3.fromRGB(18,103,86) or Color3.fromRGB(25,43,60)
        end
        connect(btn.Activated,function()
            local state=farmEnv.ONYX_FARM_API.GetState()
            farmEnv.ONYX_FARM_API[method](not state[key])
            paint()
        end)
        paint()
    end

    -- Status Farm di ATAS tombol: pesan selalu terlihat tanpa scroll.
    local farmStatus=Instance.new("TextLabel")
    farmStatus.Name="OnyxFarmStatus"
    farmStatus.Size=UDim2.new(1,-24,0,36)
    farmStatus.BackgroundTransparency=1
    farmStatus.BorderSizePixel=0
    farmStatus.Text="FARM STATUS: READY"
    farmStatus.TextColor3=Color3.fromRGB(133,173,198)
    farmStatus.TextSize=9
    farmStatus.Font=Enum.Font.Gotham
    farmStatus.TextXAlignment=Enum.TextXAlignment.Left
    farmStatus.TextWrapped=true
    farmStatus.ZIndex=7
    farmStatus.Parent=contentScroll
    farmEnv.ONYX_FARM_STATUS=function(msg)
        if farmStatus and farmStatus.Parent then farmStatus.Text="FARM STATUS: "..tostring(msg) end
    end

    if farmLoaded then
        farmButton("OnyxFarmPickupButton","PICKUP","pickup","SetPickup")
        farmButton("OnyxFarmFeedButton","FEED","feed","SetFeed")
        farmButton("OnyxFarmConvertButton","CONVERT","convert","SetConvert")
    else
        farmEnv.ONYX_FARM_API=nil
        farmStatus.Text="FARM OFFLINE: "..tostring(farmLoadError):sub(1,90)
    end

    -- ONYX PAGE NAVIGATION: real pages, one feature category at a time.
    menuButton:Destroy()
    if railCaption then railCaption:Destroy() end
    fxButton.Parent = header
    fxButton.Position = UDim2.new(1, -155, 0, 8)
    fxButton.Size = UDim2.fromOffset(28, 26)

    -- Home is the active Roblox account profile, not a feature dump.
    hero.Size = UDim2.new(1, -24, 0, 104)
    heroTitle.Position = UDim2.fromOffset(100, 22)
    heroTitle.Size = UDim2.new(1, -112, 0, 26)
    heroTitle.Text = tostring(player.DisplayName or player.Name)
    heroTitle.TextSize = 14
    heroSub.Position = UDim2.fromOffset(100, 49)
    heroSub.Size = UDim2.new(1, -112, 0, 18)
    heroSub.Text = "@" .. tostring(player.Name)
    heroSub.TextSize = 10
    heroAccent.Position = UDim2.fromOffset(88, 18)
    heroAccent.Size = UDim2.fromOffset(3, 68)

    local accountAvatar = Instance.new("ImageLabel")
    accountAvatar.Name = "AccountAvatar"
    accountAvatar.Size = UDim2.fromOffset(64, 64)
    accountAvatar.Position = UDim2.fromOffset(14, 20)
    accountAvatar.BackgroundColor3 = Color3.fromRGB(23, 40, 59)
    accountAvatar.BorderSizePixel = 0
    accountAvatar.Image = ""
    accountAvatar.ZIndex = 6
    accountAvatar.Parent = hero
    Instance.new("UICorner", accountAvatar).CornerRadius = UDim.new(1, 0)
    local avatarStroke = Instance.new("UIStroke")
    avatarStroke.Color = Color3.fromRGB(87, 222, 220)
    avatarStroke.Thickness = 1.5
    avatarStroke.Parent = accountAvatar

    task.spawn(function()
        local ok, image = pcall(function()
            return game:GetService("Players"):GetUserThumbnailAsync(
                player.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size100x100
            )
        end)
        if ok and accountAvatar.Parent then accountAvatar.Image = image end
    end)

    local metricAge = contentScroll:FindFirstChild("MetricModules")
    local metricId = contentScroll:FindFirstChild("MetricInterface")
    local metricSession = contentScroll:FindFirstChild("MetricSession")
    local function updateMetric(card, label, value)
        if not card then return end
        local labels = {}
        for _, child in ipairs(card:GetChildren()) do
            if child:IsA("TextLabel") then table.insert(labels, child) end
        end
        if labels[1] then labels[1].Text = label end
        if labels[2] then labels[2].Text = value end
    end
    updateMetric(metricAge, "ACCOUNT AGE", tostring(player.AccountAge) .. " DAYS")
    updateMetric(metricId, "USER ID", tostring(player.UserId))
    updateMetric(metricSession, "FITUR AKTIF", "0")
    task.spawn(function()
        while alive() and frame.Parent do
            local active = 0
            for _, object in ipairs(contentScroll:GetDescendants()) do
                if object:IsA("TextButton") then
                    local text = tostring(object.Text):upper()
                    if text:find("%[ON%]") or text:find(":%s*ON%f[%W]") then
                        active += 1
                    end
                end
            end
            updateMetric(metricSession, "FITUR AKTIF", tostring(active))
            task.wait(1)
        end
    end)
    for _, card in ipairs({metricAge, metricId, metricSession}) do
        if card then
            card.Position = UDim2.new(card.Position.X.Scale, card.Position.X.Offset, 0, 140)
            card.Size = UDim2.new(1 / 3, -7, 0, 48)
        end
    end
    section.Position = UDim2.fromOffset(12, 118)
    section.Text = "ACCOUNT OVERVIEW"

    local backgroundLogo=Instance.new("ImageLabel")
    backgroundLogo.Name="OnyxBackgroundLogo"
    backgroundLogo.Size=UDim2.fromOffset(210,210)
    backgroundLogo.AnchorPoint=Vector2.new(0.5,0.5)
    backgroundLogo.Position=UDim2.new(0.5,0,0.56,0)
    backgroundLogo.BackgroundTransparency=1
    backgroundLogo.Image="rbxthumb://type=Asset&id=95978775515481&w=420&h=420"
    backgroundLogo.ImageTransparency=0.86
    backgroundLogo.ScaleType=Enum.ScaleType.Fit
    backgroundLogo.ZIndex=3
    backgroundLogo.Parent=contentScroll
    local backgroundRotationTween = TweenService:Create(backgroundLogo,TweenInfo.new(32,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1),{Rotation=360})
    fxTweens[#fxTweens + 1] = backgroundRotationTween
    backgroundRotationTween:Play()
    local backgroundFadeTween = TweenService:Create(backgroundLogo,TweenInfo.new(3.8,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{ImageTransparency=0.92})
    fxTweens[#fxTweens + 1] = backgroundFadeTween
    backgroundFadeTween:Play()

    local pageTitle = Instance.new("TextLabel")
    pageTitle.Name = "OnyxPageTitle"
    pageTitle.Size = UDim2.new(1, -24, 0, 26)
    pageTitle.Position = UDim2.fromOffset(12, 8)
    pageTitle.BackgroundTransparency = 1
    pageTitle.TextColor3 = Color3.fromRGB(229, 242, 255)
    pageTitle.TextSize = 15
    pageTitle.Font = Enum.Font.GothamBlack
    pageTitle.TextXAlignment = Enum.TextXAlignment.Left
    pageTitle.ZIndex = 7
    pageTitle.Visible = false
    pageTitle.Parent = contentScroll

    local emptyPage = Instance.new("TextLabel")
    emptyPage.Name = "OnyxEmptyPage"
    emptyPage.Size = UDim2.new(1, -24, 0, 64)
    emptyPage.Position = UDim2.fromOffset(12, 48)
    emptyPage.BackgroundColor3 = Color3.fromRGB(17, 29, 46)
    emptyPage.BorderSizePixel = 0
    emptyPage.Text = "No controls in this category yet"
    emptyPage.TextColor3 = Color3.fromRGB(143, 164, 188)
    emptyPage.TextSize = 10
    emptyPage.Font = Enum.Font.GothamMedium
    emptyPage.TextWrapped = true
    emptyPage.ZIndex = 5
    emptyPage.Visible = false
    emptyPage.Parent = contentScroll
    Instance.new("UICorner", emptyPage).CornerRadius = UDim.new(0, 9)
    local emptyStroke = Instance.new("UIStroke")
    emptyStroke.Color = Color3.fromRGB(48, 67, 91)
    emptyStroke.Transparency = 0.35
    emptyStroke.Parent = emptyPage

    local pages = {
        {id = "Home", label = "HOME", icon = "⌂"},
        {id = "Automation", label = "AUTOMATION", icon = "⚙"},
        {id = "Gacha", label = "GACHA", icon = "✦"},
        {id = "Event", label = "EVENT", icon = "❄"},
        {id = "Farm", label = "FARM", icon = "⌁"}
    }
    -- Normalize page metadata before it is used by navigation string operations.
    for index, page in ipairs(pages) do
        if type(page) ~= "table" then
            pages[index] = {
                id = "Page" .. tostring(index),
                label = "PAGE " .. tostring(index),
                icon = "•"
            }
        else
            page.id = tostring(page.id or ("Page" .. tostring(index)))
            page.label = tostring(page.label or page.id)
            page.icon = tostring(page.icon or "•")
        end
    end
    local navButtons = {}
    local pageControls = {}
    local function getControlPage(control)
        local name=tostring(control.Name or ""):lower()
        local caption=control:IsA("TextButton") and tostring(control.Text or ""):lower() or ""
        local key=name.." "..caption
        if key:find("farm",1,true) or key:find("feed",1,true) or key:find("convert",1,true) or key:find("pickup",1,true) then return "Farm" end
        if key:find("gacha",1,true) then return "Gacha" end
        if key:find("christmas",1,true) or key:find("kado",1,true) or key:find("santa",1,true) then return "Event" end
        if key:find("homework",1,true) or key:find("autoacc",1,true) or key:find("auto acc",1,true)
        or key:find("clean",1,true) or key:find("jam",1,true) or key:find("automation",1,true) then return "Automation" end
        if key:find("afk",1,true) or key:find("tp",1,true) then return nil end
        return "Automation"
    end

    local function registerPageControl(child)
        if not child or not child.Parent then return end
        local category
        if child:IsA("TextButton") then category=getControlPage(child)
        elseif child.Name=="OnyxSantaSection" or child.Name=="OnyxSantaStatus" then category="Event"
        elseif child.Name=="OnyxTestCleanSection" then category="Automation"
        elseif child.Name=="OnyxFarmStatus" then category="Farm" end
        if not category then
            if child:IsA("TextButton") then child.Visible=false end
            return
        end
        pageControls[category]=pageControls[category] or {}
        for _,existing in ipairs(pageControls[category]) do if existing==child then return end end
        table.insert(pageControls[category],child)
    end
    for _,child in ipairs(contentScroll:GetChildren()) do registerPageControl(child) end

    local activePageId="Home"
    local function showPage(pageId)
        if not alive() then return end
        activePageId=pageId
        local isHome = pageId == "Home"
        hero.Visible = isHome
        section.Visible = isHome
        pageTitle.Visible = not isHome
        if isHome then
            for _, card in ipairs({metricAge, metricId, metricSession}) do
                if card then card.Visible = true end
            end
        else
            pageTitle.Text = string.upper(pageId)
            for _, card in ipairs({metricAge, metricId, metricSession}) do
                if card then card.Visible = false end
            end
        end

        local visibleCount = 0
        local y = 46
        for _, page in ipairs(pages) do
            for _, control in ipairs(pageControls[page.id] or {}) do
                local visible = page.id == pageId
                control.Visible = visible
                if visible then
                    control.Position = UDim2.new(0, 12, 0, y)
                    if control:IsA("TextLabel") then
                        local isStatus = control.Name:find("Status", 1, true) ~= nil
                        if isStatus then control.TextWrapped = true end
                        control.Size = UDim2.new(1, -24, 0, isStatus and 36 or 20)
                        y = y + (isStatus and 42 or 26)
                    else
                        control.Size = UDim2.new(1, -24, 0, 40)
                        y = y + 48
                    end
                    control.ZIndex = 7
                    visibleCount = visibleCount + 1
                end
            end
        end
        if not isHome and visibleCount == 0 then
            emptyPage.Text = "No controls in this category yet."
            emptyPage.Visible = true
        else
            emptyPage.Visible = false
        end
        contentScroll.CanvasPosition = Vector2.new(0, 0)
        contentScroll.CanvasSize = UDim2.new(0, 0, 0,
            isHome and 200 or math.max(128, y + 8))
        for _, item in ipairs(pages) do
            local button = navButtons[item.id]
            if button then
                local selected = item.id == pageId
                button.BackgroundColor3 = selected
                    and Color3.fromRGB(24, 65, 78)
                    or Color3.fromRGB(14, 25, 40)
                button.TextColor3 = selected
                    and Color3.fromRGB(135, 245, 230)
                    or Color3.fromRGB(143, 165, 188)
                local stroke = button:FindFirstChildOfClass("UIStroke")
                if stroke then
                    stroke.Transparency = selected and 0.12 or 0.78
                    stroke.Color = selected
                        and Color3.fromRGB(79, 221, 219)
                        or Color3.fromRGB(68, 93, 120)
                end
            end
        end
    end

    connect(contentScroll.ChildAdded, function(child)
        task.defer(function()
            if not child.Parent then return end
            registerPageControl(child)
            showPage(activePageId)
        end)
    end)

    for index, item in ipairs(pages) do
        local button = Instance.new("TextButton")
        local safePageId = tostring(type(item) == "table" and item.id or index)
        button.Name = "Nav_" .. safePageId:gsub("%s+", "")
        button.Size = UDim2.new(1, -10, 0, 32)
        button.Position = UDim2.fromOffset(5, 52 + (index - 1) * 35)
        button.BackgroundColor3 = Color3.fromRGB(14, 25, 40)
        button.BorderSizePixel = 0
        button.Text = item.icon .. "  " .. item.label
        button.TextColor3 = Color3.fromRGB(143, 165, 188)
        button.TextSize = 10
        button.Font = Enum.Font.GothamBold
        button.TextWrapped = true
        button.ZIndex = 43
        button.Parent = rail
        Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(68, 93, 120)
        stroke.Transparency = 0.78
        stroke.Thickness = 1
        stroke.Parent = button
        navButtons[item.id] = button
        connect(button.Activated, function() showPage(item.id) end)
    end

    -- Animated neon perimeter and branded minimize bubble.
    local perimeter = frame:FindFirstChildOfClass("UIStroke")
    if not perimeter then
        perimeter = Instance.new("UIStroke")
        perimeter.Parent = frame
    end
    perimeter.Thickness = 2
    perimeter.Color = Color3.fromRGB(83, 215, 224)
    perimeter.Transparency = 0.12
    local perimeterGradient = perimeter:FindFirstChildOfClass("UIGradient")
        or Instance.new("UIGradient")
    perimeterGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(69, 224, 226)),
        ColorSequenceKeypoint.new(0.48, Color3.fromRGB(127, 105, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(69, 224, 226))
    })
    perimeterGradient.Parent = perimeter
    local perimeterGradientTween = TweenService:Create(
        perimeterGradient,
        TweenInfo.new(8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
        {Rotation = 360}
    )
    fxTweens[#fxTweens + 1] = perimeterGradientTween
    perimeterGradientTween:Play()
    local perimeterPulseTween = TweenService:Create(
        perimeter,
        TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {Transparency = 0.48}
    )
    fxTweens[#fxTweens + 1] = perimeterPulseTween
    perimeterPulseTween:Play()

    miniButton.Size = UDim2.fromOffset(54, 54)
    miniButton.Text = ""
    miniButton.ZIndex = 50
    miniButton.BackgroundColor3 = Color3.fromRGB(12, 24, 40)
    miniButton.ClipsDescendants = true
    local miniCorner=miniButton:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
    miniCorner.CornerRadius=UDim.new(1,0)
    miniCorner.Parent=miniButton
    local miniLogo=miniButton:FindFirstChild("OnyxMiniLogo") or Instance.new("ImageLabel")
    miniLogo.Name="OnyxMiniLogo"
    miniLogo.Size=UDim2.fromScale(1,1)
    miniLogo.Position=UDim2.fromScale(0,0)
    miniLogo.BackgroundTransparency=1
    miniLogo.Image="rbxthumb://type=Asset&id=95978775515481&w=420&h=420"
    miniLogo.ScaleType=Enum.ScaleType.Fit
    miniLogo.ZIndex=51
    miniLogo.Parent=miniButton
    local miniStroke = miniButton:FindFirstChildOfClass("UIStroke")
        or Instance.new("UIStroke")
    miniStroke.Thickness = 2
    miniStroke.Color = Color3.fromRGB(89, 224, 230)
    miniStroke.Parent = miniButton
    local miniGradient = miniStroke:FindFirstChildOfClass("UIGradient")
        or Instance.new("UIGradient")
    miniGradient.Color = perimeterGradient.Color
    miniGradient.Parent = miniStroke
    local miniGradientTween = TweenService:Create(
        miniGradient,
        TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
        {Rotation = 360}
    )
    fxTweens[#fxTweens + 1] = miniGradientTween
    miniGradientTween:Play()

    showPage("Home")

    -- Hanya satu tombol X, ditempatkan di header utama.
    exitButton.ZIndex = 25
    exitButton.Visible = true

    -- Satu frame memuat sidebar + konten. Drag memindahkan seluruh jendela.
    local UserInputService = game:GetService("UserInputService")
    local dragging, dragStart, startPosition = false, nil, nil
    local function beginWindowDrag(input)
        if input.UserInputType ~= Enum.UserInputType.Touch
        and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
    local function updateWindowDrag(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.Touch
        and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
    header.Active = true
    rail.Active = true
    connect(header.InputBegan, beginWindowDrag)
    connect(rail.InputBegan, beginWindowDrag)
    connect(UserInputService.InputChanged, updateWindowDrag)
    connect(UserInputService.TouchMoved, updateWindowDrag)
end
]====]

]==]

wrapper = wrapper:sub(1, at - 1) .. patch .. "\n" .. wrapper:sub(at)

-- AUTO ACC PREFLIGHT: cek keberadaan fungsi, bukan menghitung marker di wrapper.
assert(wrapper:find("-- AUTO ACC - FILTER NOMINAL SEWA", 1, true),
    "AUTO ACC PREFLIGHT: blok filter tidak ditemukan")
assert(wrapper:find("local function autoAccGetCards()", 1, true),
    "AUTO ACC PREFLIGHT: scanner tidak ditemukan")
assert(wrapper:find("local function autoAccClick(item)", 1, true),
    "AUTO ACC PREFLIGHT: handler klik tidak ditemukan")
assert(wrapper:find("local function autoAccParseAmount(value)", 1, true),
    "AUTO ACC PREFLIGHT: parser tidak ditemukan")

diagnosticStatus("MENG-COMPILE WRAPPER...", false)
local chunk, compileError = loadstring(wrapper)
assert(chunk, "Wrapper compile gagal: " .. tostring(compileError))
diagnosticStatus("MENJALANKAN CORE...", false)
chunk()

-- Core and Onyx dashboard are ready. main.lua adds the Santa and Cleaner extensions.
diagnosticStatus("ONYX CORE BERHASIL DIMUAT", false)
end

local bootOK, bootError = pcall(bootOnyxHub)
if bootOK then
    diagnosticStatus("CORE BERHASIL DIEKSEKUSI", false)
    task.delay(2, function()
        if diagnosticGui and diagnosticGui.Parent then
            diagnosticGui:Destroy()
        end
    end)
else
    diagnosticStatus("GAGAL: " .. tostring(bootError):sub(1, 180), true)
end
