-- ROJEK SIMULATOR - GAME LOGIC DIAGNOSTIC
-- Version: 1.0.0
-- READ ONLY: observes replicated instances, UI, values, attributes and world interactions.
-- Does not invoke RemoteEvents/RemoteFunctions, simulate input, modify values, or move the player.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local TITLE = "ROJEK SIMULATOR DIAGNOSTIC"
local MAX_LINES = 1400
local MAX_TEXT = 240
local lastReport = ""
local gui

local function safeCall(fn, fallback)
    local ok, result = pcall(fn)
    if ok then return result end
    return fallback
end

local function fullName(object)
    return safeCall(function() return object:GetFullName() end, object.Name)
end

local function valueString(value)
    local kind = typeof(value)
    if kind == "string" then
        return string.format("%q", value:sub(1, MAX_TEXT))
    elseif kind == "Instance" then
        return fullName(value)
    elseif kind == "Vector3" then
        return string.format("(%.2f, %.2f, %.2f)", value.X, value.Y, value.Z)
    elseif kind == "Vector2" then
        return string.format("(%.2f, %.2f)", value.X, value.Y)
    elseif kind == "Color3" then
        return string.format("(%.2f, %.2f, %.2f)", value.R, value.G, value.B)
    end
    return tostring(value)
end

