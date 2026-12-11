-- RoEmpire: Conquer the Real World | Diagnostic Collector
-- Read-only inspection. Does not fire remotes, change values, or automate gameplay.
-- Output is copied to clipboard when setclipboard is available.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local lines = {}
local seen = {}

local function add(s)
    lines[#lines + 1] = tostring(s)
end

local function safe(fn, fallback)
    local ok, value = pcall(fn)
    if ok then return value end
    return fallback or ("<error: " .. tostring(value) .. ">")
end

local function fullName(obj)
    return safe(function() return obj:GetFullName() end, obj.Name)
end

local function classCounts(root, maxItems)
    local counts, total = {}, 0
    for _, obj in ipairs(safe(function() return root:GetDescendants() end, {})) do
        total = total + 1
        counts[obj.ClassName] = (counts[obj.ClassName] or 0) + 1
        if total >= maxItems then break end
    end
    local keys = {}
    for k in pairs(counts) do keys[#keys + 1] = k end
    table.sort(keys)
    local out = {}
    for _, k in ipairs(keys) do out[#out + 1] = k .. "=" .. counts[k] end
    return total, table.concat(out, ", ")
end

local function dumpTree(root, maxDepth, maxChildren, prefix)
    local function walk(obj, depth)
        if depth > maxDepth then return end
        local children = safe(function() return obj:GetChildren() end, {})
        table.sort(children, function(a, b)
            if a.ClassName == b.ClassName then return a.Name < b.Name end
            return a.ClassName < b.ClassName
        end)
        for i, child in ipairs(children) do
            if i > maxChildren then
                add(prefix .. string.rep("  ", depth + 1) .. "... +" .. (#children - maxChildren) .. " children")
                break
            end
            add(prefix .. string.rep("  ", depth + 1) .. child.Name .. " [" .. child.ClassName .. "]")
            if child:IsA("Folder") or child:IsA("Model") or child:IsA("Configuration")
                or child:IsA("ScreenGui") or child:IsA("Frame") then
                walk(child, depth + 1)
            end
        end
    end
    add(prefix .. root.Name .. " [" .. root.ClassName .. "]")
    walk(root, 0)
end

local function dumpValues(root, limit)
    local count = 0
    for _, obj in ipairs(safe(function() return root:GetDescendants() end, {})) do
        if obj:IsA("ValueBase") then
            count = count + 1
            if count <= limit then
                add("  VALUE " .. fullName(obj) .. " [" .. obj.ClassName .. "] = " ..
                    safe(function() return tostring(obj.Value) end, "?"))
            end
        elseif obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj:IsA("BindableEvent")
            or obj:IsA("BindableFunction") then
            count = count + 1
            if count <= limit then add("  REMOTE " .. fullName(obj) .. " [" .. obj.ClassName .. "]") end
        end
        if count >= limit then break end
    end
    add("  Listed entries: " .. math.min(count, limit) .. (count >= limit and " (limit reached)" or ""))
end

add("=== ROEMPIRE DIAGNOSTIC ===")
add("Time: " .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId: " .. tostring(game.PlaceId))
add("GameId: " .. tostring(game.GameId))
add("JobId: " .. tostring(game.JobId))
add("PlaceVersion: " .. tostring(game.PlaceVersion))
add("IsStudio: " .. tostring(RunService:IsStudio()))
add("Player: " .. (player and player.Name or "nil"))
add("UserId: " .. (player and tostring(player.UserId) or "nil"))

if player then
    add("\n=== CHARACTER ===")
    local char = player.Character
    add("Character: " .. tostring(char))
    if char then
        add("Root: " .. tostring(char:FindFirstChild("HumanoidRootPart")))
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            add("Health: " .. hum.Health .. "/" .. hum.MaxHealth)
            add("WalkSpeed: " .. hum.WalkSpeed)
            add("JumpPower: " .. hum.JumpPower)
            add("UseJumpPower: " .. tostring(hum.UseJumpPower))
        end
        for _, obj in ipairs(char:GetChildren()) do
            add("  " .. obj.Name .. " [" .. obj.ClassName .. "]")
        end
    end

    add("\n=== PLAYER GUI ===")
    local gui = safe(function() return player:FindFirstChildOfClass("PlayerGui") end)
    if gui then dumpTree(gui, 5, 60, "") else add("PlayerGui unavailable") end

    add("\n=== PLAYER VALUES / ATTRIBUTES ===")
    for k, v in pairs(safe(function() return player:GetAttributes() end, {})) do
        add("  ATTRIBUTE " .. tostring(k) .. " = " .. tostring(v))
    end
    if gui then dumpValues(gui, 250) end
    local backpack = safe(function() return player:FindFirstChildOfClass("Backpack") end)
    if backpack then
        add("\n=== BACKPACK ===")
        for _, tool in ipairs(backpack:GetChildren()) do
            add("  " .. tool.Name .. " [" .. tool.ClassName .. "]")
        end
    end
end

add("\n=== REPLICATED STORAGE TREE ===")
dumpTree(ReplicatedStorage, 7, 80, "")
add("\n=== REPLICATED STORAGE REMOTES / VALUES ===")
dumpValues(ReplicatedStorage, 500)

add("\n=== WORKSPACE SUMMARY ===")
local total, counts = classCounts(Workspace, 10000)
add("Descendants scanned: " .. total)
add("Class counts: " .. counts)
add("\n=== WORKSPACE TOP LEVEL ===")
for _, obj in ipairs(Workspace:GetChildren()) do
    add("  " .. obj.Name .. " [" .. obj.ClassName .. "]")
end

add("\n=== WORKSPACE INTERACTABLES / PROMPTS ===")
local promptCount, clickCount, seatCount = 0, 0, 0
for _, obj in ipairs(Workspace:GetDescendants()) do
    if obj:IsA("ProximityPrompt") then
        promptCount = promptCount + 1
        if promptCount <= 250 then
            add("  PROMPT " .. fullName(obj) .. " | Action=" .. obj.ActionText ..
                " | Object=" .. obj.ObjectText .. " | Hold=" .. obj.HoldDuration ..
                " | Enabled=" .. tostring(obj.Enabled))
        end
    elseif obj:IsA("ClickDetector") then
        clickCount = clickCount + 1
        if clickCount <= 150 then
            add("  CLICK " .. fullName(obj) .. " | Distance=" .. tostring(obj.MaxActivationDistance))
        end
    elseif obj:IsA("Seat") or obj:IsA("VehicleSeat") then
        seatCount = seatCount + 1
        if seatCount <= 100 then add("  SEAT " .. fullName(obj) .. " [" .. obj.ClassName .. "]") end
    end
end
add("Prompt count=" .. promptCount .. ", ClickDetector count=" .. clickCount .. ", Seat count=" .. seatCount)

add("\n=== REPLICATED FIRST-PARTY / SHARED MODULE LOCATIONS ===")
for _, root in ipairs({ReplicatedStorage, Workspace}) do
    for _, obj in ipairs(root:GetDescendants()) do
        if obj:IsA("ModuleScript") then
            add("  MODULE " .. fullName(obj))
        end
    end
end

add("\n=== END DIAGNOSTIC ===")
local report = table.concat(lines, "\n")
_G.__ROEMPIRE_DIAGNOSTIC = report

local copied = false
if type(setclipboard) == "function" then
    copied = pcall(setclipboard, report)
end

pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire Diagnosis",
        Text = copied and "Laporan disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_DIAGNOSTIC",
        Duration = 6
    })
end)

print(report)
