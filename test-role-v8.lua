-- ONYX HOMEWORK ROLE V8 TEST LOADER
-- Memakai test-role-v7.lua sebagai basis; main.lua tidak disentuh.
-- GetMyBoss menjadi satu-satunya sumber status hubungan kerja aktif.

local url = "https://raw.githubusercontent.com/onyxhub-official/Onyx-Hub/main/test-role-v7.lua"
local response = game:HttpGet(url)
assert(type(response) == "string" and #response > 10000,
    "HOMEWORK V8: test-role-v7 gagal diunduh")

local oldBlock = [=[local function hwTargetOwnerId()
    local role = tostring(player:GetAttribute("KokosanRole") or ""):lower()

    if role == "owner" then
        return player.UserId
    end
    if role ~= "karyawan" then
        return nil
    end

    local matches = {}
    for _, candidate in ipairs(game:GetService("Players"):GetPlayers()) do
        if candidate ~= player
        and tostring(candidate:GetAttribute("KokosanRole") or ""):lower() == "owner"
        and tonumber(candidate:GetAttribute("BosUserId")) == player.UserId then
            table.insert(matches, candidate.UserId)
        end
    end
    if #matches == 1 then
        return matches[1]
    end
    return nil
end]=]

local newBlock = [=[local hwEmployerCache = {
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
end]=]

local first, last = response:find(oldBlock, 1, true)
assert(first, "HOMEWORK V8: blok hwTargetOwnerId v7 tidak ditemukan")
assert(not response:find(oldBlock, last + 1, true),
    "HOMEWORK V8: blok hwTargetOwnerId ditemukan lebih dari sekali")

response = response:sub(1, first - 1) .. newBlock .. response:sub(last + 1)

-- HOMEWORK AUTO-EQUIP SAPU BIASA SAAT MEMBERSIHKAN RUMAH
local hwUseAnchor = "local hwUseBridge = [=[\nlocal function hwUse(prompt)"
local hwUseReplacement = [=[local hwUseBridge = [=[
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

    pcall(function()
        humanoid:EquipTool(tool)
    end)
    task.wait(0.25)
end

local function hwUse(prompt)]=]

local hwUseStart, hwUseEnd = response:find(hwUseAnchor, 1, true)
assert(hwUseStart, "HOMEWORK EQUIP: anchor hwUseBridge tidak ditemukan")
assert(not response:find(hwUseAnchor, hwUseEnd + 1, true),
    "HOMEWORK EQUIP: anchor hwUseBridge duplikat")
response = response:sub(1, hwUseStart - 1)
    .. hwUseReplacement
    .. response:sub(hwUseEnd + 1)

local hwUseImplAnchor = "        return hwUseImpl(prompt)"
local hwUseImplReplacement = "        hwEquipSapuBiasa(prompt)\n        return hwUseImpl(prompt)"
local implStart, implEnd = response:find(hwUseImplAnchor, 1, true)
assert(implStart, "HOMEWORK EQUIP: pemanggilan hwUseImpl tidak ditemukan")
assert(not response:find(hwUseImplAnchor, implEnd + 1, true),
    "HOMEWORK EQUIP: pemanggilan hwUseImpl duplikat")
response = response:sub(1, implStart - 1)
    .. hwUseImplReplacement
    .. response:sub(implEnd + 1)

local chunk, compileError = loadstring(response)
assert(type(chunk) == "function",
    "HOMEWORK V8: kompilasi gagal: " .. tostring(compileError))
chunk()
