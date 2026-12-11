-- RoEmpire: Auto Upgrade - Read-only runtime diagnosis
-- Collects upgrade UI, visible controls, player values/attributes, and related object names.
-- Does not click UI, require modules, invoke remotes, or change gameplay.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer

local lines = {}
local chars = 0
local LIMIT = 48000
local function add(v)
    local s = tostring(v)
    if chars + #s + 1 > LIMIT then return false end
    lines[#lines + 1] = s
    chars = chars + #s + 1
    return true
end
local function safe(fn)
    local ok, result = pcall(fn)
    if ok then return result end
    return nil
end
local function fullName(obj)
    return safe(function() return obj:GetFullName() end) or "?"
end
local function getAttrs(obj)
    local attrs = safe(function() return obj:GetAttributes() end) or {}
    local out = {}
    for k, v in pairs(attrs) do
        out[#out + 1] = tostring(k) .. "=" .. tostring(v)
    end
    table.sort(out)
    return table.concat(out, ", ")
end
local function isRelevantName(name)
    name = string.lower(name)
    return string.find(name, "upgrad", 1, true)
        or string.find(name, "tech", 1, true)
        or string.find(name, "research", 1, true)
        or string.find(name, "econom", 1, true)
        or string.find(name, "income", 1, true)
        or string.find(name, "build", 1, true)
        or string.find(name, "develop", 1, true)
        or string.find(name, "level", 1, true)
end

add("=== ROEMPIRE AUTO-UPGRADE DIAGNOSIS ===")
add("Time UTC: " .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId: " .. tostring(game.PlaceId) .. " | GameId: " .. tostring(game.GameId) .. " | Version: " .. tostring(game.PlaceVersion))
add("Player: " .. (player and player.Name or "nil") .. " | UserId: " .. (player and tostring(player.UserId) or "nil"))
add("Safety: read-only; no clicks, require(), remote calls, or gameplay changes.")
add("")

if player then
    add("=== PLAYER ATTRIBUTES ===")
    add(getAttrs(player))
    add("=== PLAYER VALUE OBJECTS ===")
    for _, obj in ipairs(player:GetDescendants()) do
        if obj:IsA("ValueBase") then
            add(fullName(obj) .. " [" .. obj.ClassName .. "] = " .. tostring(obj.Value))
        end
    end
end

add("")
add("=== UPGRADE / ECONOMY RELATED INSTANCES ===")
local roots = {ReplicatedStorage}
if player then
    local pg = safe(function() return player:FindFirstChildOfClass("PlayerGui") end)
    if pg then roots[#roots + 1] = pg end
end
local relatedCount = 0
for _, root in ipairs(roots) do
    for _, obj in ipairs(root:GetDescendants()) do
        if isRelevantName(obj.Name) then
            relatedCount = relatedCount + 1
            local extra = ""
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                extra = " | Text=" .. string.sub(tostring(obj.Text), 1, 180)
            elseif obj:IsA("GuiObject") then
                extra = " | Visible=" .. tostring(obj.Visible)
            end
            add(fullName(obj) .. " [" .. obj.ClassName .. "]" .. extra .. " | Attr={" .. getAttrs(obj) .. "}")
        end
    end
end
add("Related instance count: " .. relatedCount)

add("")
add("=== UPGRADE GUI TREE ===")
if player then
    local pg = safe(function() return player:FindFirstChildOfClass("PlayerGui") end)
    local gui = pg and pg:FindFirstChild("RoEmpireUpgrades", true)
    if gui then
        add("Found: " .. fullName(gui) .. " [" .. gui.ClassName .. "]")
        for _, obj in ipairs(gui:GetDescendants()) do
            local line = fullName(obj) .. " [" .. obj.ClassName .. "]"
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                line = line .. " | Text=" .. string.sub(tostring(obj.Text), 1, 220)
            end
            if obj:IsA("GuiObject") then
                line = line .. " | Visible=" .. tostring(obj.Visible) .. " | Active=" .. tostring(obj.Active)
            end
            if obj:IsA("GuiButton") then
                line = line .. " | Interactable=" .. tostring(safe(function() return obj.Interactable end))
            end
            add(line)
        end
    else
        add("RoEmpireUpgrades GUI not found in PlayerGui.")
    end
end

add("")
add("=== REPLICATED REMOTE INVENTORY (NAMES ONLY) ===")
local remoteCount = 0
for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
    if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or false then
        remoteCount = remoteCount + 1
        add(fullName(obj) .. " [" .. obj.ClassName .. "]")
    end
end
add("Remote count: " .. remoteCount)

add("")
add("=== RELEVANT MODULE INVENTORY (NO SOURCE / NO REQUIRE) ===")
local moduleCount = 0
for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
    if obj:IsA("ModuleScript") and isRelevantName(obj.Name) then
        moduleCount = moduleCount + 1
        add(fullName(obj) .. " [ModuleScript]")
    end
end
add("Relevant modules: " .. moduleCount)

add("")
add("=== EXECUTOR CAPABILITY CHECK ===")
local env = safe(function() return getgenv() end)
add("getgenv: " .. tostring(type(getgenv) == "function"))
add("getloadedmodules: " .. tostring(type(getloadedmodules) == "function"))
add("getgc: " .. tostring(type(getgc) == "function"))
add("getupvalues: " .. tostring(debug and type(debug.getupvalues) == "function"))
add("getconstants: " .. tostring(debug and type(debug.getconstants) == "function"))
add("getconnections: " .. tostring(type(getconnections) == "function"))
add("setclipboard: " .. tostring(type(setclipboard) == "function"))

add("")
add("=== END ===")
local report = table.concat(lines, "\n")
_G.__ROEMPIRE_AUTO_UPGRADE_DIAGNOSIS = report
local copied = false
if type(setclipboard) == "function" then copied = pcall(setclipboard, report) end
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire Auto Upgrade",
        Text = copied and "Diagnosis disalin ke clipboard." or "Laporan tersimpan di _G.__ROEMPIRE_AUTO_UPGRADE_DIAGNOSIS",
        Duration = 7
    })
end)
print(report)
