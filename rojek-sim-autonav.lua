-- ROJEK SIMULATOR | ONYX AUTO NAV
-- Standalone Onyx-styled UI. Does not require the main Onyx Hub.
-- Uses the game's accepted order and road waypoints; never accepts/rejects orders.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

-- Silent anti-AFK: react only to Roblox's idle event; no UI control.
local sharedEnv = type(getgenv) == "function" and getgenv() or _G
local previousAntiAFK = sharedEnv.ONYX_ROJEK_ANTI_AFK
if previousAntiAFK then
    pcall(function() previousAntiAFK:Disconnect() end)
end
local antiAFKConnection
antiAFKConnection = LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end)
end)
sharedEnv.ONYX_ROJEK_ANTI_AFK = antiAFKConnection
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
local HudController = loadModule("HudController")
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
local maxSpeed = 150 -- km/h shown on the vehicle dashboard
local boostedVehicle = nil
local smoothedSteer = 0
local lastSteerAt = nil
local originalVehicleAttributes = nil

local function restoreVehicleBoost()
    if boostedVehicle and boostedVehicle.Parent and originalVehicleAttributes then
        for name, value in pairs(originalVehicleAttributes) do
            pcall(function() boostedVehicle:SetAttribute(name, value) end)
        end
    end
    boostedVehicle = nil
    originalVehicleAttributes = nil
end

local function applyVehicleBoost(vehicle)
    if boostedVehicle ~= vehicle then
        restoreVehicleBoost()
        boostedVehicle = vehicle
        originalVehicleAttributes = {
            EffectiveSpeed = vehicle:GetAttribute("EffectiveSpeed"),
            EffectiveAcceleration = vehicle:GetAttribute("EffectiveAcceleration"),
            EffectiveHandling = vehicle:GetAttribute("EffectiveHandling")
        }
    end
    -- EffectiveSpeed is consumed directly by the game's vehicle controller.
    -- Keep the UI limit in the same native scale; the separate displacement
    -- limiter below enforces the displayed km/h cap.
    vehicle:SetAttribute("EffectiveSpeed", maxSpeed)
    -- The native bike acceleration (9.36 in the captured session) is too weak
    -- for the boosted speed target; raise acceleration while preserving handling.
    vehicle:SetAttribute("EffectiveAcceleration", 45)
end

local routeKey = nil
local progressIndex = 1
local lastRootPosition = nil
local lastSpeedSampleAt = nil
local measuredSpeed = 0
local lowProgressSince = nil
local reverseUntil = 0
local avoidUntil = 0
local avoidSide = 0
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

local function speedLimitedInputs(steer, finalDistance)
    local speedKmh = measuredSpeed * 3.6
    local targetKmh = maxSpeed
    -- Do not crawl toward ordinary intermediate waypoints. Reduce speed only
    -- in the final few metres of the complete route.
    if finalDistance and finalDistance < 7 then
        targetKmh = math.min(targetKmh, math.max(24, finalDistance * 2.2 * 3.6))
    end

    local throttle
    local brake = false
    if speedKmh > targetKmh + 8 then
        throttle = 0
        brake = true
    elseif speedKmh >= targetKmh then
        throttle = 0
    else
        -- Strong launch torque: displacement sampling is noisy at low speed,
        -- so avoid tapering the throttle before the target speed is reached.
        throttle = math.clamp((targetKmh - speedKmh) / 20, 0.65, 1)
    end
    setInputs(throttle, steer, brake)
    return speedKmh
end

local function smoothSteer(target)
    local now = os.clock()
    local dt = lastSteerAt and math.clamp(now - lastSteerAt, 0, 0.1) or 1 / 60
    lastSteerAt = now
    local alpha = 1 - math.exp(-dt * 7)
    smoothedSteer += (target - smoothedSteer) * alpha
    return smoothedSteer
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

local spawnRequestedAt = 0
local lastSeatAttempt = 0

local function findOwnedMotor()
    local runtime = workspace:FindFirstChild("RojekRuntime")
    local vehicles = runtime and runtime:FindFirstChild("Vehicles")
    local model = vehicles and vehicles:FindFirstChild("Motor_" .. tostring(LocalPlayer.UserId))
    if model and model:IsA("Model") and model.PrimaryPart then
        return model
    end
    return nil
end

