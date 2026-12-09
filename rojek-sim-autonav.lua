-- ROJEK SIMULATOR | ONYX AUTO NAV
-- Standalone Onyx-styled UI. Does not require the main Onyx Hub.
-- Uses the game's accepted order and road waypoints; never accepts/rejects orders.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerScripts = LocalPlayer:WaitForChild("PlayerScripts", 15)
if not PlayerScripts then error("ROJEK AUTO NAV: PlayerScripts tidak ditemukan", 0) end

local RojekClient = PlayerScripts:WaitForChild("RojekClient", 15)
if not RojekClient then error("ROJEK AUTO NAV: RojekClient tidak ditemukan", 0) end

local function loadModule(name)
    local module = RojekClient:WaitForChild(name, 10)
    if not module or not module:IsA("ModuleScript") then
        error("ROJEK AUTO NAV: ModuleScript " .. name .. " tidak ditemukan", 0)
    end
    local ok, result = pcall(require, module)
    if not ok then error("ROJEK AUTO NAV: gagal require " .. name .. ": " .. tostring(result), 0) end
    return result
end

local AppController = loadModule("AppController")
local NavigationController = loadModule("NavigationController")
local VehicleInputController = loadModule("VehicleInputController")

local GUI_NAME = "OnyxRojekAutoNav"
local BIND_NAME = "OnyxRojekAutoNavDrive"
local previous = nil
pcall(function()
    local root = type(gethui) == "function" and gethui() or LocalPlayer:WaitForChild("PlayerGui")
    previous = root:FindFirstChild(GUI_NAME)
    if previous then previous:Destroy() end
end)

local enabled = false
local alive = true
local maxSpeed = 48
local routeKey = nil
local progressIndex = 1
local lastRootPosition = nil
local lastSpeedSampleAt = nil
local measuredSpeed = 0
local renderBound = false
pcall(function() RunService:UnbindFromRenderStep(BIND_NAME) end)

local function setInputs(throttle, steer, brake)
    VehicleInputController.TouchThrottle = throttle
    VehicleInputController.TouchSteer = steer
    VehicleInputController.KeyBrake = brake
end

local function stopDrive()
    setInputs(0, 0, true)
end

local function getVehicle()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local seat = humanoid and humanoid.SeatPart
    local model = seat and seat.Parent
    if model and model:IsA("Model") and model.PrimaryPart
        and model:GetAttribute("EffectiveSpeed") ~= nil then
        return model, model.PrimaryPart
    end
    return nil, nil
end

local function activeTarget(order, state)
    if not order then return nil, "TIDAK ADA ORDER", nil end
    if state == "ToPickup" then
        return order.PickupPosition, "MENUJU JEMPUT", "pickup"
    elseif state == "ToDropoff" then
        return order.DropoffPosition, "MENUJU TUJUAN", "dropoff"
    elseif state == "AtPickup" or state == "PickupProcessing" then
        return nil, "MENUNGGU PESANAN", "hold"
    elseif state == "AtDropoff" then
        return nil, "MENYELESAIKAN ORDER", "hold"
    end
    return nil, "STATE: " .. tostring(state), nil
end

local function flat(v)
    return Vector3.new(v.X, 0, v.Z)
end