local function add(lines, text)
    if #lines < MAX_LINES then
        lines[#lines + 1] = tostring(text)
    end
end

local function addAttributes(lines, object)
    local attributes = safeCall(function() return object:GetAttributes() end, {})
    for name, value in pairs(attributes) do
        add(lines, "  Attribute | " .. name .. " = " .. valueString(value))
    end
end

local function addValueObject(lines, object)
    if object:IsA("ValueBase") then
        add(lines, "  Value | " .. valueString(object.Value))
    end
end

local function addGuiInfo(lines, object)
    if object:IsA("GuiObject") then
        add(lines, "  Visible=" .. tostring(object.Visible)
            .. " Active=" .. tostring(object.Active)
            .. " Size=" .. valueString(object.Size)
            .. " Position=" .. valueString(object.Position))
    end
    if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
        local text = safeCall(function() return object.Text end, "")
        if text ~= "" then add(lines, "  Text=" .. valueString(text)) end
    end
    if object:IsA("ImageLabel") or object:IsA("ImageButton") then
        local image = safeCall(function() return object.Image end, "")
        if image ~= "" then add(lines, "  Image=" .. tostring(image)) end
    end
end

local function scanTree(lines, root, section, options)
    add(lines, "")
    add(lines, "[" .. section .. "]")
    if not root then
        add(lines, "NOT FOUND")
        return
    end

    local count = 0
    local objects = safeCall(function() return root:GetDescendants() end, {})
    for _, object in ipairs(objects) do
        local include = false
        if options == "remotes" then
            include = object:IsA("RemoteEvent") or object:IsA("RemoteFunction")
                or object:IsA("BindableEvent") or object:IsA("BindableFunction")
        elseif options == "values" then
            include = object:IsA("ValueBase")
        elseif options == "scripts" then
            include = object:IsA("LocalScript") or object:IsA("ModuleScript")
                or object:IsA("Script")
        elseif options == "prompts" then
            include = object:IsA("ProximityPrompt") or object:IsA("ClickDetector")
                or object:IsA("TouchTransmitter")
        elseif options == "gui" then
            include = object:IsA("GuiObject")
        end

        if include then
            count = count + 1
            if count <= 260 then
                add(lines, object.ClassName .. " | " .. fullName(object))
                if options == "values" then addValueObject(lines, object) end
                if options == "gui" then addGuiInfo(lines, object) end
                if options ~= "remotes" and options ~= "scripts" then
                    addAttributes(lines, object)
                end
            end
        end
    end
    add(lines, "Total=" .. count .. " | Listed=" .. math.min(count, 260))
    if options == "remotes" then
        add(lines, "Remote names/paths only. No remote was invoked.")
    elseif options == "scripts" then
        add(lines, "Script names/paths only. Source code was not read.")
    end
end

local function scanPlayer(lines)
    add(lines, "")
    add(lines, "[PLAYER / CHARACTER]")
    add(lines, "Name=" .. LocalPlayer.Name .. " | UserId=" .. LocalPlayer.UserId)
    add(lines, "DisplayName=" .. LocalPlayer.DisplayName)
    add(lines, "PlaceId=" .. game.PlaceId .. " | GameId=" .. game.GameId)
    add(lines, "JobId=" .. game.JobId)
    add(lines, "AccountAge=" .. tostring(LocalPlayer.AccountAge))
    local character = LocalPlayer.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = character:FindFirstChild("HumanoidRootPart")
        if humanoid then
            add(lines, "Health=" .. tostring(humanoid.Health)
                .. "/" .. tostring(humanoid.MaxHealth)
                .. " | WalkSpeed=" .. tostring(humanoid.WalkSpeed)
                .. " | JumpPower=" .. tostring(humanoid.JumpPower)
                .. " | Sit=" .. tostring(humanoid.Sit))
        end
        if root then add(lines, "Position=" .. valueString(root.Position)) end
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Tool") then
                add(lines, "Equipped/Character Tool=" .. child.Name)
            end
        end
    else
        add(lines, "Character=NOT SPAWNED")
    end
end

local function scanTopLevel(lines, root, label)
    add(lines, "")
    add(lines, "[" .. label .. " TOP-LEVEL CHILDREN]")
    if not root then add(lines, "NOT FOUND"); return end
    local children = safeCall(function() return root:GetChildren() end, {})
    for index, child in ipairs(children) do
        if index > 180 then break end
        add(lines, child.ClassName .. " | " .. child.Name
            .. " | Children=" .. tostring(#safeCall(function() return child:GetChildren() end, {})))
    end
    add(lines, "Total=" .. #children)
end

local function scan()
    local lines = {}
    add(lines, TITLE .. " | v1.0.0")
    add(lines, "Timestamp=" .. os.date("!%Y-%m-%d %H:%M:%S UTC"))
    add(lines, "READ ONLY. No remote calls, input simulation, value edits, or movement.")
    scanPlayer(lines)

    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    scanTopLevel(lines, playerGui, "PLAYER GUI")
    scanTree(lines, playerGui, "GUI OBJECTS / VISIBLE TEXT", "gui")
    scanTree(lines, ReplicatedStorage, "REPLICATED STORAGE REMOTES", "remotes")
    scanTree(lines, ReplicatedStorage, "REPLICATED STORAGE VALUE OBJECTS", "values")
    scanTree(lines, ReplicatedStorage, "REPLICATED STORAGE SCRIPT NAMES", "scripts")
    scanTopLevel(lines, ReplicatedStorage, "REPLICATED STORAGE")

    local playerData = LocalPlayer:FindFirstChild("leaderstats")
    scanTopLevel(lines, playerData, "LEADERSTATS")
    if playerData then
        scanTree(lines, playerData, "LEADERSTATS VALUES", "values")
    end

    scanTree(lines, LocalPlayer, "PLAYER VALUE OBJECTS / INVENTORY VALUES", "values")
    scanTree(lines, LocalPlayer, "PLAYER SCRIPT NAMES", "scripts")
    scanTree(lines, Workspace, "WORLD INTERACTION PROMPTS / CLICK DETECTORS", "prompts")
    scanTopLevel(lines, Workspace, "WORKSPACE")

    add(lines, "")
    add(lines, "[POTENTIAL GAME SYSTEM KEYWORDS]")
    local keywords = {"order", "delivery", "passenger", "customer", "food", "grocery",
        "parcel", "motor", "bike", "vehicle", "garage", "upgrade", "business",
        "gang", "reward", "daily", "weekly", "cash", "money", "rupiah", "wallet",
        "level", "job", "mission", "quest", "shop", "fuel", "vehicle"}
    local roots = {ReplicatedStorage, playerGui, Workspace, LocalPlayer}
    local matched, seen = 0, {}
    for _, root in ipairs(roots) do
        if root then
            for _, object in ipairs(safeCall(function() return root:GetDescendants() end, {})) do
                local name = object.Name:lower()
                local matchedKeyword
                for _, keyword in ipairs(keywords) do
                    if name:find(keyword, 1, true) then matchedKeyword = keyword break end
                end
                if matchedKeyword then
                    local path = fullName(object)
                    if not seen[path] then
                        seen[path] = true
                        matched = matched + 1
                        if matched <= 300 then
                            add(lines, object.ClassName .. " | " .. path .. " | keyword=" .. matchedKeyword)
                        end
                    end
                end
            end
        end
    end
    add(lines, "Keyword matches=" .. matched .. " | Listed=" .. math.min(matched, 300))
    add(lines, "")
    add(lines, "[LIMITATIONS]")
    add(lines, "Client-side inspection cannot reveal server-only scripts or authoritative server logic.")
    add(lines, "Remote arguments and server responses are intentionally not intercepted.")
    add(lines, "Use the report to identify real object paths; do not assume names imply behavior.")
    return table.concat(lines, "\n")
end

local function makeButton(parent, name, text, position, color)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(0, 112, 0, 34)
    button.Position = position
    button.BackgroundColor3 = color
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 12
    button.Parent = parent
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)
    return button
end

local function showPanel()
    local parent = safeCall(function() return gethui() end, nil)
    if not parent then parent = game:GetService("CoreGui") end
    gui = Instance.new("ScreenGui")
    gui.Name = "RojekSimulatorDiagnostic"
    gui.ResetOnSpawn = false
    gui.Parent = parent

    local frame = Instance.new("Frame")
    frame.Name = "Panel"
    frame.Size = UDim2.new(0, 370, 0, 190)
    frame.Position = UDim2.new(0.5, -185, 0.5, -95)
    frame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -48, 0, 32)
    title.Position = UDim2.new(0, 12, 0, 8)
    title.BackgroundTransparency = 1
    title.Text = "ROJEK SIMULATOR • DIAGNOSTIC"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local close = makeButton(frame, "Close", "X", UDim2.new(1, -42, 0, 7), Color3.fromRGB(155, 55, 55))
    close.Size = UDim2.new(0, 30, 0, 28)
    local scanButton = makeButton(frame, "Scan", "SCAN GAME", UDim2.new(0, 12, 0, 52), Color3.fromRGB(48, 100, 170))
    local copyButton = makeButton(frame, "Copy", "COPY REPORT", UDim2.new(0, 130, 0, 52), Color3.fromRGB(45, 125, 80))
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -24, 0, 70)
    status.Position = UDim2.new(0, 12, 0, 100)
    status.BackgroundTransparency = 1
    status.Text = lastReport ~= "" and ("Scan otomatis selesai (" .. #lastReport .. " karakter). Tekan COPY REPORT.") or "Tekan SCAN GAME untuk memulai diagnosis."
    status.TextColor3 = Color3.fromRGB(220, 220, 225)
    status.Font = Enum.Font.Gotham
    status.TextSize = 11
    status.TextWrapped = true
    status.TextYAlignment = Enum.TextYAlignment.Top
    status.Parent = frame

    scanButton.MouseButton1Click:Connect(function()
        status.Text = "Memindai struktur game..."
        local ok, result = pcall(scan)
        if ok then
            lastReport = result
            status.Text = "Scan selesai (" .. #lastReport .. " karakter). Tekan COPY REPORT."
        else
            status.Text = "Scan gagal: " .. tostring(result)
        end
    end)

    copyButton.MouseButton1Click:Connect(function()
        if lastReport == "" then status.Text = "Jalankan SCAN GAME terlebih dahulu."; return end
        local copied = safeCall(function()
            if type(setclipboard) ~= "function" then error("Clipboard API unavailable") end
            setclipboard(lastReport)
            return true
        end, false)
        if copied then
            status.Text = "Report berhasil disalin. Kirim hasil clipboard ke chat."
        else
            local box = Instance.new("TextBox")
            box.Name = "ReportFallback"
            box.Size = UDim2.new(1, -24, 0, 250)
            box.Position = UDim2.new(0, 12, 0, 176)
            box.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
            box.TextColor3 = Color3.new(1, 1, 1)
            box.TextSize = 11
            box.Font = Enum.Font.Code
            box.TextXAlignment = Enum.TextXAlignment.Left
            box.TextYAlignment = Enum.TextYAlignment.Top
            box.TextWrapped = false
            box.MultiLine = true
            box.ClearTextOnFocus = false
            box.Text = lastReport
            box.Parent = frame
            status.Text = "Clipboard tidak tersedia. Report ditampilkan di kotak teks."
        end
    end)

    close.MouseButton1Click:Connect(function()
        gui:Destroy()
    end)
end

-- Run a read-only scan immediately. No GUI is shown when clipboard access works.
local scanOk, scanResult = pcall(scan)
if scanOk then
    lastReport = scanResult
    local copied = safeCall(function()
        if type(setclipboard) ~= "function" then error("Clipboard API unavailable") end
        setclipboard(lastReport)
        return true
    end, false)
    if not copied then
        showPanel() -- Fallback panel includes an X button that destroys the entire GUI.
    end
else
    lastReport = "DIAGNOSTIC SCAN FAILED: " .. tostring(scanResult)
    showPanel() -- Error details remain copyable; X closes the panel.
end
