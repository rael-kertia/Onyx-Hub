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
local maxSpeed = 100
local boostedVehicle = nil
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
            EffectiveAcceleration = vehicle:GetAttribute("EffectiveAcceleration")
        }
    end
    -- Raise the client-side limits used by the vehicle and Auto Nav controller.
    vehicle:SetAttribute("EffectiveSpeed", maxSpeed)
    vehicle:SetAttribute("EffectiveAcceleration", 28)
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
    applyVehicleBoost(vehicle)
    local targetSpeed = maxSpeed * math.min(cornerFactor, approachFactor)

    -- Probe the lane with a sphere (the stock game controller uses the same
    -- radius/height), then choose the side with more clearance instead of idling.
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local exclusions = {vehicle, workspace.Terrain}
    if LocalPlayer.Character then exclusions[#exclusions + 1] = LocalPlayer.Character end
    local runtime = workspace:FindFirstChild("RojekRuntime")
    if runtime then
        local orderProps = runtime:FindFirstChild("OrderProps")
        local customers = runtime:FindFirstChild("Customers")
        if orderProps then exclusions[#exclusions + 1] = orderProps end
        if customers then exclusions[#exclusions + 1] = customers end
    end
    params.FilterDescendantsInstances = exclusions

    local probeDistance = math.clamp(speed * 0.65 + 10, 14, 30)
    local castOrigin = root.Position + Vector3.new(0, 2.4, 0)
    local right = Vector3.new(-forward.Z, 0, forward.X)
    local frontHit = workspace:Spherecast(castOrigin + forward * 1.5, 1.7,
        forward * probeDistance, params)
    local blockedDistance = math.huge
    if frontHit and frontHit.Normal.Y < 0.7
        and frontHit.Instance.Transparency < 0.95 then
        blockedDistance = frontHit.Distance
    end

    local function sideClearance(side)
        local direction = (forward * 0.72 + right * side * 0.69).Unit
        local hit = workspace:Spherecast(castOrigin + direction * 1.5, 1.35,
            direction * 12, params)
        if not hit or hit.Normal.Y >= 0.7 or hit.Instance.Transparency >= 0.95 then
            return 12
        end
        return hit.Distance
    end

    local avoidanceActive = os.clock() < avoidUntil
    if blockedDistance < 12 and not avoidanceActive then
        local leftClear = sideClearance(-1)
        local rightClear = sideClearance(1)
        if math.max(leftClear, rightClear) >= 4.5 then
            avoidSide = rightClear >= leftClear and 1 or -1
            avoidUntil = os.clock() + 1.15
            avoidanceActive = true
        else
            reverseUntil = math.max(reverseUntil, os.clock() + 1.1)
        end
    end

    if avoidanceActive then
        local lateralAim = (forward * 0.55 + right * avoidSide * 0.9).Unit
        local avoidCross = forward.X * lateralAim.Z - forward.Z * lateralAim.X
        steer = math.clamp(math.atan2(avoidCross, forward:Dot(lateralAim)) * 1.8, -1, 1)
        targetSpeed = math.min(targetSpeed, 13)
    end

    -- Detect a genuine stall. Reverse briefly, then retry with the opposite
    -- steering bias; this mirrors the recovery behavior in the game's controller.
    if speed < 1.1 and targetSpeed > 6 and destinationDistance > 10 then
        lowProgressSince = lowProgressSince or now
        if now - lowProgressSince > 1.8 and now >= reverseUntil then
            reverseUntil = now + 1.25
            avoidUntil = now + 2.6
            if avoidSide == 0 then
                local leftClear = sideClearance(-1)
                local rightClear = sideClearance(1)
                avoidSide = rightClear >= leftClear and 1 or -1
            else
                avoidSide = -avoidSide
            end
            lowProgressSince = now
        end
    else
        lowProgressSince = nil
    end

    if now < reverseUntil then
        -- VehicleInputController accepts negative TouchThrottle for reverse.
        setInputs(-0.3, math.clamp(-steer, -0.8, 0.8), false)
        return "TERHALANG - MUNDUR & CARI JALAN"
    end

    if blockedDistance < 5 and not avoidanceActive then
        -- A close obstacle with no safe side: reverse/reposition, never wait forever.
        reverseUntil = now + 1
        setInputs(-0.3, 0.35, false)
        return "JALAN TERTUTUP - MUNDUR"
    end

    if blockedDistance < math.huge then
        targetSpeed = math.min(targetSpeed, math.clamp((blockedDistance - 3) * 2.2, 6, 18))
    end

    if speed > targetSpeed + 3 then
        setInputs(0, steer, true)
    else
        setInputs(1, math.abs(steer) < 0.035 and 0 or steer, false)
    end

    local obstacleStatus = avoidanceActive and " | MENGHINDAR" or ""
    return string.format("%s | %.0f/%.0f | belok %.0f°%s", label, speed, targetSpeed,
        math.deg(headingError), obstacleStatus)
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
        lowProgressSince = nil
        reverseUntil = 0
        avoidUntil = 0
        avoidSide = 0
        toggle.Text = "AUTO NAV: ON"
        toggle.BackgroundColor3 = Color3.fromRGB(5, 150, 105)
        status.Text = "STATUS: MENCARI RUTE"
    else
        toggle.Text = "AUTO NAV: OFF"
        toggle.BackgroundColor3 = Color3.fromRGB(127, 29, 29)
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
status.Text = "STATUS: SIAP - TERIMA ORDER MANUAL"
