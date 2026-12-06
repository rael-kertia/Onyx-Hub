-- ONYX HOMEWORK ROLE DIAGNOSTIC V3
-- Read-only. Tidak mengaktifkan Homework, bergerak, atau memicu prompt.
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local lines = {}
table.insert(lines, "=== HOMEWORK ROLE DIAGNOSTIC V3 ===")
table.insert(lines, "PLAYER " .. tostring(LP.Name) .. " | UserId=" .. tostring(LP.UserId))

local function dumpAttributes(obj, label)
    for key, value in pairs(obj:GetAttributes()) do
        table.insert(lines, label .. " ATTR " .. tostring(key) .. "=" .. tostring(value))
    end
end

pcall(function()
    dumpAttributes(LP, "LOCALPLAYER")
    dumpAttributes(LP.Character or LP, "CHARACTER")
    dumpAttributes(LP:FindFirstChildOfClass("Backpack") or LP, "BACKPACK")
    for _, player in ipairs(Players:GetPlayers()) do
        table.insert(lines, "PLAYER " .. tostring(player.Name) .. " | UserId=" .. tostring(player.UserId))
        dumpAttributes(player, "PLAYER " .. tostring(player.Name))
    end
    local gui = LP:FindFirstChildOfClass("PlayerGui") or LP
    for _, obj in ipairs(gui:GetDescendants()) do
        pcall(function()
            table.insert(lines, "GUI " .. obj:GetFullName() .. " | Class=" .. tostring(obj.ClassName) .. " | Text=" .. tostring(obj.Text) .. " | Value=" .. tostring(obj.Value))
        end)
    end
    local folder = workspace:FindFirstChild("KosanSpawned")
    for _, house in ipairs(folder and folder:GetChildren() or {}) do
        table.insert(lines, "HOUSE " .. tostring(house.Name) .. " | OwnerUserId=" .. tostring(house:GetAttribute("OwnerUserId")))
    end
end)

table.insert(lines, "=== END ===")
local report = table.concat(lines, "\n")
pcall(function() setclipboard(report) end)
warn(report)
print("Homework diagnostic V3 selesai.")
