-- ONYX HOMEWORK ROLE DIAGNOSTIC V3
-- Read-only. Tidak mengaktifkan Homework, bergerak, atau memicu prompt.
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local lines = {}
table.insert(lines, "=== HOMEWORK ROLE DIAGNOSTIC V3 ===")
table.insert(lines, "PLAYER " .. tostring(LP.Name) .. " | UserId=" .. tostring(LP.UserId))

local function dumpAttributes(obj, label)
    local attrs = obj:GetAttributes()
    for key, value in pairs(attrs) do
        table.insert(lines, label .. " ATTR " .. tostring(key) .. "=" .. tostring(value))
    end
end

pcall(function()
    dumpAttributes(LP, "LOCALPLAYER")
    dumpAttributes(LP.Character, "CHARACTER")
    dumpAttributes(LP:FindFirstChildOfClass("Backpack"), "BACKPACK")
    for _, player in ipairs(Players:GetPlayers()) do
        table.insert(lines, "PLAYER " .. tostring(player.Name) .. " | UserId=" .. tostring(player.UserId))
        dumpAttributes(player, "PLAYER " .. tostring(player.Name))
    end
    for _, obj in ipairs(LP:FindFirstChildOfClass("PlayerGui"):GetDescendants()) do
        local className = obj.ClassName
        if className == "StringValue" or className == "IntValue" or className == "NumberValue" or className == "BoolValue" then
            table.insert(lines, "GUI VALUE " .. obj:GetFullName() .. "=" .. tostring(obj.Value))
        end
        if className == "TextLabel" or className == "TextButton" or className == "TextBox" then
            local txt = tostring(obj.Text)
            if txt ~= "" then
                table.insert(lines, "GUI TEXT " .. obj:GetFullName() .. "=[" .. txt .. "]")
            end
        end
    end
    local folder = workspace:FindFirstChild("KosanSpawned")
    for _, house in ipairs(folder and folder:GetChildren() or {}) do
        table.insert(lines, "HOUSE " .. house.Name .. " | OwnerUserId=" .. tostring(house:GetAttribute("OwnerUserId")))
    end
end)

table.insert(lines, "=== END ===")
local report = table.concat(lines, "\n")
pcall(function() setclipboard(report) end)
warn(report)
print("Homework diagnostic V3 selesai.")
