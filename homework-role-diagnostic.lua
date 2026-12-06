-- ONYX HOMEWORK ROLE DIAGNOSTIC V2
-- Read-only: tidak mengaktifkan Homework, bergerak, atau memicu prompt.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local lines = {}

local function add(value)
    lines[#lines + 1] = tostring(value)
end

local function safe(value)
    if typeof(value) == "Instance" then
        return value:GetFullName()
    end
    return tostring(value)
end

local function relevant(value)
    local s = tostring(value):lower()
    local words = {"role", "owner", "bos", "majikan", "kerja", "employ", "job", "worker", "homework", "kosan", "rumah", "zona", "zone", "house"}
    for _, word in ipairs(words) do
        if string.find(s, word, 1, true) then
            return true
        end
    end
    return false
end

local function getAttrs(obj)
    local result = {}
    local ok, data = pcall(function()
        return obj:GetAttributes()
    end)
    if ok then
        for key, value in pairs(data) do
            if relevant(key) then
                result[#result + 1] = tostring(key) .. "=" .. safe(value)
            end
        end
    end
    table.sort(result)
    if #result == 0 then
        return "-"
    end
    return table.concat(result, ", ")
end

local function scanValues(root, label, limit)
    if not root then
        add(label .. ": root tidak ditemukan")
        return
    end
    local count = 0
    for _, obj in ipairs(root:GetDescendants()) do
        if count >= limit then
            break
        end
        if obj:IsA("StringValue") or obj:IsA("IntValue") or obj:IsA("NumberValue") or obj:IsA("BoolValue") then
            if relevant(obj.Name) or (obj.Parent and relevant(obj.Parent.Name)) then
                add(label .. " VALUE " .. obj:GetFullName() .. "=" .. safe(obj.Value))
                count = count + 1
            end
        elseif obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            local value = tostring(obj.Text or "")
            if value ~= "" and (relevant(obj.Name) or relevant(value)) then
                add(label .. " TEXT " .. obj:GetFullName() .. "=[" .. value:gsub("\n", " ") .. "]")
                count = count + 1
            end
        end
    end
    if count == 0 then
        add(label .. ": tidak ada nilai/teks terkait")
    end
end

local ok, err = pcall(function()
    add("=== ONYX HOMEWORK ROLE DIAGNOSTIC V2 ===")
    add("Player: " .. LP.Name .. " | UserId=" .. tostring(LP.UserId))
    add("LocalPlayer Attributes: " .. getAttrs(LP))
    if LP.Character then
        add("Character Attributes: " .. getAttrs(LP.Character))
    end
    local backpack = LP:FindFirstChildOfClass("Backpack")
    if backpack then
        add("Backpack Attributes: " .. getAttrs(backpack))
    end
    scanValues(LP, "PLAYER", 80)
    scanValues(LP:FindFirstChildOfClass("PlayerGui"), "PLAYERGUI", 120)

    add("--- PLAYER LIST ---")
    for _, player in ipairs(Players:GetPlayers()) do
        add("PLAYER " .. player.Name .. " | UserId=" .. tostring(player.UserId) .. " | Attr: " .. getAttrs(player))
    end

    add("--- KOSANSPAWNED ---")
    local folder = Workspace:FindFirstChild("KosanSpawned")
    if not folder then
        add("Workspace.KosanSpawned tidak ditemukan")
    else
        local counts = {}
        local total = 0
        for _, house in ipairs(folder:GetChildren()) do
            if house:IsA("Model") then
                total = total + 1
                local owner = house:GetAttribute("OwnerUserId")
                local key = owner == nil and "NIL" or tostring(owner)
                counts[key] = (counts[key] or 0) + 1
                local promptCount = 0
                for _, descendant in ipairs(house:GetDescendants()) do
                    if descendant:IsA("ProximityPrompt") and descendant.Name == "BersihkanPrompt" then
                        promptCount = promptCount + 1
                    end
                end
                if total <= 45 then
                    add("HOUSE " .. house.Name .. " | OwnerUserId=" .. key .. " | Attr={" .. getAttrs(house) .. "} | BersihkanPrompt=" .. tostring(promptCount))
                end
            end
        end
        add("Jumlah Model rumah/zona: " .. tostring(total))
        for owner, count in pairs(counts) do
            add("OWNER COUNT " .. owner .. "=" .. tostring(count))
        end
    end

    add("--- ROLE/EMPLOYER ATTRIBUTES IN WORLD + REPLICATEDSTORAGE ---")
    local roots = {Workspace, ReplicatedStorage}
    local found = 0
    for _, root in ipairs(roots) do
        for _, obj in ipairs(root:GetDescendants()) do
            local attributes = getAttrs(obj)
            if attributes ~= "-" then
                add("INSTANCE " .. obj:GetFullName() .. " [" .. attributes .. "]")
                found = found + 1
                if found >= 100 then
                    break
                end
            end
        end
        if found >= 100 then
            break
        end
    end
    add("Attribute matches: " .. tostring(found))
    add("=== END DIAGNOSTIC ===")
end)

if not ok then
    add("DIAGNOSTIC RUNTIME ERROR: " .. tostring(err))
end

local report = table.concat(lines, "\n")
local copied = false
if type(setclipboard) == "function" then
    copied = pcall(setclipboard, report)
end
if type(warn) == "function" then
    pcall(warn, report)
end
if type(print) == "function" then
    pcall(print, "Homework diagnostic selesai. Clipboard success=" .. tostring(copied))
end
