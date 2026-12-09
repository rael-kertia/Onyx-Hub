-- ROJEK SIMULATOR - TARGETED GAME LOGIC DIAGNOSTIC
-- Version: 2.1.0
-- REPLACES the previous diagnostic; safe to rerun (old panel is removed).
-- READ ONLY: never invokes remotes, simulates input, edits values, or moves the player.
-- Purpose: inspect relevant client ModuleScript source and remote call sites when executor decompile() is available.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local GUI_NAME = "RojekSimulatorDiagnostic"
local MAX_REPORT = 95000
local MAX_SOURCE_LINES_PER_MODULE = 180
local MAX_MODULES = 45
local lastReport = ""

local function safe(fn, fallback)
    local ok, result = pcall(fn)
    if ok then return result end
    return fallback
end

local function pathOf(object)
    return safe(function() return object:GetFullName() end, object.Name)
end

local function add(lines, value)
    local text = tostring(value)
    if #table.concat(lines, "\n") + #text + 1 < MAX_REPORT then
        lines[#lines + 1] = text
    end
end

local function stringify(value)
    local kind = typeof(value)
    if kind == "Instance" then return pathOf(value) end
    if kind == "string" then return string.format("%q", value:sub(1, 180)) end
    if kind == "Vector3" then return string.format("(%.2f, %.2f, %.2f)", value.X, value.Y, value.Z) end
    if kind == "CFrame" then return tostring(value.Position) end
    return tostring(value)
end

local function scanValues(lines, root, label, limit)
    add(lines, "")
    add(lines, "[" .. label .. "]")
    if not root then add(lines, "NOT FOUND"); return end
    local count = 0
    for _, obj in ipairs(safe(function() return root:GetDescendants() end, {})) do
        if obj:IsA("ValueBase") then
            count += 1
            if count <= limit then
                add(lines, obj.ClassName .. " | " .. pathOf(obj) .. " = " .. stringify(obj.Value))
            end
        end
    end
    add(lines, "Total=" .. count .. " | Listed=" .. math.min(count, limit))
end

local function scanRemotes(lines)
    add(lines, "")
    add(lines, "[REMOTE INVENTORY - NO CALLS MADE]")
    local count = 0
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            count += 1
            add(lines, obj.ClassName .. " | " .. pathOf(obj))
        end
    end
    add(lines, "Total=" .. count)
end

local function sourceApi()
    if type(decompile) == "function" then return "decompile" end
    if type(getscriptbytecode) == "function" then return "getscriptbytecode (bytecode only; not decoded)" end
    return "UNAVAILABLE"
end

local function matchesModule(name)
    local n = name:lower()
    local terms = {
        "order", "delivery", "pickup", "navigation", "route", "drive", "vehicle",
        "motor", "customer", "service", "location", "road", "state", "phone",
        "offer", "hud", "panel", "career", "mission", "progression", "config",
        "reward", "wallet", "job", "shop", "garage"
    }
    for _, term in ipairs(terms) do
        if n:find(term, 1, true) then return true end
    end
    return false
end

local function extractRelevantSource(lines, module)
    if type(decompile) ~= "function" then
        add(lines, "SOURCE UNAVAILABLE: executor does not expose decompile(ModuleScript).")
        return
    end

    local ok, source = pcall(decompile, module)
    if not ok or type(source) ~= "string" or source == "" then
        add(lines, "DECOMPILE FAILED: " .. tostring(source))
        return
    end

    add(lines, "DecompiledLength=" .. #source)
    local sourceLines = {}
    for line in (source .. "\n"):gmatch("(.-)\n") do
        sourceLines[#sourceLines + 1] = line
    end

    local needles = {
        "FireServer", "InvokeServer", "OnClientEvent", "OnClientInvoke",
        "Order", "order", "Delivery", "delivery", "Pickup", "pickup",
        "Customer", "customer", "Route", "route", "Vehicle", "vehicle",
        "AutoDrive", "StateSync", "PlayerAction", "GetInitialState"
    }
    local selected, used = {}, {}
    for i, line in ipairs(sourceLines) do
        local hit = false
        for _, needle in ipairs(needles) do
            if line:find(needle, 1, true) then hit = true break end
        end
        if hit then
            local first = math.max(1, i - 4)
            local last = math.min(#sourceLines, i + 5)
            for j = first, last do
                if not used[j] then
                    used[j] = true
                    selected[#selected + 1] = string.format("%04d | %s", j, sourceLines[j])
                end
            end
        end
    end

    if #selected == 0 then
        add(lines, "No matching logic lines found in this module.")
        return
    end

    add(lines, "Relevant source excerpts (line numbers refer to decompiled source):")
    local emitted = 0
    for _, line in ipairs(selected) do
        emitted += 1
        if emitted > MAX_SOURCE_LINES_PER_MODULE then
            add(lines, "... excerpts truncated at " .. MAX_SOURCE_LINES_PER_MODULE .. " lines.")
            break
        end
        add(lines, line)
    end
end

local function scanModules(lines)
    add(lines, "")
    add(lines, "[TARGETED CLIENT MODULE SOURCE]")
    add(lines, "Source API: " .. sourceApi())
    local roots = {
        LocalPlayer:FindFirstChild("PlayerScripts"),
        ReplicatedStorage
    }
    local modules, seen = {}, {}
    for _, root in ipairs(roots) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("ModuleScript") and matchesModule(obj.Name) then
                    local path = pathOf(obj)
                    if not seen[path] then
                        seen[path] = true
                        modules[#modules + 1] = obj
                    end
                end
            end
        end
    end
    table.sort(modules, function(a, b) return pathOf(a) < pathOf(b) end)
    add(lines, "Matching modules=" .. #modules .. " | maximum listed=" .. MAX_MODULES)
    for index, module in ipairs(modules) do
        if index > MAX_MODULES then break end
        add(lines, "")
        add(lines, "### MODULE " .. index .. " | " .. pathOf(module))
        extractRelevantSource(lines, module)
    end
end

local function scanWorld(lines)
    add(lines, "")
    add(lines, "[WORLD INTERACTION OBJECTS]")
    local count = 0
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector") then
            count += 1
            if count <= 180 then
                add(lines, obj.ClassName .. " | " .. pathOf(obj))
                for key, value in pairs(safe(function() return obj:GetAttributes() end, {})) do
                    add(lines, "  Attribute " .. key .. "=" .. stringify(value))
                end
                if obj:IsA("ProximityPrompt") then
                    add(lines, "  ActionText=" .. obj.ActionText .. " | ObjectText=" .. obj.ObjectText
                        .. " | Enabled=" .. tostring(obj.Enabled) .. " | HoldDuration=" .. tostring(obj.HoldDuration))
                end
            end
        end
    end
    add(lines, "Total=" .. count .. " | Listed=" .. math.min(count, 180))
end

local function scan()
    local lines = {}
    add(lines, "ROJEK SIMULATOR TARGETED DIAGNOSTIC | v2.1.0")
    add(lines, "UTC=" .. os.date("!%Y-%m-%d %H:%M:%S"))
    add(lines, "PlaceId=" .. game.PlaceId .. " | GameId=" .. game.GameId .. " | JobId=" .. game.JobId)
    add(lines, "Player=" .. LocalPlayer.Name .. " | UserId=" .. LocalPlayer.UserId)
    add(lines, "READ ONLY: no remotes invoked, no input simulation, no value edits, no movement.")

    local character = LocalPlayer.Character
    if character then
        local hum = character:FindFirstChildOfClass("Humanoid")
        local root = character:FindFirstChild("HumanoidRootPart")
        if hum then
            add(lines, "Character Health=" .. hum.Health .. "/" .. hum.MaxHealth
                .. " | Sit=" .. tostring(hum.Sit) .. " | WalkSpeed=" .. hum.WalkSpeed)
        end
        if root then add(lines, "Character Position=" .. stringify(root.Position)) end
    else
        add(lines, "Character=NOT SPAWNED")
    end

    -- Put source extraction first: the previous inventory-first order consumed the 95 KB cap before module source was reached.\n    scanModules(lines)\n\n    scanValues(lines, LocalPlayer:FindFirstChild("leaderstats"), "LEADERSTATS", 40)\n    scanValues(lines, LocalPlayer, "PLAYER REPLICATED VALUES", 80)\n    scanValues(lines, ReplicatedStorage, "REPLICATED STORAGE VALUES", 60)\n    scanRemotes(lines)\n    scanWorld(lines)

    add(lines, "")
    add(lines, "[IMPORTANT LIMITS]")
    add(lines, "Client source is available only if the executor's decompile(ModuleScript) works.")
    add(lines, "Server-only code and authoritative validation cannot be inspected from the client.")
    add(lines, "This report does not hook, intercept, invoke, or replay any remote.")
    add(lines, "If source extraction is unavailable, report will still include live object paths and values.")
    return table.concat(lines, "\n")
end

local function destroyOldPanel()
    local parents = {
        safe(function() return gethui() end, nil),
        safe(function() return game:GetService("CoreGui") end, nil),
        safe(function() return LocalPlayer:FindFirstChildOfClass("PlayerGui") end, nil)
    }
    for _, parent in ipairs(parents) do
        if parent then
            local old = parent:FindFirstChild(GUI_NAME)
            if old then safe(function() old:Destroy() end) end
        end
    end
end

local function showPanel(message)
    local parent = safe(function() return gethui() end, nil)
        or safe(function() return game:GetService("CoreGui") end, nil)
        or LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not parent then return end

    local gui = Instance.new("ScreenGui")
    gui.Name = GUI_NAME
    gui.ResetOnSpawn = false
    gui.Parent = parent

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(370, 205)
    frame.Position = UDim2.new(0.5, -185, 0.5, -102)
    frame.BackgroundColor3 = Color3.fromRGB(24, 26, 32)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 9)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -52, 0, 32)
    title.Position = UDim2.fromOffset(12, 7)
    title.BackgroundTransparency = 1
    title.Text = "ROJEK DIAGNOSTIC v2.1"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local function button(name, text, x, width, color)
        local b = Instance.new("TextButton")
        b.Name = name
        b.Size = UDim2.fromOffset(width, 34)
        b.Position = UDim2.fromOffset(x, 49)
        b.BackgroundColor3 = color
        b.Text = text
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.Parent = frame
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        return b
    end

    local close = button("Close", "X", 328, 30, Color3.fromRGB(150, 55, 55))
    local scanButton = button("Scan", "SCAN ULANG", 12, 105, Color3.fromRGB(48, 100, 170))
    local copyButton = button("Copy", "COPY REPORT", 126, 120, Color3.fromRGB(45, 125, 80))

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -24, 0, 100)
    status.Position = UDim2.fromOffset(12, 94)
    status.BackgroundTransparency = 1
    status.Text = message or ("Scan selesai: " .. #lastReport .. " karakter. Tekan COPY REPORT.")
    status.TextColor3 = Color3.fromRGB(225, 225, 230)
    status.Font = Enum.Font.Gotham
    status.TextSize = 11
    status.TextWrapped = true
    status.TextYAlignment = Enum.TextYAlignment.Top
    status.Parent = frame

    scanButton.MouseButton1Click:Connect(function()
        status.Text = "Memindai module dan struktur game..."
        local ok, result = pcall(scan)
        if ok then
            lastReport = result
            status.Text = "Selesai: " .. #lastReport .. " karakter. Tekan COPY REPORT."
        else
            lastReport = "SCAN ERROR: " .. tostring(result)
            status.Text = lastReport
        end
    end)

    copyButton.MouseButton1Click:Connect(function()
        if lastReport == "" then status.Text = "Belum ada report."; return end
        local ok = safe(function()
            if type(setclipboard) ~= "function" then error("setclipboard unavailable") end
            setclipboard(lastReport)
            return true
        end, false)
        if ok then
            status.Text = "Report disalin. Kirim seluruh teks hasil clipboard ke chat."
            return
        end
        local box = frame:FindFirstChild("ReportFallback")
        if not box then
            box = Instance.new("TextBox")
            box.Name = "ReportFallback"
            box.Size = UDim2.new(1, -24, 0, 270)
            box.Position = UDim2.fromOffset(12, 202)
            box.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
            box.TextColor3 = Color3.new(1, 1, 1)
            box.Font = Enum.Font.Code
            box.TextSize = 10
            box.TextXAlignment = Enum.TextXAlignment.Left
            box.TextYAlignment = Enum.TextYAlignment.Top
            box.TextWrapped = false
            box.MultiLine = true
            box.ClearTextOnFocus = false
            box.Parent = frame
        end
        box.Text = lastReport
        status.Text = "Clipboard tidak tersedia; report tampil di kotak teks."
    end)

    close.MouseButton1Click:Connect(function() gui:Destroy() end)
end

destroyOldPanel()
local ok, result = pcall(scan)
if ok then
    lastReport = result
    local copied = safe(function()
        if type(setclipboard) ~= "function" then error("setclipboard unavailable") end
        setclipboard(lastReport)
        return true
    end, false)
    -- Always show the panel so the user can see the scan status and explicitly copy the current report.
    showPanel(copied and ("Scan v2.1 selesai: " .. #lastReport .. " karakter. Clipboard terisi; tekan COPY REPORT bila perlu.") or
        ("Scan v2.1 selesai: " .. #lastReport .. " karakter. Clipboard otomatis gagal; tekan COPY REPORT." ))
else
    lastReport = "DIAGNOSTIC SCAN FAILED: " .. tostring(result)
    showPanel(lastReport)
end
