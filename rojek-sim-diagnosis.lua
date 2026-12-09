-- ROJEK SIMULATOR - DEEP TARGETED DIAGNOSTIC
-- Version: 3.0.0
-- Replaces the previous diagnostic; safe to rerun (old panel is removed).
-- READ ONLY: never invokes remotes, simulates input, edits values, or moves the player.
-- Captures complete source for compact order/drive controllers and focused call-site excerpts
-- across client modules, including the code that owns InvokeAction and AutoDrive.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local GUI_NAME = "RojekSimulatorDiagnostic"
local MAX_REPORT = 180000
local MAX_FULL_SOURCE = 16000
local MAX_CONTEXT_LINES = 7
local lastReport = ""

local function safe(fn, fallback)
    local ok, result = pcall(fn)
    if ok then return result end
    return fallback
end

local function pathOf(object)
    return safe(function() return object:GetFullName() end, object.Name)
end

local function add(lines, state, value)
    local line = tostring(value)
    local extra = #line + 1
    if state.size + extra <= MAX_REPORT - 1200 then
        lines[#lines + 1] = line
        state.size = state.size + extra
        return true
    end
    state.truncated = true
    return false
end

local function stringify(value)
    local kind = typeof(value)
    if kind == "Instance" then return pathOf(value) end
    if kind == "string" then return string.format("%q", value:sub(1, 180)) end
    if kind == "Vector3" then return string.format("(%.2f, %.2f, %.2f)", value.X, value.Y, value.Z) end
    if kind == "CFrame" then return tostring(value.Position) end
    return tostring(value)
end

local function getModuleRoots()
    local roots = {}
    local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
    if playerScripts then table.insert(roots, playerScripts) end
    local rojek = ReplicatedStorage:FindFirstChild("Rojek")
    if rojek then table.insert(roots, rojek) end
    return roots
end

local function collectModules()
    local modules, seen = {}, {}
    for _, root in ipairs(getModuleRoots()) do
        for _, obj in ipairs(safe(function() return root:GetDescendants() end, {})) do
            if obj:IsA("ModuleScript") then
                local path = pathOf(obj)
                if not seen[path] then
                    seen[path] = true
                    modules[#modules + 1] = obj
                end
            end
        end
    end
    table.sort(modules, function(a, b) return pathOf(a) < pathOf(b) end)
    return modules
end

local FULL_SOURCE_NAMES = {
    AutoDriveController = true,
    MotorArrivalController = true,
    NavigationController = true,
    OrderStatusController = true,
    OrderWaitController = true,
    CustomerChatController = true,
    CustomerToastController = true,
    HolderPhoneView = true
}

local PRIORITY_NAMES = {
    AutoDriveController = true,
    MotorArrivalController = true,
    NavigationController = true,
    OfferPopupController = true,
    OrderStatusController = true,
    OrderWaitController = true,
    CustomerChatController = true,
    CustomerToastController = true,
    HolderPhoneView = true,
    HudController = true,
    PanelsController = true,
    OrderDuoController = true
}

local function isRelevantLine(line)
    local lower = line:lower()
    local needles = {
        "invokeserver", "fireserver", "invokeaction", "onclientevent", "onclientinvoke",
        "autodrive", "setattribute", "getattribute", "acceptoffer", "declineoffer",
        "pickup", "dropoff", "handover", "complete", "arrived", "startdriving",
        "availability", "jobstate", "currentorder", "playeraction", "motorarrival",
        "proximityprompt", "triggered", "fireproximityprompt", "touchinterest",
        "vehicle", "throttle", "steer", "brake"
    }
    for _, needle in ipairs(needles) do
        if lower:find(needle, 1, true) then return true end
    end
    return false
end

local function decompileModule(module)
    if type(decompile) ~= "function" then
        return nil, "decompile(ModuleScript) is unavailable in this executor."
    end
    local ok, source = pcall(decompile, module)
    if not ok then return nil, "DECOMPILE FAILED: " .. tostring(source) end
    if type(source) ~= "string" or source == "" then
        return nil, "DECOMPILE returned empty/non-string source."
    end
    return source
end

local function emitFullSource(lines, state, module, source)
    add(lines, state, "SOURCE_MODE=FULL | DecompiledLength=" .. #source)
    if #source > MAX_FULL_SOURCE then
        add(lines, state, "Full source exceeds per-module limit; focused excerpts follow.")
        return false
    end
    add(lines, state, "----- BEGIN FULL SOURCE -----")
    local lineNo = 0
    for line in (source .. "\n"):gmatch("(.-)\n") do
        lineNo = lineNo + 1
        if not add(lines, state, string.format("%04d | %s", lineNo, line)) then
            add(lines, state, "SOURCE TRUNCATED BY GLOBAL REPORT LIMIT.")
            return true
        end
    end
    add(lines, state, "----- END FULL SOURCE -----")
    return true
end

local function emitRelevantExcerpts(lines, state, source)
    local sourceLines = {}
    for line in (source .. "\n"):gmatch("(.-)\n") do
        sourceLines[#sourceLines + 1] = line
    end

    local selected, used = {}, {}
    for i, line in ipairs(sourceLines) do
        if isRelevantLine(line) then
            local first = math.max(1, i - MAX_CONTEXT_LINES)
            local last = math.min(#sourceLines, i + MAX_CONTEXT_LINES)
            for j = first, last do
                if not used[j] then
                    used[j] = true
                    selected[#selected + 1] = j
                end
            end
        end
    end

    add(lines, state, "SOURCE_MODE=FOCUSED_EXCERPTS | DecompiledLength=" .. #source)
    if #selected == 0 then
        add(lines, state, "No matching order/drive/remote call sites in this module.")
        return
    end

    add(lines, state, "----- BEGIN RELEVANT SOURCE EXCERPTS -----")
    local previous = 0
    for _, lineNo in ipairs(selected) do
        if lineNo > previous + 1 then add(lines, state, "...") end
        if not add(lines, state, string.format("%04d | %s", lineNo, sourceLines[lineNo])) then
            break
        end
        previous = lineNo
    end
    add(lines, state, "----- END RELEVANT SOURCE EXCERPTS -----")
end

local function scanModules(lines, state)
    add(lines, state, "")
    add(lines, state, "[TARGETED MODULE SOURCE]")
    add(lines, state, "Source API: " .. (type(decompile) == "function" and "decompile available" or "decompile unavailable"))
    local modules = collectModules()
    local found = {}
    for _, module in ipairs(modules) do
        if PRIORITY_NAMES[module.Name] then
            found[module.Name] = (found[module.Name] or 0) + 1
        end
    end
    add(lines, state, "ModuleScripts found=" .. #modules)
    for name in pairs(PRIORITY_NAMES) do
        add(lines, state, "Target " .. name .. " = " .. tostring(found[name] or 0))
    end

    local processed = {}
    for _, module in ipairs(modules) do
        local name = module.Name
        if PRIORITY_NAMES[name] then
            local path = pathOf(module)
            add(lines, state, "")
            add(lines, state, "### MODULE | " .. path)
            local source, err = decompileModule(module)
            if not source then
                add(lines, state, err)
            else
                local fullAllowed = FULL_SOURCE_NAMES[name] and #source <= MAX_FULL_SOURCE
                if fullAllowed then
                    emitFullSource(lines, state, module, source)
                else
                    emitRelevantExcerpts(lines, state, source)
                end
            end
            processed[path] = true
        end
    end

    add(lines, state, "")
    add(lines, state, "[OTHER MODULES WITH ORDER/DRIVE CALL SITES]")
    local extraCount = 0
    for _, module in ipairs(modules) do
        local path = pathOf(module)
        if not processed[path] then
            local source = decompileModule(module)
            if source then
                local lower = source:lower()
                if lower:find("invokeaction", 1, true)
                    or lower:find("invokeserver", 1, true)
                    or lower:find("fireserver", 1, true)
                    or lower:find("autodrive", 1, true) then
                    extraCount = extraCount + 1
                    add(lines, state, "")
                    add(lines, state, "### MODULE | " .. path)
                    emitRelevantExcerpts(lines, state, source)
                    if extraCount >= 18 or state.truncated then break end
                end
            end
        end
    end
    add(lines, state, "Additional matching modules=" .. extraCount)
end

local function scanRemoteInventory(lines, state)
    add(lines, state, "")
    add(lines, state, "[REMOTE INVENTORY - NAMES ONLY; NO CALLS]")
    local remotes = {}
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            remotes[#remotes + 1] = obj
        end
    end
    table.sort(remotes, function(a, b) return pathOf(a) < pathOf(b) end)
    for _, remote in ipairs(remotes) do
        add(lines, state, remote.ClassName .. " | " .. pathOf(remote))
    end
    add(lines, state, "Total remotes=" .. #remotes)
end

local function scanPlayerVehicle(lines, state)
    add(lines, state, "")
    add(lines, state, "[AUTODRIVE PLAYER/VEHICLE STATE - READ ONLY]")
    add(lines, state, "Player AutoDrive attribute=" .. tostring(LocalPlayer:GetAttribute("AutoDrive")))
    local character = LocalPlayer.Character
    if character then
        add(lines, state, "Character=" .. pathOf(character))
        add(lines, state, "Character AutoDrive attribute=" .. tostring(character:GetAttribute("AutoDrive")))
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = character:FindFirstChild("HumanoidRootPart")
        if humanoid then
            add(lines, state, "Humanoid Sit=" .. tostring(humanoid.Sit)
                .. " WalkSpeed=" .. tostring(humanoid.WalkSpeed)
                .. " Health=" .. tostring(humanoid.Health))
        end
        if root then add(lines, state, "RootPosition=" .. stringify(root.Position)) end
    else
        add(lines, state, "Character=NOT SPAWNED")
    end

    local runtime = Workspace:FindFirstChild("RojekRuntime")
    local vehicles = runtime and runtime:FindFirstChild("Vehicles")
    local motor = vehicles and vehicles:FindFirstChild("Motor_" .. tostring(LocalPlayer.UserId))
    if not motor then
        add(lines, state, "Own motor model not found at RojekRuntime.Vehicles.Motor_<UserId>.")
        return
    end
    add(lines, state, "OwnMotor=" .. pathOf(motor) .. " | Class=" .. motor.ClassName)
    for key, value in pairs(safe(function() return motor:GetAttributes() end, {})) do
        add(lines, state, "Motor Attribute " .. key .. "=" .. stringify(value))
    end
    for _, child in ipairs(motor:GetDescendants()) do
        if child:IsA("VehicleSeat") or child:IsA("Seat") or child:IsA("VehicleController") then
            add(lines, state, "Motor component=" .. child.ClassName .. " | " .. pathOf(child))
            for key, value in pairs(safe(function() return child:GetAttributes() end, {})) do
                add(lines, state, "  Attribute " .. key .. "=" .. stringify(value))
            end
        end
    end
end

local function scan()
    local lines, state = {}, { size = 0, truncated = false }
    add(lines, state, "ROJEK SIMULATOR DEEP TARGETED DIAGNOSTIC | v3.0.0")
    add(lines, state, "UTC=" .. os.date("!%Y-%m-%d %H:%M:%S"))
    add(lines, state, "PlaceId=" .. game.PlaceId .. " | GameId=" .. game.GameId .. " | JobId=" .. game.JobId)
    add(lines, state, "Player=" .. LocalPlayer.Name .. " | UserId=" .. LocalPlayer.UserId)
    add(lines, state, "READ ONLY: no remotes invoked, no input simulation, no value edits, no movement.")
    scanModules(lines, state)
    scanPlayerVehicle(lines, state)
    scanRemoteInventory(lines, state)
    if state.truncated then
        add(lines, state, "")
        add(lines, state, "[REPORT LIMIT]")
        add(lines, state, "Report reached the size limit. Some later module source or inventory may be omitted.")
    end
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
    title.Text = "ROJEK DIAGNOSTIC v3.0"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local function makeButton(name, text, x, width, color)
        local button = Instance.new("TextButton")
        button.Name = name
        button.Size = UDim2.fromOffset(width, 34)
        button.Position = UDim2.fromOffset(x, 49)
        button.BackgroundColor3 = color
        button.Text = text
        button.TextColor3 = Color3.new(1, 1, 1)
        button.Font = Enum.Font.GothamBold
        button.TextSize = 11
        button.Parent = frame
        Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
        return button
    end

    local closeButton = makeButton("Close", "X", 328, 30, Color3.fromRGB(150, 55, 55))
    local scanButton = makeButton("Scan", "SCAN ULANG", 12, 105, Color3.fromRGB(48, 100, 170))
    local copyButton = makeButton("Copy", "COPY REPORT", 126, 120, Color3.fromRGB(45, 125, 80))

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
        status.Text = "Memindai source controller order dan motor..."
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

    closeButton.MouseButton1Click:Connect(function() gui:Destroy() end)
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
    showPanel(copied and ("Scan v3.0 selesai: " .. #lastReport .. " karakter. Clipboard terisi; tekan COPY REPORT bila perlu.")
        or ("Scan v3.0 selesai: " .. #lastReport .. " karakter. Tekan COPY REPORT untuk menyalin."))
else
    lastReport = "DIAGNOSTIC SCAN FAILED: " .. tostring(result)
    showPanel(lastReport)
end
