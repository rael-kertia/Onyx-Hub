-- RoEmpire: Conquer the Real World | Module Source Diagnosis
-- Read-only source collector. Does not require modules, invoke remotes, or modify gameplay.
-- Run after the game UI has loaded. Copies source excerpts to clipboard when supported.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local lines = {}
local totalChars = 0
local MAX_REPORT = 52000
local MAX_PER_MODULE = 4200

local function add(value)
    local text = tostring(value)
    if totalChars + #text + 1 > MAX_REPORT then
        return false
    end
    lines[#lines + 1] = text
    totalChars = totalChars + #text + 1
    return true
end

local function findModule(path)
    local current = ReplicatedStorage
    for name in string.gmatch(path, "[^%.]+") do
        current = current and current:FindFirstChild(name)
        if not current then
            return nil
        end
    end
    if current and current:IsA("ModuleScript") then
        return current
    end
    return nil
end

local TARGETS = {
    "Empire.Core.Sim",
    "Empire.Core.SimState",
    "Empire.Core.GameState",
    "Empire.Core.SimAttacks",
    "Empire.Core.SimNav",
    "Empire.Core.SimAI",
    "Empire.Core.SimAIEconomy",
    "Empire.Core.SimArsenal",
    "Empire.Core.SimStructures",
    "Empire.Core.SimObjectives",
    "Empire.Core.SimUpgrades",
    "Empire.Core.SimNaval",
    "Empire.Core.SimNukes",
    "Empire.Core.WorldMap",
    "Empire.Core.Rules",
    "Empire.Core.Defs",
    "Empire.Core.Teams",
    "Empire.Core.Upgrades",
    "Empire.Net.Protocol",
    "Empire.Net.MapFetch",
    "Empire.Core.MapCodec",
}

add("=== ROEMPIRE MODULE SOURCE DIAGNOSTIC ===")
add("Time: " .. os.date("!%Y-%m-%dT%H:%M:%SZ"))
add("PlaceId: " .. tostring(game.PlaceId))
add("GameId: " .. tostring(game.GameId))
add("PlaceVersion: " .. tostring(game.PlaceVersion))
add("Player: " .. (player and player.Name or "nil"))
add("UserId: " .. (player and tostring(player.UserId) or "nil"))
add("Note: Source access depends on executor permissions; failures are reported per module.")
add("Safety: no require(), no RemoteEvent/RemoteFunction calls, no gameplay changes.")
add("")

local found, missing, failed = 0, 0, 0
for _, path in ipairs(TARGETS) do
    local module = findModule(path)
    add(("\n===== MODULE %s ====="):format(path))

    if not module then
        missing = missing + 1
        add("STATUS: NOT FOUND")
    else
        found = found + 1
        add("PATH: " .. module:GetFullName())

        local ok, source = pcall(function()
            return module.Source
        end)

        if not ok then
            failed = failed + 1
            add("STATUS: SOURCE READ FAILED")
            add("ERROR: " .. tostring(source))
        elseif type(source) ~= "string" or source == "" then
            add("STATUS: SOURCE EMPTY OR UNAVAILABLE")
        else
            local originalLength = #source
            local excerpt = source
            if #excerpt > MAX_PER_MODULE then
                excerpt = string.sub(excerpt, 1, MAX_PER_MODULE)
            end

            add("STATUS: SOURCE READ")
            add("SOURCE_LENGTH: " .. tostring(originalLength))
            add("EXCERPT_LENGTH: " .. tostring(#excerpt))
            if originalLength > #excerpt then
                add("TRUNCATED: yes")
            else
                add("TRUNCATED: no")
            end
            add("--- SOURCE BEGIN ---")
            for line in string.gmatch(excerpt .. "\n", "(.-)\n") do
                if not add(line) then
                    add("--- REPORT SIZE LIMIT REACHED ---")
                    break
                end
            end
            add("--- SOURCE END ---")
        end
    end

    if totalChars >= MAX_REPORT - 500 then
        add("\nREPORT LIMIT: remaining modules omitted to stay within clipboard size.")
        break
    end
end

add("\n=== SUMMARY ===")
add("Found: " .. found)
add("Missing: " .. missing)
add("Source read failures: " .. failed)
add("Characters: " .. totalChars)
add("=== END DIAGNOSTIC ===")

local report = table.concat(lines, "\n")
_G.__ROEMPIRE_SOURCE_DIAGNOSTIC = report

local copied = false
if type(setclipboard) == "function" then
    copied = pcall(setclipboard, report)
end

pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "RoEmpire Source Diagnosis",
        Text = copied and "Source modul disalin ke clipboard." or "Laporan ada di _G.__ROEMPIRE_SOURCE_DIAGNOSTIC",
        Duration = 7
    })
end)

print(report)