local function routeSnapshot(target, order)
    local source = NavigationController.ActiveWaypoints
    if type(source) ~= "table" or #source < 2 then return nil end
    local points = {}
    for _, point in ipairs(source) do
        if typeof(point) == "Vector3" then
            points[#points + 1] = flat(point)
        end
    end
    if #points < 2 then return nil end
    if target and (points[#points] - flat(target)).Magnitude > 5 then
        points[#points + 1] = flat(target)
    end
    local keyParts = {tostring(order and order.OrderId), tostring(#points)}
    for _, point in ipairs(points) do
        keyParts[#keyParts + 1] = tostring(point)
    end
    local key = table.concat(keyParts, "|")
    if key ~= routeKey then
        routeKey = key
        progressIndex = 1
    end
    return points
end

local function pointAlong(points, segmentIndex, startPoint, distance)
    local current = startPoint
    local index = segmentIndex
    while index < #points do
        local nextPoint = points[index + 1]
        local delta = nextPoint - current
        local length = delta.Magnitude
        if length > 0.01 then
            if distance <= length then
                return current + delta.Unit * distance, delta.Unit
            end
            distance = distance - length
        end
        current = nextPoint
        index = index + 1
    end
    local finalDelta = points[#points] - points[math.max(1, #points - 1)]
    return points[#points], finalDelta.Magnitude > 0.01 and finalDelta.Unit or Vector3.new(0, 0, 1)
end

local function findProgress(points, position)
    local bestDistance = math.huge
    local bestIndex = progressIndex
    local bestPoint = points[math.clamp(progressIndex, 1, #points)]
    local first = math.max(1, progressIndex - 1)
    local last = math.min(#points - 1, progressIndex + 7)
    for i = first, last do
        local a, b = points[i], points[i + 1]
        local delta = b - a
        local length2 = delta:Dot(delta)
        if length2 > 0.01 then
            local t = math.clamp((position - a):Dot(delta) / length2, 0, 1)
            local projected = a + delta * t
            local distance = (position - projected).Magnitude
            if distance < bestDistance then
                bestDistance = distance
                bestIndex = i
                bestPoint = projected
            end
        end
    end
    progressIndex = math.max(progressIndex, bestIndex)
    return progressIndex, bestPoint, bestDistance
end

local function driveStep()
    if not enabled or not alive then
        return "NONAKTIF"
    end

    -- The stock controller is disabled while this controller owns the inputs.
    if LocalPlayer:GetAttribute("AutoDrive") ~= false then
        LocalPlayer:SetAttribute("AutoDrive", false)
    end

    local order = AppController.CurrentOrder
    local state = AppController.JobState
    local target, label, mode = activeTarget(order, state)
    if mode == "hold" then
        stopDrive()
        return label
    end
    if not target or typeof(target) ~= "Vector3" then
        setInputs(0, 0, false)
        return label
    end

    local vehicle, root = getVehicle()
    if not vehicle then
        setInputs(0, 0, false)
        return "NAIK MOTOR TERLEBIH DAHULU"
    end

    local points = routeSnapshot(target, order)
    if not points then
        stopDrive()
        return "MENUNGGU RUTE JALAN"
    end

    local position = flat(root.Position)
    local destinationDistance = (flat(target) - position).Magnitude
    if destinationDistance <= 5 then
        stopDrive()
        return "TIBA DI TITIK"
    end

    local index, projected, crossTrack = findProgress(points, position)
    -- Chassis pada kendaraan game ini dapat Anchored; AssemblyLinearVelocity
    -- tidak selalu mencerminkan gerak. Ukur perpindahan PrimaryPart langsung.
    local now = os.clock()
    if lastRootPosition and lastSpeedSampleAt and now > lastSpeedSampleAt then
        local deltaTime = now - lastSpeedSampleAt
        local instantaneous = (position - lastRootPosition).Magnitude / deltaTime
        measuredSpeed = measuredSpeed + (instantaneous - measuredSpeed) * math.clamp(deltaTime * 5, 0, 1)
    else
        measuredSpeed = 0
    end
    lastRootPosition = position
    lastSpeedSampleAt = now
    local speed = measuredSpeed
    local lookAhead = math.clamp(8 + speed * 0.55, 9, 20)
    local aimPoint, pathDirection = pointAlong(points, index, projected, lookAhead)

    local forward = flat(root.CFrame.LookVector)
    if forward.Magnitude < 0.01 then
        stopDrive()
        return "ARAH MOTOR TIDAK TERBACA"
    end
    forward = forward.Unit

    local toAim = aimPoint - position
    if toAim.Magnitude < 0.5 then toAim = pathDirection end
    local desired = toAim.Unit
    local cross = forward.X * desired.Z - forward.Z * desired.X
    local dot = math.clamp(forward:Dot(desired), -1, 1)
    local headingError = math.atan2(cross, dot)

    -- Progressive steering with a small cross-track correction; clamp to avoid snap turns.
    local crossTrackCorrection = math.clamp(crossTrack * 0.025, 0, 0.35)
    local steer = math.clamp(headingError * 1.45, -1, 1)
    if crossTrack > 3 then
        steer = math.clamp(steer + math.sign(cross) * crossTrackCorrection, -1, 1)
    end

    -- Reduce speed for corners and the final approach.
    local cornerFactor = math.clamp(1 - math.abs(headingError) * 0.42, 0.48, 1)
    local approachFactor = math.clamp(destinationDistance / 24, 0.35, 1)
    local targetSpeed = math.min(maxSpeed, tonumber(vehicle:GetAttribute("EffectiveSpeed")) or maxSpeed)
        * math.min(cornerFactor, approachFactor)

    -- Stop if the route is obstructed; do not blindly accelerate into traffic.
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local exclusions = {vehicle}
    if LocalPlayer.Character then exclusions[#exclusions + 1] = LocalPlayer.Character end
    params.FilterDescendantsInstances = exclusions
    local obstruction = workspace:Raycast(root.Position + Vector3.new(0, 2, 0),
        forward * math.clamp(speed * 0.65 + 8, 10, 24), params)
    if obstruction and obstruction.Normal.Y < 0.65 then
        local distance = (obstruction.Position - root.Position).Magnitude
        if distance < 9 then
            stopDrive()
            return "TERHALANG - MENUNGGU"
        end
        targetSpeed = math.min(targetSpeed, math.max(5, distance * 1.2))
    end

    if speed > targetSpeed + 3 then
        setInputs(0, steer, true)
    else
        local throttle = math.clamp((targetSpeed - speed + 4) / math.max(maxSpeed, 10), 0.12, 1)
        setInputs(throttle, math.abs(steer) < 0.035 and 0 or steer, false)
    end

    return string.format("%s | %.0f/%.0f | belok %.0f°", label, speed, targetSpeed,
        math.deg(headingError))
end

-- Standalone Onyx-styled window.
local guiRoot
if type(gethui) == "function" then
    local ok, hidden = pcall(gethui)
    if ok and hidden then guiRoot = hidden end
end
guiRoot = guiRoot or LocalPlayer:WaitForChild("PlayerGui")

local screen = Instance.new("ScreenGui")
screen.Name = GUI_NAME
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.DisplayOrder = 100000
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.Parent = guiRoot

local panel = Instance.new("Frame")
panel.Name = "Main"
panel.Size = UDim2.fromOffset(292, 188)
panel.Position = UDim2.new(0.5, -146, 0.68, -94)
panel.BackgroundColor3 = Color3.fromRGB(10, 17, 28)
panel.BorderSizePixel = 0
panel.Parent = screen
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
local outline = Instance.new("UIStroke", panel)
outline.Color = Color3.fromRGB(28, 190, 165)
outline.Thickness = 1.4

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 38)
header.BackgroundColor3 = Color3.fromRGB(15, 39, 48)
header.BorderSizePixel = 0
header.Parent = panel
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Position = UDim2.fromOffset(13, 0)
title.Size = UDim2.new(1, -58, 1, 0)
title.Font = Enum.Font.GothamBlack
title.Text = "ONYX  /  ROJEK AUTO NAV"
title.TextColor3 = Color3.fromRGB(104, 235, 205)
title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(28, 26)
close.Position = UDim2.new(1, -34, 0, 6)
close.BackgroundColor3 = Color3.fromRGB(120, 43, 55)
close.Text = "×"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 18
close.Font = Enum.Font.GothamBold
close.Parent = header
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 7)

local status = Instance.new("TextLabel")
status.BackgroundColor3 = Color3.fromRGB(17, 28, 42)
status.Position = UDim2.fromOffset(12, 49)
status.Size = UDim2.new(1, -24, 0, 40)
status.Font = Enum.Font.Gotham
status.Text = "STATUS: MATIKAN"
status.TextColor3 = Color3.fromRGB(205, 215, 225)
status.TextSize = 11
status.TextWrapped = true
status.Parent = panel
Instance.new("UICorner", status).CornerRadius = UDim.new(0, 7)

local toggle = Instance.new("TextButton")
toggle.Position = UDim2.fromOffset(12, 98)
toggle.Size = UDim2.new(1, -24, 0, 36)
toggle.BackgroundColor3 = Color3.fromRGB(22, 54, 63)
toggle.Text = "AUTO NAV  :  OFF"
toggle.TextColor3 = Color3.fromRGB(105, 235, 205)
toggle.TextSize = 12
toggle.Font = Enum.Font.GothamBold
toggle.Parent = panel
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 8)
local toggleStroke = Instance.new("UIStroke", toggle)
toggleStroke.Color = Color3.fromRGB(35, 120, 110)

local speedLabel = Instance.new("TextLabel")
speedLabel.BackgroundTransparency = 1
speedLabel.Position = UDim2.fromOffset(12, 145)
speedLabel.Size = UDim2.fromOffset(105, 26)
speedLabel.Font = Enum.Font.GothamBold
speedLabel.Text = "BATAS: 22"
speedLabel.TextColor3 = Color3.fromRGB(220, 230, 240)
speedLabel.TextSize = 11
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = panel

local slower = Instance.new("TextButton")
slower.Position = UDim2.new(1, -94, 0, 145)
slower.Size = UDim2.fromOffset(36, 26)
slower.Text = "−"
slower.Font = Enum.Font.GothamBold
slower.TextSize = 16
slower.TextColor3 = Color3.new(1, 1, 1)
slower.BackgroundColor3 = Color3.fromRGB(32, 48, 64)
slower.Parent = panel
Instance.new("UICorner", slower).CornerRadius = UDim.new(0, 6)

local faster = Instance.new("TextButton")
faster.Position = UDim2.new(1, -52, 0, 145)
faster.Size = UDim2.fromOffset(40, 26)
faster.Text = "+"
faster.Font = Enum.Font.GothamBold
faster.TextSize = 16
faster.TextColor3 = Color3.new(1, 1, 1)
faster.BackgroundColor3 = Color3.fromRGB(32, 48, 64)
faster.Parent = panel
Instance.new("UICorner", faster).CornerRadius = UDim.new(0, 6)

local function refreshSpeed()
    speedLabel.Text = "BATAS: " .. tostring(maxSpeed)
end

toggle.Activated:Connect(function()
    enabled = not enabled
    if enabled then
        LocalPlayer:SetAttribute("AutoDrive", false)
        routeKey = nil
        progressIndex = 1
        lastRootPosition = nil
        lastSpeedSampleAt = nil
        measuredSpeed = 0
        toggle.Text = "AUTO NAV  :  ON"
        toggle.BackgroundColor3 = Color3.fromRGB(22, 105, 78)
    else
        toggle.Text = "AUTO NAV  :  OFF"
        toggle.BackgroundColor3 = Color3.fromRGB(22, 54, 63)
        setInputs(0, 0, false)
    end
end)

slower.Activated:Connect(function()
    maxSpeed = math.max(10, maxSpeed - 2)
    refreshSpeed()
end)
faster.Activated:Connect(function()
    maxSpeed = math.min(60, maxSpeed + 2)
    refreshSpeed()
end)

-- Drag window from its header.
local dragging, dragInput, dragStart, startPosition
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)

local function cleanup()
    if not alive then return end
    alive = false
    enabled = false
    if renderBound then
        RunService:UnbindFromRenderStep(BIND_NAME)
        renderBound = false
    end
    LocalPlayer:SetAttribute("AutoDrive", false)
    setInputs(0, 0, false)
    if screen and screen.Parent then screen:Destroy() end
end

close.Activated:Connect(cleanup)
RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Input.Value + 2, function()
    if not alive then return end
    if enabled then
        local ok, result = pcall(driveStep)
        if ok then
            lastStatus = result
            status.Text = "STATUS: " .. result
            status.TextColor3 = result:find("TERHALANG", 1, true)
                and Color3.fromRGB(245, 190, 100)
                or Color3.fromRGB(190, 225, 215)
        else
            stopDrive()
            status.Text = "ERROR: " .. tostring(result)
            status.TextColor3 = Color3.fromRGB(255, 125, 125)
        end
    else
        status.Text = "STATUS: MATIKAN"
        status.TextColor3 = Color3.fromRGB(205, 215, 225)
    end
end)
renderBound = true

refreshSpeed()
status.Text = "STATUS: SIAP - TERIMA ORDER SECARA MANUAL"