local function normalizeWaypoints(source)
    if type(source) ~= "table" or #source < 2 then return nil end
    local clean = {}
    for _, point in ipairs(source) do
        if typeof(point) == "Vector3" then
            clean[#clean + 1] = flat(point)
        elseif typeof(point) == "CFrame" then
            clean[#clean + 1] = flat(point.Position)
        elseif type(point) == "table" and typeof(point.Position) == "Vector3" then
            clean[#clean + 1] = flat(point.Position)
        end
    end
    return #clean >= 2 and clean or nil
end

local function getNavigationRoute()
    -- HudController owns the real map/facility and service navigation state.
    -- NavigationController.ActiveWaypoints belongs to the compact order HUD and
    -- can remain populated independently of the user's selected map target.
    local mapTarget, mapWaypoints, serviceTarget, serviceWaypoints
    local okMap, _pickupPosition, _dropoffPosition, target, waypoints = pcall(function()
        return HudController.GetMapNavigation()
    end)
    if okMap then
        mapTarget = target
        mapWaypoints = waypoints
    end
    local okService, target, _serviceKind, waypoints = pcall(function()
        return HudController.GetServiceNavigation()
    end)
    if okService then
        serviceTarget = target
        serviceWaypoints = waypoints
    end

    local targetPosition = typeof(serviceTarget) == "Vector3" and serviceTarget or mapTarget
    local points = normalizeWaypoints(serviceWaypoints) or normalizeWaypoints(mapWaypoints)
    if typeof(targetPosition) ~= "Vector3" or not points then return nil end

    if (points[#points] - flat(targetPosition)).Magnitude > 5 then
        points[#points + 1] = flat(targetPosition)
    end
    local keyParts = {tostring(targetPosition), tostring(#points)}
    for _, point in ipairs(points) do keyParts[#keyParts + 1] = tostring(point) end
    local key = table.concat(keyParts, "|")
    if key ~= routeKey then
        routeKey = key
        progressIndex = 1
    end
    return points
end

local function hasDrivingOrder(order, state)
    if not order then return false end
    return state == "ToPickup" or state == "AtPickup"
        or state == "PickupProcessing" or state == "ToDropoff"
        or state == "AtDropoff"
end

local function autoRideStep()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then return false, "MENUNGGU KARAKTER" end
    if humanoid.SeatPart then return true, "MOTOR TERDETEKSI" end

    local motor = findOwnedMotor()
    if not motor then
        local now = os.clock()
        if now - spawnRequestedAt >= 8 then
            spawnRequestedAt = now
            local ok, err = pcall(function()
                AppController.InvokeAction("SpawnMotor", {})
            end)
            if not ok then return false, "GAGAL SPAWN MOTOR: " .. tostring(err) end
        end
        return false, "MEMANGGIL MOTOR SENDIRI"
    end

    local driverSeat = motor:FindFirstChild("DriverSeat", true)
    if not driverSeat or not (driverSeat:IsA("VehicleSeat") or driverSeat:IsA("Seat")) then
        return false, "MENUNGGU DRIVER SEAT"
    end
    local now = os.clock()
    if now - lastSeatAttempt >= 1 then
        lastSeatAttempt = now
        pcall(function() driverSeat:Sit(humanoid) end)
    end
    return false, "OTOMATIS NAIK MOTOR"
end

local function followMapNavigation(vehicle, root, points)
    local position = flat(root.Position)
    local index, projected, crossTrack = findProgress(points, position)
    local lookAhead = math.clamp(22 + measuredSpeed * 0.42, 22, 42)
    local targetPoint = pointAlong(points, index, projected, lookAhead)
    local direction = flat(targetPoint - position)
    if direction.Magnitude < 0.5 then
        setInputs(0, 0, true)
        return "MENYELESAIKAN NAVIGASI"
    end
    direction = direction.Unit

    local forward = flat(root.CFrame.LookVector)
    if forward.Magnitude < 0.1 then forward = Vector3.new(0, 0, 1) end
    forward = forward.Unit
    local angle = math.atan2(forward.X * direction.Z - forward.Z * direction.X,
        forward.X * direction.X + forward.Z * direction.Z)
    local steer = smoothSteer(math.clamp(angle * 1.45, -0.68, 0.68))

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character, vehicle}
    local castOrigin = root.Position + Vector3.new(0, 2.2, 0)
    -- Ignore distant traffic in the forward scan; begin evasive action only
    -- when an object is within the near-field safety envelope.
    local hit = workspace:Spherecast(castOrigin, 1.8, forward * 10, params)
    if hit and hit.Normal.Y < 0.7 and hit.Distance <= 8 then
        local right = Vector3.new(-forward.Z, 0, forward.X)
        local leftHit = workspace:Spherecast(castOrigin, 1.5, (forward - right * 0.85).Unit * 11, params)
        local rightHit = workspace:Spherecast(castOrigin, 1.5, (forward + right * 0.85).Unit * 11, params)
        if not leftHit or leftHit.Distance > 6 then
            steer = smoothSteer(-0.58)
            speedLimitedInputs(steer)
            return "MENGHINDARI HALANGAN KIRI"
        elseif not rightHit or rightHit.Distance > 6 then
            steer = smoothSteer(0.58)
            speedLimitedInputs(steer)
            return "MENGHINDARI HALANGAN KANAN"
        elseif hit.Distance <= 4.5 then
            setInputs(-0.3, smoothSteer(steer >= 0 and -0.5 or 0.5), false)
            return "MUNDUR - JALUR TERTUTUP"
        else
            speedLimitedInputs(smoothSteer(steer >= 0 and -0.45 or 0.45))
            return "MENGAMBIL JALUR ALTERNATIF"
        end
    end

    local finalDistance = (points[#points] - position).Magnitude
    if math.abs(angle) > 0.65 then
        speedLimitedInputs(steer, finalDistance)
    else
        speedLimitedInputs(steer, finalDistance)
    end
    return string.format("NAVIGASI | %.0f km/h / %.0f | %.0f m",
        measuredSpeed * 3.6, maxSpeed, finalDistance)
end

local function driveStep()
    if not enabled or not alive then return "NONAKTIF" end

    local order = AppController.CurrentOrder
    local state = AppController.JobState
    local orderActive = hasDrivingOrder(order, state)
    local orderTarget = orderActive and activeTarget(order, state) or nil
    local orderRoute = typeof(orderTarget) == "Vector3"
        and routeSnapshot(orderTarget, order) or nil
    local mapRoute = not orderActive and getNavigationRoute() or nil

    if not orderActive and not mapRoute then
        LocalPlayer:SetAttribute("AutoDrive", false)
        setInputs(0, 0, false)
        restoreVehicleBoost()
        routeKey = nil
        lastRootPosition = nil
        lastSpeedSampleAt = nil
        measuredSpeed = 0
        return "MENUNGGU ORDER / NAVIGASI"
    end

    local seated, rideStatus = autoRideStep()
    if not seated then
        LocalPlayer:SetAttribute("AutoDrive", false)
        return rideStatus
    end

    local vehicle, root = getVehicle()
    if not vehicle or not root then
        LocalPlayer:SetAttribute("AutoDrive", false)
        return "MENUNGGU KENDARAAN"
    end
    applyVehicleBoost(vehicle)

    local now = os.clock()
    if lastRootPosition and lastSpeedSampleAt and now > lastSpeedSampleAt then
        measuredSpeed = (root.Position - lastRootPosition).Magnitude / (now - lastSpeedSampleAt)
    end
    lastRootPosition = root.Position
    lastSpeedSampleAt = now

    if orderActive then
        if orderRoute then
            -- Use Onyx waypoint steering for active order legs; the stock controller
            -- caps desired speed at 34 and applies overly conservative corner speeds.
            LocalPlayer:SetAttribute("AutoDrive", false)
            local routeStatus = followMapNavigation(vehicle, root, orderRoute)
            if state == "ToPickup" then return "ORDER | JEMPUTAN | " .. routeStatus end
            if state == "ToDropoff" then return "ORDER | TUJUAN | " .. routeStatus end
            return "ORDER | " .. routeStatus
        end

        -- Keep the stock controller only as a fallback when the game exposes no order waypoints.
        LocalPlayer:SetAttribute("AutoDrive", true)
        if state == "ToPickup" then return "ORDER AKTIF | MENUJU PENJEMPUTAN (NATIVE)" end
        if state == "ToDropoff" then return "ORDER AKTIF | MENUJU TUJUAN (NATIVE)" end
        return "ORDER AKTIF | MENUNGGU INTERAKSI"
    end

    -- A user-selected map/facility route without an order uses its own waypoints.
    -- Keep native AutoDrive off here because its no-order branch creates random wander routes.
    LocalPlayer:SetAttribute("AutoDrive", false)
    return followMapNavigation(vehicle, root, mapRoute)
end

-- ONYX HUB compact core-style panel (same visual language as main.lua).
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

local function round(obj, px)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, px)
    c.Parent = obj
end

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(252, 174)
frame.Position = UDim2.new(1, -266, 0, 95)
frame.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = screen
round(frame, 12)

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 43)
header.BackgroundColor3 = Color3.fromRGB(17, 94, 89)
header.BorderSizePixel = 0
header.Parent = frame
round(header, 12)

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, -76, 0, 21)
title.Position = UDim2.fromOffset(12, 5)
title.BackgroundTransparency = 1
title.Text = "ONYX HUB"
title.TextColor3 = Color3.fromRGB(240, 253, 250)
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -76, 0, 13)
subtitle.Position = UDim2.fromOffset(12, 24)
subtitle.BackgroundTransparency = 1
subtitle.Text = "ROJEK AUTO NAV"
subtitle.TextColor3 = Color3.fromRGB(153, 246, 228)
subtitle.TextSize = 8
subtitle.Font = Enum.Font.GothamBold
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = header

local minimize = Instance.new("TextButton")
minimize.Name = "MinimizeButton"
minimize.Size = UDim2.fromOffset(27, 25)
minimize.Position = UDim2.new(1, -35, 0, 9)
minimize.BackgroundColor3 = Color3.fromRGB(15, 118, 110)
minimize.BorderSizePixel = 0
minimize.Text = "−"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.TextSize = 17
minimize.Font = Enum.Font.GothamBold
minimize.Parent = header
round(minimize, 7)

local miniButton = Instance.new("TextButton")
miniButton.Name = "OnyxMiniButton"
miniButton.Size = UDim2.fromOffset(48, 48)
miniButton.Position = UDim2.new(1, -62, 0, 95)
miniButton.BackgroundColor3 = Color3.fromRGB(13, 148, 136)
miniButton.BorderSizePixel = 0
miniButton.Text = "ONYX"
miniButton.TextColor3 = Color3.new(1, 1, 1)
miniButton.TextSize = 10
miniButton.Font = Enum.Font.GothamBlack
miniButton.Visible = false
miniButton.Active = true
miniButton.Parent = screen
round(miniButton, 24)

local function makeButton(name, text, x, y, width, color, height)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = UDim2.fromOffset(width, height or 32)
    b.Position = UDim2.fromOffset(x, y)
    b.BackgroundColor3 = color
    b.BorderSizePixel = 0
    b.TextColor3 = Color3.fromRGB(248, 250, 252)
    b.TextSize = 10
    b.Font = Enum.Font.GothamBold
    b.Text = text
    b.Parent = frame
    round(b, 7)
    return b
end

local toggle = makeButton("AutoNavToggle", "AUTO NAV: OFF", 12, 53, 228,
    Color3.fromRGB(127, 29, 29), 34)

local speedCaption = Instance.new("TextLabel")
speedCaption.Size = UDim2.fromOffset(110, 24)
speedCaption.Position = UDim2.fromOffset(12, 96)
speedCaption.BackgroundTransparency = 1
speedCaption.Text = "SPEED LIMIT"
speedCaption.TextColor3 = Color3.fromRGB(203, 213, 225)
speedCaption.TextSize = 9
speedCaption.Font = Enum.Font.GothamBold
speedCaption.TextXAlignment = Enum.TextXAlignment.Left
speedCaption.Parent = frame

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.fromOffset(62, 27)
speedLabel.Position = UDim2.fromOffset(12, 117)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = tostring(maxSpeed)
speedLabel.TextColor3 = Color3.fromRGB(94, 234, 212)
speedLabel.TextSize = 20
speedLabel.Font = Enum.Font.GothamBlack
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = frame

local slower = makeButton("SpeedDown", "−", 166, 108, 32, Color3.fromRGB(51, 65, 85), 34)
local faster = makeButton("SpeedUp", "+", 204, 108, 36, Color3.fromRGB(15, 118, 110), 34)

local statusPanel = Instance.new("Frame")
statusPanel.Name = "StatusPanel"
statusPanel.Size = UDim2.new(1, -24, 0, 22)
statusPanel.Position = UDim2.fromOffset(12, 145)
statusPanel.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
statusPanel.BorderSizePixel = 0
statusPanel.Parent = frame
round(statusPanel, 6)

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Size = UDim2.new(1, -12, 1, 0)
status.Position = UDim2.fromOffset(6, 0)
status.BackgroundTransparency = 1
status.Text = "STATUS: READY"
status.TextColor3 = Color3.fromRGB(253, 230, 138)
status.TextSize = 8
status.Font = Enum.Font.GothamMedium
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextTruncate = Enum.TextTruncate.AtEnd
status.Parent = statusPanel

local function refreshSpeed()
    speedLabel.Text = tostring(maxSpeed)
end

local function makeDraggable(object)
    local dragging = false
    local dragStart
    local startPosition
    object.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPosition = object.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            object.Position = UDim2.new(startPosition.X.Scale,
                startPosition.X.Offset + delta.X, startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y)
        end
    end)
end

makeDraggable(frame)
makeDraggable(miniButton)

toggle.Activated:Connect(function()
    enabled = not enabled
    if enabled then
        LocalPlayer:SetAttribute("AutoDrive", false)
        routeKey = nil
        progressIndex = 1
        lastRootPosition = nil
        lastSpeedSampleAt = nil
        measuredSpeed = 0
        smoothedSteer = 0
        lastSteerAt = nil
        lowProgressSince = nil
        reverseUntil = 0
        avoidUntil = 0
        avoidSide = 0
        toggle.Text = "AUTO NAV: ON"
        toggle.BackgroundColor3 = Color3.fromRGB(5, 150, 105)
        status.Text = "STATUS: MENUNGGU NAVIGASI / ORDER"
    else
        toggle.Text = "AUTO NAV: OFF"
        toggle.BackgroundColor3 = Color3.fromRGB(127, 29, 29)
        LocalPlayer:SetAttribute("AutoDrive", false)
        setInputs(0, 0, false)
        restoreVehicleBoost()
        status.Text = "STATUS: MANUAL"
    end
end)

slower.Activated:Connect(function()
    maxSpeed = math.max(20, maxSpeed - 5)
    refreshSpeed()
end)

faster.Activated:Connect(function()
    maxSpeed = math.min(150, maxSpeed + 5)
    refreshSpeed()
end)

minimize.Activated:Connect(function()
    frame.Visible = false
    miniButton.Visible = true
end)

miniButton.Activated:Connect(function()
    miniButton.Visible = false
    frame.Visible = true
end)

local function cleanup()
    if not alive then return end
    alive = false
    enabled = false
    if renderBound then
        RunService:UnbindFromRenderStep(BIND_NAME)
        renderBound = false
    end
    restoreVehicleBoost()
    if antiAFKConnection then
        antiAFKConnection:Disconnect()
        if sharedEnv.ONYX_ROJEK_ANTI_AFK == antiAFKConnection then
            sharedEnv.ONYX_ROJEK_ANTI_AFK = nil
        end
    end
    LocalPlayer:SetAttribute("AutoDrive", false)
    setInputs(0, 0, false)
    if screen and screen.Parent then screen:Destroy() end
end

RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Input.Value + 2, function()
    if not alive then return end
    if enabled then
        local ok, result = pcall(driveStep)
        if ok then
            lastStatus = result
            if LocalPlayer:GetAttribute("AutoDrive") == true then
                -- The stock controller hard-caps its target at 34. On clear,
                -- Keep moving past distant traffic: only yield to the native
                -- brake decision when the detected object is within 10 studs.
                local vehicle = select(1, getVehicle())
                local debugText = LocalPlayer:GetAttribute("AutoDriveDebug")
                if vehicle and type(debugText) == "string" then
                    local currentSpeed, _wantedSpeed, room, steer, _segment, _segmentCount, stop = debugText:match(
                        "v=([%-%.%d]+)%s+want=([%-%.%d]+)%s+room=([%-%.%d]+)%s+steer=([%-%.%d]+)%s+seg=(%d+)/(%d+)%s+stop=(%a+)"
                    )
                    currentSpeed = tonumber(currentSpeed)
                    room = tonumber(room)
                    steer = tonumber(steer)
                    if currentSpeed and steer
                        and (room == -1 or (room and room > 10))
                        and math.abs(steer) < 0.55 then
                        VehicleInputController.TouchThrottle = 1
                        VehicleInputController.KeyBrake = false
                    end
                end
            end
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
        status.Text = "STATUS: MANUAL"
        status.TextColor3 = Color3.fromRGB(205, 215, 225)
    end
end)
renderBound = true

refreshSpeed()
status.Text = "STATUS: MENUNGGU ORDER / NAVIGASI"
