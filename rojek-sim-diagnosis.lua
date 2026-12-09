-- ROJEK SIMULATOR - DEEP TARGETED DIAGNOSTIC
-- Version: 5.3.0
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
    VehicleInputController = true,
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
    VehicleInputController = true,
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


local function scanClientBootstrap(lines, state)
    add(lines, state, "")
    add(lines, state, "[CLIENT BOOTSTRAP / AUTODRIVE INITIALIZATION]")
    local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
    local root = playerScripts and playerScripts:FindFirstChild("RojekClient")
    add(lines, state, "PlayerScripts.RojekClient=" .. (root and pathOf(root) or "not found"))
    if not playerScripts then return end

    local candidates = {}
    for _, obj in ipairs(playerScripts:GetDescendants()) do
        if obj:IsA("LocalScript") or obj:IsA("ModuleScript") then
            candidates[#candidates + 1] = obj
        end
    end
    table.sort(candidates, function(a, b) return pathOf(a) < pathOf(b) end)
    add(lines, state, "Client script candidates=" .. #candidates)

    local matched, emitted = 0, 0
    for _, scriptObject in ipairs(candidates) do
        local source, err = decompileModule(scriptObject)
        if source then
            local lower = source:lower()
            local hasAutoDrive = lower:find("autodrivecontroller", 1, true)
                or lower:find('"autodrive"', 1, true)
                or lower:find("'autodrive'", 1, true)
                or lower:find("autodrive", 1, true)
            if hasAutoDrive then
                matched = matched + 1
                add(lines, state, "")
                add(lines, state, "### CLIENT SCRIPT | " .. scriptObject.ClassName .. " | " .. pathOf(scriptObject))
                add(lines, state, "SourceLength=" .. #source)
                local sourceLines = {}
                for line in (source .. "\n"):gmatch("(.-)\n") do
                    sourceLines[#sourceLines + 1] = line
                end
                local selected, used = {}, {}
                for i, line in ipairs(sourceLines) do
                    local low = line:lower()
                    if low:find("autodrive", 1, true)
                        or low:find("require", 1, true) and low:find("controller", 1, true)
                        or low:find(":init", 1, true)
                        or low:find(".init", 1, true) then
                        for j = math.max(1, i - 9), math.min(#sourceLines, i + 14) do
                            if not used[j] then used[j] = true; selected[#selected + 1] = j end
                        end
                    end
                end
                table.sort(selected)
                local prev = 0
                for _, n in ipairs(selected) do
                    if n > prev + 1 then add(lines, state, "...") end
                    if not add(lines, state, string.format("%04d | %s", n, sourceLines[n])) then break end
                    prev = n
                end
                emitted = emitted + 1
                if emitted >= 10 or state.truncated then break end
            end
        elseif scriptObject:IsA("LocalScript") then
            add(lines, state, "DECOMPILE ERROR | " .. pathOf(scriptObject) .. " | " .. tostring(err))
        end
    end
    add(lines, state, "Scripts containing AutoDrive references=" .. matched)
    add(lines, state, "AutoDrive initialization scan complete. No attributes changed and no controller invoked.")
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

local function scanLiveInputController(lines, state)
    add(lines, state, "")
    add(lines, state, "[LIVE VEHICLE INPUT CONTROLLER - READ ONLY]")
    local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
    local client = playerScripts and playerScripts:FindFirstChild("RojekClient")
    local module = client and client:FindFirstChild("VehicleInputController")
    if not module or not module:IsA("ModuleScript") then
        add(lines, state, "VehicleInputController ModuleScript not found.")
        return
    end
    local ok, controller = pcall(require, module)
    if not ok or type(controller) ~= "table" then
        add(lines, state, "require failed: " .. tostring(controller))
        return
    end
    local keys = {}
    for key in pairs(controller) do keys[#keys + 1] = tostring(key) end
    table.sort(keys)
    add(lines, state, "EXPORTED_KEYS=" .. table.concat(keys, ", "))
    local function snapshot(label)
        local fields = {"TouchThrottle", "TouchSteer", "KeyBrake", "Throttle", "Steer", "Brake", "CurrentSpeed"}
        local values = {}
        for _, key in ipairs(fields) do
            local value = controller[key]
            if value ~= nil then values[#values + 1] = key .. "=" .. stringify(value) end
        end
        add(lines, state, label .. " | " .. (#values > 0 and table.concat(values, " | ") or "No public input fields"))
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local seat = humanoid and humanoid.SeatPart
        local vehicle = seat and seat.Parent
        if vehicle and vehicle:IsA("Model") then
            local root = vehicle.PrimaryPart
            add(lines, state, label .. " | AutoDrive=" .. tostring(LocalPlayer:GetAttribute("AutoDrive"))
                .. " | EffectiveSpeed=" .. tostring(vehicle:GetAttribute("EffectiveSpeed"))
                .. " | EffectiveAcceleration=" .. tostring(vehicle:GetAttribute("EffectiveAcceleration"))
                .. " | CurrentSpeed=" .. tostring(vehicle:GetAttribute("CurrentSpeed"))
                .. " | ChassisPos=" .. (root and stringify(root.Position) or "nil"))
        end
    end
    snapshot("INPUT_SAMPLE_0")
    for i = 1, 8 do
        task.wait(0.25)
        snapshot("INPUT_SAMPLE_" .. i)
        if state.truncated then break end
    end
end

local function scanPlayerVehicle(lines, state)
    add(lines, state, "")
    add(lines, state, "[LIVE SEATED VEHICLE STATE - READ ONLY]")
    add(lines, state, "Player AutoDrive attribute=" .. tostring(LocalPlayer:GetAttribute("AutoDrive")))

    local character = LocalPlayer.Character
    if not character then
        add(lines, state, "Character=NOT SPAWNED")
        add(lines, state, "ACTION=Spawn character, sit on your motor, then press SCAN ULANG.")
        return
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if humanoid then
        add(lines, state, "Humanoid Sit=" .. tostring(humanoid.Sit)
            .. " | SeatPart=" .. (humanoid.SeatPart and pathOf(humanoid.SeatPart) or "nil")
            .. " | WalkSpeed=" .. tostring(humanoid.WalkSpeed)
            .. " | Health=" .. tostring(humanoid.Health))
    end
    if root then
        add(lines, state, "CharacterRoot Position=" .. stringify(root.Position)
            .. " | AssemblyLinearVelocity=" .. stringify(root.AssemblyLinearVelocity))
    end

    local seatPart = humanoid and humanoid.SeatPart
    if not seatPart then
        add(lines, state, "SEATED_VEHICLE=NOT FOUND")
        add(lines, state, "ACTION=Sit directly on the Rojek motor seat, keep the motor spawned, then press SCAN ULANG.")
        return
    end

    add(lines, state, "SEAT_PART=" .. pathOf(seatPart) .. " | Class=" .. seatPart.ClassName)
    local vehicleModel = seatPart:FindFirstAncestorOfClass("Model")
    local parent = seatPart.Parent
    if parent and parent:IsA("Model") then
        vehicleModel = parent
    end
    if not vehicleModel then
        add(lines, state, "VEHICLE_MODEL=No Model ancestor found for SeatPart.")
        return
    end

    add(lines, state, "VEHICLE_MODEL=" .. pathOf(vehicleModel)
        .. " | PrimaryPart=" .. (vehicleModel.PrimaryPart and pathOf(vehicleModel.PrimaryPart) or "nil"))
    local function emitAttributes(label, object)
        local attributes = safe(function() return object:GetAttributes() end, {})
        local keys = {}
        for key in pairs(attributes) do keys[#keys + 1] = key end
        table.sort(keys)
        if #keys == 0 then
            add(lines, state, label .. " Attributes=(none)")
        else
            for _, key in ipairs(keys) do
                add(lines, state, label .. " Attribute " .. key .. "=" .. stringify(attributes[key]))
            end
        end
    end

    emitAttributes("PLAYER", LocalPlayer)
    emitAttributes("VEHICLE", vehicleModel)
    emitAttributes("SEAT", seatPart)

    local function emitPart(label, part)
        add(lines, state, label .. " | " .. pathOf(part)
            .. " | Anchored=" .. tostring(part.Anchored)
            .. " | Mass=" .. string.format("%.3f", safe(function() return part.AssemblyMass end, 0))
            .. " | AssemblyLinearVelocity=" .. stringify(part.AssemblyLinearVelocity)
            .. " | AssemblyAngularVelocity=" .. stringify(part.AssemblyAngularVelocity)
            .. " | CanCollide=" .. tostring(part.CanCollide))
    end

    if seatPart:IsA("BasePart") then emitPart("SEAT_PHYSICS", seatPart) end
    if vehicleModel.PrimaryPart then emitPart("PRIMARY_PART_PHYSICS", vehicleModel.PrimaryPart) end

    local partCount, scriptCount, valueCount = 0, 0, 0
    add(lines, state, "[VEHICLE DESCENDANTS - CLASSES, PHYSICS, VALUES]")
    for _, obj in ipairs(vehicleModel:GetDescendants()) do
        if obj:IsA("BasePart") then
            partCount = partCount + 1
            if partCount <= 45 then
                emitPart("PART_" .. partCount, obj)
                emitAttributes("PART_" .. partCount, obj)
            end
        elseif obj:IsA("Constraint") or obj:IsA("BodyMover") or obj:IsA("WeldConstraint")
            or obj:IsA("Motor6D") or obj:IsA("Attachment") then
            add(lines, state, "COMPONENT | " .. obj.ClassName .. " | " .. pathOf(obj))
        elseif obj:IsA("ValueBase") then
            valueCount = valueCount + 1
            if valueCount <= 40 then
                add(lines, state, "VALUE | " .. obj.ClassName .. " | " .. pathOf(obj)
                    .. " | Value=" .. stringify(obj.Value))
            end
        elseif obj:IsA("Script") or obj:IsA("LocalScript") or obj:IsA("ModuleScript") then
            scriptCount = scriptCount + 1
            if scriptCount <= 35 then
                add(lines, state, "SCRIPT_OBJECT | " .. obj.ClassName .. " | " .. pathOf(obj))
            end
        end
        if state.truncated then break end
    end
    add(lines, state, "Vehicle descendant totals: BaseParts=" .. partCount
        .. " | ValueBases=" .. valueCount .. " | ScriptObjects=" .. scriptCount)
    if partCount > 45 then add(lines, state, "NOTE=Only first 45 BaseParts were emitted.") end
    if valueCount > 40 then add(lines, state, "NOTE=Only first 40 ValueBases were emitted.") end
    if scriptCount > 35 then add(lines, state, "NOTE=Only first 35 script objects were emitted.") end

    local runtime = Workspace:FindFirstChild("RojekRuntime")
    local vehicles = runtime and runtime:FindFirstChild("Vehicles")
    add(lines, state, "[RUNTIME CROSS-CHECK]")
    add(lines, state, "RojekRuntime=" .. (runtime and pathOf(runtime) or "not found"))
    add(lines, state, "VehiclesFolder=" .. (vehicles and pathOf(vehicles) or "not found"))
    if vehicles then
        local matching = 0
        for _, obj in ipairs(vehicles:GetChildren()) do
            if obj:IsA("Model") then
                local isSeatAncestor = seatPart:IsDescendantOf(obj)
                local isNamedForPlayer = obj.Name == "Motor_" .. tostring(LocalPlayer.UserId)
                if isSeatAncestor or isNamedForPlayer then
                    matching = matching + 1
                    add(lines, state, "MATCHING_RUNTIME_MODEL=" .. pathOf(obj)
                        .. " | SeatAncestor=" .. tostring(isSeatAncestor)
                        .. " | UserMotorName=" .. tostring(isNamedForPlayer))
                    emitAttributes("RUNTIME_MODEL", obj)
                end
            end
        end
        add(lines, state, "Matching runtime models=" .. matching)
    end
    add(lines, state, "INSTRUCTION=Run one scan while stationary and another while accelerating forward; compare AssemblyLinearVelocity and EffectiveSpeed.")
end

local function scan()
    local lines, state = {}, { size = 0, truncated = false }
    add(lines, state, "ROJEK SIMULATOR DEEP TARGETED DIAGNOSTIC | v5.3.0")
    add(lines, state, "UTC=" .. os.date("!%Y-%m-%d %H:%M:%S"))
    add(lines, state, "PlaceId=" .. game.PlaceId .. " | GameId=" .. game.GameId .. " | JobId=" .. game.JobId)
    add(lines, state, "Player=" .. LocalPlayer.Name .. " | UserId=" .. LocalPlayer.UserId)
    add(lines, state, "READ ONLY: no remotes invoked, no input simulation, no value edits, no movement.")
    -- Isolate scan stages so one collector error is preserved in the report.
    local function runStage(name, callback)
        local ok, err = pcall(callback, lines, state)
        if not ok then
            add(lines, state, "")
            add(lines, state, "[SCAN STAGE ERROR] " .. name)
            add(lines, state, tostring(err))
        end
    end

    -- Bootstrap must run first so verbose vehicle/module output cannot crowd it out.
    runStage("CLIENT BOOTSTRAP", scanClientBootstrap)
    runStage("LIVE INPUT CONTROLLER", scanLiveInputController)
    runStage("LIVE VEHICLE", scanPlayerVehicle)
    runStage("REMOTE INVENTORY", scanRemoteInventory)
    runStage("MODULE SOURCE", scanModules)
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
    title.Text = "ROJEK DIAGNOSTIC v5.3"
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
    showPanel(copied and ("Scan v5.3 selesai: " .. #lastReport .. " karakter. Clipboard terisi; tekan COPY REPORT bila perlu.")
        or ("Scan v5.2 selesai: " .. #lastReport .. " karakter. Tekan COPY REPORT untuk menyalin."))
else
    lastReport = "DIAGNOSTIC SCAN FAILED: " .. tostring(result)
    showPanel(lastReport)
end
